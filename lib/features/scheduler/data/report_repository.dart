import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../core/utils/safe_write.dart';
import '../domain/models/report_model.dart';

class ReportRepository {
  final _db = FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> _col(String uid) {
    return _db.collection('users').doc(uid).collection('reports');
  }

  Stream<List<PickupReport>> watchReports(String uid) {
    return _col(uid)
        .orderBy('reportedAt', descending: true)
        .snapshots()
        .map((snap) => snap.docs.map(PickupReport.fromDoc).toList());
  }

  Future<bool> addReport(String uid, String description) {
    return confirmedWrite(_col(uid).add({
      'description': description,
      'status': 'pending',
      'reportedAt': FieldValue.serverTimestamp(),
    }));
  }
}
