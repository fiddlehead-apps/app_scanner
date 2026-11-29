#if DEBUG
import UIKit

/// A made-up letter as a camera page, to try the whole flow in the simulator (`-debugScreen sample`).
/// German or English, following the app language.
enum DebugSample {
    private static let german: [(String, CGFloat, Bool)] = [
        ("Stadtwerke Musterstadt GmbH · Hafenstraße 12 · 12345 Musterstadt", 26, false),
        ("Familie Beispiel", 34, false),
        ("Lindenweg 3", 34, false),
        ("12345 Musterstadt", 34, false),
        ("Musterstadt, 14.10.2026", 34, false),
        ("Rechnung Nr. 2026-10-4471", 46, true),
        ("Stromlieferung 01.09.2026 bis 30.09.2026", 34, false),
        ("Verbrauch: 212 kWh", 34, false),
        ("Grundpreis: 12,90 €", 34, false),
        ("Arbeitspreis: 71,30 €", 34, false),
        ("Gesamtbetrag: 84,20 €", 38, true),
        ("Der Betrag wird am 28.10.2026 von Ihrem Konto abgebucht.", 34, false),
        ("Mit freundlichen Grüßen", 34, false),
        ("Ihre Stadtwerke Musterstadt", 34, false),
    ]

    private static let english: [(String, CGFloat, Bool)] = [
        ("Northside Energy Ltd · 12 Harbour Street · Springfield", 26, false),
        ("The Example Family", 34, false),
        ("3 Linden Way", 34, false),
        ("Springfield 12345", 34, false),
        ("Springfield, October 14, 2026", 34, false),
        ("Invoice No. 2026-10-4471", 46, true),
        ("Electricity supply September 1 to 30, 2026", 34, false),
        ("Consumption: 212 kWh", 34, false),
        ("Standing charge: $12.90", 34, false),
        ("Unit charge: $71.30", 34, false),
        ("Total amount: $84.20", 38, true),
        ("The amount will be debited from your account on October 28, 2026.", 34, false),
        ("Kind regards", 34, false),
        ("Your Northside Energy team", 34, false),
    ]

    static func letter() -> UIImage {
        let size = CGSize(width: 1240, height: 1754)
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        return UIGraphicsImageRenderer(size: size, format: format).image { _ in
            UIColor.white.setFill()
            UIRectFill(CGRect(origin: .zero, size: size))
            let lines = Bundle.main.preferredLocalizations.first == "de" ? german : english
            var y: CGFloat = 120
            for (text, size, bold) in lines {
                let font = UIFont.systemFont(ofSize: size, weight: bold ? .bold : .regular)
                (text as NSString).draw(at: CGPoint(x: 110, y: y), withAttributes: [.font: font, .foregroundColor: UIColor.black])
                y += size * 2.2
            }
        }
    }

    /// The letter as a PDF with only a picture and no text, like a phone photo of the page:
    /// yellowish light and a shadow across it, for trying the page looks.
    static func pdf() -> URL {
        let image = letter()
        let bounds = CGRect(x: 0, y: 0, width: 595, height: 842)
        let data = UIGraphicsPDFRenderer(bounds: bounds).pdfData { context in
            context.beginPage()
            image.draw(in: bounds)
            let colors = [UIColor(red: 0.55, green: 0.5, blue: 0.4, alpha: 0.55).cgColor,
                          UIColor(red: 0.95, green: 0.88, blue: 0.7, alpha: 0.25).cgColor]
            if let shadow = CGGradient(colorsSpace: CGColorSpaceCreateDeviceRGB(), colors: colors as CFArray, locations: [0, 1]) {
                context.cgContext.setBlendMode(.multiply)
                context.cgContext.drawLinearGradient(shadow, start: .zero, end: CGPoint(x: bounds.maxX, y: bounds.maxY), options: [])
            }
        }
        let url = URL.temporaryDirectory.appending(path: "Scan 0815.pdf")
        try? data.write(to: url)
        return url
    }
}
#endif
