# Padu

An iOS app for couples who want to track their spending together. Share a transfer receipt from your bank or e-wallet app to Padu, it reads the details for you, and you both see the record.

## Features

- Sign in with Apple or Google
- Pair with your partner using an invite link or a 6-character code
- Share Extension: share a receipt image and the amount, payee and date are read on device (OCR)
- Expense categories: Essential, Secondary, Wants, Unexpected
- Monthly recap: total spent, what's left of your income, each partner's share and top payees
- Banks and e-wallets: BCA, BRI, Mandiri, BNI, GoPay, ShopeePay, DANA, OVO
- In-app deletion of your account and data

## Tech stack

- SwiftUI, iOS 26, iPhone only
- Firebase Auth and Cloud Firestore (project `padu-9ad8e`)
- Google Sign-In, Sign in with Apple
- XcodeGen
- Firebase Hosting for the invite, privacy and terms pages

## Getting started

You need Xcode with the iOS 26 SDK, and XcodeGen.

```bash
brew install xcodegen
```

```bash
xcodegen generate
```

```bash
open Padu.xcodeproj
```

`Padu.xcodeproj` is not tracked in git. Run `xcodegen generate` again after pulling, and after adding or removing files. Change project settings in `project.yml`, not in Xcode.

### Using your own bundle ID

The defaults live in `Config/defaults.yml`. To override them, create `project.local.yml` in the root (ignored by git):

```yaml
settings:
  base:
    DEVELOPMENT_TEAM: YOUR_TEAM_ID
    PADU_BUNDLE_ID: com.example.padu
    PADU_GOOGLE_CLIENT_ID: CLIENT_ID from your plist
    PADU_GOOGLE_URL_SCHEME: REVERSED_CLIENT_ID from your plist
    PADU_FIREBASE_PLIST: Config/GoogleService-Info.mine.plist
```

The bundle ID must be registered in Firebase. For invite links to open your build, add `TEAM_ID.BUNDLE_ID` to `web/public/.well-known/apple-app-site-association` and deploy hosting.

## Project structure

```
Padu/
  App/       entry point and dependencies
  Core/      models, services (auth, pairing, transactions), session
  Shared/    code used by both the app and the Share Extension
  View/      screens, grouped by feature
ShareExtension/   receives receipts from other apps
web/              Firebase Hosting pages
firestore.rules   database access rules
```

## Deploying the web pages

```bash
cd web && npx firebase-tools deploy --only hosting --project padu-9ad8e
```

## Releasing to TestFlight

1. Bump `CURRENT_PROJECT_VERSION` in `project.yml` (the app and the extension must match), then run `xcodegen generate`.
2. In Xcode: Product → Archive → Distribute App.
3. The App Store Connect copy is in [TESTFLIGHT.md](TESTFLIGHT.md).

The "Upload Symbols Failed" warnings for the Firestore frameworks are safe to ignore.

## Team

Muhammad Athallah Bahi, Alif Tito Shiddiq Arrosyid, Feivel Qutby
