import 'package:cloud_firestore/cloud_firestore.dart';

class Payment {
  final String id;
  final String title;
  final int amount;
  final String method;
  final String reference;
  final DateTime paidAt;

  const Payment({
    required this.id,
    required this.title,
    required this.amount,
    required this.method,
    required this.reference,
    required this.paidAt,
  });

  factory Payment.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data()!;
    return Payment(
      id: doc.id,
      title: d['title'] as String? ?? '',
      amount: (d['amount'] as num?)?.toInt() ?? 0,
      method: d['method'] as String? ?? '',
      reference: d['reference'] as String? ?? '',
      paidAt: (d['paidAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'amount': amount,
      'method': method,
      'reference': reference,
      'paidAt': FieldValue.serverTimestamp(),
    };
  }
}
