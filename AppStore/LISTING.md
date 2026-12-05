# Sola Scanner: App Store listing

Everything App Store Connect asks for. The store texts are in [`metadata/`](metadata)
in fastlane format; `fastlane metadata` uploads them (see [GUIDE.md](GUIDE.md)).

Not in the repo: the phone number of the review contact (`ASC_REVIEW_PHONE`). The app page,
privacy policy and support page are on fiddlehead.eu (repository `fiddlehead.eu`,
folder `sola-scanner/`).

## App Information (once per app)

| Field | Value |
| --- | --- |
| Name | Sola Scanner |
| Bundle ID | eu.fiddlehead.sola.scanner |
| SKU | eu.fiddlehead.sola.scanner |
| Primary language | German (de-DE), as chosen when the app was created |
| Category | Productivity |
| Secondary category | Utilities |
| Content rights | No, it does not contain, show or access third-party content |
| Age rating | 4+ (all answers "None" / "No", see below) |
| Privacy Policy URL | https://fiddlehead.eu/sola-scanner/privacy/ |

### Age rating questionnaire

Every content question (violence, sexual content, profanity, horror, alcohol and
drugs, medical or treatment information, gambling, contests): **None**.

| Question | Answer |
| --- | --- |
| Parental controls | No |
| Age assurance | No |
| Unrestricted web access | No |
| User-generated content | No |
| Messaging and chat | No |
| Advertising | No |
| Loot boxes / simulated gambling | No |

Result: **4+**.

### App Privacy

- "Do you or your third-party partners collect data from this app?" **No, we do
  not collect data from this app.**
- Result on the store page: **Data Not Collected**.

This matches `SolaScanner/PrivacyInfo.xcprivacy` (no tracking, no collected data
types). Crash reports and TestFlight feedback come from Apple, only from users who
opted in, and don't count as the app collecting data.

### Pricing and Availability

| Field | Value |
| --- | --- |
| Price | Free (USD 0.00) |
| Availability | All countries or regions |
| Pre-orders | No |

Apple Intelligence isn't offered everywhere (for example mainland China). There
the app saves scans with text recognition only, as on devices without Apple
Intelligence.

## Store texts (fastlane format)

The texts are single files in [`metadata/`](metadata), one per field and language.
They are the only source: change them there, then upload them with
`fastlane metadata` (see the GUIDE, step 8). `fastlane check` checks the length
limits.

| Field | File |
| --- | --- |
| Name (30) | `metadata/<language>/name.txt` |
| Subtitle (30) | `metadata/<language>/subtitle.txt` |
| Promotional text (170, can change any time without review) | `metadata/<language>/promotional_text.txt` |
| Description (4000) | `metadata/<language>/description.txt` |
| Keywords (100 bytes, commas, no spaces; umlauts count twice) | `metadata/<language>/keywords.txt` |
| Support, marketing, privacy policy URL | `metadata/<language>/support_url.txt`, `marketing_url.txt`, `privacy_url.txt` |
| What's New (from 1.1 on) | `metadata/<language>/release_notes.txt` (create it) |
| Copyright, categories | `metadata/copyright.txt`, `primary_category.txt`, `secondary_category.txt` |
| Age rating (all "None" / "No") | `metadata/age_rating.json` |
| Content rights (no third-party content) | `metadata/content_rights.txt` |
| Review notes and contact | `metadata/review_information/*.txt`; the phone number stays out of the public repo, in `ASC_REVIEW_PHONE` |

`<language>` is `de-DE` (primary language of the App Store record) or `en-US`.
Words from the name are indexed anyway, so the keywords leave them out.

## Screenshots

Made by `AppStore/screenshots.sh` into `AppStore/screenshots/<de-DE|en-US>/` (not in
git; run the script again to get them). `fastlane metadata` uploads them in this order:

| # | File | Shows |
| --- | --- | --- |
| 1 | `*-1-home.png` | Start screen: folder, name template, recent scans |
| 2 | `*-2-scan.png` | A scan just saved, with the facts from Apple Intelligence |
| 3 | `*-3-document.png` | A saved document with its PDF and facts |
| 4 | `*-4-pdf.png` | An opened PDF with the enhanced page look |
| 5 | `*-5-settings.png` | Folders and the privacy note |

- **iPhone 6.9" display**: `iphone-*.png` (1320 × 2868). App Store Connect
  scales them down for the smaller iPhones.
- **iPad 13" display**: `ipad-*.png` (2064 × 2752).

## Copyright

```
2026 Christoph Schneider
```

## App Review Information

| Field | Value |
| --- | --- |
| Sign-in required | No |
| Contact | Christoph Schneider, support@fiddlehead.eu, phone from `ASC_REVIEW_PHONE` |
| Notes | `metadata/review_information/notes.txt` |

## Version Release

Choose **Manually release this version**, so you decide when it goes live after
approval.
