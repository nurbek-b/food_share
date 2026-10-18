# Testing guide

## 1. One-time setup

```bash
flutter pub get
npm --prefix functions install
dart pub global activate flutterfire_cli   # if not already installed
firebase login
flutterfire configure                       # writes lib/firebase_options.dart,
                                             # android/app/google-services.json,
                                             # ios/Runner/GoogleService-Info.plist
```

## 2. Running against the Firebase emulator suite (recommended for dev)

Emulators give you a disposable local Auth/Firestore/Storage/Functions
backend — no real project quota, no risk of polluting production data.

```bash
firebase emulators:start
```

This starts Auth (`:9099`), Firestore (`:8080`), Storage (`:9199`),
Functions (`:5001`), and the Emulator UI (`:4000`) using the ports pinned in
`firebase.json`.

In a second terminal, seed some sample data:

```bash
node scripts/seed_data.js
```

Then run the app pointed at the emulators:

```bash
flutter run \
  --dart-define=USE_FIREBASE_EMULATOR=true \
  --dart-define=EMULATOR_HOST=localhost
```

Use your machine's LAN IP instead of `localhost` for `EMULATOR_HOST` when
running on a physical device or a simulator that can't reach your host's
loopback address (see `lib/core/config/emulator_config.dart`).

To reset back to an empty state: `node scripts/clear_data.js`, or just
restart the emulators (in-memory by default, nothing persists across
restarts unless you pass `--import`/`--export-on-exit`).

## 3. Running against a real Firebase project

Skip `--dart-define=USE_FIREBASE_EMULATOR=...` entirely — `EmulatorConfig`
defaults to `false`, so `flutter run` talks to whatever project
`flutterfire configure` pointed it at. Deploy rules/indexes/functions first:

```bash
firebase deploy --only firestore:rules,firestore:indexes,storage,functions
```

## 4. Unit / widget / bloc tests

```bash
flutter test
```

Every BLoC's dependencies are abstract (`AuthRepository`, `BatchRepository`,
etc.) specifically so `bloc_test` + `mocktail` can mock them without hitting
Firebase at all — see `pubspec.yaml`'s `dev_dependencies`. A typical bloc
test:

```dart
import 'package:bloc_test/bloc_test.dart';
import 'package:mocktail/mocktail.dart';

class MockAuthRepository extends Mock implements AuthRepository {}

void main() {
  late MockAuthRepository repository;

  setUp(() => repository = MockAuthRepository());

  blocTest<AuthBloc, AuthState>(
    'emits [authenticated] when getCurrentUser succeeds',
    build: () => AuthBloc(/* ...mocked usecases... */),
    act: (bloc) => bloc.add(const AuthUserRefreshed()),
    expect: () => [isA<AuthState>().having((s) => s.status, 'status', AuthStatus.authenticated)],
  );
}
```

## 5. Cloud Functions tests

`functions/` has no test harness wired up yet. The order state machine
(see `docs/ORDER_LIFECYCLE.md`) is transaction-based; verify it manually
against the emulator:

1. `firebase emulators:start`, then `node scripts/seed_data.js`.
2. In the Emulator UI (`http://localhost:4000`) watch a batch's
   `remainingQuantity`/`reservedQuantity`.
3. Create an order from the app (buyer), accept it (seller), press "Иду",
   then "Я получил заказ" — counters must move `remaining → reserved → sold`.
4. To test timers, set an order's `sellerResponseDeadline` / `goDeadline` to a
   past timestamp and wait for the next `processOrderTimers` tick; the order
   becomes `expired` and the stock returns.

If this grows, `firebase-functions-test` is the standard choice for unit-
testing individual callable functions against a mocked Admin SDK.

## 6. Manual QA checklist (pre-release)

- [ ] Sign in via phone OTP, Google, and Apple
- [ ] Toggle seller mode, publish a batch with photos + a video
- [ ] Confirm the batch appears in the feed within its radius, and *not*
      outside it
- [ ] Like + comment on a batch as a second account
- [ ] Create an order, let it expire, confirm the stock returns
- [ ] Create, accept, "Иду", received — stock does *not* return
- [ ] Two accounts order the last unit — only one should succeed
- [ ] Edit your profile (bio, kitchen photos) and confirm it reflects
      immediately without a full app restart (`AuthUserRefreshed`)
- [ ] Kill network mid-session, confirm cached feed/detail data still shows
      (Firestore offline persistence)
