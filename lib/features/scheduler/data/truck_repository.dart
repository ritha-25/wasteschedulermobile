import 'package:cloud_firestore/cloud_firestore.dart';
import '../domain/models/truck_model.dart';

class TruckRepository {
  final _db = FirebaseFirestore.instance;

  Stream<TruckLocation?> watchTruck(String concessionaire) {
    return _db
        .collection('trucks')
        .doc(concessionaire)
        .snapshots()
        .map((doc) => doc.exists ? TruckLocation.fromDoc(doc) : null);
  }
}
