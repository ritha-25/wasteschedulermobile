import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/rwanda_phone.dart';
import '../data/auth_providers.dart';
import '../data/auth_repository.dart';
import 'auth_widgets.dart';

class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  final _confirmCtrl = TextEditingController();
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _phoneCtrl.dispose();
    _passCtrl.dispose();
    _confirmCtrl.dispose();
    super.dispose();
  }

  String? _validate(ParsedPhone phone) {
    if (_nameCtrl.text.trim().length < 3) return 'Enter your full name.';
    if (!isValidEmail(_emailCtrl.text)) return 'Enter a valid email address.';
    if (!phone.valid) return 'Enter a valid MTN or Airtel number, for example 078 123 4567.';
    if (_passCtrl.text.length < 6) return 'Password must be at least 6 characters.';
    if (_passCtrl.text != _confirmCtrl.text) return 'The two passwords do not match.';
    return null;
  }

  Future<void> _submit() async {
    final phone = parseRwandaPhone(_phoneCtrl.text);
    final problem = _validate(phone);
    if (problem != null) {
      setState(() => _error = problem);
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref.read(authRepositoryProvider).register(
        fullName: _nameCtrl.text.trim(),
        email: _emailCtrl.text.trim(),
        phone: phone.e164,
        password: _passCtrl.text,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Account created. Please sign in.')),
      );
      context.go('/login');
    } on AuthException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Column(
                children: [
                  const AuthBrand(
                    title: 'Create your account',
                    subtitle: 'It takes a minute. You will set up your address next.',
                  ),
                  const SizedBox(height: 24),
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: AppColors.card,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Column(
                      children: [
                        AuthField(
                          label: 'Full name',
                          hint: 'Jean Paul Muraho',
                          icon: Icons.person_outline,
                          controller: _nameCtrl,
                        ),
                        const SizedBox(height: 14),
                        AuthField(
                          label: 'Email address',
                          hint: 'you@example.com',
                          icon: Icons.mail_outline,
                          controller: _emailCtrl,
                          keyboardType: TextInputType.emailAddress,
                        ),
                        const SizedBox(height: 14),
                        AuthField(
                          label: 'Phone number',
                          hint: '78 123 4567',
                          icon: Icons.phone_outlined,
                          prefix: '+250 ',
                          controller: _phoneCtrl,
                          keyboardType: TextInputType.phone,
                        ),
                        const SizedBox(height: 14),
                        AuthField(
                          label: 'Password',
                          hint: 'At least 6 characters',
                          icon: Icons.lock_outline,
                          controller: _passCtrl,
                          password: true,
                        ),
                        const SizedBox(height: 14),
                        AuthField(
                          label: 'Confirm password',
                          hint: 'Type the password again',
                          icon: Icons.lock_outline,
                          controller: _confirmCtrl,
                          password: true,
                          action: TextInputAction.done,
                          onSubmitted: (_) => _submit(),
                        ),
                        if (_error != null) ...[
                          const SizedBox(height: 14),
                          AuthMessage(text: _error!),
                        ],
                        const SizedBox(height: 20),
                        AuthButton(label: 'Create account', busy: _busy, onTap: _submit),
                      ],
                    ),
                  ),
                  const SizedBox(height: 22),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text('Already have an account? ',
                          style: authText(13, FontWeight.w400, AppColors.textLight)),
                      GestureDetector(
                        onTap: () => context.go('/login'),
                        child: Text('Sign in', style: authText(13, FontWeight.w700, AppColors.green)),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
