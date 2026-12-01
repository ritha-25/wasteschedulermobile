import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:pinput/pinput.dart';
import 'package:wastepickup/core/utils/rwanda_phone.dart';
import 'package:wastepickup/features/auth/data/auth_providers.dart';
import 'package:wastepickup/features/auth/data/auth_repository.dart';

const _green = Color(0xFF15803D);
const _greenDark = Color(0xFF166534);
const _surface = Color(0xFFF8F9FF);
const _card = Color(0xFFFFFFFF);
const _container = Color(0xFFEFF4FF);
const _amber = Color(0xFFD97706);
const _amberLight = Color(0xFFFEF3C7);

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabs;

  @override
  void initState() {
    super.initState();
    _tabs = TabController(length: 2, vsync: this);
    _tabs.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _surface,
      body: Column(
        children: [
          _Header(),
          _TrustBadges(),
          _TabBar(controller: _tabs),
          Expanded(
            child: TabBarView(
              controller: _tabs,
              children: [
                _PhoneTab(),
                _EmailTab(),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Header extends StatelessWidget {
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
        top: MediaQuery.of(context).padding.top + 24,
        bottom: 32,
        left: 24,
        right: 24,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.recycling, color: Colors.white, size: 22),
              ),
              const SizedBox(width: 12),
              Text(
                'EcoPick Rwanda',
                style: GoogleFonts.spaceGrotesk(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.3,
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Text(
            'Muraho!\nSign in to your account',
            style: GoogleFonts.spaceGrotesk(
              color: Colors.white,
              fontSize: 26,
              fontWeight: FontWeight.w700,
              height: 1.25,
              letterSpacing: -0.5,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Umurindi W\'isuku — Kigali Waste Management',
            style: GoogleFonts.spaceGrotesk(
              color: Colors.white.withValues(alpha: 0.75),
              fontSize: 13,
              fontWeight: FontWeight.w400,
            ),
          ),
        ],
      ),
    );
  }
}

class _TrustBadges extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      color: _amberLight,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Row(
        children: [
          const Icon(Icons.verified_outlined, color: _amber, size: 16),
          const SizedBox(width: 6),
          Text(
            'Regulated by REMA & City of Kigali',
            style: GoogleFonts.spaceGrotesk(
              color: _amber,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
          const Spacer(),
          _BadgeChip('REMA'),
          const SizedBox(width: 6),
          _BadgeChip('CoK'),
        ],
      ),
    );
  }
}

class _BadgeChip extends StatelessWidget {
  final String label;
  const _BadgeChip(this.label);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: _amber,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        label,
        style: GoogleFonts.spaceGrotesk(
          color: Colors.white,
          fontSize: 10,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.5,
        ),
      ),
    );
  }
}

class _TabBar extends StatelessWidget {
  final TabController controller;
  const _TabBar({required this.controller});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: _card,
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      child: TabBar(
        controller: controller,
        labelStyle: GoogleFonts.spaceGrotesk(
          fontSize: 14,
          fontWeight: FontWeight.w700,
        ),
        unselectedLabelStyle: GoogleFonts.spaceGrotesk(
          fontSize: 14,
          fontWeight: FontWeight.w500,
        ),
        labelColor: _green,
        unselectedLabelColor: const Color(0xFF6B7280),
        indicatorColor: _green,
        indicatorWeight: 2.5,
        tabs: const [
          Tab(text: 'Phone / OTP'),
          Tab(text: 'Email'),
        ],
      ),
    );
  }
}

class _PhoneTab extends ConsumerStatefulWidget {
  @override
  ConsumerState<_PhoneTab> createState() => _PhoneTabState();
}

class _PhoneTabState extends ConsumerState<_PhoneTab> {
  final _phoneCtrl = TextEditingController();
  final _otpCtrl = TextEditingController();

  bool _otpSent = false;
  bool _loading = false;
  String? _error;
  String? _verificationId;
  int? _resendToken;
  int _countdown = 0;
  ParsedPhone? _parsed;

  void _onPhoneChanged(String val) {
    setState(() {
      _parsed = parseRwandaPhone(val);
      _error = null;
    });
  }

