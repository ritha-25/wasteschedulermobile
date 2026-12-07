import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../core/utils/mobile_money.dart';
import '../../../core/utils/pdf_export.dart';
import '../../../core/utils/pickup_days.dart';
import '../../../core/utils/rwanda_phone.dart';
import '../../../core/widgets/app_bottom_nav.dart';
import '../../../core/widgets/app_top_bar.dart';
import '../../auth/data/auth_providers.dart';
import '../../scheduler/data/payment_providers.dart';
import '../../scheduler/domain/models/payment_model.dart';
import '../../scheduler/domain/models/user_model.dart';
import '../../../core/theme/app_colors.dart';

Color get _card => AppColors.card;
Color get _green => AppColors.green;
Color get _greenDark => AppColors.greenDark;
Color get _greenLight => AppColors.greenLight;
Color get _surface => AppColors.surface;
Color get _container => AppColors.container;
Color get _amber => AppColors.amber;
Color get _amberLight => AppColors.amberLight;
Color get _border => AppColors.border;
Color get _textDark => AppColors.textDark;
Color get _textMid => AppColors.textMid;
Color get _textLight => AppColors.textLight;

const _tariff = 3000;

const _contacts = {
  'Agruni Ltd': '+250788000001',
  'COPED Rwanda': '+250788000002',
  'Baheza': '+250788000003',
};

class BillingScreen extends ConsumerStatefulWidget {
  const BillingScreen({super.key});

  @override
  ConsumerState<BillingScreen> createState() => _BillingScreenState();
}

class _BillingScreenState extends ConsumerState<BillingScreen> {
  bool _showAll = false;

  String get _uid => FirebaseAuth.instance.currentUser!.uid;

