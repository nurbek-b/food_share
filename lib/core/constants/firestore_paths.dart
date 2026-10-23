/// Centralized Firestore collection/subcollection names. Keep this in sync
/// with `functions/src/constants.ts` — both sides must agree on paths.
class FirestorePaths {
  FirestorePaths._();

  static const String users = 'users';
  static const String batches = 'batches';
  static const String comments = 'comments';
  static const String likes = 'likes';
  static const String orders = 'orders';
  static const String notifications = 'notifications';
  static const String blocks = 'blocks';
  static const String reports = 'reports';
  static const String follows = 'follows';
}
