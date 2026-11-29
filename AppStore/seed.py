#!/usr/bin/env python3
"""Writes a scanner.json with made-up scans for App Store screenshots.

    seed.py de|en <path/to/scanner.json>

The entries only fill the list on the start screen; their PDFs don't exist.
"""
import json
import sys
from datetime import datetime, timedelta, timezone

LOCAL = "00000000-0000-0000-0000-000000000001"

SCANS = {
    "de": [
        ("Bescheid Grundsteuer 2027", "notice", "Stadt Musterstadt", "2026-11-10", "286,00 €",
         "Grundsteuer für 2027, fällig in vier Raten ab 15.02.2027.", ["Grundsteuer", "Bescheid", "Stadt"]),
        ("Kassenbon Baumarkt", "receipt", "Baumarkt Huber", "2026-11-07", "47,95 €",
         "Farbe, Pinsel und Abdeckfolie, bar bezahlt.", ["Kassenbon", "Baumarkt", "Renovierung"]),
        ("Beitragsrechnung Kfz-Versicherung", "invoice", "Nordlicht Versicherung AG", "2026-11-02", "412,80 €",
         "Jahresbeitrag für Haftpflicht und Teilkasko, Abbuchung am 01.12.2026.", ["Versicherung", "Auto", "Beitrag"]),
        ("Mietvertrag Lindenweg 3", "contract", "Hausverwaltung Sonnenhof", "2026-10-20", "",
         "Mietvertrag für die Wohnung im 2. OG, Beginn 01.12.2026, Kaltmiete 890 €.", ["Miete", "Vertrag", "Wohnung"]),
        ("Lohnsteuerbescheinigung 2025", "certificate", "Beispiel GmbH", "2026-02-12", "",
         "Bescheinigung über Bruttolohn und einbehaltene Lohnsteuer 2025.", ["Steuer", "Lohn", "2025"]),
    ],
    "en": [
        ("Property tax notice 2027", "notice", "City of Springfield", "2026-11-10", "$286.00",
         "Property tax for 2027, due in four installments from February 15, 2027.", ["property tax", "notice", "city"]),
        ("Hardware store receipt", "receipt", "Miller Hardware", "2026-11-07", "$47.95",
         "Paint, brushes and drop cloth, paid in cash.", ["receipt", "hardware", "renovation"]),
        ("Car insurance premium", "invoice", "Northern Light Insurance", "2026-11-02", "$412.80",
         "Annual premium for liability and comprehensive cover, charged on December 1, 2026.", ["insurance", "car", "premium"]),
        ("Lease agreement 3 Linden Way", "contract", "Sunny Court Property Management", "2026-10-20", "",
         "Lease for the second-floor apartment from December 1, 2026, rent $890.", ["lease", "contract", "apartment"]),
        ("Annual tax statement 2025", "certificate", "Example Inc.", "2026-02-12", "",
         "Statement of gross pay and tax withheld in 2025.", ["tax", "wages", "2025"]),
    ],
}


def main():
    lang, path = sys.argv[1], sys.argv[2]
    now = datetime.now(timezone.utc).replace(microsecond=0)
    records = []
    for i, (title, kind, sender, date, amount, summary, keywords) in enumerate(SCANS[lang]):
        records.append({
            "id": f"5C0A0000-0000-0000-0000-00000000000{i + 1}",
            "fileName": f"{date} {title}.pdf",
            "folderID": LOCAL,
            "folderName": "Sola Scanner",
            "created": (now - timedelta(days=1 + i * 3, hours=i * 2)).isoformat().replace("+00:00", "Z"),
            "pages": [2, 1, 1, 4, 1][i],
            "text": f"{sender} {title} {summary}",
            "info": {"title": title, "kind": kind, "sender": sender, "date": date, "amount": amount,
                     "summary": summary, "keywords": keywords},
        })
    data = {"records": records, "folders": [], "currentFolder": LOCAL,
            "template": "{Date} {Title}", "counter": 6, "splitPages": False, "useAI": True}
    with open(path, "w", encoding="utf-8") as f:
        json.dump(data, f, ensure_ascii=False)


if __name__ == "__main__":
    main()