  Future<void> _sendOtp() async {
    if (_parsed == null || !_parsed!.valid) {
      setState(() => _error = 'Enter a valid Rwandan phone number.');
      return;
    }
    setState(() {
      _loading = true;
      _error = null;
    });

    await ref.read(authRepositoryProvider).sendOtp(
      phoneE164: _parsed!.e164,
      resendToken: _resendToken,
      onCodeSent: (vid, token) {
        setState(() {
          _verificationId = vid;
          _resendToken = token;
          _otpSent = true;
          _loading = false;
          _countdown = 60;
        });
        _startCountdown();
      },
      onAutoVerified: (_) {
        if (mounted) Navigator.of(context).pushReplacementNamed('/home');
      },
      onError: (msg) {
        setState(() {
          _error = msg;
          _loading = false;
        });
      },
    );
  }

  void _startCountdown() {
    Future.doWhile(() async {
      await Future.delayed(const Duration(seconds: 1));
      if (!mounted) return false;
      setState(() => _countdown--);
      return _countdown > 0;
    });
  }

  Future<void> _verifyOtp() async {
    if (_otpCtrl.text.length < 6) return;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      await ref.read(authRepositoryProvider).verifyOtp(
        verificationId: _verificationId!,
        smsCode: _otpCtrl.text,
      );
      if (mounted) Navigator.of(context).pushReplacementNamed('/home');
    } on AuthException catch (e) {
      setState(() {
        _error = e.message;
        _loading = false;
      });
    }
  }

  @override
  void dispose() {
    _phoneCtrl.dispose();
    _otpCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (!_otpSent) ...[
            _SectionLabel('Rwanda Phone Number'),
            const SizedBox(height: 8),
            _PhoneField(
              controller: _phoneCtrl,
              parsed: _parsed,
              onChanged: _onPhoneChanged,
            ),
            if (_parsed != null && _parsed!.valid) ...[
              const SizedBox(height: 8),
              _CarrierTag(carrier: _parsed!.carrier),
            ],
            const SizedBox(height: 20),
            _PrimaryButton(
              label: 'Send OTP via SMS',
              loading: _loading,
              onTap: _sendOtp,
            ),
            const SizedBox(height: 16),
            _UssdHint(),
          ] else ...[
            _OtpSection(
              phone: _parsed!.e164,
              controller: _otpCtrl,
              countdown: _countdown,
              onResend: _countdown == 0 ? _sendOtp : null,
              onCompleted: (_) => _verifyOtp(),
            ),
            const SizedBox(height: 20),
            _PrimaryButton(
              label: 'Verify & Sign In',
              loading: _loading,
              onTap: _verifyOtp,
            ),
          ],
          if (_error != null) ...[
            const SizedBox(height: 12),
            _ErrorBanner(message: _error!),
          ],
        ],
      ),
    );
  }
}

class _PhoneField extends StatelessWidget {
  final TextEditingController controller;
  final ParsedPhone? parsed;
  final ValueChanged<String> onChanged;

  const _PhoneField({
    required this.controller,
    required this.parsed,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final hasError = parsed != null && !parsed!.valid && controller.text.isNotEmpty;

    return Container(
      decoration: BoxDecoration(
        color: _card,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: hasError
              ? Colors.red.shade300
              : parsed != null && parsed!.valid
                  ? _green
                  : const Color(0xFFE5E7EB),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
            decoration: BoxDecoration(
              color: _container,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(11),
                bottomLeft: Radius.circular(11),
              ),
            ),
            child: Text(
              '+250',
              style: GoogleFonts.spaceGrotesk(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: _greenDark,
              ),
            ),
          ),
          Expanded(
            child: TextField(
              controller: controller,
              onChanged: onChanged,
              keyboardType: TextInputType.phone,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              style: GoogleFonts.spaceGrotesk(
                fontSize: 16,
                fontWeight: FontWeight.w500,
                color: const Color(0xFF111827),
              ),
              decoration: InputDecoration(
                hintText: '78 000 0000',
                hintStyle: GoogleFonts.spaceGrotesk(
                  color: const Color(0xFF9CA3AF),
                  fontSize: 15,
                ),
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(horizontal: 14),
              ),
            ),
          ),
          if (parsed != null && parsed!.valid)
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: Icon(Icons.check_circle, color: _green, size: 20),
            ),
        ],
      ),
    );
  }
}

class _CarrierTag extends StatelessWidget {
  final Carrier carrier;
  const _CarrierTag({required this.carrier});

