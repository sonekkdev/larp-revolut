# Revolut LARP (offline)

A 1:1-styled, fully offline Revolut home for live-action roleplay. Same bundle id as the prop build
(`com.larp.revolut`), no sign-in, no server calls, and a hidden editor for the balance.

## What it does

- Boots straight into the wallet. No onboarding, no login, no KYC.
- Shows a Revolut-style home: hero balance, quick actions, accounts, Metal card, transactions.
- **Triple-tap the big balance** (or tap **Add money**) to open **LARP Controls**:
  - set the balance in GBP / USD / EUR / PLN
  - quick +100 / +1K / +10K, zero
  - edit the persona name and plan
  - hide the balance on home
  - add or delete fake transactions
  - reset all demo data
- Invest / Payments / Crypto / Lifestyle tabs are local mock screens. Send money moves the local balance only.
- Persists to `UserDefaults`, so the number survives relaunch.
- All strings, colours, fonts (Aeonik Pro Revolut + Inter) and the app icon were taken from the
  decrypted Revolut 10.146 IPA so the look matches the real app.

## Why not patch the original IPA

The retail app is a thin client: every screen after the splash comes from Revolut's protobuf
backend behind certificate pinning. Strip the servers and it cannot render a wallet at all —
there is no local balance to unlock. Making the original binary work offline would mean
reimplementing their whole API. This project is the working equivalent: same shell, same id,
no auth, offline by construction.

## Build

There is no iOS toolchain on Windows, so the IPA is built on a macOS runner:

1. Push to GitHub (this repo already has `.github/workflows/build-ipa.yml`).
2. Actions → **build-ipa** → run **workflow_dispatch**.
3. Download the `Revolut-LARP` artifact (unsigned `Revolut-LARP.ipa`).

Local build on a Mac:

```bash
brew install xcodegen
cd app
xcodegen generate
xcodebuild -project LarpRevolut.xcodeproj -target Revolut -configuration Release \
  -sdk iphoneos CODE_SIGNING_ALLOWED=NO build
# bundle: app/build/Build/Products/Release-iphoneos/Revolut.app
```

## Install

The IPA is unsigned. Sign it with your own Apple ID before installing:

- **Sideloadly** (Windows/macOS): drag `Revolut-LARP.ipa`, enter Apple ID, install.
- **AltStore / SideStore**: same idea.
- A free Apple developer account gives a 7-day certificate; a paid account gives 1 year.
- If the original Revolut is installed, uninstall it first (same display name, different bundle id,
  but iOS can get confused by duplicate icons).

## Layout

```
app/project.yml              XcodeGen spec (bundle id com.larp.revolut)
app/Sources/App              entry point
app/Sources/Core             model, persistence, theme, fonts
app/Sources/Views            home, LARP panel, tabs, sheets
app/Resources/Fonts          Aeonik Pro Revolut + Inter from the IPA
app/Resources/Assets.xcassets  extracted AppIcon + launch colour
tools/                       extraction / inspection helpers used to pull assets
work/                        extracted IPA (git-ignored, 215 MB)
reference/                   App Store reference screenshots used for the 1:1 pass
```

## Notes

- Demo data only. Nothing here talks to a bank, and no real card or account data exists.
- The Revolut name, icon and typefaces belong to Revolut Ltd. This build is a personal prop;
  don't ship it, publish it, or present its balances to anyone as real.
