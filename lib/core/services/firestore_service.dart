import 'package:cloud_firestore/cloud_firestore.dart';

/// Generic Firestore access helpers shared by every feature's remote data
/// source. Keeps `withConverter` boilerplate, snapshot streaming, and
/// pagination cursors in one place.
class FirestoreService {
  final FirebaseFirestore _db;

  FirestoreService({FirebaseFirestore? firestore})
    : _db = firestore ?? FirebaseFirestore.instance;

  FirebaseFirestore get db => _db;

  CollectionReference<Map<String, dynamic>> collection(String path) =>
      _db.collection(path);

  DocumentReference<Map<String, dynamic>> doc(String path) => _db.doc(path);

  /// Runs [updateFunction] inside a Firestore transaction. Used by
  /// client-side optimistic paths (e.g. likes/comments count) — the
  /// *authoritative* stock mutations always go through Cloud Functions,
  /// never a client transaction, per the stock-safety rules.
  Future<T> runTransaction<T>(
    Future<T> Function(Transaction transaction) updateFunction,
  ) {
    return _db.runTransaction(updateFunction);
  }

  WriteBatch batch() => _db.batch();

  /// Enables offline persistence (on by default for mobile, but explicit
  /// here so the offline-safe UI requirement is documented in code).
  Future<void> enableOfflinePersistence() async {
    _db.settings = const Settings(persistenceEnabled: true);
  }
}
