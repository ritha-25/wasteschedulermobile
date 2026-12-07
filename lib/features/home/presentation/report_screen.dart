import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:go_router/go_router.dart';
import '../../../core/widgets/app_bottom_nav.dart';
import '../../scheduler/data/report_repository.dart';
import '../../scheduler/domain/models/report_model.dart';
import '../../../core/theme/app_colors.dart';

Color get _green => AppColors.green;
Color get _greenDark => AppColors.greenDark;
Color get _surface => AppColors.surface;
Color get _card => AppColors.card;
Color get _border => AppColors.border;
Color get _textDark => AppColors.textDark;
Color get _textMid => AppColors.textMid;
Color get _textLight => AppColors.textLight;
Color get _red => AppColors.red;
Color get _redLight => AppColors.redLight;

class ReportScreen extends StatefulWidget {
  const ReportScreen({super.key});

  @override
  State<ReportScreen> createState() => _ReportScreenState();
}

class _ReportScreenState extends State<ReportScreen> {
  final _repo = ReportRepository();
  final _descCtrl = TextEditingController();
  bool _busy = false;
  String? _error;

  String get _uid => FirebaseAuth.instance.currentUser!.uid;

  Future<void> _submit() async {
    final desc = _descCtrl.text.trim();
    if (desc.isEmpty) {
      setState(() => _error = 'Please describe what happened.');
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final saved = await _repo.addReport(_uid, desc);
      _descCtrl.clear();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: _green,
            content: Text(
              saved
                  ? 'Report sent. A crew will come back to collect it at no charge.'
                  : 'You are offline. Your report is saved and will be sent when you reconnect.',
              style: GoogleFonts.spaceGrotesk(color: Colors.white),
            ),
          ),
        );
      }
    } catch (_) {
      setState(() => _error = 'Failed to submit. Please try again.');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  void dispose() {
    _descCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _surface,
      bottomNavigationBar: const AppBottomNav(current: '/report'),
      body: Column(
        children: [
          _Header(onBack: () => context.go('/home')),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _InfoCard(),
                  const SizedBox(height: 20),
                  Text(
                    'What happened?',
                    style: GoogleFonts.spaceGrotesk(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: _textMid,
                    ),
                  ),
                  const SizedBox(height: 8),
                  _DescriptionField(
                    controller: _descCtrl,
                    onChanged: (_) {
                      if (_error != null) setState(() => _error = null);
                    },
                  ),
                  if (_error != null) ...[
                    const SizedBox(height: 8),
                    _ErrorBanner(message: _error!),
                  ],
                  const SizedBox(height: 20),
                  _SubmitButton(busy: _busy, onTap: _submit),
                  const SizedBox(height: 28),
                  Text(
                    'Your past reports',
                    style: GoogleFonts.spaceGrotesk(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: _textDark,
                      letterSpacing: -0.2,
                    ),
                  ),
                  const SizedBox(height: 12),
                  _ReportHistory(uid: _uid, repo: _repo),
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
      decoration: BoxDecoration(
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
                'Report Missed Pickup',
                style: GoogleFonts.spaceGrotesk(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.3,
                ),
              ),
              Text(
                'We track every complaint',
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

class _InfoCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: _redLight,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _red.withValues(alpha: 0.4)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.report_problem_outlined, color: _red, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'Waste not collected on your pickup day? Tell us below. Re-collection is free, with no extra charge.',
              style: GoogleFonts.spaceGrotesk(
                fontSize: 13,
                color: _red,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DescriptionField extends StatelessWidget {
  final TextEditingController controller;
  final ValueChanged<String> onChanged;

  const _DescriptionField({required this.controller, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: _card,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _border, width: 1.5),
      ),
      child: TextField(
        controller: controller,
        onChanged: onChanged,
        maxLines: 4,
        style: GoogleFonts.spaceGrotesk(fontSize: 15, color: _textDark),
        decoration: InputDecoration(
          hintText: 'e.g. The truck did not come on Monday 7 AM as scheduled...',
          hintStyle: GoogleFonts.spaceGrotesk(color: _textLight, fontSize: 14),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.all(14),
        ),
      ),
    );
  }
}

class _SubmitButton extends StatelessWidget {
  final bool busy;
  final VoidCallback onTap;

  const _SubmitButton({required this.busy, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: ElevatedButton(
        onPressed: busy ? null : onTap,
        style: ElevatedButton.styleFrom(
          backgroundColor: _red,
          disabledBackgroundColor: _red.withValues(alpha: 0.5),
          foregroundColor: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
        child: busy
            ? const SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5),
              )
            : Text(
                'Submit Report',
                style: GoogleFonts.spaceGrotesk(fontSize: 15, fontWeight: FontWeight.w700),
              ),
      ),
    );
  }
}

class _ReportHistory extends StatelessWidget {
  final String uid;
  final ReportRepository repo;

  const _ReportHistory({required this.uid, required this.repo});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<PickupReport>>(
      stream: repo.watchReports(uid),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Center(child: CircularProgressIndicator(color: _green));
        }
        final reports = snapshot.data ?? [];
        if (reports.isEmpty) {
          return Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: _card,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: _border),
            ),
            child: Center(
              child: Text(
                'No reports yet',
                style: GoogleFonts.spaceGrotesk(color: _textLight, fontSize: 14),
              ),
            ),
          );
        }
        return ListView.separated(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: reports.length,
          separatorBuilder: (_, _) => const SizedBox(height: 10),
          itemBuilder: (context, i) => _ReportTile(report: reports[i]),
        );
      },
    );
  }
}

class _ReportTile extends StatelessWidget {
  final PickupReport report;
  const _ReportTile({required this.report});

  @override
  Widget build(BuildContext context) {
    final resolved = report.status == 'resolved';
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: _card,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: resolved ? AppColors.greenLight : _redLight,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              resolved ? Icons.check_circle_outline : Icons.pending_outlined,
              color: resolved ? _green : _red,
              size: 18,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  report.description,
                  style: GoogleFonts.spaceGrotesk(
                    fontSize: 13,
                    color: _textDark,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Text(
                      _fmtDate(report.reportedAt),
                      style: GoogleFonts.spaceGrotesk(fontSize: 11, color: _textLight),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                      decoration: BoxDecoration(
                        color: resolved ? AppColors.greenLight : AppColors.amberLight,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        resolved ? 'Resolved' : 'Pending',
                        style: GoogleFonts.spaceGrotesk(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          color: resolved ? _green : AppColors.amber,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _fmtDate(DateTime d) {
    return '${d.day}/${d.month}/${d.year}';
  }
}

class _ErrorBanner extends StatelessWidget {
  final String message;
  const _ErrorBanner({required this.message});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: _redLight,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.red.withValues(alpha: 0.4)),
      ),
      child: Row(
        children: [
          Icon(Icons.error_outline, color: _red, size: 15),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              message,
              style: GoogleFonts.spaceGrotesk(fontSize: 13, color: AppColors.red),
            ),
          ),
        ],
      ),
    );
  }
}
