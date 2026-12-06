import 'package:cloud_firestore/cloud_firestore.dart';

class PickupSchedule {
  final String id;
  final String sector;
  final String district;
  final String dayOfWeek;
  final String timeWindow;
  final String concessionaire;
  final String notes;
  final DateTime updatedAt;

  const PickupSchedule({
    required this.id,
    required this.sector,
    required this.district,
    required this.dayOfWeek,
    required this.timeWindow,
    required this.concessionaire,
    required this.notes,
    required this.updatedAt,
  });

  factory PickupSchedule.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data()!;
    return PickupSchedule(
      id: doc.id,
      sector: d['sector'] as String? ?? '',
      district: d['district'] as String? ?? '',
      dayOfWeek: d['dayOfWeek'] as String? ?? '',
      timeWindow: d['timeWindow'] as String? ?? '7:00 AM – 11:00 AM',
      concessionaire: d['concessionaire'] as String? ?? '',
      notes: d['notes'] as String? ?? '',
      updatedAt: (d['updatedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'sector': sector,
      'district': district,
      'dayOfWeek': dayOfWeek,
      'timeWindow': timeWindow,
      'concessionaire': concessionaire,
      'notes': notes,
      'updatedAt': Timestamp.fromDate(updatedAt),
    };
  }
}
