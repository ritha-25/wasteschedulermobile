import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_colors.dart';

Color get _card => AppColors.card;
Color get _green => AppColors.green;
Color get _border => AppColors.border;
Color get _textLight => AppColors.textLight;

class AppBottomNav extends StatelessWidget {
  final String current;
  final bool showBilling;

  const AppBottomNav({super.key, required this.current, this.showBilling = false});

  @override
  Widget build(BuildContext context) {
    final items = [
      ('/home', 'Home', Icons.local_shipping_outlined),
      ('/schedule', 'Schedule', Icons.calendar_month_outlined),
      ('/report', 'Report', Icons.warning_amber_rounded),
      ('/sacks', 'Special', Icons.recycling),
      if (showBilling) ('/billing', 'Billing', Icons.credit_card_outlined),
    ];

    return Container(
      decoration: BoxDecoration(
        color: _card,
        border: Border(top: BorderSide(color: _border)),
      ),
      padding: EdgeInsets.only(
        top: 8,
        bottom: MediaQuery.of(context).padding.bottom + 8,
      ),
      child: Row(
        children: items.map((item) {
          final active = item.$1 == current;
          return Expanded(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () {
                if (!active) context.go(item.$1);
              },
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(item.$3, size: 22, color: active ? _green : _textLight),
                  const SizedBox(height: 2),
                  Text(
                    item.$2,
                    style: GoogleFonts.spaceGrotesk(
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                      color: active ? _green : _textLight,
                    ),
                  ),
                ],
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}
