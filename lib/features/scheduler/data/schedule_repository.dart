import 'package:cloud_firestore/cloud_firestore.dart';
import '../domain/models/pickup_schedule.dart';

class ScheduleRepository {
  final _db = FirebaseFirestore.instance;

  Stream<List<PickupSchedule>> watchAll() {
    return _db
        .collection('schedules')
        .orderBy('sector')
        .snapshots()
        .map((snap) => snap.docs.map(PickupSchedule.fromDoc).toList());
  }

  Stream<PickupSchedule?> watchForSector(String sector) {
    return _db
        .collection('schedules')
        .where('sector', isEqualTo: sector)
        .limit(1)
        .snapshots()
        .map((snap) => snap.docs.isEmpty ? null : PickupSchedule.fromDoc(snap.docs.first));
  }
}
