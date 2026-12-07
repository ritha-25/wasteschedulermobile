import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:go_router/go_router.dart';
import '../../../core/widgets/app_bottom_nav.dart';
import 'special_pickup_section.dart';
import '../../scheduler/data/sack_repository.dart';
import '../../scheduler/domain/models/sack_request_model.dart';
import '../../../core/theme/app_colors.dart';

Color get _green => AppColors.green;
Color get _greenDark => AppColors.greenDark;
Color get _surface => AppColors.surface;
Color get _card => AppColors.card;
Color get _container => AppColors.container;
Color get _border => AppColors.border;
Color get _textDark => AppColors.textDark;
Color get _textMid => AppColors.textMid;
Color get _textLight => AppColors.textLight;
Color get _blue => AppColors.blue;
Color get _blueLight => AppColors.container;

class SacksScreen extends StatefulWidget {
  const SacksScreen({super.key});

  @override
  State<SacksScreen> createState() => _SacksScreenState();
}

class _SacksScreenState extends State<SacksScreen> {
  final _repo = SackRepository();
  int _quantity = 1;
  bool _busy = false;
  bool _special = false;

  String get _uid => FirebaseAuth.instance.currentUser!.uid;
  int get _total => _quantity * 500;

  Future<void> _confirm() async {
    final go = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(
          'Confirm Request',
          style: GoogleFonts.spaceGrotesk(fontWeight: FontWeight.w700),
        ),
        content: Text(
          'Request $_quantity sack${_quantity > 1 ? 's' : ''} for $_total RWF?',
          style: GoogleFonts.spaceGrotesk(),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text('Cancel', style: GoogleFonts.spaceGrotesk(color: _textLight)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text('Confirm', style: GoogleFonts.spaceGrotesk(color: _green, fontWeight: FontWeight.w700)),
          ),
        ],
      ),
    );
    if (go != true) return;

    setState(() => _busy = true);
    try {
      final saved = await _repo.addRequest(_uid, _quantity);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: _green,
            content: Text(
              saved
                  ? 'Request sent. Your sacks will arrive before the next pickup.'
                  : 'You are offline. Your request is saved and will be sent when you reconnect.',
              style: GoogleFonts.spaceGrotesk(color: Colors.white),
            ),
          ),
        );
        setState(() => _quantity = 1);
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to submit. Try again.', style: GoogleFonts.spaceGrotesk()),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _surface,
      bottomNavigationBar: const AppBottomNav(current: '/sacks'),
      body: Column(
        children: [
          _Header(onBack: () => context.go('/home')),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _ModeSwitch(
                    special: _special,
                    onChanged: (v) => setState(() => _special = v),
                  ),
                  const SizedBox(height: 18),
                  if (_special)
                    const SpecialPickupSection()
                  else ...[
                  _PriceNote(),
                  const SizedBox(height: 20),
                  _QuantityCard(
                    quantity: _quantity,
                    total: _total,
                    onDecrement: () {
                      if (_quantity > 1) setState(() => _quantity--);
                    },
                    onIncrement: () {
                      if (_quantity < 10) setState(() => _quantity++);
                    },
                  ),
                  const SizedBox(height: 20),
                  _OrderButton(busy: _busy, quantity: _quantity, total: _total, onTap: _confirm),
                  const SizedBox(height: 28),
                  Text(
                    'Past requests',
                    style: GoogleFonts.spaceGrotesk(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: _textDark,
                      letterSpacing: -0.2,
                    ),
                  ),
                  const SizedBox(height: 12),
                  _RequestHistory(uid: _uid, repo: _repo),
                  ],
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
                'Special Requests',
                style: GoogleFonts.spaceGrotesk(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.3,
                ),
              ),
              Text(
                'Extra sacks or a one-off pickup',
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

class _PriceNote extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: _blueLight,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.shopping_bag_outlined, color: _blue, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'Standard green waste sacks are 500 RWF each. They will be delivered to your gate before your next scheduled pickup.',
              style: GoogleFonts.spaceGrotesk(
                fontSize: 13,
                color: AppColors.textMid,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _QuantityCard extends StatelessWidget {
  final int quantity;
  final int total;
  final VoidCallback onDecrement;
  final VoidCallback onIncrement;

  const _QuantityCard({
    required this.quantity,
    required this.total,
    required this.onDecrement,
    required this.onIncrement,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: _card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _border),
      ),
      child: Column(
        children: [
          Text(
            'Number of sacks',
            style: GoogleFonts.spaceGrotesk(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: _textMid,
            ),
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _CounterButton(
                icon: Icons.remove,
                onTap: onDecrement,
                enabled: quantity > 1,
              ),
              const SizedBox(width: 28),
              Text(
                '$quantity',
                style: GoogleFonts.spaceGrotesk(
                  fontSize: 48,
                  fontWeight: FontWeight.w800,
                  color: _textDark,
                  letterSpacing: -2,
                ),
              ),
              const SizedBox(width: 28),
              _CounterButton(
                icon: Icons.add,
                onTap: onIncrement,
                enabled: quantity < 10,
              ),
            ],
          ),
          const SizedBox(height: 20),
          Container(
            height: 1,
            color: _border,
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Total cost',
                style: GoogleFonts.spaceGrotesk(fontSize: 14, color: _textMid),
              ),
              Text(
                '$total RWF',
                style: GoogleFonts.spaceGrotesk(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: _green,
                  letterSpacing: -0.5,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _CounterButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  final bool enabled;

  const _CounterButton({required this.icon, required this.onTap, required this.enabled});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: enabled ? onTap : null,
      child: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: enabled ? _container : AppColors.container,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: enabled ? AppColors.border : _border),
        ),
        child: Icon(icon, color: enabled ? _blue : _textLight, size: 20),
      ),
    );
  }
}

class _OrderButton extends StatelessWidget {
  final bool busy;
  final int quantity;
  final int total;
  final VoidCallback onTap;

  const _OrderButton({
    required this.busy,
    required this.quantity,
    required this.total,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: ElevatedButton(
        onPressed: busy ? null : onTap,
        style: ElevatedButton.styleFrom(
          backgroundColor: _green,
          disabledBackgroundColor: _green.withValues(alpha: 0.5),
          foregroundColor: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
        child: busy
            ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5))
            : Text(
                'Order $quantity Sack${quantity > 1 ? 's' : ''} · $total RWF',
                style: GoogleFonts.spaceGrotesk(fontSize: 15, fontWeight: FontWeight.w700),
              ),
      ),
    );
  }
}

