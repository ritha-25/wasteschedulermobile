import 'package:cloud_firestore/cloud_firestore.dart';

class PickupReport {
  final String id;
  final String description;
  final String status;
  final DateTime reportedAt;

  const PickupReport({
    required this.id,
    required this.description,
    required this.status,
    required this.reportedAt,
  });

  factory PickupReport.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data()!;
    return PickupReport(
      id: doc.id,
      description: d['description'] as String? ?? '',
      status: d['status'] as String? ?? 'pending',
      reportedAt: (d['reportedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'description': description,
      'status': status,
      'reportedAt': FieldValue.serverTimestamp(),
    };
  }
}
