import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'pickup_days.dart';

Future<String?> chooseMobileMoney(BuildContext context, int amount, String reason) {
  return showModalBottomSheet<String>(
    context: context,
    showDragHandle: true,
    builder: (ctx) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Pay ${money(amount)} RWF', style: Theme.of(ctx).textTheme.titleLarge),
            const SizedBox(height: 4),
            Text(reason, style: Theme.of(ctx).textTheme.bodyMedium),
            const SizedBox(height: 12),
            ListTile(
              leading: const Icon(Icons.phone_android),
              title: const Text('MTN Mobile Money'),
              subtitle: const Text('Opens the dialer with *182#'),
              onTap: () => Navigator.pop(ctx, 'MTN MoMo'),
            ),
            ListTile(
              leading: const Icon(Icons.phone_android),
              title: const Text('Airtel Money'),
              subtitle: const Text('Opens the dialer with *500#'),
              onTap: () => Navigator.pop(ctx, 'Airtel Money'),
            ),
          ],
        ),
      ),
    ),
  );
}

Future<bool> confirmMobileMoneyPayment(BuildContext context, String method, int amount) async {
  final code = method == 'MTN MoMo' ? '*182#' : '*500#';
  final opened = await launchUrl(
    Uri.parse('tel:${Uri.encodeComponent(code)}'),
    mode: LaunchMode.externalApplication,
  );
  if (!context.mounted) return false;
  if (!opened) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Could not open the phone dialer on this device.')),
    );
    return false;
  }
  final done = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: const Text('Did the payment go through?'),
      content: Text('Confirm only if you approved ${money(amount)} RWF with $method.'),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Not yet')),
        TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Yes, I paid')),
      ],
    ),
  );
  return done == true;
}
