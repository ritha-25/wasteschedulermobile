import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../core/utils/pdf_export.dart';
import '../../../core/utils/pickup_days.dart';
import '../../../core/widgets/app_bottom_nav.dart';
import '../../../core/widgets/app_top_bar.dart';
import '../../auth/data/auth_providers.dart';
import '../domain/models/user_model.dart';
import '../../../core/theme/app_colors.dart';

Color get _card => AppColors.card;
Color get _green => AppColors.green;
Color get _greenDark => AppColors.greenDark;
Color get _greenLight => AppColors.greenLight;
Color get _surface => AppColors.surface;
Color get _container => AppColors.container;
Color get _red => AppColors.red;
Color get _blue => AppColors.blue;
const _grey = Color(0xFF78716C);
Color get _border => AppColors.border;
Color get _textDark => AppColors.textDark;
Color get _textMid => AppColors.textMid;
Color get _textLight => AppColors.textLight;

enum _Stream { organic, recycling, event }

const _filters = ['All Streams', 'Organic (Byangirika)', 'Dry Recyclables'];

const _dayLetters = ['SUN', 'MON', 'TUE', 'WED', 'THU', 'FRI', 'SAT'];

class ZoneScheduleScreen extends ConsumerStatefulWidget {
  const ZoneScheduleScreen({super.key});

  @override
  ConsumerState<ZoneScheduleScreen> createState() => _ZoneScheduleScreenState();
}

class _ZoneScheduleScreenState extends ConsumerState<ZoneScheduleScreen> {
  DateTime _month = DateTime(DateTime.now().year, DateTime.now().month);
  int _filter = 0;
  DateTime _selected = DateTime(DateTime.now().year, DateTime.now().month, DateTime.now().day);

  List<_Stream> _streams(DateTime day, List<int> weekdays) {
    final list = <_Stream>[];
    if (weekdays.contains(day.weekday)) {
      list.add(_Stream.organic);
      if (day.weekday == weekdays.last) list.add(_Stream.recycling);
    }
    if (day == lastSaturday(day.year, day.month)) list.add(_Stream.event);
    return list;
  }

  bool _matches(_Stream s) {
    if (_filter == 0) return true;
    if (_filter == 1) return s == _Stream.organic;
    return s == _Stream.recycling;
  }

  List<(DateTime, _Stream)> _upcoming(List<int> weekdays) {
    final today = DateTime.now();
    final result = <(DateTime, _Stream)>[];
    for (var i = 0; i < 45 && result.length < 4; i++) {
      final day = DateTime(today.year, today.month, today.day + i);
      for (final s in _streams(day, weekdays)) {
        if (_matches(s)) result.add((day, s));
      }
    }
    return result.take(4).toList();
  }

