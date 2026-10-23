import 'package:cloud_functions/cloud_functions.dart';

/// Changes a dish's total portions through the `updateBatchQuantity` Cloud
/// Function (clients can't write stock fields; see firestore.rules).
class BatchQuantityService {
  BatchQuantityService._();

  static Future<void> setTotal(String batchId, int total) async {
    try {
      await FirebaseFunctions.instance
          .httpsCallable('updateBatchQuantity')
          .call({'batchId': batchId, 'totalQuantity': total});
    } on FirebaseFunctionsException catch (e) {
      throw Exception(e.message ?? e.code);
    }
  }
}