  @override
  Widget build(BuildContext context) {
    final isMtn = carrier == Carrier.mtn;
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: isMtn ? const Color(0xFFFEF9C3) : const Color(0xFFEFF6FF),
            borderRadius: BorderRadius.circular(6),
            border: Border.all(
              color: isMtn ? const Color(0xFFF59E0B) : const Color(0xFF3B82F6),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.sim_card_outlined,
                size: 13,
                color: isMtn ? const Color(0xFFB45309) : const Color(0xFF1D4ED8),
              ),
              const SizedBox(width: 4),
              Text(
                isMtn ? 'MTN MoMo  *182#' : 'Airtel Money  *500#',
                style: GoogleFonts.spaceGrotesk(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: isMtn ? const Color(0xFFB45309) : const Color(0xFF1D4ED8),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _OtpSection extends StatelessWidget {
  final String phone;
  final TextEditingController controller;
  final int countdown;
  final VoidCallback? onResend;
  final ValueChanged<String> onCompleted;

  const _OtpSection({
    required this.phone,
    required this.controller,
    required this.countdown,
    required this.onResend,
    required this.onCompleted,
  });

  @override
  Widget build(BuildContext context) {
    final defaultPinTheme = PinTheme(
      width: 52,
      height: 56,
      textStyle: GoogleFonts.spaceGrotesk(
        fontSize: 22,
        fontWeight: FontWeight.w700,
        color: const Color(0xFF111827),
      ),
      decoration: BoxDecoration(
        color: _card,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE5E7EB), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: _container,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              const Icon(Icons.sms_outlined, color: _green, size: 20),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'OTP sent to $phone',
                  style: GoogleFonts.spaceGrotesk(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: _greenDark,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        _SectionLabel('Enter 6-digit OTP'),
        const SizedBox(height: 12),
        Pinput(
          controller: controller,
          length: 6,
          defaultPinTheme: defaultPinTheme,
          focusedPinTheme: defaultPinTheme.copyWith(
            decoration: defaultPinTheme.decoration!.copyWith(
              border: Border.all(color: _green, width: 2),
            ),
          ),
          submittedPinTheme: defaultPinTheme.copyWith(
            decoration: defaultPinTheme.decoration!.copyWith(
              color: _container,
              border: Border.all(color: _green, width: 1.5),
            ),
          ),
          onCompleted: onCompleted,
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Text(
              countdown > 0
                  ? 'Resend OTP in ${countdown}s'
                  : 'Didn\'t receive the code?',
              style: GoogleFonts.spaceGrotesk(
                fontSize: 13,
                color: const Color(0xFF6B7280),
              ),
            ),
            if (countdown == 0) ...[
              const SizedBox(width: 6),
              GestureDetector(
                onTap: onResend,
                child: Text(
                  'Resend',
                  style: GoogleFonts.spaceGrotesk(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: _green,
                    decoration: TextDecoration.underline,
                  ),
                ),
              ),
            ],
          ],
        ),
      ],
    );
  }
}

class _UssdHint extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: _amberLight,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFFDE68A)),
      ),
      child: Row(
        children: [
          const Icon(Icons.info_outline, color: _amber, size: 16),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              'No internet? Dial *182# (MTN) or *500# (Airtel) to pay fees directly.',
              style: GoogleFonts.spaceGrotesk(
                fontSize: 12,
                color: const Color(0xFF92400E),
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _EmailTab extends ConsumerStatefulWidget {
  @override
  ConsumerState<_EmailTab> createState() => _EmailTabState();
}

class _EmailTabState extends ConsumerState<_EmailTab> {
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  bool _loading = false;
  bool _obscure = true;
  String? _error;
  bool _isSignUp = false;

  Future<void> _submit() async {
    final email = _emailCtrl.text.trim();
    final pass = _passCtrl.text;
    if (email.isEmpty || pass.isEmpty) {
      setState(() => _error = 'Please fill in all fields.');
      return;
    }
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      if (_isSignUp) {
        await ref.read(authRepositoryProvider).signUpWithEmail(
          email: email,
          password: pass,
          fullName: '',
        );
      } else {
        await ref.read(authRepositoryProvider).signInWithEmail(
          email: email,
          password: pass,
        );
      }
      if (mounted) Navigator.of(context).pushReplacementNamed('/home');
    } on AuthException catch (e) {
      setState(() {
        _error = e.message;
        _loading = false;
      });
    }
  }

  Future<void> _forgotPassword() async {
    final email = _emailCtrl.text.trim();
    if (email.isEmpty) {
      setState(() => _error = 'Enter your email first.');
      return;
    }
    try {
      await ref.read(authRepositoryProvider).sendPasswordReset(email);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Password reset email sent.',
              style: GoogleFonts.spaceGrotesk(),
            ),
            backgroundColor: _green,
          ),
        );
      }
    } on AuthException catch (e) {
      setState(() => _error = e.message);
    }
  }

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _SectionLabel('Email Address'),
          const SizedBox(height: 8),
          _InputField(
            controller: _emailCtrl,
            hint: 'you@example.com',
            keyboardType: TextInputType.emailAddress,
            prefixIcon: Icons.email_outlined,
          ),
          const SizedBox(height: 16),
          _SectionLabel('Password'),
          const SizedBox(height: 8),
          _InputField(
            controller: _passCtrl,
            hint: '••••••••',
            obscure: _obscure,
            prefixIcon: Icons.lock_outline,
            suffixIcon: _obscure ? Icons.visibility_off_outlined : Icons.visibility_outlined,
            onSuffixTap: () => setState(() => _obscure = !_obscure),
          ),
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerRight,
            child: GestureDetector(
              onTap: _forgotPassword,
              child: Text(
                'Forgot password?',
                style: GoogleFonts.spaceGrotesk(
                  fontSize: 13,
                  color: _green,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
          const SizedBox(height: 20),
          _PrimaryButton(
            label: _isSignUp ? 'Create Account' : 'Sign In',
            loading: _loading,
            onTap: _submit,
          ),
          const SizedBox(height: 14),
          Center(
            child: GestureDetector(
              onTap: () => setState(() {
                _isSignUp = !_isSignUp;
                _error = null;
              }),
              child: RichText(
                text: TextSpan(
                  style: GoogleFonts.spaceGrotesk(
                    fontSize: 13,
                    color: const Color(0xFF6B7280),
                  ),
                  children: [
                    TextSpan(
                      text: _isSignUp
                          ? 'Already have an account? '
                          : 'New resident? ',
                    ),
                    TextSpan(
                      text: _isSignUp ? 'Sign In' : 'Create Account',
                      style: GoogleFonts.spaceGrotesk(
                        fontSize: 13,
                        color: _green,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          if (_error != null) ...[
            const SizedBox(height: 12),
            _ErrorBanner(message: _error!),
          ],
        ],
      ),
    );
  }
}

class _InputField extends StatelessWidget {
  final TextEditingController controller;
  final String hint;
  final TextInputType keyboardType;
  final bool obscure;
  final IconData prefixIcon;
  final IconData? suffixIcon;
  final VoidCallback? onSuffixTap;

  const _InputField({
    required this.controller,
    required this.hint,
    this.keyboardType = TextInputType.text,
    this.obscure = false,
    required this.prefixIcon,
    this.suffixIcon,
    this.onSuffixTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: _card,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE5E7EB), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: TextField(
        controller: controller,
        keyboardType: keyboardType,
        obscureText: obscure,
        style: GoogleFonts.spaceGrotesk(
          fontSize: 15,
          fontWeight: FontWeight.w500,
          color: const Color(0xFF111827),
        ),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: GoogleFonts.spaceGrotesk(
            color: const Color(0xFF9CA3AF),
            fontSize: 14,
          ),
          prefixIcon: Icon(prefixIcon, color: const Color(0xFF9CA3AF), size: 20),
          suffixIcon: suffixIcon != null
              ? GestureDetector(
                  onTap: onSuffixTap,
                  child: Icon(suffixIcon, color: const Color(0xFF9CA3AF), size: 20),
                )
              : null,
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(vertical: 16),
        ),
      ),
    );
  }
}

class _PrimaryButton extends StatelessWidget {
  final String label;
  final bool loading;
  final VoidCallback onTap;

  const _PrimaryButton({
    required this.label,
    required this.loading,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: ElevatedButton(
        onPressed: loading ? null : onTap,
        style: ElevatedButton.styleFrom(
          backgroundColor: _green,
          disabledBackgroundColor: _green.withValues(alpha: 0.6),
          foregroundColor: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: loading
            ? const SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(
                  color: Colors.white,
                  strokeWidth: 2.5,
                ),
              )
            : Text(
                label,
                style: GoogleFonts.spaceGrotesk(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.2,
                ),
              ),
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final String text;
  const _SectionLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: GoogleFonts.spaceGrotesk(
        fontSize: 13,
        fontWeight: FontWeight.w600,
        color: const Color(0xFF374151),
        letterSpacing: 0.1,
      ),
    );
  }
}

class _ErrorBanner extends StatelessWidget {
  final String message;
  const _ErrorBanner({required this.message});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFFEF2F2),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFFCA5A5)),
      ),
      child: Row(
        children: [
          const Icon(Icons.error_outline, color: Color(0xFFDC2626), size: 16),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              message,
              style: GoogleFonts.spaceGrotesk(
                fontSize: 13,
                color: const Color(0xFF991B1B),
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
