import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';

/// Toggle Firebase emulator usage without touching `main.dart`.
///
/// Run against local emulators with:
/// ```
/// flutter run \
///   --dart-define=USE_FIREBASE_EMULATOR=true \
///   --dart-define=EMULATOR_HOST=localhost   # use your LAN IP for a real device
/// ```
/// See docs/TESTING_GUIDE.md for the full emulator walkthrough.
class EmulatorConfig {
  EmulatorConfig._();

  static const bool useEmulator = bool.fromEnvironment(
    'USE_FIREBASE_EMULATOR',
    defaultValue: false,
  );

  static const String host = String.fromEnvironment(
    'EMULATOR_HOST',
    defaultValue: 'localhost',
  );

  static Future<void> connectIfEnabled() async {
    if (!useEmulator) return;

    await FirebaseAuth.instance.useAuthEmulator(host, 9099);
    FirebaseFirestore.instance.useFirestoreEmulator(host, 8080);
    await FirebaseStorage.instance.useStorageEmulator(host, 9199);
    FirebaseFunctions.instance.useFunctionsEmulator(host, 5001);
  }
}
