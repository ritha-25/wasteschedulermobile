import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../data/schedule_providers.dart';
import '../data/weather_service.dart';
import '../domain/models/pickup_schedule.dart';
import '../domain/models/weather_model.dart';

const _green = Color(0xFF15803D);
const _greenDark = Color(0xFF166534);
const _surface = Color(0xFFF8F9FF);
const _card = Color(0xFFFFFFFF);
const _amber = Color(0xFFD97706);
const _amberLight = Color(0xFFFEF3C7);
const _border = Color(0xFFE5E7EB);
const _textDark = Color(0xFF111827);
const _textMid = Color(0xFF374151);
const _textLight = Color(0xFF6B7280);

class ScheduleScreen extends ConsumerStatefulWidget {
  const ScheduleScreen({super.key});

  @override
  ConsumerState<ScheduleScreen> createState() => _ScheduleScreenState();
}

class _ScheduleScreenState extends ConsumerState<ScheduleScreen> {
  final _weatherService = WeatherService();
  Future<WeatherData>? _weatherFuture;

  @override
  void initState() {
    super.initState();
    _weatherFuture = _loadWeather();
  }

  Future<WeatherData> _loadWeather() async {
    try {
      return await _weatherService.fetchKigaliWeather();
    } catch (_) {
      final cached = await _weatherService.loadCached();
      if (cached != null) return cached;
      rethrow;
    }
  }

  @override
  Widget build(BuildContext context) {
    final schedules = ref.watch(allSchedulesProvider);

    return Scaffold(
      backgroundColor: _surface,
      body: Column(
        children: [
          _Header(onBack: () => Navigator.pop(context)),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  FutureBuilder<WeatherData>(
                    future: _weatherFuture,
                    builder: (context, snap) {
                      if (snap.connectionState == ConnectionState.waiting) {
                        return const _WeatherCardSkeleton();
                      }
                      if (snap.hasError || snap.data == null) {
                        return const SizedBox.shrink();
                      }
                      return _WeatherCard(weather: snap.data!);
                    },
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'All Zone Schedules',
                    style: GoogleFonts.spaceGrotesk(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: _textDark,
                      letterSpacing: -0.2,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Kigali · All three districts',
                    style: GoogleFonts.spaceGrotesk(fontSize: 12, color: _textLight),
                  ),
                  const SizedBox(height: 12),
                  schedules.when(
                    loading: () => const Center(child: CircularProgressIndicator(color: _green)),
                    error: (e, _) => _ErrorCard(message: e.toString()),
                    data: (list) {
                      if (list.isEmpty) {
                        return _EmptySchedules();
                      }
                      return ListView.separated(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: list.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 10),
                        itemBuilder: (_, i) => _ScheduleTile(schedule: list[i]),
                      );
                    },
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Header extends StatelessWidget {
  final VoidCallback onBack;
  const _Header({required this.onBack});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [_greenDark, _green],
        ),
      ),
      padding: EdgeInsets.only(
        top: MediaQuery.of(context).padding.top + 16,
        bottom: 24,
        left: 20,
        right: 20,
      ),
      child: Row(
        children: [
          GestureDetector(
            onTap: onBack,
            child: Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(Icons.arrow_back_rounded, color: Colors.white, size: 18),
            ),
          ),
          const SizedBox(width: 14),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Zone Schedule',
                style: GoogleFonts.spaceGrotesk(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.3,
                ),
              ),
              Text(
                'Pickup days for all Kigali sectors',
                style: GoogleFonts.spaceGrotesk(
                  color: Colors.white.withValues(alpha: 0.75),
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _WeatherCard extends StatelessWidget {
  final WeatherData weather;
  const _WeatherCard({required this.weather});

  @override
  Widget build(BuildContext context) {
    final isGood = weather.code <= 3;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isGood ? const Color(0xFFF0FDF4) : _amberLight,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: isGood ? const Color(0xFFBBF7D0) : const Color(0xFFFDE68A)),
      ),
      child: Row(
        children: [
          Text(weather.icon, style: const TextStyle(fontSize: 28)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Kigali today · ${weather.temperature.toStringAsFixed(0)}°C · ${weather.description}',
                  style: GoogleFonts.spaceGrotesk(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: isGood ? const Color(0xFF166534) : const Color(0xFF92400E),
                  ),
                ),
                Text(
                  isGood ? 'Good conditions for waste collection' : 'Collection may be affected',
                  style: GoogleFonts.spaceGrotesk(
                    fontSize: 12,
                    color: isGood ? _green : _amber,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _WeatherCardSkeleton extends StatelessWidget {
  const _WeatherCardSkeleton();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 64,
      decoration: BoxDecoration(
        color: _border,
        borderRadius: BorderRadius.circular(12),
      ),
    );
  }
}

class _ScheduleTile extends StatelessWidget {
  final PickupSchedule schedule;
  const _ScheduleTile({required this.schedule});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: _card,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _border),
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: const Color(0xFFDCFCE7),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.calendar_today_outlined, color: _green, size: 22),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  schedule.sector,
                  style: GoogleFonts.spaceGrotesk(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: _textDark,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  schedule.district,
                  style: GoogleFonts.spaceGrotesk(fontSize: 12, color: _textLight),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    const Icon(Icons.business_outlined, color: _textLight, size: 12),
                    const SizedBox(width: 4),
                    Text(
                      schedule.concessionaire,
                      style: GoogleFonts.spaceGrotesk(fontSize: 11, color: _textLight),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: _green,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  schedule.dayOfWeek,
                  style: GoogleFonts.spaceGrotesk(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                schedule.timeWindow,
                style: GoogleFonts.spaceGrotesk(fontSize: 10, color: _textLight),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _EmptySchedules extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: _card,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _border),
      ),
      child: Column(
        children: [
          const Icon(Icons.calendar_month_outlined, color: _textLight, size: 36),
          const SizedBox(height: 10),
          Text(
            'No schedules loaded yet',
            style: GoogleFonts.spaceGrotesk(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: _textMid,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Schedules are managed by the City of Kigali',
            style: GoogleFonts.spaceGrotesk(fontSize: 12, color: _textLight),
          ),
        ],
      ),
    );
  }
}

class _ErrorCard extends StatelessWidget {
  final String message;
  const _ErrorCard({required this.message});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFFEF2F2),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFFCA5A5)),
      ),
      child: Text(
        'Could not load schedules: $message',
        style: GoogleFonts.spaceGrotesk(fontSize: 13, color: const Color(0xFF991B1B)),
      ),
    );
  }
}
