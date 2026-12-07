import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/theme/app_colors.dart';

TextStyle authText(double size, FontWeight weight, Color color) {
  return GoogleFonts.spaceGrotesk(fontSize: size, fontWeight: weight, color: color);
}

class AuthBrand extends StatelessWidget {
  final String title;
  final String subtitle;

  const AuthBrand({super.key, required this.title, required this.subtitle});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: 64,
          height: 64,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [AppColors.greenDark, AppColors.green],
            ),
            borderRadius: BorderRadius.circular(20),
          ),
          child: const Icon(Icons.recycling, color: Colors.white, size: 34),
        ),
        const SizedBox(height: 16),
        Text(title, style: authText(24, FontWeight.w700, AppColors.textDark)),
        const SizedBox(height: 6),
        Text(
          subtitle,
          textAlign: TextAlign.center,
          style: authText(13, FontWeight.w400, AppColors.textLight),
        ),
      ],
    );
  }
}

class AuthField extends StatefulWidget {
  final String label;
  final String hint;
  final IconData icon;
  final TextEditingController controller;
  final TextInputType keyboardType;
  final bool password;
  final String? prefix;
  final TextInputAction action;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;

  const AuthField({
    super.key,
    required this.label,
    required this.hint,
    required this.icon,
    required this.controller,
    this.keyboardType = TextInputType.text,
    this.password = false,
    this.prefix,
    this.action = TextInputAction.next,
    this.onChanged,
    this.onSubmitted,
  });

  @override
  State<AuthField> createState() => _AuthFieldState();
}

class _AuthFieldState extends State<AuthField> {
  bool _hidden = true;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(widget.label, style: authText(12, FontWeight.w600, AppColors.textMid)),
        const SizedBox(height: 6),
        TextField(
          controller: widget.controller,
          keyboardType: widget.keyboardType,
          obscureText: widget.password && _hidden,
          textInputAction: widget.action,
          onChanged: widget.onChanged,
          onSubmitted: widget.onSubmitted,
          style: authText(14, FontWeight.w500, AppColors.textDark),
          decoration: InputDecoration(
            hintText: widget.hint,
            hintStyle: authText(14, FontWeight.w400, AppColors.textLight),
            prefixIcon: Icon(widget.icon, size: 20, color: AppColors.textLight),
            prefixText: widget.prefix,
            prefixStyle: authText(14, FontWeight.w600, AppColors.textDark),
            suffixIcon: widget.password
                ? IconButton(
                    icon: Icon(
                      _hidden ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                      size: 20,
                      color: AppColors.textLight,
                    ),
                    onPressed: () => setState(() => _hidden = !_hidden),
                  )
                : null,
            filled: true,
            fillColor: AppColors.container,
            contentPadding: const EdgeInsets.symmetric(vertical: 16),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: AppColors.border),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: AppColors.border),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: AppColors.green, width: 1.6),
            ),
          ),
        ),
      ],
    );
  }
}

class AuthButton extends StatelessWidget {
  final String label;
  final bool busy;
  final VoidCallback? onTap;

  const AuthButton({super.key, required this.label, required this.busy, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: FilledButton(
        onPressed: busy ? null : onTap,
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.green,
          disabledBackgroundColor: AppColors.green.withValues(alpha: 0.6),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
        child: busy
            ? const SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(strokeWidth: 2.4, color: Colors.white),
              )
            : Text(label, style: authText(15, FontWeight.w700, Colors.white)),
      ),
    );
  }
}

class AuthMessage extends StatelessWidget {
  final String text;
  final bool error;

  const AuthMessage({super.key, required this.text, this.error = true});

  @override
  Widget build(BuildContext context) {
    final color = error ? AppColors.red : AppColors.green;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: error ? AppColors.redLight : AppColors.greenLight,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(error ? Icons.error_outline : Icons.check_circle_outline, color: color, size: 18),
          const SizedBox(width: 8),
          Expanded(child: Text(text, style: authText(12, FontWeight.w500, color))),
        ],
      ),
    );
  }
}

bool isValidEmail(String value) {
  return RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(value.trim());
}