class _RequestHistory extends StatelessWidget {
  final String uid;
  final SackRepository repo;

  const _RequestHistory({required this.uid, required this.repo});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<SackRequest>>(
      stream: repo.watchRequests(uid),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Center(child: CircularProgressIndicator(color: _green));
        }
        final list = snapshot.data ?? [];
        if (list.isEmpty) {
          return Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: _card,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: _border),
            ),
            child: Center(
              child: Text(
                'No requests yet',
                style: GoogleFonts.spaceGrotesk(color: _textLight, fontSize: 14),
              ),
            ),
          );
        }
        return ListView.separated(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: list.length,
          separatorBuilder: (_, _) => const SizedBox(height: 10),
          itemBuilder: (_, i) => _RequestTile(request: list[i]),
        );
      },
    );
  }
}

class _RequestTile extends StatelessWidget {
  final SackRequest request;
  const _RequestTile({required this.request});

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
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: _container,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(Icons.shopping_bag_outlined, color: _blue, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${request.quantity} sack${request.quantity > 1 ? 's' : ''}',
                  style: GoogleFonts.spaceGrotesk(fontSize: 14, fontWeight: FontWeight.w700, color: _textDark),
                ),
                Text(
                  '${request.requestedAt.day}/${request.requestedAt.month}/${request.requestedAt.year}',
                  style: GoogleFonts.spaceGrotesk(fontSize: 12, color: _textLight),
                ),
              ],
            ),
          ),
          Text(
            '${request.totalCost} RWF',
            style: GoogleFonts.spaceGrotesk(fontSize: 14, fontWeight: FontWeight.w700, color: _green),
          ),
        ],
      ),
    );
  }
}

class _ModeSwitch extends StatelessWidget {
  final bool special;
  final ValueChanged<bool> onChanged;
  const _ModeSwitch({required this.special, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    Widget option(String label, bool value) {
      final active = special == value;
      return Expanded(
        child: GestureDetector(
          onTap: () => onChanged(value),
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 11),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: active ? _card : Colors.transparent,
              borderRadius: BorderRadius.circular(10),
              border: active ? Border.all(color: _border) : null,
            ),
            child: Text(
              label,
              style: GoogleFonts.spaceGrotesk(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: active ? _green : _textLight,
              ),
            ),
          ),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: _container,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(children: [option('Extra sacks', false), option('Special pickup', true)]),
    );
  }
}
