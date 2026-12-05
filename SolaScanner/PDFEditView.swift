import SwiftUI

/// A PDF opened from the Files app: choose a page look, let Apple Intelligence name it, then save.
struct PDFEditView: View {
    let editor: PDFEditor
    let store: Store
    @Environment(\.dismiss) private var dismiss
    @Environment(\.scenePhase) private var scenePhase
    @State private var aiStatus = Assistant.status
    @State private var confirmReplace = false

    private var working: Bool {
        switch editor.phase {
        case .loading, .thinking, .saving: true
        default: false
        }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 18) {
                    switch editor.phase {
                    case .loading:
                        progress("Opening the PDF…")
                    case .saving:
                        progress(editor.look != .original || !editor.hasText ? "Redrawing the pages and reading the text…" : "Saving…")
                    case .failed(let message):
                        failed(message)
                    case .done:
                        done
                    case .ready, .thinking:
                        previewCard
                        lookCard
                        aiCard
                        nameCard
                    }
                }
                .padding(20)
            }
            .scrollDismissesKeyboard(.interactively)
            .background(Color.bg)
            .navigationTitle(editor.phase == .done ? String(localized: "Saved") : editor.file.lastPathComponent)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                if editor.phase == .done {
                    ToolbarItem(placement: .confirmationAction) {
                        Button("Done") { dismiss() }
                    }
                } else {
                    ToolbarItem(placement: .cancellationAction) {
                        Button("Cancel") { dismiss() }
                            .disabled(editor.phase == .saving)
                    }
                }
            }
            .safeAreaInset(edge: .bottom) {
                if editor.phase == .ready || editor.phase == .thinking { saveButtons }
            }
            .confirmationDialog("The original file is overwritten with the new version.",
                                isPresented: $confirmReplace, titleVisibility: .visible) {
                Button("Replace original", role: .destructive) { Task { await editor.save(.replace) } }
            }
        }
        .interactiveDismissDisabled(working)
        .task { await editor.load() }
        .task(id: editor.look) { await editor.updatePreview() }
        .onChange(of: scenePhase) { _, phase in
            if phase == .active { aiStatus = Assistant.status }
        }
    }

    // MARK: Editing

    @ViewBuilder
    private var previewCard: some View {
        VStack(spacing: 8) {
            Group {
                if editor.look == .original, let document = editor.document {
                    PDFPreview(document: document)
                } else if let preview = editor.preview {
                    Image(decorative: preview, scale: 1)
                        .resizable()
                        .scaledToFit()
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                        .background(Color(uiColor: .secondarySystemBackground))
                } else {
                    ProgressView()
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                        .background(Color(uiColor: .secondarySystemBackground))
                }
            }
            .frame(height: 440)
            .clipShape(.rect(cornerRadius: 16))
            .overlay(RoundedRectangle(cornerRadius: 16).strokeBorder(Color.line, lineWidth: 1.5))
            Text(editor.look == .original ? String(localized: "\(editor.pageCount) pages")
                                          : String(localized: "Preview of page 1 of \(editor.pageCount)"))
                .font(.system(size: 13))
                .foregroundStyle(Color.muted)
        }
    }

    private var lookCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Page look").sectionTitle()
            FlowLayout(spacing: 8, lineSpacing: 8) {
                ForEach(PageLook.allCases, id: \.self) { look in
                    let selected = editor.look == look
                    Button { editor.look = look } label: {
                        Text(look.label)
                            .font(.system(size: 14, weight: .semibold))
                            .padding(.horizontal, 14)
                            .frame(height: 34)
                            .foregroundStyle(selected ? Color.brandInk : Color.brand)
                            .background(selected ? Color.brand : Color.brandSoft, in: .capsule)
                    }
                    .buttonStyle(PressStyle())
                    .accessibilityAddTraits(selected ? .isSelected : [])
                }
            }
            .disabled(editor.phase != .ready)
            Group {
                if editor.losesSharpText {
                    Label("This PDF has its own text, probably made on a computer. A page look turns the pages into pictures: the text stays searchable but is no longer sharp.",
                          systemImage: "exclamationmark.triangle")
                        .foregroundStyle(Color.danger)
                } else if !editor.hasText {
                    Text("The PDF has no text yet. Saving adds text recognition, so the Files app can search it.")
                        .foregroundStyle(Color.muted)
                } else if editor.look != .original {
                    Text("The pages are redrawn and their text is read again.")
                        .foregroundStyle(Color.muted)
                }
            }
            .font(.system(size: 13))
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .card()
    }

    @ViewBuilder
    private var aiCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Apple Intelligence").sectionTitle()
            if editor.phase == .thinking {
                HStack(spacing: 12) {
                    ProgressView()
                    Text("Apple Intelligence is reading the document…")
                        .font(.system(size: 15, weight: .medium))
                        .foregroundStyle(Color.muted)
                }
            } else if let info = editor.info {
                InfoGrid(info: info)
            } else {
                Button { Task { await editor.analyze() } } label: {
                    Label("Read title, sender and date", systemImage: "sparkles")
                        .font(.system(size: 16, weight: .semibold))
                }
                .disabled(aiStatus != .ready)
                Text(editor.noInfo ? String(localized: "Apple Intelligence couldn't read anything useful from this document.")
                                   : aiStatus == .ready ? String(localized: "Suggests a file name from your name template and fills in title, sender, date, keywords and summary.")
                                                        : aiStatus.message)
                    .font(.system(size: 13))
                    .foregroundStyle(Color.muted)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .card()
    }

    private var nameCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("File name").sectionTitle()
            HStack(spacing: 4) {
                TextField("Name", text: Binding(get: { editor.name }, set: { editor.name = $0 }))
                    .font(.system(size: 17))
                    .autocorrectionDisabled()
                    .submitLabel(.done)
                Text(verbatim: ".pdf")
                    .font(.system(size: 17))
                    .foregroundStyle(Color.muted)
            }
            .padding(12)
            .background(Color.bg, in: .rect(cornerRadius: 12))
            if let suggestion = editor.suggestedName, editor.name == suggestion {
                Text("Made from your name template.")
                    .font(.system(size: 13))
                    .foregroundStyle(Color.muted)
            }
        }
        .card()
        .disabled(editor.phase != .ready)
    }

    private var saveButtons: some View {
        VStack(spacing: 6) {
            HStack(spacing: 12) {
                Button("Replace original") { confirmReplace = true }
                    .buttonStyle(BigButtonStyle(primary: false))
                Button("Save copy") { Task { await editor.save(.copy) } }
                    .buttonStyle(BigButtonStyle(primary: true))
            }
            .disabled(editor.phase != .ready)
            Text("Copy goes to “\(store.currentFolder.name)”")
                .font(.system(size: 12))
                .foregroundStyle(Color.muted)
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 10)
        .background { Color.bg.ignoresSafeArea() }
    }

    // MARK: States

    private func progress(_ text: LocalizedStringKey) -> some View {
        VStack(spacing: 16) {
            ProgressView()
                .controlSize(.large)
            Text(text)
                .font(.system(size: 17, weight: .semibold))
                .foregroundStyle(Color.muted)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.top, 160)
    }

    private func failed(_ message: String) -> some View {
        VStack(spacing: 14) {
            Image(systemName: "exclamationmark.triangle.fill")
                .font(.system(size: 44))
                .foregroundStyle(Color.danger)
            Text("Not saved")
                .font(.system(size: 22, weight: .bold))
            Text(message)
                .foregroundStyle(Color.muted)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.top, 120)
    }

    private var done: some View {
        VStack(spacing: 14) {
            if let folder = editor.fellBack {
                note("“\(folder)” couldn't be reached, so the copy went into the Sola Scanner folder. Pick the folder again in the settings.")
            }
            if editor.notRenamed {
                note("The file was saved, but this place doesn't allow renaming it, so it kept its name.")
            }
            VStack(alignment: .leading, spacing: 12) {
                HStack(alignment: .top, spacing: 12) {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.system(size: 26))
                        .foregroundStyle(Color.good)
                    VStack(alignment: .leading, spacing: 3) {
                        Text(editor.saved.flatMap { saved in store.records.first { $0.id == saved.id } }?.fileName ?? editor.savedName)
                            .font(.system(size: 17, weight: .semibold))
                            .foregroundStyle(Color.ink)
                        Label(editor.savedPlace, systemImage: "folder")
                            .font(.system(size: 14))
                            .foregroundStyle(Color.muted)
                    }
                    Spacer(minLength: 0)
                }
                if let info = editor.info {
                    Divider()
                    InfoGrid(info: info)
                }
                if let saved = editor.saved {
                    NavigationLink { DocumentView(store: store, id: saved.id) } label: {
                        Label("Show", systemImage: "doc.text.magnifyingglass")
                    }
                    .font(.system(size: 15, weight: .semibold))
                } else {
                    Text("The file isn't in one of the app's folders, so it doesn't appear under Recent scans.")
                        .font(.system(size: 13))
                        .foregroundStyle(Color.muted)
                }
            }
            .card()
        }
    }

    private func note(_ text: LocalizedStringKey) -> some View {
        Label(text, systemImage: "exclamationmark.triangle")
            .font(.system(size: 14))
            .foregroundStyle(Color.danger)
            .frame(maxWidth: .infinity, alignment: .leading)
            .card()
    }
}