  Future<void> _addToCalendar(AppUser user, List<int> weekdays) async {
    final next = nextPickup(weekdays, DateTime.now());
    String stamp(DateTime d) =>
        '${d.year}${d.month.toString().padLeft(2, '0')}${d.day.toString().padLeft(2, '0')}T${d.hour.toString().padLeft(2, '0')}0000';
    final end = DateTime(next.year, next.month, next.day, pickupEndHour);
    const codes = ['MO', 'TU', 'WE', 'TH', 'FR', 'SA', 'SU'];
    final uri = Uri.https('calendar.google.com', '/calendar/render', {
      'action': 'TEMPLATE',
      'text': 'Waste pickup - ${user.concessionaire ?? ''}',
      'dates': '${stamp(next)}/${stamp(end)}',
      'details': 'Place sacks outside the gate before pickup.',
      'recur': 'RRULE:FREQ=WEEKLY;BYDAY=${weekdays.map((d) => codes[d - 1]).join(',')}',
    });
    final ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!ok && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not open the calendar.')),
      );
    }
  }

  Future<void> _downloadPdf(AppUser user, List<int> weekdays) {
    final days = weekdays.map((d) => weekdayNames[d - 1]).join(' & ');
    final lines = <String>[
      '${user.sector ?? ''} · ${user.district ?? ''}',
      'Operator: ${user.concessionaire ?? ''}',
      'Pickup days: $days, ${timeWindow()}',
      'Umuganda: ${_date(lastSaturday(_month.year, _month.month))}',
      '',
      for (final e in _upcoming(weekdays)) '${_date(e.$1)} - ${_label(e.$2)}',
    ];
    return sharePdf('${(user.sector ?? 'zone').toLowerCase()}_schedule.pdf',
        '${user.sector ?? ''} Zone Schedule', lines);
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(currentAppUserProvider).value;

    if (user == null) {
      return Scaffold(
        backgroundColor: _surface,
        body: Center(child: CircularProgressIndicator(color: _green)),
      );
    }

    final weekdays = weekdaysFor(user.concessionaire);
    final upcoming = _upcoming(weekdays);

    return Scaffold(
      backgroundColor: _surface,
      bottomNavigationBar: const AppBottomNav(current: '/schedule'),
      body: Column(
        children: [
          AppTopBar(
            location: '${user.district ?? ''} District - ${user.sector ?? ''} Sector',
            initial: (user.fullName ?? 'R').substring(0, 1).toUpperCase(),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                _subscribed(user),
                const SizedBox(height: 14),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      for (var i = 0; i < _filters.length; i++)
                        GestureDetector(
                          onTap: () => setState(() => _filter = i),
                          child: Container(
                            margin: const EdgeInsets.only(right: 8),
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                            decoration: BoxDecoration(
                              color: _filter == i ? _greenDark : _container,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              _filters[i],
                              style: _t(12, FontWeight.w600, _filter == i ? Colors.white : _textMid),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                _calendar(weekdays),
                const SizedBox(height: 10),
                _selectedDay(weekdays),
                const SizedBox(height: 14),
                Container(
                  height: 120,
                  padding: const EdgeInsets.all(14),
                  alignment: Alignment.bottomLeft,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [Color(0xFF4D7C0F), _greenDark],
                    ),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('KIGALI GREEN CITY & CLEANLINESS ROUTE',
                          style: _t(9, FontWeight.w700, const Color(0xFFBBF7D0))),
                      const SizedBox(height: 4),
                      Text('Monthly Umuganda & Agro-Residual Collection Schedule',
                          style: _t(17, FontWeight.w700, Colors.white)),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Upcoming Pickups', style: _t(16, FontWeight.w700, _textDark)),
                    Text('${upcoming.length} Events Listed', style: _t(10, FontWeight.w700, _green)),
                  ],
                ),
                const SizedBox(height: 10),
                for (final e in upcoming) _eventCard(e.$1, e.$2),
                const SizedBox(height: 6),
                GestureDetector(
                  onTap: () => _addToCalendar(user, weekdays),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    decoration: BoxDecoration(color: _green, borderRadius: BorderRadius.circular(12)),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.sync, color: Colors.white, size: 18),
                        const SizedBox(width: 8),
                        Text('Add to Apple / Google Calendar', style: _t(14, FontWeight.w700, Colors.white)),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                GestureDetector(
                  onTap: () => _downloadPdf(user, weekdays),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    decoration: BoxDecoration(
                      color: _card,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: _border),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.download, color: _textDark, size: 18),
                        const SizedBox(width: 8),
                        Text('Download ${user.sector ?? ''} Zone Schedule (.PDF)',
                            style: _t(13, FontWeight.w600, _textDark)),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  'Automatic 2-way feed updates when severe weather shifts collection routes.',
                  textAlign: TextAlign.center,
                  style: _t(11, FontWeight.w400, _textLight),
                ),
                const SizedBox(height: 16),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _subscribed(AppUser user) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: _greenLight.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: _border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(color: _green, borderRadius: BorderRadius.circular(12)),
                child: const Icon(Icons.recycling, color: Colors.white, size: 24),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('SUBSCRIBED DISTRICT', style: _t(9, FontWeight.w700, _textLight)),
                    Text('${user.district ?? ''} District · ${user.sector ?? ''}',
                        style: _t(15, FontWeight.w700, _textDark)),
                    Text('City of Kigali Waste Concession · ${user.concessionaire ?? ''}',
                        style: _t(10, FontWeight.w400, _textLight)),
                  ],
                ),
              ),
              GestureDetector(
                onTap: () => context.push('/weekly'),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                  decoration: BoxDecoration(
                    color: _card,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: _border),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text('Change', style: _t(11, FontWeight.w700, _textDark)),
                      const SizedBox(width: 4),
                      Icon(Icons.swap_horiz, size: 14, color: _green),
                    ],
                  ),
                ),
              ),
            ],
          ),
          if (upcomingUmuganda(DateTime.now(), daysAhead: 7) != null) ...[
            const SizedBox(height: 10),
            Row(
              children: [
                Icon(Icons.groups_outlined, color: _red, size: 16),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    'Umuganda this week: ${_date(upcomingUmuganda(DateTime.now(), daysAhead: 7)!)}',
                    style: _t(11, FontWeight.w500, _textMid),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _calendar(List<int> weekdays) {
    final first = DateTime(_month.year, _month.month);
    final daysInMonth = DateTime(_month.year, _month.month + 1, 0).day;
    final offset = first.weekday % 7;
    final today = DateTime.now();

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: _card,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: _border),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Icon(Icons.calendar_month_outlined, color: _green, size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Text('${monthNames[_month.month - 1]} ${_month.year}',
                    style: _t(16, FontWeight.w700, _textDark)),
              ),
              _arrow(Icons.chevron_left, () => setState(() => _month = DateTime(_month.year, _month.month - 1))),
              const SizedBox(width: 6),
              _arrow(Icons.chevron_right, () => setState(() => _month = DateTime(_month.year, _month.month + 1))),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _legend('Organics', _green),
              _legend('Recycling', _blue),
              _legend('General', _grey),
              _legend('Shift / Event', _red),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              for (final d in _dayLetters)
                Expanded(
                  child: Center(child: Text(d, style: _t(10, FontWeight.w600, _textLight))),
                ),
            ],
          ),
          const SizedBox(height: 6),
          GridView.count(
            crossAxisCount: 7,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            childAspectRatio: 0.85,
            children: [
              for (var i = 0; i < offset; i++) const SizedBox.shrink(),
              for (var d = 1; d <= daysInMonth; d++) _dayCell(DateTime(_month.year, _month.month, d), weekdays, today),
            ],
          ),
        ],
      ),
    );
  }

  Widget _dayCell(DateTime day, List<int> weekdays, DateTime today) {
    final isToday = sameDay(day, today);
    final past = day.isBefore(DateTime(today.year, today.month, today.day));
    final chosen = sameDay(day, _selected);
    final dots = _streams(day, weekdays).where(_matches).toList();
    final colors = {
      _Stream.organic: _green,
      _Stream.recycling: _blue,
      _Stream.event: _red,
    };

    return GestureDetector(
      onTap: past ? null : () => setState(() => _selected = day),
      child: Opacity(
        opacity: past ? 0.35 : 1,
        child: Container(
          margin: const EdgeInsets.all(2),
          decoration: BoxDecoration(
            color: chosen ? _green : (isToday ? _greenLight : null),
            borderRadius: BorderRadius.circular(10),
            border: isToday && !chosen ? Border.all(color: _green) : null,
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text('${day.day}',
                  style: _t(14, FontWeight.w700, chosen ? Colors.white : _textDark)),
              const SizedBox(height: 3),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (final s in dots)
                    Container(
                      width: 5,
                      height: 5,
                      margin: const EdgeInsets.symmetric(horizontal: 1),
                      decoration: BoxDecoration(
                        color: chosen ? Colors.white : colors[s],
                        shape: BoxShape.circle,
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _selectedDay(List<int> weekdays) {
    final streams = _streams(_selected, weekdays);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: _card,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: _border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(_date(_selected), style: _t(14, FontWeight.w700, _textDark)),
          const SizedBox(height: 6),
          if (streams.isEmpty)
            Text('No pickup on this day.', style: _t(12, FontWeight.w400, _textLight))
          else
            for (final s in streams)
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Text(_label(s), style: _t(12, FontWeight.w500, _textMid)),
              ),
          const SizedBox(height: 6),
          GestureDetector(
            onTap: () => context.go('/sacks'),
            child: Text(
              'Need an extra collection? Book a special pickup',
              style: _t(12, FontWeight.w700, _green),
            ),
          ),
        ],
      ),
    );
  }

  Widget _arrow(IconData icon, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 30,
        height: 30,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: _border),
        ),
        child: Icon(icon, size: 18, color: _textMid),
      ),
    );
  }

  Widget _legend(String text, Color color) {
    return Row(
      children: [
        Container(width: 6, height: 6, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
        const SizedBox(width: 4),
        Text(text, style: _t(10, FontWeight.w500, _textMid)),
      ],
    );
  }

  Widget _eventCard(DateTime day, _Stream stream) {
    final colors = {_Stream.organic: _green, _Stream.recycling: _blue, _Stream.event: _red};
    final icons = {
      _Stream.organic: Icons.eco_outlined,
      _Stream.recycling: Icons.recycling,
      _Stream.event: Icons.groups_outlined,
    };
    final tags = {
      _Stream.organic: 'COMPOST PURITY TIP',
      _Stream.recycling: 'RECYCLING TIP',
      _Stream.event: 'UMUGANDA COMMUNITY WORK',
    };
    final texts = {
      _Stream.organic: 'Remove Vinyl Twist Ties & Netting',
      _Stream.recycling: 'Keep Recyclables Clean & Dry',
      _Stream.event: 'Monthly Community Service Day',
    };
    final details = {
      _Stream.organic:
          'Vineyard twine and nursery tapes contaminate organic bio-digesters. Ensure all organics are loose in the green sack.',
      _Stream.recycling:
          'Rinse containers and keep paper dry. Place recyclables in the blue sack, separate from organics.',
      _Stream.event:
          'Community work from 8:00 AM. Collection resumes after the cleanup is complete.',
    };

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: _card,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: _border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: colors[stream]!.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icons[stream], color: colors[stream], size: 26),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(tags[stream]!, style: _t(9, FontWeight.w700, colors[stream]!)),
                const SizedBox(height: 2),
                Text(texts[stream]!, style: _t(14, FontWeight.w700, _textDark)),
                const SizedBox(height: 2),
                Text(
                  '${_date(day)}${stream == _Stream.event ? '' : ' · ${timeWindow()}'}',
                  style: _t(11, FontWeight.w600, _textMid),
                ),
                const SizedBox(height: 2),
                Text(details[stream]!, style: _t(11, FontWeight.w400, _textLight)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

String _label(_Stream s) {
  return switch (s) {
    _Stream.organic => 'Organic pickup, ${timeWindow()}',
    _Stream.recycling => 'Dry recyclables pickup, ${timeWindow()}',
    _Stream.event => 'Umuganda community work',
  };
}

String _date(DateTime d) {
  return '${weekdayNames[d.weekday - 1].substring(0, 3)}, ${monthNames[d.month - 1].substring(0, 3)} ${d.day}';
}

TextStyle _t(double size, FontWeight weight, Color color) {
  return GoogleFonts.spaceGrotesk(fontSize: size, fontWeight: weight, color: color);
}
