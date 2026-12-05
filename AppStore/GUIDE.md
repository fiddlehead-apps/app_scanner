# Releasing Sola Scanner in the App Store

You have a tested TestFlight build and the app record in App Store Connect. These
steps take version 1.0 from there to the App Store. All texts to paste are in
[LISTING.md](./LISTING.md).

Rough time: one evening of filling in forms, then usually 1–2 days of App
Review.

## Step 1: Publish the app page on fiddlehead.eu

Apple requires a privacy policy and a support page that anyone can open. They
are on the Fiddlehead website, in the `fiddlehead.eu` repository:

| File | Becomes |
| --- | --- |
| `sola-scanner/index.md` | https://fiddlehead.eu/sola-scanner/ (app page, text from `_data/apps.yml`) |
| `sola-scanner/privacy.md` | https://fiddlehead.eu/sola-scanner/privacy/ |
| `sola-scanner/support.md` | https://fiddlehead.eu/sola-scanner/support/ |
| `assets/icons/sola-scanner.png` | the icon on the homepage card and app page |

The homepage lists the app automatically (from `_data/apps.yml`), and the
open-source list in `index.md` links its repository.

1. Look over the pages locally if you like (`bundle exec jekyll serve` in that
   repository), then commit and push it.
2. After a minute or two, all three URLs above should open in a browser.
3. Once the app is live, add its App Store link to the website: `appstore:` in
   `_data/apps.yml`, entry `sola-scanner` (fiddlehead.eu PR #1 adds the button).

## Step 2: Commit this repository

```sh
git add -A && git commit -m "App Store 1.0" && git push
```

## Step 3: Upload the release build

The app changed since your TestFlight build: the texts now say "this device"
instead of "this iPhone", and Apple Intelligence now keeps the language of the
document (it had written Spanish for an English letter). So upload a new build:

```sh
./build.sh --testflight
git tag testflight-<build number it printed>
```

When the build is processed (email from App Store Connect), install it from
TestFlight and quickly check:

- Scan a page. Title, sender and date are filled in, in the document's language.
- If you have an iPad, try it there once: scan, open a PDF, open the settings.

## Step 4: App Information

In [App Store Connect](https://appstoreconnect.apple.com) → **Apps** → **Sola
Scanner** → **App Information** (left, under *General*):

`fastlane metadata` (step 8) fills in name, subtitle, privacy policy URL,
categories and the age rating for both languages. By hand, here:

1. **Content Rights**: "No, it does not contain, show, or access third-party
   content."
2. **Age Rating**: check that it shows 4+ after step 8 (`metadata/age_rating.json`,
   all "None" / "No").
3. Click **Save**.

## Step 5: Pricing and Availability

Done on 5 Dec 2026 via the API: Free (base country Germany), all 175 countries or regions, new ones automatically. `fastlane pricing` does the same for a new app and leaves a set price alone. By hand:

**Pricing and Availability** (left, under *General*):

1. **Price**: *Add Pricing* → base country your own, price **Free** → *Confirm*.
2. **App Availability**: *Set Up Availability* → all countries or regions →
   *Confirm*.

## Step 6: App Privacy

**App Privacy** (left, under *Trust & Safety*):

1. **Privacy Policy URL**: https://fiddlehead.eu/sola-scanner/privacy/
2. **Data Types** → *Get Started* → "No, we do not collect data from this app"
   → *Save*.
3. Click **Publish**. The store page will show *Data Not Collected*.

## Step 7: EU trader status (Digital Services Act)

To be offered in the EU, you must declare whether you are a *trader*.
App Store Connect asks for this under **Business** (or shows a banner until you
answer).

- **Trader**: you offer apps as part of a business or profession. Your address,
  phone number and email are then shown on the EU store page, and Apple verifies
  them.
- **Not a trader**: for example a private person publishing a free app outside
  any business. Nothing extra is shown.

This is your legal call. If you're unsure, the Apple help page *Manage European
Union Digital Services Act (DSA) trader requirements* explains it.

## Step 8: Fill in version 1.0

1. **Screenshots**: make them first:

   ```sh
   AppStore/screenshots.sh
   ```

   This builds a Debug version, starts the iPhone 18 Pro Max and iPad Pro 13"
   simulators, fills the list with made-up scans, scans a generated letter and
   saves 5 screens per device and language to `AppStore/screenshots/de-DE` and
   `/en-US`, without alpha channel. It takes about 5 minutes. Apple Intelligence
   must be on on this Mac.

2. **Texts, screenshots, review notes**, with the API key and `ASC_REVIEW_PHONE`
   set (see the top of `fastlane/Fastfile`):

   ```sh
   fastlane metadata
   ```

   It checks the length limits first (`fastlane check`), then uploads the texts
   from `AppStore/metadata/`, the screenshots (replacing those already there),
   copyright, categories, age rating and the App Review contact and notes for
   both languages. It neither uploads a build nor submits.
3. **Build**: once the build from step 3 is processed:

   ```sh
   fastlane select_build build:<build number>
   ```

   (or *Add Build* in App Store Connect). Export compliance isn't asked:
   `Config/SolaScanner-Info.plist` already answers it.
4. In App Store Connect, check **App Store Version Release**: *Manually release
   this version*. Click **Save** if you changed anything.

`fastlane status` shows the versions, their state, the attached build and the
latest uploads.

Optional, newer field: **Accessibility** (Accessibility Nutrition Labels). Only
declare features you have actually checked (for example VoiceOver, Larger Text,
Dark Interface). You can skip it.

## Step 9: Submit

1. Top right: **Add for Review**. App Store Connect lists anything still
   missing; fix it and click again.
2. On the next page, **Submit to App Review**.
3. The status goes *Waiting for Review* → *In Review* → *Pending Developer
   Release*. You get an email at each step. Review usually takes 24–48 hours.

If Apple asks a question or rejects the app, the message is in App Store Connect
under **App Review**. Answer there; for a fix, upload a new build (step 3),
select it in the version and submit again.

| Typical rejection | What to do |
| --- | --- |
| 2.1 App Completeness: reviewer couldn't see the Apple Intelligence features | Reply that they need a device with Apple Intelligence on, as the review notes say, and that the app works without it (text recognition only). |
| 5.1.1 Privacy: privacy policy URL doesn't load | Check that the fiddlehead.eu repository is pushed (step 1), then reply. |
| 2.3 Accurate Metadata: screenshots or text show something the app doesn't do | Change the text or screenshots; no new build needed. |
| 4.0 Design: problems on iPad | Fix the layout, upload a new build. |
| Name "Sola Scanner" is already taken | Choose another name in App Information, for example "Sola Scanner – PDF". |

## Step 10: Release

When the status is **Pending Developer Release**, open the version and click
**Release This Version**. The app shows up in the store within a few hours
(sometimes up to 24). Then:

```sh
git tag v1.0 && git push --tags
```

## Next versions

1. Raise the version: in Xcode, target *SolaScanner* → *General* → *Version*
   (for example `1.1`), or `MARKETING_VERSION` in `project.pbxproj` (Debug and
   Release).
2. Test with TestFlight as before (`./build.sh --testflight` or `fastlane build`).
3. In App Store Connect, click **+** next to *iOS App* and enter the version.
   Write **What's New** into `AppStore/metadata/<language>/release_notes.txt`,
   then `fastlane metadata` (or `fastlane metadata screenshots:false`).
4. New screenshots only if the screens changed: `AppStore/screenshots.sh`.
5. Pick the build, submit, release as in steps 8–10.

The promotional text can be changed at any time, without a new version or review.
