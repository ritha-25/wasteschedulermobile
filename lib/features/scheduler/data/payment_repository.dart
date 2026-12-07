import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../core/utils/safe_write.dart';
import '../domain/models/payment_model.dart';

class PaymentRepository {
  final _db = FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> _col(String uid) {
    return _db.collection('users').doc(uid).collection('payments');
  }

  Stream<List<Payment>> watchPayments(String uid) {
    return _col(uid)
        .orderBy('paidAt', descending: true)
        .snapshots()
        .map((snap) => snap.docs.map(Payment.fromDoc).toList());
  }

  Future<bool> addPayment(String uid, Payment payment) {
    return confirmedWrite(_col(uid).add(payment.toMap()));
  }
}
