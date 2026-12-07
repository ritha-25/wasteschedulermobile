import 'package:cloud_firestore/cloud_firestore.dart';

class TruckLocation {
  final double lat;
  final double lng;
  final DateTime updatedAt;

  const TruckLocation({required this.lat, required this.lng, required this.updatedAt});

  factory TruckLocation.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data()!;
    return TruckLocation(
      lat: (d['lat'] as num?)?.toDouble() ?? 0,
      lng: (d['lng'] as num?)?.toDouble() ?? 0,
      updatedAt: (d['updatedAt'] as Timestamp?)?.toDate() ?? DateTime.fromMillisecondsSinceEpoch(0),
    );
  }

  bool get isLive => DateTime.now().difference(updatedAt).inMinutes < 10;
}
