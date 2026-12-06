import 'package:cloud_firestore/cloud_firestore.dart';

class UserRepository {
  final _db = FirebaseFirestore.instance;

  Future<void> update(String uid, Map<String, dynamic> fields) {
    return _db.collection('users').doc(uid).update(fields);
  }
}
