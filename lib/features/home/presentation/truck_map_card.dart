import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../../../core/theme/app_colors.dart';
import '../../scheduler/data/schedule_providers.dart';
import '../../scheduler/domain/models/truck_model.dart';

const _kigali = LatLng(-1.9441, 30.0619);

class TruckMapCard extends ConsumerStatefulWidget {
  final String concessionaire;
  final String sector;

  const TruckMapCard({super.key, required this.concessionaire, required this.sector});

  @override
  ConsumerState<TruckMapCard> createState() => _TruckMapCardState();
}

class _TruckMapCardState extends ConsumerState<TruckMapCard> {
  GoogleMapController? _map;
  LatLng? _me;

  @override
  void initState() {
    super.initState();
    _locateMe();
  }

  @override
  void dispose() {
    _map?.dispose();
    super.dispose();
  }

  Future<void> _locateMe() async {
    try {
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        return;
      }
      final position = await Geolocator.getCurrentPosition();
      if (mounted) setState(() => _me = LatLng(position.latitude, position.longitude));
    } catch (_) {
      return;
    }
  }

  void _frame(TruckLocation? truck) {
    final controller = _map;
    if (controller == null) return;
    final points = <LatLng>[
      ?(truck == null ? null : LatLng(truck.lat, truck.lng)),
      ?_me,
    ];
    if (points.isEmpty) return;
    if (points.length == 1) {
      controller.animateCamera(CameraUpdate.newLatLngZoom(points.first, 15));
      return;
    }
    final south = points.map((p) => p.latitude).reduce((a, b) => a < b ? a : b);
    final north = points.map((p) => p.latitude).reduce((a, b) => a > b ? a : b);
    final west = points.map((p) => p.longitude).reduce((a, b) => a < b ? a : b);
    final east = points.map((p) => p.longitude).reduce((a, b) => a > b ? a : b);
    controller.animateCamera(
      CameraUpdate.newLatLngBounds(
        LatLngBounds(southwest: LatLng(south, west), northeast: LatLng(north, east)),
        70,
      ),
    );
  }

  String _status(TruckLocation? truck) {
    if (truck == null) return 'Truck not on the road yet';
    if (!truck.isLive) return 'Last seen ${_ago(truck.updatedAt)}';
    if (_me == null) return 'Truck is on its route';
    final meters = Geolocator.distanceBetween(
      _me!.latitude,
      _me!.longitude,
      truck.lat,
      truck.lng,
    );
    if (meters < 1000) return 'Truck is ${meters.round()} m away';
    return 'Truck is ${(meters / 1000).toStringAsFixed(1)} km away';
  }

  String _ago(DateTime time) {
    final diff = DateTime.now().difference(time);
    if (diff.inMinutes < 60) return '${diff.inMinutes} min ago';
    if (diff.inHours < 24) return '${diff.inHours} h ago';
    return '${diff.inDays} days ago';
  }

  @override
  Widget build(BuildContext context) {
    final truck = ref.watch(truckProvider(widget.concessionaire)).value;
    ref.listen(truckProvider(widget.concessionaire), (_, next) => _frame(next.value));

    final truckPoint = truck == null ? null : LatLng(truck.lat, truck.lng);
    final start = truckPoint ?? _me ?? _kigali;
    final live = truck != null && truck.isLive;

    return ClipRRect(
      borderRadius: BorderRadius.circular(18),
      child: SizedBox(
        height: 210,
        child: Stack(
          children: [
            GoogleMap(
              initialCameraPosition: CameraPosition(target: start, zoom: 14),
              onMapCreated: (c) {
                _map = c;
                _frame(truck);
              },
              markers: {
                if (truckPoint != null)
                  Marker(
                    markerId: const MarkerId('truck'),
                    position: truckPoint,
                    icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueGreen),
                    infoWindow: InfoWindow(title: widget.concessionaire),
                  ),
                if (_me != null)
                  Marker(
                    markerId: const MarkerId('me'),
                    position: _me!,
                    icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueAzure),
                    infoWindow: const InfoWindow(title: 'You'),
                  ),
              },
              zoomControlsEnabled: false,
              mapToolbarEnabled: false,
              myLocationButtonEnabled: false,
            ),
            Positioned(
              top: 10,
              left: 10,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.6),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.circle, size: 8, color: live ? Colors.greenAccent : Colors.grey),
                    const SizedBox(width: 6),
                    Text(
                      live ? 'LIVE' : 'NOT LIVE',
                      style: GoogleFonts.spaceGrotesk(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Positioned(
              left: 10,
              right: 10,
              bottom: 10,
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.card,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    Icon(Icons.local_shipping_outlined, color: AppColors.green, size: 20),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _status(truck),
                            style: GoogleFonts.spaceGrotesk(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textDark,
                            ),
                          ),
                          Text(
                            '${widget.concessionaire} · ${widget.sector}',
                            style: GoogleFonts.spaceGrotesk(
                              fontSize: 11,
                              color: AppColors.textLight,
                            ),
                          ),
                        ],
                      ),
                    ),
                    GestureDetector(
                      onTap: () => _frame(truck),
                      child: Icon(Icons.my_location, color: AppColors.green, size: 20),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
