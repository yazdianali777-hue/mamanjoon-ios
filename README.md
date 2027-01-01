# Maman Joon McLean — iOS app

Native iOS wrapper for the Maman Joon McLean web app: a full-screen
`WKWebView` (SwiftUI, no navigation chrome) that loads the bundled
`MamanJoon/Web/index.html` — the same page and pattern as the Android
wrapper (`file:///android_asset/index.html`).

- Links inside the bundled page (file://) stay in the WebView.
- `tel:` links open the dialer; DoorDash / Uber Eats / order.online /
  Google Maps (http/https) links open in the system browser.

## App facts

| | |
|---|---|
| Display name | Maman Joon McLean |
| Bundle ID | com.aliyazdian.mamanjoon |
| Version | 1.0.11 (build 12) |
| Deployment target | iOS 15.0+, iPhone + iPad, portrait |
| App Store Connect app | "Maman Joon McLean", Apple ID 6854925703 |
| Apple Developer team | H6VB857NPZ (Ali Yazdian, Individual) |

## Project layout

```
project.yml                  XcodeGen spec — the .xcodeproj is generated, never committed by hand
codemagic.yaml               Codemagic workflow (build + TestFlight upload)
MamanJoon/
  Sources/
    MamanJoonApp.swift       @main entry point
    ContentView.swift        full-screen container
    WebView.swift            WKWebView + link policy
    Info.plist
    Assets.xcassets/         AppIcon (1024x1024, from the real logo) + launch background color
  Web/                       bundled web app (folder reference, copied verbatim)
    index.html
    assets-img/              menu photos (62 referenced by index.html)
```

To update the bundled page, replace `MamanJoon/Web/index.html` and
`MamanJoon/Web/assets-img/` with the latest build from
`~/workspace/deploy-app/app/` and bump the version in `project.yml`.

## What remains before the first real build

Everything below is a one-time account step that only Ali can do —
the code and build configuration in this folder are complete.

1. **Put this folder in a Git repository** (e.g. a private GitHub repo)
   and push it. Codemagic builds from a repo.
2. **Sign up for Codemagic** (codemagic.io, free tier is enough to
   start) and add the repository as an application.
3. **Connect App Store Connect in Codemagic:**
   Codemagic → Teams → Integrations → App Store Connect → connect with
   an App Store Connect API key (created in App Store Connect →
   Users and Access → Integrations → App Store Connect API, using Ali's
   Apple ID) **or** the Apple ID connection Codemagic offers.
   **Name the integration exactly `MamanJoonASC`** — `codemagic.yaml`
   references it by that name.
4. **Trigger the `ios-release` workflow** in Codemagic. It will:
   install XcodeGen → generate the Xcode project → create/fetch the
   iOS Distribution certificate and App Store provisioning profile
   automatically → build the `.ipa` → upload it to **TestFlight**
   under the existing "Maman Joon McLean" app record.
5. **In App Store Connect:** wait for the build to finish processing,
   complete any missing compliance/listing fields, attach the build to
   the 1.0 version and submit for App Review. (To have Codemagic submit
   for review automatically later, uncomment `submit_to_app_store` in
   `codemagic.yaml`.)

### Local build (optional, needs a Mac)

```
brew install xcodegen
xcodegen generate
open MamanJoon.xcodeproj
```

Then in Xcode → target MamanJoon → Signing & Capabilities, select team
**H6VB857NPZ** (signs with Ali's Apple Developer account).
