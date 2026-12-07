import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../core/utils/safe_write.dart';
import '../domain/models/sack_request_model.dart';

class SackRepository {
  final _db = FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> _col(String uid) {
    return _db.collection('users').doc(uid).collection('sackRequests');
  }

  Stream<List<SackRequest>> watchRequests(String uid) {
    return _col(uid)
        .orderBy('requestedAt', descending: true)
        .snapshots()
        .map((snap) => snap.docs.map(SackRequest.fromDoc).toList());
  }

  Future<bool> addRequest(String uid, int quantity) {
    return confirmedWrite(_col(uid).add({
      'quantity': quantity,
      'totalCost': quantity * 500,
      'requestedAt': FieldValue.serverTimestamp(),
    }));
  }
}
