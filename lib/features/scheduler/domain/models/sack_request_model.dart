import 'package:cloud_firestore/cloud_firestore.dart';

class SackRequest {
  final String id;
  final int quantity;
  final int totalCost;
  final DateTime requestedAt;

  const SackRequest({
    required this.id,
    required this.quantity,
    required this.totalCost,
    required this.requestedAt,
  });

  factory SackRequest.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data()!;
    return SackRequest(
      id: doc.id,
      quantity: (d['quantity'] as num?)?.toInt() ?? 1,
      totalCost: (d['totalCost'] as num?)?.toInt() ?? 500,
      requestedAt: (d['requestedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'quantity': quantity,
      'totalCost': totalCost,
      'requestedAt': FieldValue.serverTimestamp(),
    };
  }
}
