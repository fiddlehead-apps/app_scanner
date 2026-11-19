# Sola Scanner on TestFlight

A step-by-step guide from this repository to testers who have the app on their
iPhone. Steps 1–7 get the app to **internal testers** (you and up to 100 people
in your App Store Connect team, no review). Step 8 adds **external testers** (up
to 10,000 people by email or public link, after a short Beta App Review).

## What is already prepared in the repo

| File | Purpose |
| --- | --- |
| `Config/SolaScanner-Info.plist` | `ITSAppUsesNonExemptEncryption = NO`. The app uses no encryption beyond what iOS provides, so App Store Connect won't ask the export compliance question for each build. |
| `SolaScanner/PrivacyInfo.xcprivacy` | Privacy manifest: no tracking, no data collected, and the reason for the one "required reason" API the app uses (file dates, in `Files.setDate`). Builds without it get rejected with ITMS-91053. |
| `Config/ExportOptions-TestFlight.plist` | Tells Xcode to sign the archive for App Store Connect and upload it. |
| `build.sh --archive` | Archives a Release build into Xcode's archive folder, for uploading from the Organizer. |
| `build.sh --testflight` | Archives and uploads in one go. |
| `docs/privacy.html` | Privacy policy (German and English) to put online. Needed for external testing. |
| This guide | The steps, plus every text App Store Connect asks for (sections 4 and 8). |

Every archive gets a new build number from the date and time, such as
`20261119.1430`. The version stays `1.0` (`MARKETING_VERSION` in the project)
until you change it.

Already checked: the app icon is 1024 × 1024 without alpha, the camera has a
usage text in English and German, iPad supports all orientations, and a local
archive builds and contains the privacy manifest.

---

## Step 1: Check your Apple Developer account

TestFlight needs a **paid** Apple Developer Program membership (99 € per year).
The free Personal Team can't upload.