  void _toast(String message) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _open(Uri uri) async {
    final ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!ok && mounted) _toast('Could not open this on your device.');
  }

  Future<void> _pay(String method) async {
    final paid = await confirmMobileMoneyPayment(context, method, _tariff);
    if (!paid || !mounted) return;
    final now = DateTime.now();
    final saved = await ref.read(paymentRepositoryProvider).addPayment(
          _uid,
          Payment(
            id: '',
            title: '${monthNames[now.month - 1]} ${now.year} Sanitation',
            amount: _tariff,
            method: method,
            reference: 'TX${now.millisecondsSinceEpoch.toString().substring(5)}',
            paidAt: now,
          ),
        );
    if (mounted) {
      _toast(saved
          ? 'Payment saved. Your receipt is below.'
          : 'You are offline. The receipt will be saved when you reconnect.');
    }
  }

  Future<void> _changePhone(AppUser user) async {
    final ctrl = TextEditingController(text: user.momoPhone ?? user.phone ?? '');
    final value = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Registered phone'),
        content: TextField(
          controller: ctrl,
          keyboardType: TextInputType.phone,
          decoration: const InputDecoration(hintText: '078 123 4567'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          TextButton(onPressed: () => Navigator.pop(ctx, ctrl.text), child: const Text('Save')),
        ],
      ),
    );
    ctrl.dispose();
    if (value == null) return;
    final parsed = parseRwandaPhone(value);
    if (!parsed.valid) {
      _toast('Enter a valid Rwandan phone number.');
      return;
    }
    await ref.read(userRepositoryProvider).update(_uid, {'momoPhone': parsed.e164});
    ref.invalidate(currentAppUserProvider);
  }

  Future<void> _toggleAutoDebit(bool value) async {
    await ref.read(userRepositoryProvider).update(_uid, {'autoDebit': value});
    ref.invalidate(currentAppUserProvider);
  }

  void _tariffInfo() {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Monthly fee'),
        content: const Text(
          'Official residential sanitation tariff: 3,000 RWF per month.\n\nRURA Gazetted No. 004/SAN',
        ),
        actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Close'))],
      ),
    );
  }

  Future<void> _receiptPdf(Payment p) {
    return sharePdf('receipt_${p.reference}.pdf', 'Payment Receipt', [
      p.title,
      'Amount: ${p.amount} RWF',
      'Method: ${p.method}',
      'Reference: ${p.reference}',
      'Date: ${p.paidAt.day} ${monthNames[p.paidAt.month - 1]} ${p.paidAt.year}',
    ]);
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(currentAppUserProvider).value;
    final payments = ref.watch(paymentsProvider).value ?? const <Payment>[];

    if (user == null) {
      return Scaffold(body: Center(child: CircularProgressIndicator(color: _green)));
    }

    final now = DateTime.now();
    final dueDate = DateTime(now.year, now.month + 1, 5);
    final daysLeft = dueDate.difference(DateTime(now.year, now.month, now.day)).inDays;
    final shown = _showAll ? payments : payments.take(3).toList();
    final gate = (user.gateNumber ?? '').isEmpty ? '' : 'Gate #${user.gateNumber}';
    final place = [gate, user.street ?? ''].where((e) => e.isNotEmpty).join(' • ');
    final days = weekdaysFor(user.concessionaire).map((d) => weekdayNames[d - 1]).join(' & ');
    final operator = user.concessionaire ?? '';

    return Scaffold(
      backgroundColor: _surface,
      bottomNavigationBar: const AppBottomNav(current: '/billing', showBilling: true),
      body: Column(
        children: [
          AppTopBar(
            location: '${user.sector ?? ''} - ${user.district ?? ''}',
            initial: (user.fullName ?? 'R').substring(0, 1).toUpperCase(),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                _title(user),
                const SizedBox(height: 16),
                _billingCard(user, now, dueDate, daysLeft, place),
                const SizedBox(height: 16),
                _payCard(user),
                const SizedBox(height: 16),
                _planPanel(days),
                const SizedBox(height: 16),
                if (operator.isNotEmpty) _operatorPanel(user, operator, days),
                const SizedBox(height: 16),
                _receipts(payments, shown),
                const SizedBox(height: 4),
                _Panel(
                  color: _container,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(Icons.verified_user_outlined, color: _green, size: 18),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'You pay on your own phone. After you approve the prompt, confirm here and your receipt is saved.',
                          style: _t(11, FontWeight.w400, _textMid),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _title(AppUser user) {
    return Row(
      children: [
        GestureDetector(
          onTap: () => context.go('/home'),
          child: Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(color: _greenLight, borderRadius: BorderRadius.circular(18)),
            child: Icon(Icons.arrow_back, color: _green, size: 20),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Sanitation & MoMo', style: _t(17, FontWeight.w700, _textDark)),
              Text('${user.district ?? ''} District · ${user.sector ?? ''}',
                  style: _t(11, FontWeight.w500, _textLight)),
            ],
          ),
        ),
        GestureDetector(
          onTap: _tariffInfo,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: _container,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: _border),
            ),
            child: Text('Fee info', style: _t(11, FontWeight.w600, _textMid)),
          ),
        ),
      ],
    );
  }

  Widget _billingCard(AppUser user, DateTime now, DateTime dueDate, int daysLeft, String place) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [_greenDark, _green],
        ),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('CURRENT BILLING CYCLE', style: _t(10, FontWeight.w700, Colors.white70)),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(color: _amberLight, borderRadius: BorderRadius.circular(12)),
                child: Text(
                  'Due in $daysLeft days (${monthNames[dueDate.month - 1].substring(0, 3)} ${dueDate.day})',
                  style: _t(10, FontWeight.w700, _amber),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text('${monthNames[now.month - 1]} ${now.year}', style: _t(15, FontWeight.w600, Colors.white)),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text('3,000', style: _t(34, FontWeight.w700, Colors.white)),
              const SizedBox(width: 6),
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Text('RWF', style: _t(14, FontWeight.w600, Colors.white70)),
              ),
            ],
          ),
          Text('Official Residential Sanitation Tariff · 1 Month',
              style: _t(12, FontWeight.w400, Colors.white70)),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              children: [
                const Icon(Icons.location_on_outlined, color: Colors.white, size: 16),
                const SizedBox(width: 6),
                Expanded(child: Text(place, style: _t(12, FontWeight.w600, Colors.white))),
                Text('ID: #${_accountId(user)}', style: _t(10, FontWeight.w700, Colors.white)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _payCard(AppUser user) {
    return _Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.phone_android, color: _green, size: 20),
              const SizedBox(width: 8),
              Expanded(child: Text('Pay Instantly via MoMo', style: _t(15, FontWeight.w700, _textDark))),
              Text('Instant USSD', style: _t(10, FontWeight.w600, _green)),
            ],
          ),
          const SizedBox(height: 12),
          _Panel(
            color: _container,
            child: Row(
              children: [
                Text(_displayPhone(user.momoPhone ?? user.phone), style: _t(15, FontWeight.w700, _textDark)),
                const Spacer(),
                GestureDetector(
                  onTap: () => _changePhone(user),
                  child: Text('Change', style: _t(12, FontWeight.w700, _green)),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          GestureDetector(
            onTap: () => _pay('MTN MoMo'),
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(color: _green, borderRadius: BorderRadius.circular(12)),
              child: Row(
                children: [
                  _badge('MTN', const Color(0xFFFACC15), _textDark),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Pay 3,000 RWF', style: _t(14, FontWeight.w700, Colors.white)),
                        Text('Push to *182# PIN Prompt', style: _t(10, FontWeight.w400, Colors.white70)),
                      ],
                    ),
                  ),
                  Text('Authorize', style: _t(12, FontWeight.w700, Colors.white)),
                  const SizedBox(width: 4),
                  const Icon(Icons.arrow_forward, color: Colors.white, size: 16),
                ],
              ),
            ),
          ),
          const SizedBox(height: 10),
          GestureDetector(
            onTap: () => _pay('Airtel Money'),
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(color: _container, borderRadius: BorderRadius.circular(12)),
              child: Row(
                children: [
                  _badge('AIR', AppColors.redLight, AppColors.red),
                  const SizedBox(width: 10),
                  Expanded(child: Text('Pay with Airtel Money (*500#)', style: _t(13, FontWeight.w600, _textDark))),
                  Icon(Icons.chevron_right, color: _textLight),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          _Panel(
            color: _container,
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Auto-Debit every 1st of month', style: _t(13, FontWeight.w700, _textDark)),
                      Text('Never miss sanitation pickup or incur municipal delay flags',
                          style: _t(10, FontWeight.w400, _textLight)),
                    ],
                  ),
                ),
                Switch(
                  value: user.autoDebit,
                  activeThumbColor: Colors.white,
                  activeTrackColor: _green,
                  onChanged: _toggleAutoDebit,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _badge(String text, Color bg, Color fg) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(4)),
      child: Text(text, style: _t(10, FontWeight.w800, fg)),
    );
  }

  Widget _planPanel(String days) {
    final rows = [
      (Icons.calendar_month_outlined, 'Your pickup days', '$days, ${timeWindow()}'),
      (Icons.delete_outline, 'Monthly fee', '3,000 RWF for regular household waste collection'),
      (Icons.shopping_bag_outlined, 'Extra sacks', '500 RWF each, delivered before your next pickup'),
      (Icons.local_shipping_outlined, 'Special pickup', '2,000 RWF to collect extra waste on a day you choose'),
      (Icons.report_problem_outlined, 'Missed pickup', 'Free. Report it and a crew comes back'),
    ];
    return _Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('How your plan works', style: _t(14, FontWeight.w700, _textDark)),
          const SizedBox(height: 6),
          for (final r in rows)
            Padding(
              padding: const EdgeInsets.only(top: 10),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CircleAvatar(
                    radius: 16,
                    backgroundColor: _greenLight,
                    child: Icon(r.$1, color: _green, size: 16),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(r.$2, style: _t(13, FontWeight.w700, _textDark)),
                        Text(r.$3, style: _t(11, FontWeight.w400, _textLight)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _operatorPanel(AppUser user, String operator, String days) {
    final phone = _contacts[operator] ?? '';
    return _Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => context.push('/concessionaire'),
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(color: _green, borderRadius: BorderRadius.circular(10)),
                  child: Text(operator.substring(0, 2).toUpperCase(), style: _t(15, FontWeight.w700, Colors.white)),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(operator, style: _t(16, FontWeight.w700, _textDark)),
                      Text('${user.sector ?? ''} Exclusive Concessionaire', style: _t(10, FontWeight.w500, _textLight)),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(color: _greenLight, borderRadius: BorderRadius.circular(10)),
                  child: Text('Active', style: _t(10, FontWeight.w700, _green)),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          _Panel(
            color: _container,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('$days Pickup Routine', style: _t(13, FontWeight.w700, _textDark)),
                Text('${timeWindow()} · Place sacks outside gate', style: _t(11, FontWeight.w400, _textMid)),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _ActionButton(
                  label: 'Call Dispatch',
                  icon: Icons.call_outlined,
                  color: _container,
                  onTap: () => _open(Uri(scheme: 'tel', path: phone)),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _ActionButton(
                  label: 'WhatsApp Rep',
                  icon: Icons.chat_bubble_outline,
                  color: const Color(0xFF4ADE80),
                  onTap: () => _open(Uri.parse('https://wa.me/${phone.replaceAll('+', '')}')),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _receipts(List<Payment> payments, List<Payment> shown) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(Icons.history, color: _green, size: 18),
            const SizedBox(width: 6),
            Expanded(child: Text('Payment Receipts', style: _t(15, FontWeight.w700, _textDark))),
            if (payments.length > 3)
              GestureDetector(
                onTap: () => setState(() => _showAll = !_showAll),
                child: Text(_showAll ? 'Show Less' : 'View All', style: _t(12, FontWeight.w700, _green)),
              ),
          ],
        ),
        const SizedBox(height: 10),
        if (payments.isEmpty) _Panel(child: Text('No payments yet.', style: _t(12, FontWeight.w500, _textLight))),
        for (final p in shown)
          Container(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: _card,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: _border),
            ),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 18,
                  backgroundColor: _greenLight,
                  child: Icon(Icons.check_circle_outline, color: _green, size: 18),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(p.title, style: _t(12, FontWeight.w700, _textDark)),
                      Text(
                        'Paid ${monthNames[p.paidAt.month - 1].substring(0, 3)} ${p.paidAt.day.toString().padLeft(2, '0')} · ${p.method} · Ref: ${p.reference}',
                        style: _t(10, FontWeight.w400, _textLight),
                      ),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text('${_money(p.amount)} RWF', style: _t(13, FontWeight.w700, _textDark)),
                    const SizedBox(height: 4),
                    GestureDetector(
                      onTap: () => _receiptPdf(p),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(color: _container, borderRadius: BorderRadius.circular(6)),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.download, size: 12, color: _textMid),
                            const SizedBox(width: 3),
                            Text('PDF', style: _t(10, FontWeight.w700, _textMid)),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
      ],
    );
  }
}

TextStyle _t(double size, FontWeight weight, Color color) {
  return GoogleFonts.spaceGrotesk(fontSize: size, fontWeight: weight, color: color);
}

String _money(int value) {
  final s = value.toString();
  return s.length > 3 ? '${s.substring(0, s.length - 3)},${s.substring(s.length - 3)}' : s;
}

String _accountId(AppUser user) {
  final prefix = (user.concessionaire ?? 'ECO').padRight(3).substring(0, 3).toUpperCase();
  return '$prefix-${user.uid.substring(0, 4).toUpperCase()}';
}

String _displayPhone(String? e164) {
  if (e164 == null || e164.isEmpty) return 'Not set';
  final digits = e164.replaceAll(RegExp(r'\D'), '');
  if (digits.length == 12 && digits.startsWith('250')) {
    final n = digits.substring(3);
    return '+250 ${n.substring(0, 3)} ${n.substring(3, 6)} ${n.substring(6)}';
  }
  return e164;
}

class _Panel extends StatelessWidget {
  final Widget child;
  final Color? color;
  const _Panel({required this.child, this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color ?? _card,
        borderRadius: BorderRadius.circular(16),
        border: color == null ? Border.all(color: _border) : null,
      ),
      child: child,
    );
  }
}

class _ActionButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _ActionButton({
    required this.label,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(10)),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 16, color: _textDark),
            const SizedBox(width: 6),
            Text(label, style: _t(12, FontWeight.w700, _textDark)),
          ],
        ),
      ),
    );
  }
}
