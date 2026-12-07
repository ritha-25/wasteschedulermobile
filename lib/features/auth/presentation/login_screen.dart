import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:pinput/pinput.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/rwanda_phone.dart';
import '../data/auth_providers.dart';
import '../data/auth_repository.dart';
import 'auth_widgets.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _otpCtrl = TextEditingController();

  bool _useOtp = false;
  bool _busy = false;
  bool _codeSent = false;
  String? _verificationId;
  int? _resendToken;
  int _seconds = 0;
  Timer? _timer;
  String? _error;
  String? _info;

  @override
  void dispose() {
    _timer?.cancel();
    _emailCtrl.dispose();
    _passCtrl.dispose();
    _phoneCtrl.dispose();
    _otpCtrl.dispose();
    super.dispose();
  }

  void _setMode(bool otp) {
    setState(() {
      _useOtp = otp;
      _error = null;
      _info = null;
    });
  }

  Future<void> _signInWithPassword() async {
    final email = _emailCtrl.text.trim();
    final pass = _passCtrl.text;
    if (!isValidEmail(email)) {
      setState(() => _error = 'Enter the email address you registered with.');
      return;
    }
    if (pass.isEmpty) {
      setState(() => _error = 'Enter your password.');
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
      _info = null;
    });
    try {
      await ref.read(authRepositoryProvider).signInWithEmail(email: email, password: pass);
      if (mounted) context.go('/home');
    } on AuthException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _forgotPassword() async {
    final email = _emailCtrl.text.trim();
    if (!isValidEmail(email)) {
      setState(() {
        _error = 'Type your email above first, then tap Forgot password.';
        _info = null;
      });
      return;
    }
    try {
      await ref.read(authRepositoryProvider).sendPasswordReset(email);
      if (mounted) {
        setState(() {
          _error = null;
          _info = 'A reset link was sent to $email. Check your inbox.';
        });
      }
    } on AuthException catch (e) {
      if (mounted) setState(() => _error = e.message);
    }
  }

  void _startCountdown() {
    _timer?.cancel();
    setState(() => _seconds = 60);
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (_seconds <= 1) {
        t.cancel();
        setState(() => _seconds = 0);
      } else {
        setState(() => _seconds--);
      }
    });
  }

  Future<void> _sendCode() async {
    final parsed = parseRwandaPhone(_phoneCtrl.text);
    if (!parsed.valid) {
      setState(() => _error = 'Enter a valid MTN or Airtel number, for example 078 123 4567.');
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
      _info = null;
    });
    await ref.read(authRepositoryProvider).sendOtp(
      phoneE164: parsed.e164,
      resendToken: _resendToken,
      onCodeSent: (id, token) {
        if (!mounted) return;
        setState(() {
          _verificationId = id;
          _resendToken = token;
          _codeSent = true;
          _busy = false;
          _info = 'We sent a 6-digit code to ${parsed.e164}.';
        });
        _startCountdown();
      },
      onAutoVerified: (_) {
        if (mounted) context.go('/home');
      },
      onError: (message) {
        if (mounted) {
          setState(() {
            _error = message;
            _busy = false;
          });
        }
      },
    );
  }

  Future<void> _verifyCode() async {
    if (_otpCtrl.text.length != 6) {
      setState(() => _error = 'Enter the 6-digit code from the SMS.');
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref.read(authRepositoryProvider).verifyOtp(
        verificationId: _verificationId!,
        smsCode: _otpCtrl.text,
      );
      if (mounted) context.go('/home');
    } on AuthException catch (e) {
      if (mounted) {
        setState(() {
          _error = e.message;
          _busy = false;
        });
      }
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
                    title: 'Welcome back',
                    subtitle: 'Sign in to manage your waste pickups in Kigali.',
                  ),
                  const SizedBox(height: 28),
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: AppColors.card,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _modeSwitch(),
                        const SizedBox(height: 20),
                        if (_useOtp) ..._otpForm() else ..._passwordForm(),
                        if (_error != null) ...[
                          const SizedBox(height: 14),
                          AuthMessage(text: _error!),
                        ],
                        if (_info != null) ...[
                          const SizedBox(height: 14),
                          AuthMessage(text: _info!, error: false),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 22),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text('New to EcoPick? ',
                          style: authText(13, FontWeight.w400, AppColors.textLight)),
                      GestureDetector(
                        onTap: () => context.go('/register'),
                        child: Text('Create account',
                            style: authText(13, FontWeight.w700, AppColors.green)),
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

  Widget _modeSwitch() {
    Widget option(String label, bool otp) {
      final active = _useOtp == otp;
      return Expanded(
        child: GestureDetector(
          onTap: () => _setMode(otp),
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 11),
            decoration: BoxDecoration(
              color: active ? AppColors.card : Colors.transparent,
              borderRadius: BorderRadius.circular(10),
              border: active ? Border.all(color: AppColors.border) : null,
            ),
            alignment: Alignment.center,
            child: Text(
              label,
              style: authText(13, FontWeight.w700, active ? AppColors.green : AppColors.textLight),
            ),
          ),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.container,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(children: [option('Email & password', false), option('Phone code (OTP)', true)]),
    );
  }

  List<Widget> _passwordForm() {
    return [
      AuthField(
        label: 'Email address',
        hint: 'you@example.com',
        icon: Icons.mail_outline,
        controller: _emailCtrl,
        keyboardType: TextInputType.emailAddress,
      ),
      const SizedBox(height: 14),
      AuthField(
        label: 'Password',
        hint: 'Enter your password',
        icon: Icons.lock_outline,
        controller: _passCtrl,
        password: true,
        action: TextInputAction.done,
        onSubmitted: (_) => _signInWithPassword(),
      ),
      Align(
        alignment: Alignment.centerRight,
        child: TextButton(
          onPressed: _forgotPassword,
          child: Text('Forgot password?', style: authText(12, FontWeight.w600, AppColors.green)),
        ),
      ),
      AuthButton(label: 'Sign in', busy: _busy, onTap: _signInWithPassword),
    ];
  }

  List<Widget> _otpForm() {
    final pin = PinTheme(
      width: 46,
      height: 54,
      textStyle: authText(20, FontWeight.w700, AppColors.textDark),
      decoration: BoxDecoration(
        color: AppColors.container,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
    );

    return [
      AuthField(
        label: 'Phone number',
        hint: '78 123 4567',
        icon: Icons.phone_outlined,
        prefix: '+250 ',
        controller: _phoneCtrl,
        keyboardType: TextInputType.phone,
        action: TextInputAction.done,
      ),
      if (_codeSent) ...[
        const SizedBox(height: 18),
        Text('Verification code', style: authText(12, FontWeight.w600, AppColors.textMid)),
        const SizedBox(height: 8),
        Center(
          child: Pinput(
            length: 6,
            controller: _otpCtrl,
            defaultPinTheme: pin,
            focusedPinTheme: pin.copyWith(
              decoration: pin.decoration!.copyWith(
                border: Border.all(color: AppColors.green, width: 1.6),
              ),
            ),
            onCompleted: (_) => _verifyCode(),
          ),
        ),
        const SizedBox(height: 8),
        Align(
          alignment: Alignment.centerRight,
          child: TextButton(
            onPressed: _seconds == 0 && !_busy ? _sendCode : null,
            child: Text(
              _seconds == 0 ? 'Resend code' : 'Resend in ${_seconds}s',
              style: authText(12, FontWeight.w600, AppColors.green),
            ),
          ),
        ),
      ] else
        const SizedBox(height: 18),
      AuthButton(
        label: _codeSent ? 'Verify and sign in' : 'Send code',
        busy: _busy,
        onTap: _codeSent ? _verifyCode : _sendCode,
      ),
    ];
  }
}
