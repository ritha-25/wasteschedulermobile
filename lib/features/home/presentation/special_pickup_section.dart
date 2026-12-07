import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/mobile_money.dart';
import '../../../core/utils/pickup_days.dart';
import '../../auth/data/auth_providers.dart';
import '../../scheduler/data/payment_providers.dart';
import '../../scheduler/domain/models/payment_model.dart';
import '../../scheduler/domain/models/special_pickup_model.dart';

const specialPickupFee = 2000;

const _wasteTypes = [
  'Garden waste',
  'Furniture',
  'Electronics',
  'Construction debris',
  'Other',
];

class SpecialPickupSection extends ConsumerStatefulWidget {
  const SpecialPickupSection({super.key});

  @override
  ConsumerState<SpecialPickupSection> createState() => _SpecialPickupSectionState();
}

class _SpecialPickupSectionState extends ConsumerState<SpecialPickupSection> {
  final _reasonCtrl = TextEditingController();
  DateTime? _date;
  String _type = _wasteTypes.first;
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _reasonCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final today = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _date ?? today,
      firstDate: DateTime(today.year, today.month, today.day),
      lastDate: today.add(const Duration(days: 60)),
      helpText: 'Choose a collection day',
    );
    if (picked != null) setState(() => _date = picked);
  }

  void _snack(String message) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _submit() async {
    if (_date == null) {
      setState(() => _error = 'Choose the day you want the waste collected.');
      return;
    }
    if (_reasonCtrl.text.trim().length < 8) {
      setState(() => _error = 'Tell the collectors what happened, so they come prepared.');
      return;
    }
    final uid = ref.read(authStateProvider).value?.uid;
    if (uid == null) return;

    setState(() => _error = null);
    final method = await chooseMobileMoney(
      context,
      specialPickupFee,
      'Special pickup fee for $_type on ${shortDate(_date!)}',
    );
    if (method == null || !mounted) return;
    final paid = await confirmMobileMoneyPayment(context, method, specialPickupFee);
    if (!paid || !mounted) return;

    setState(() => _busy = true);
    try {
      final now = DateTime.now();
      final saved = await ref.read(specialPickupRepositoryProvider).add(
            uid,
            SpecialPickup(
              id: '',
              wasteType: _type,
              reason: _reasonCtrl.text.trim(),
              scheduledFor: _date!,
              fee: specialPickupFee,
              status: 'scheduled',
              requestedAt: now,
            ),
          );
      await ref.read(paymentRepositoryProvider).addPayment(
            uid,
            Payment(
              id: '',
              title: 'Special pickup: $_type',
              amount: specialPickupFee,
              method: method,
              reference: 'SP${now.millisecondsSinceEpoch.toString().substring(5)}',
              paidAt: now,
            ),
          );
      if (!mounted) return;
      _reasonCtrl.clear();
      setState(() => _date = null);
      _snack(saved
          ? 'Special pickup booked. The collectors have been notified.'
          : 'You are offline. Your booking is saved and will be sent when you reconnect.');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final history = ref.watch(specialPickupsProvider).value ?? const <SpecialPickup>[];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.greenLight,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.info_outline, color: AppColors.green, size: 20),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Extra waste that appeared after your pickup? Book a one-off collection on the day you choose. A fee of ${money(specialPickupFee)} RWF applies. If a regular pickup was missed, report it instead. That is free.',
                  style: _t(12, FontWeight.w500, AppColors.textMid),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        _label('Collection day'),
        GestureDetector(
          onTap: _pickDate,
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: _box(),
            child: Row(
              children: [
                Icon(Icons.event_outlined, color: AppColors.green, size: 20),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    _date == null ? 'Tap to choose a date' : shortDate(_date!),
                    style: _t(14, FontWeight.w600,
                        _date == null ? AppColors.textLight : AppColors.textDark),
                  ),
                ),
                Icon(Icons.chevron_right, color: AppColors.textLight),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        _label('Type of waste'),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final t in _wasteTypes)
              GestureDetector(
                onTap: () => setState(() => _type = t),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
                  decoration: BoxDecoration(
                    color: _type == t ? AppColors.green : AppColors.card,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: _type == t ? AppColors.green : AppColors.border),
                  ),
                  child: Text(
                    t,
                    style: _t(12, FontWeight.w600, _type == t ? Colors.white : AppColors.textMid),
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 16),
        _label('What happened?'),
        TextField(
          controller: _reasonCtrl,
          maxLines: 3,
          onChanged: (_) {
            if (_error != null) setState(() => _error = null);
          },
          style: _t(14, FontWeight.w500, AppColors.textDark),
          decoration: InputDecoration(
            hintText: 'Example: Tree branches fell after the storm. About 10 bags.',
            hintStyle: _t(13, FontWeight.w400, AppColors.textLight),
            filled: true,
            fillColor: AppColors.card,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: AppColors.border),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: AppColors.border),
            ),
          ),
        ),
        if (_error != null) ...[
          const SizedBox(height: 10),
          Text(_error!, style: _t(12, FontWeight.w500, AppColors.red)),
        ],
        const SizedBox(height: 18),
        SizedBox(
          width: double.infinity,
          height: 52,
          child: FilledButton(
            onPressed: _busy ? null : _submit,
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.green,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            child: _busy
                ? const SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(strokeWidth: 2.4, color: Colors.white),
                  )
                : Text('Book and pay ${money(specialPickupFee)} RWF',
                    style: _t(15, FontWeight.w700, Colors.white)),
          ),
        ),
        const SizedBox(height: 26),
        Text('Your special pickups', style: _t(15, FontWeight.w700, AppColors.textDark)),
        const SizedBox(height: 10),
        if (history.isEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(18),
            decoration: _box(),
            child: Text('No special pickups yet.', style: _t(13, FontWeight.w500, AppColors.textLight)),
          ),
        for (final p in history)
          Container(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.all(14),
            decoration: _box(),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: AppColors.container,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(Icons.local_shipping_outlined, color: AppColors.green, size: 20),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(p.wasteType, style: _t(14, FontWeight.w700, AppColors.textDark)),
                      Text(shortDate(p.scheduledFor), style: _t(12, FontWeight.w500, AppColors.textLight)),
                      Text(p.reason,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: _t(11, FontWeight.w400, AppColors.textLight)),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text('${money(p.fee)} RWF', style: _t(13, FontWeight.w700, AppColors.green)),
                    Text(p.status, style: _t(11, FontWeight.w600, AppColors.textLight)),
                  ],
                ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _label(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(text, style: _t(13, FontWeight.w600, AppColors.textMid)),
    );
  }

  BoxDecoration _box() {
    return BoxDecoration(
      color: AppColors.card,
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: AppColors.border),
    );
  }
}

TextStyle _t(double size, FontWeight weight, Color color) {
  return GoogleFonts.spaceGrotesk(fontSize: size, fontWeight: weight, color: color);
}
