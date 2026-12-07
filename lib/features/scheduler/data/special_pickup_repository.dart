import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../core/utils/safe_write.dart';
import '../domain/models/special_pickup_model.dart';

class SpecialPickupRepository {
  final _db = FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> _col(String uid) {
    return _db.collection('users').doc(uid).collection('specialPickups');
  }

  Stream<List<SpecialPickup>> watchAll(String uid) {
    return _col(uid)
        .orderBy('requestedAt', descending: true)
        .snapshots()
        .map((snap) => snap.docs.map(SpecialPickup.fromDoc).toList());
  }

  Future<bool> add(String uid, SpecialPickup pickup) {
    return confirmedWrite(_col(uid).add(pickup.toMap()));
  }
}
