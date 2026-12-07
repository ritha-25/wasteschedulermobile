import 'package:cloud_firestore/cloud_firestore.dart';

class SpecialPickup {
  final String id;
  final String wasteType;
  final String reason;
  final DateTime scheduledFor;
  final int fee;
  final String status;
  final DateTime requestedAt;

  const SpecialPickup({
    required this.id,
    required this.wasteType,
    required this.reason,
    required this.scheduledFor,
    required this.fee,
    required this.status,
    required this.requestedAt,
  });

  factory SpecialPickup.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data()!;
    return SpecialPickup(
      id: doc.id,
      wasteType: d['wasteType'] as String? ?? '',
      reason: d['reason'] as String? ?? '',
      scheduledFor: (d['scheduledFor'] as Timestamp?)?.toDate() ?? DateTime.now(),
      fee: (d['fee'] as num?)?.toInt() ?? 0,
      status: d['status'] as String? ?? 'scheduled',
      requestedAt: (d['requestedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'wasteType': wasteType,
      'reason': reason,
      'scheduledFor': Timestamp.fromDate(scheduledFor),
      'fee': fee,
      'status': status,
      'requestedAt': FieldValue.serverTimestamp(),
    };
  }
}