1. Open [developer.apple.com/account](https://developer.apple.com/account) and
   check **Membership details**. The team ID must be `Z4Z62632W2`, which is the
   team in `Config/Config.xcconfig` and `../sola-local.xcconfig`. If your paid
   team has a different ID, put it in `../sola-local.xcconfig` as
   `SOLA_TEAM = <ID>`.
2. Open [appstoreconnect.apple.com](https://appstoreconnect.apple.com) →
   **Business** (or **Agreements, Tax, and Banking**) and accept any pending
   agreements. For a free app, the Apple Developer Program License Agreement is
   enough. You don't need the paid apps agreement or tax forms.
3. Your role must be **Account Holder** or **Admin**. With a lower role, Xcode
   can't create the distribution certificate in step 5.

## Step 2: Sign in to Xcode

1. Xcode → **Settings…** → **Accounts**.
2. Add your Apple Account with **+** if it isn't listed.
3. Select the team. It must **not** say "(Personal Team)". If it does, the
   membership isn't active for this account yet.

## Step 3: Freeze what you upload

TestFlight builds should match a commit, so you know what testers have.

```sh
./build.sh --sim        # compiles?
./build.sh              # try it on your own iPhone once more
git add -A && git commit -m "TestFlight 1.0"
```

After the upload in step 5, tag the commit with the build number it printed,
for example `git tag testflight-20261119.1430`.

## Step 4: Create the app in App Store Connect

1. App Store Connect → **Apps** → **+** → **New App**.
2. Fill in the form:

   | Field | Value |
   | --- | --- |
   | Platforms | iOS |
   | Name | `Sola Scanner` (30 characters max, must be unique in the whole App Store; if it's taken, try `Sola Scanner – PDF`) |
   | Primary Language | German (or English, if most testers read English) |
   | Bundle ID | `eu.fiddlehead.sola.scanner` |
   | SKU | `eu.fiddlehead.sola.scanner` (internal only, never shown) |
   | User Access | Full Access |

   The name in App Store Connect is the store name only. The name under the
   icon on the home screen stays "Sola Scanner" either way.

3. **If the bundle ID isn't in the list:** your device builds registered it
   with a different team, or not at all. Register it at
   [developer.apple.com/account/resources/identifiers](https://developer.apple.com/account/resources/identifiers/list):
   **+** → **App IDs** → **App** → **Explicit**, enter
   `eu.fiddlehead.sola.scanner`, give it the description "Sola Scanner", and
   leave all capabilities off. Then reload the New App form.

4. In the new app, open **App Information** and set the **Category** to
   *Productivity*. It's optional for TestFlight, but you'll need it later.

## Step 5: Upload the first build

Pick one of the three ways. **A** is the quickest.

### A. With the script (uses your Xcode account)

```sh
./build.sh --testflight
```

It prints two ✓ lines, for the archive and the upload. The first upload takes
longer, because Xcode creates an **Apple Distribution** certificate in your
account (managed by Apple, nothing to install). If the upload fails, the log
path is printed. See the troubleshooting section below.

### B. With Xcode's Organizer (if you prefer clicking, or A fails)

```sh
./build.sh --archive
```

Then in Xcode: **Window** → **Organizer** → **Archives** → select *Sola Scanner
\<build number\>* → **Distribute App** → **TestFlight & App Store** →
**Distribute**. The Organizer shows signing problems more clearly than the
script.

### C. With an App Store Connect API key (no Xcode login, also for CI)

1. App Store Connect → **Users and Access** → **Integrations** → **App Store
   Connect API** → **Team Keys** → **+**. Name it "Sola upload" and give it
   the **Admin** role, so it may create the distribution certificate.
2. Download the `.p8` file. **This is only possible once.** Store it as
   `~/.appstoreconnect/private_keys/AuthKey_<KEY ID>.p8` and keep it out of
   git.
3. Note the **Key ID** and the **Issuer ID** shown above the list, then run:

```sh
ASC_KEY_ID=<Key ID> ASC_ISSUER_ID=<Issuer ID> \
ASC_KEY_PATH=~/.appstoreconnect/private_keys/AuthKey_<Key ID>.p8 \
./build.sh --testflight
```

## Step 6: Wait for processing

App Store Connect → your app → **TestFlight**. The build first appears as
*Processing*. This usually takes 5–30 minutes, and Apple emails you when it's
done. If Apple finds a problem (icon, privacy manifest, Info.plist), the email
says so with an ITMS error number.

Because of `ITSAppUsesNonExemptEncryption = NO`, there is no "Missing
Compliance" warning. If one appears anyway, answer: *None of the algorithms
mentioned above*.

## Step 7: Internal testing (you and your team)

1. **TestFlight** → **Internal Testing** → **+** → create a group, for example
   "Team". Leave *Enable automatic distribution* on, so new builds reach the
   group by themselves.
2. Add testers. Internal testers must be users of your App Store Connect team
   (**Users and Access** → **+** to invite someone). You are one already.
3. Add the build to the group, if automatic distribution didn't do it.
4. On the iPhone: install **TestFlight** from the App Store, open the
   invitation email or the TestFlight app, and tap **Install**.

There's no review. The build is available as soon as processing is done.

## Step 8: External testing (friends, family, anyone)

### 8.1 Put the privacy policy online

External testing needs a privacy policy URL.

1. Fill in the placeholders in `docs/privacy.html`: `[Name]`, the address and
   `[Kontakt-E-Mail]` / `[contact email]`. German law (DSGVO) requires a
   name and an address you can be reached at.
2. Commit and push.
3. GitHub → `fiddlehead-apps/app_scanner` → **Settings** → **Pages** →
   *Deploy from a branch*. Pick branch `main`, folder `/docs`, and **Save**.
4. After about a minute, the policy is at
   `https://fiddlehead-apps.github.io/app_scanner/privacy.html`.

You can host the file on your own website instead. Any public URL works.

### 8.2 Fill in the Test Information

**TestFlight** → **Test Information** (in the sidebar, under *Additional
Information*). Fill it in for the primary language, and add the other language
with the language menu at the top.

**Beta App Description, German:**

```text
Sola Scanner scannt Dokumente mit der iPhone-Kamera und legt sie als durchsuchbares PDF in einem Ordner deiner Wahl ab, mit einem Dateinamen nach deiner Vorlage. Auf Wunsch liest Apple Intelligence Titel, Absender, Datum und Betrag aus dem Dokument. Außerdem lassen sich vorhandene PDFs öffnen, aufbessern (z. B. Schatten entfernen, Schwarzweiß) und neu benennen. Alles läuft auf dem Gerät: kein Konto, kein Server.
```

**Beta App Description, English:**

```text
Sola Scanner scans documents with the iPhone camera and saves them as searchable PDFs in a folder you choose, named from your own template. If you like, Apple Intelligence reads the title, sender, date and amount from the document. You can also open existing PDFs, clean them up (remove shadows, black and white) and rename them. Everything runs on the device: no account, no server.
```

The remaining fields:

| Field | Value |
| --- | --- |
| Feedback Email | the address that should receive tester feedback |
| Marketing URL | leave empty |
| Privacy Policy URL | `https://fiddlehead-apps.github.io/app_scanner/privacy.html` |
| Beta App Review contact | your first and last name, phone and email (only Apple sees these) |
| Sign-in required | **No** |

**Review Notes:**

```text
No account or sign-in. To test: tap "Scan" and point the camera at any printed page. "Photos" and "PDF" use existing images or PDFs instead. Scans are saved to Files > On My iPhone > Sola Scanner unless another folder is chosen under "Save to". Reading title, sender and date needs a device with Apple Intelligence turned on; without it, the app saves the PDF with text recognition only. All processing happens on the device; the app makes no network requests.
```

### 8.3 Create the group and submit

1. **TestFlight** → **External Testing** → **+** → create a group, for example
   "Beta".
2. **Builds** → **+** → choose the build. In **What to Test**, paste one of
   the texts below.
3. Submit for review. The first build of a version needs **Beta App Review**,
   which usually takes less than a day. Later builds of the same version
   usually go through faster.
4. When the build is approved, add testers in either of two ways:
   - **Testers** → **+**: by email. Testers get an invitation.
   - **Public Link**: turn it on and share the link. You can set a tester limit.

**What to Test, German:**

```text
Danke fürs Testen! Bitte probiere vor allem:
• Mehrere Dokumente scannen (Brief mit mehreren Seiten, Kassenbon). Stimmen Name, Datum und Absender?
• Unter „Speichern in“ einen anderen Ordner wählen (iCloud Drive, USB-Stick) und hineinscannen.
• Eine eigene Namensvorlage bauen, z. B. {Datum} {Absender} {Titel}.
• Apple Intelligence aus- und wieder einschalten (falls dein iPhone es hat).
• Ein vorhandenes PDF über „PDF“ öffnen, ein Aussehen wählen, dann „Kopie sichern“ und „Original ersetzen“.
• Die Suche unter „Letzte Scans“ und in der iPhone-Suche (Spotlight).
• Umbenennen, aus der Liste entfernen, Datei löschen.
Fehler, falsche Namen oder Dateien am falschen Ort bitte mit einem Screenshot melden: im TestFlight-Screenshot-Menü auf „Feedback senden“ tippen.
```

**What to Test, English:**

```text
Thanks for testing! Please try in particular:
• Scan several documents (a multi-page letter, a receipt). Are the name, date and sender right?
• Choose another folder under "Save to" (iCloud Drive, a USB drive) and scan into it.
• Build your own name template, e.g. {Date} {Sender} {Title}.
• Turn Apple Intelligence off and on again (if your iPhone has it).
• Open an existing PDF with "PDF", pick a page look, then try "Save copy" and "Replace original".
• Search under "Recent scans" and in the iPhone search (Spotlight).
• Rename, remove from the list, delete the file.
Please report bugs, wrong names or files in the wrong place with a screenshot: take a screenshot and tap "Send Feedback" in the TestFlight menu.
```

Testers need **iOS 26** or later. The Apple Intelligence features also need a
device that supports Apple Intelligence. Everything else works without it.

## Step 9: Read the feedback

**TestFlight** → **Feedback**. There you find **Screenshots** (with the tester's
comment) and **Crashes**. You can open crash logs in Xcode under **Window** →
**Organizer** → **Crashes**. Symbols are uploaded with every build, so the logs
show function names.

## Step 10: Next builds

1. Fix, commit, then run `./build.sh --testflight` again. The build number
   increases by itself.
2. Internal groups with automatic distribution get the build right after
   processing. For external groups, add the build to the group and update
   *What to Test*.
3. For a new **version** (for example `1.1`), change `MARKETING_VERSION` in
   Xcode (target → General → Version) or in `project.pbxproj`, in both
   configurations. The first build of each new version goes through Beta App
   Review again.
4. TestFlight builds expire after **90 days**. Upload a new one before then.

---

## Troubleshooting

| Message | Cause and fix |
| --- | --- |
| `No Account for Team "Z4Z62632W2"` / `No signing certificate "iOS Distribution" found` | Xcode isn't signed in with an account of that team, or your role is too low to create the certificate. Repeat step 2. Account Holder or Admin role is needed. |
| `Cloud signing permission error` | Your role lacks *Access to Cloud Managed Distribution Certificate*. The Account Holder can grant it under **Users and Access**, or can run the upload once. |
| `No profiles for 'eu.fiddlehead.sola.scanner' were found` | The bundle ID is registered in another team. Register it in this team (step 4.3), or change `BUNDLE_ID_PREFIX` in `../sola-local.xcconfig` and use the new ID in App Store Connect. |
| `Error Downloading App Information` / `No suitable application records were found` | The App Store Connect app (step 4) is missing, or has a different bundle ID. |
| `The bundle version must be higher than the previously uploaded version` | You set `BUILD_NUMBER` by hand to a number already used. Leave it unset. |
| `ITMS-91053: Missing API declaration` | The app now uses another "required reason" API. Add it to `SolaScanner/PrivacyInfo.xcprivacy`. |
| `ITMS-90717: Invalid large app icon` | The icon got an alpha channel. Regenerate it with `python3 tools/make_icon.py`. |
| The build stays on *Processing* for hours | This happens sometimes on Apple's side. Wait, or upload a new build. |
| Testers don't see the build | Is the build added to their group? Has external review finished? Are the testers on iOS 26? |

## Later, for the App Store (not needed for TestFlight)

- **App Privacy:** answer *Data Not Collected*. The app sends nothing anywhere
  (see `PrivacyInfo.xcprivacy`).
- **Screenshots:** iPhone 6.9″, and iPad 13″ because the app supports iPad.
  The debug launch arguments `-debugScreen sample` and `-debugScreen pdf` help
  in the simulator.
- **Store texts:** a description, keywords, a support URL and an age rating
  questionnaire (everything "None", which gives 4+).
- **Pricing:** Free, and the countries to sell in.
