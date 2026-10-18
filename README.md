# Koshuna

A hyperlocal marketplace for home-cooked food in Bishkek. Neighbours post a
dish with a pickup window; buyers send a request, the seller accepts it, the
buyer presses "Иду" ("on my way") and pays **cash on pickup**. Prices are in
сом. UI languages: Russian and Kyrgyz. Light theme only.

Flutter + BLoC + Clean Architecture on the client; Firebase (phone Auth,
Firestore, Storage, Cloud Functions, FCM) + Google Maps on the backend.

## How an order works

`pending → accepted → onTheWay → completed`, with the exits `declined`,
`expired`, `cancelled` and `noShow`. The seller has 10 minutes to answer (one
10-minute extension), the buyer 15 minutes to press "Иду", the exact pickup
place is revealed only after "Иду", and an order auto-completes 2 hours after
the pickup window. All transitions run in Cloud Functions — see
[`docs/ORDER_LIFECYCLE.md`](docs/ORDER_LIFECYCLE.md).

## Features

Feed, map, dish publishing (with pickup address picker, edit and pause),
orders for buyers and sellers, chat per order, notifications (in-app + push),
reviews, favourite sellers, blocking and reports, settings (language),
account deletion, rules and privacy.

## Architecture

Each feature under `lib/features/<name>/` follows the same three layers:

```
domain/       entities, repository interfaces, use cases — no Firebase imports
data/         models (Firestore JSON <-> entity), data sources, repository impls
presentation/ BLoC (event/state/bloc as `part`/`part of` files), pages, widgets
```

`lib/core/` holds cross-feature services (Firestore/Storage/Auth wrappers,
geohashing, freshness/distance calculators, logging) and
`lib/core/di/injection_container.dart` wires all of it together with
`get_it`. `lib/core/router/app_router.dart` is the single `go_router` graph,
gated on `AuthBloc`'s status.

The one invariant worth knowing before touching anything: a batch's stock
fields (`remainingQuantity`/`reservedQuantity`/`soldQuantity`) are mutated
**exclusively** by Cloud Functions running inside Firestore transactions
(`functions/src/index.ts`) — never by the client directly, and
`firestore.rules` enforces that even if a client tried. See
`docs/FIRESTORE_SCHEMA.md` for the full data model.

## Getting started

```bash
flutter pub get
npm --prefix functions install

dart pub global activate flutterfire_cli
firebase login
flutterfire configure   # writes lib/firebase_options.dart + native config files
```

Add your Google Maps API key to the Android manifest and iOS `AppDelegate`.
In Firebase Auth enable the **Phone** provider (and add test numbers for
development). Then either run against the local emulator suite or a real project — see
**`docs/TESTING_GUIDE.md`** for the full walkthrough (seeding sample data,
emulator ports, manual QA checklist).

```bash
firebase emulators:start &
node scripts/seed_data.js          # Bishkek sample sellers, buyers and dishes
flutter run --dart-define=USE_FIREBASE_EMULATOR=true --dart-define=EMULATOR_HOST=localhost
```

### Local config (`.env`)

Build-time settings live in a git-ignored `.env` (template: `.env.example`):
`GOOGLE_MAPS_API_KEY`, `AUTH_TEST_MODE`, `USE_FIREBASE_EMULATOR`, `EMULATOR_HOST`.
Run with `flutter run --dart-define-from-file=.env` (VS Code: the *Koshuna (.env)* launch
config; Android Studio: *Run → Edit Configurations → Additional run args*). The Google key must
allow **Places API (New)** and **Geocoding API**. In CI it comes from the `GOOGLE_MAPS_API_KEY`
repository secret.

On a physical iPhone without an APNs key, sign in with a Firebase *test phone
number* by running `flutter run --dart-define=AUTH_TEST_MODE=true` (dev only;
real numbers don't work with it).

Reset test data on a real project (destructive, asks for confirmation):

```bash
GOOGLE_APPLICATION_CREDENTIALS=./sa.json node scripts/clear_data.js --real --auth
GOOGLE_APPLICATION_CREDENTIALS=./sa.json node scripts/seed_data.js --real
```

## Deploying the backend

```bash
firebase deploy --only firestore:rules,firestore:indexes,storage,functions
```

## Docs

- [`docs/ORDER_LIFECYCLE.md`](docs/ORDER_LIFECYCLE.md) — statuses, timers and
  the Cloud Functions behind them.
- [`docs/FIRESTORE_SCHEMA.md`](docs/FIRESTORE_SCHEMA.md) — every collection,
  field, and index, and who's allowed to write what.
- [`docs/TESTING_GUIDE.md`](docs/TESTING_GUIDE.md) — emulator setup, seeding,
  bloc tests, manual QA checklist.

## CI/CD

- `.github/workflows/ci.yml` — on every push/PR to `main`: `flutter gen-l10n`,
  `dart format` check, `flutter analyze`, `flutter test`, a debug Android
  build, the Cloud Functions build and a rules syntax check.
- `.github/workflows/deploy-firebase.yml` — deploys rules, indexes, storage
  rules and functions on backend changes (secret `FIREBASE_SERVICE_ACCOUNT`).
- `.github/workflows/release-android.yml` — signed AAB on a `v*` tag (secrets
  `GOOGLE_SERVICES_JSON`, `ANDROID_KEYSTORE_BASE64`, `ANDROID_KEYSTORE_PASSWORD`,
  `ANDROID_KEY_ALIAS`, `ANDROID_KEY_PASSWORD`).

## Before a public release

Enable Firebase **App Check**, restrict phone-Auth SMS regions to Kyrgyzstan
(and other countries you serve), have the legal texts in
`lib/features/legal/legal_texts.dart` reviewed by a lawyer, and have a native
speaker review the Kyrgyz strings in `lib/l10n/app_ky.arb`.
