import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/utils/pickup_days.dart';
import '../../../core/widgets/app_bottom_nav.dart';
import '../../../core/widgets/app_top_bar.dart';
import '../../auth/data/auth_providers.dart';
import '../../scheduler/domain/models/user_model.dart';

const _green = Color(0xFF15803D);
const _greenDark = Color(0xFF166534);
const _greenLight = Color(0xFFDCFCE7);
const _surface = Color(0xFFF8F9FF);
const _container = Color(0xFFEFF4FF);
const _red = Color(0xFFDC2626);
const _border = Color(0xFFE5E7EB);
const _textDark = Color(0xFF111827);
const _textMid = Color(0xFF374151);
const _textLight = Color(0xFF6B7280);

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  late Timer _timer;
  DateTime _now = DateTime.now();
  bool _noticeVisible = true;
  final List<bool> _checked = [false, false];

  static const _checklist = [
    'Tie green organic sacks tightly',
    'Keep dry recyclables (blue sack) separate',
  ];

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      setState(() => _now = DateTime.now());
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  String _countdown(Duration d) {
    if (d.inHours >= 1) return 'In ${d.inHours} Hours';
    if (d.inMinutes >= 1) return 'In ${d.inMinutes} Minutes';
    return 'In ${d.inSeconds} Seconds';
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(currentAppUserProvider).value;

    if (user == null) {
      return const Scaffold(
        backgroundColor: _surface,
        body: Center(child: CircularProgressIndicator(color: _green)),
      );
    }

    final next = nextPickup(weekdaysFor(user.concessionaire), _now);
    final firstName = (user.fullName ?? 'Resident').split(' ').first;
    final readyCount = _checked.where((c) => c).length;
    final place = [
      if ((user.street ?? '').isNotEmpty) user.street!,
      if ((user.gateNumber ?? '').isNotEmpty) 'Gate #${user.gateNumber}',
    ].join(', ');

    return Scaffold(
      backgroundColor: _surface,
      bottomNavigationBar: const AppBottomNav(current: '/home'),
      body: Column(
        children: [
          AppTopBar(
            location: '${user.district ?? ''} - ${user.sector ?? ''}',
            initial: firstName.substring(0, 1).toUpperCase(),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Text('Muraho, $firstName',
                    style: _t(24, FontWeight.w700, _textDark)),
                if (place.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Container(
                    alignment: Alignment.centerLeft,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: _border),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.verified, color: _green, size: 14),
                          const SizedBox(width: 4),
                          Text('$place • ${user.sector ?? ''}',
                              style: _t(11, FontWeight.w600, _textMid)),
                        ],
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 14),
                if (_noticeVisible) _notice(),
                _pickupCard(user, next),
                const SizedBox(height: 14),
                _truckCard(user),
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Quick Actions', style: _t(15, FontWeight.w700, _textDark)),
                    Text("Umurindi W'isuku", style: _t(10, FontWeight.w700, _green)),
                  ],
                ),
                const SizedBox(height: 10),
                _actions(),
                const SizedBox(height: 20),
                _checklistCard(readyCount),
                const SizedBox(height: 16),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _notice() {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFFFE4E0),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFFCA5A5)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.event_busy_outlined, color: _red, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Umuganda Notice', style: _t(13, FontWeight.w700, _textDark)),
                const SizedBox(height: 2),
                Text(
                  'Saturday pickup shifted to Sunday, 8:00 AM due to community service.',
                  style: _t(12, FontWeight.w400, _textMid),
                ),
              ],
            ),
          ),
          GestureDetector(
            onTap: () => setState(() => _noticeVisible = false),
            child: const Icon(Icons.close, size: 18, color: _textMid),
          ),
        ],
      ),
    );
  }

  Widget _pickupCard(AppUser user, DateTime next) {
    final day = weekdayNames[next.weekday - 1].substring(0, 3);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: _border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _chip(_countdown(next.difference(_now)), _greenLight, _green, Icons.circle),
              const Spacer(),
              _chip('${user.concessionaire ?? ''} · ${user.sector ?? ''}', _container,
                  _textMid, Icons.local_shipping_outlined),
            ],
          ),
          const SizedBox(height: 14),
          Text('NEXT COLLECTION WINDOW', style: _t(10, FontWeight.w700, _textLight)),
          const SizedBox(height: 4),
          Text('$day, ${timeWindow().replaceAll(' – ', ' - ')}',
              style: _t(22, FontWeight.w700, _textDark)),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: _container, borderRadius: BorderRadius.circular(12)),
            child: Row(
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(color: _green, borderRadius: BorderRadius.circular(10)),
                  child: const Icon(Icons.recycling, color: Colors.white, size: 20),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Organic Compost', style: _t(14, FontWeight.w700, _textDark)),
                      Text('Green Sack • Curbside by 6:45 AM', style: _t(11, FontWeight.w400, _textLight)),
                    ],
                  ),
                ),
                const Icon(Icons.check_circle_outline, color: _green, size: 20),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _chip(String text, Color bg, Color fg, IconData icon) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(8)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 10, color: fg),
          const SizedBox(width: 4),
          Text(text, style: _t(11, FontWeight.w700, fg)),
        ],
      ),
    );
  }

  Widget _truckCard(AppUser user) {
    return Container(
      height: 150,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF365314), _greenDark],
        ),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Stack(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: 0.4),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text('LIVE • SECTOR ${user.sector ?? ''}'.toUpperCase(),
                style: _t(9, FontWeight.w700, Colors.white)),
          ),
          Positioned(
            left: 0,
            bottom: 0,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Truck 1.2 km away', style: _t(17, FontWeight.w700, Colors.white)),
                Text('En route to ${user.sector ?? ''} • ${user.street ?? ''}',
                    style: _t(11, FontWeight.w400, Colors.white70)),
              ],
            ),
          ),
          Positioned(
            right: 0,
            bottom: 0,
            child: Container(
              width: 36,
              height: 36,
              decoration: const BoxDecoration(color: _green, shape: BoxShape.circle),
              child: const Icon(Icons.navigation, color: Colors.white, size: 18),
            ),
          ),
        ],
      ),
    );
  }

  Widget _actions() {
    final items = [
      ('Pay Tariff', '3,000 RWF', Icons.payments_outlined, '/billing', true),
      ('View Schedule', 'Weekly routes', Icons.calendar_month_outlined, '/schedule', false),
      ('Report Missed', 'Log exception', Icons.warning_amber_rounded, '/report', false),
      ('Special Bulky', 'Garden & e-waste', Icons.inventory_2_outlined, '/sacks', false),
    ];
    final bg = [_green, _greenLight, const Color(0xFFFFE4E0), _container];
    final fg = [Colors.white, _green, _red, _textMid];

    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 10,
      crossAxisSpacing: 10,
      childAspectRatio: 1.45,
      children: [
        for (var i = 0; i < items.length; i++)
          GestureDetector(
            onTap: () => context.go(items[i].$4),
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: i == 0 ? _green : Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: _border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 34,
                        height: 34,
                        decoration: BoxDecoration(
                          color: i == 0 ? Colors.white.withValues(alpha: 0.2) : bg[i],
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Icon(items[i].$3, color: i == 0 ? Colors.white : fg[i], size: 18),
                      ),
                      if (items[i].$5) ...[
                        const Spacer(),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFACC15),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text('MoMo', style: _t(9, FontWeight.w800, _textDark)),
                        ),
                      ],
                    ],
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(items[i].$1,
                          style: _t(14, FontWeight.w700, i == 0 ? Colors.white : _textDark)),
                      Text(items[i].$2,
                          style: _t(11, FontWeight.w400, i == 0 ? Colors.white70 : _textLight)),
                    ],
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }

  Widget _checklistCard(int ready) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: _border),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(child: Text('Curbside Checklist', style: _t(15, FontWeight.w700, _textDark))),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(color: _greenLight, borderRadius: BorderRadius.circular(10)),
                child: Text('$ready / ${_checklist.length} Ready', style: _t(10, FontWeight.w700, _green)),
              ),
            ],
          ),
          const SizedBox(height: 10),
          for (var i = 0; i < _checklist.length; i++)
            GestureDetector(
              onTap: () => setState(() => _checked[i] = !_checked[i]),
              child: Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(color: _container, borderRadius: BorderRadius.circular(12)),
                child: Row(
                  children: [
                    Icon(
                      _checked[i] ? Icons.check_box : Icons.check_box_outline_blank,
                      color: _checked[i] ? _green : _textLight,
                      size: 22,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        _checklist[i],
                        style: _t(13, FontWeight.w500, _textDark).copyWith(
                          decoration: _checked[i] ? TextDecoration.lineThrough : null,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

TextStyle _t(double size, FontWeight weight, Color color) {
  return GoogleFonts.spaceGrotesk(fontSize: size, fontWeight: weight, color: color);
}
