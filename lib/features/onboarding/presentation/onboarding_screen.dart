import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:wastepickup/features/auth/data/auth_providers.dart';
import 'package:google_fonts/google_fonts.dart';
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

const _districts = ['Gasabo', 'Kicukiro', 'Nyarugenge'];

const _sectors = {
  'Gasabo': [
    'Bumbogo', 'Gatsata', 'Gikomero', 'Gisozi', 'Jabana',
    'Jali', 'Kacyiru', 'Kimihurura', 'Kimironko', 'Kinyinya',
    'Ndera', 'Nduba', 'Remera', 'Rusororo', 'Rutunga',
  ],
  'Kicukiro': [
    'Gahanga', 'Gatenga', 'Gikondo', 'Kagarama', 'Kanombe',
    'Kicukiro', 'Kigarama', 'Masaka', 'Niboye', 'Nyarugunga',
  ],
  'Nyarugenge': [
    'Gitega', 'Kanyinya', 'Kigali', 'Kimisagara', 'Mageragere',
    'Muhima', 'Nyakabanda', 'Nyamirambo', 'Nyarugenge', 'Rwezamenyo',
  ],
};

const _concessionaires = {
  'Gasabo': 'Agruni Ltd',
  'Kicukiro': 'COPED Rwanda',
  'Nyarugenge': 'Baheza',
};

const _binTypes = ['Standard Household', 'Commercial / Multi-tenant'];

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _cellCtrl = TextEditingController();
  final _villageCtrl = TextEditingController();
  final _streetCtrl = TextEditingController();
  final _gateCtrl = TextEditingController();

  String? _district;
  String? _sector;
  String? _binType;
  bool _saving = false;
  String? _error;

  String get _concessionaire =>
      _district != null ? (_concessionaires[_district!] ?? '') : '';

  List<String> get _sectorList =>
      _district != null ? (_sectors[_district!] ?? []) : [];

  Future<void> _save() async {
    if (_district == null ||
        _sector == null ||
        _cellCtrl.text.trim().isEmpty ||
        _villageCtrl.text.trim().isEmpty ||
        _streetCtrl.text.trim().isEmpty ||
        _gateCtrl.text.trim().isEmpty ||
        _binType == null) {
      setState(() => _error = 'Please fill in all fields.');
      return;
    }

    setState(() {
      _saving = true;
      _error = null;
    });

    try {
      final uid = FirebaseAuth.instance.currentUser!.uid;
      await FirebaseFirestore.instance.collection('users').doc(uid).update({
        'district': _district,
        'sector': _sector,
        'cell': _cellCtrl.text.trim(),
        'village': _villageCtrl.text.trim(),
        'street': _streetCtrl.text.trim(),
        'gateNumber': _gateCtrl.text.trim(),
        'concessionaire': _concessionaire,
        'binType': _binType,
        'onboardingComplete': true,
        'updatedAt': Timestamp.now(),
      });
      if (mounted) {
        ProviderScope.containerOf(context).invalidate(currentAppUserProvider);
        context.go('/home');
      }
    } catch (e) {
      setState(() {
        _error = 'Failed to save. Please try again.';
        _saving = false;
      });
    }
  }

  @override
  void dispose() {
    _cellCtrl.dispose();
    _villageCtrl.dispose();
    _streetCtrl.dispose();
    _gateCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _surface,
      body: Column(
        children: [
          _Header(),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _StepLabel('Administrative Address'),
                  const SizedBox(height: 16),
                  _FieldLabel('District'),
                  const SizedBox(height: 8),
                  _Dropdown(
                    hint: 'Select district',
                    value: _district,
                    items: _districts,
                    onChanged: (val) => setState(() {
                      _district = val;
                      _sector = null;
                    }),
                  ),
                  const SizedBox(height: 14),
                  _FieldLabel('Sector'),
                  const SizedBox(height: 8),
                  _Dropdown(
                    hint: _district == null
                        ? 'Select district first'
                        : 'Select sector',
                    value: _sector,
                    items: _sectorList,
                    onChanged: _district == null
                        ? null
                        : (val) => setState(() => _sector = val),
                  ),
                  const SizedBox(height: 14),
                  _FieldLabel('Cell'),
                  const SizedBox(height: 8),
                  _TextField(
                    controller: _cellCtrl,
                    hint: 'e.g. Kibagabaga',
                  ),
                  const SizedBox(height: 14),
                  _FieldLabel('Village'),
                  const SizedBox(height: 8),
                  _TextField(
                    controller: _villageCtrl,
                    hint: 'e.g. Nyagatovu',
                  ),
                  const SizedBox(height: 14),
                  _FieldLabel('Street'),
                  const SizedBox(height: 8),
                  _TextField(
                    controller: _streetCtrl,
                    hint: 'e.g. KG 178 St',
                  ),
                  const SizedBox(height: 14),
                  _FieldLabel('Gate / Compound Number'),
                  const SizedBox(height: 8),
                  _TextField(
                    controller: _gateCtrl,
                    hint: 'e.g. 14',
                    keyboardType: TextInputType.text,
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z0-9\s]')),
                    ],
                  ),
                  const SizedBox(height: 24),
                  _Divider(),
                  const SizedBox(height: 20),
                  _StepLabel('Waste Collection Setup'),
                  const SizedBox(height: 16),
                  if (_district != null) ...[
                    _ConcessionaireCard(
                      district: _district!,
                      concessionaire: _concessionaire,
                    ),
                    const SizedBox(height: 16),
                  ],
                  _FieldLabel('Bin Type'),
                  const SizedBox(height: 8),
                  _BinTypeSelector(
                    selected: _binType,
                    onChanged: (val) => setState(() => _binType = val),
                  ),
                  const SizedBox(height: 28),
                  if (_error != null) ...[
                    _ErrorBanner(message: _error!),
                    const SizedBox(height: 16),
                  ],
                  _SaveButton(saving: _saving, onTap: _save),
                  const SizedBox(height: 24),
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
        top: MediaQuery.of(context).padding.top + 20,
        bottom: 28,
        left: 24,
        right: 24,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(Icons.location_on_outlined,
                    color: Colors.white, size: 20),
              ),
              const SizedBox(width: 12),
              Text(
                'EcoPick Rwanda',
                style: GoogleFonts.spaceGrotesk(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Text(
            'Register your compound',
            style: GoogleFonts.spaceGrotesk(
              color: Colors.white,
              fontSize: 24,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.4,
              height: 1.2,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Link your household to your assigned\nwaste collection zone.',
            style: GoogleFonts.spaceGrotesk(
              color: Colors.white.withValues(alpha: 0.75),
              fontSize: 13,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}

class _StepLabel extends StatelessWidget {
  final String text;
  const _StepLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: GoogleFonts.spaceGrotesk(
        fontSize: 15,
        fontWeight: FontWeight.w700,
        color: _textDark,
        letterSpacing: -0.2,
      ),
    );
  }
}

class _FieldLabel extends StatelessWidget {
  final String text;
  const _FieldLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: GoogleFonts.spaceGrotesk(
        fontSize: 13,
        fontWeight: FontWeight.w600,
        color: _textMid,
      ),
    );
  }
}

class _Dropdown extends StatelessWidget {
  final String hint;
  final String? value;
  final List<String> items;
  final ValueChanged<String?>? onChanged;

  const _Dropdown({
    required this.hint,
    required this.value,
    required this.items,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: onChanged == null ? AppColors.container : _card,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: value != null ? _green : _border,
          width: 1.5,
        ),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 14),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: value,
          hint: Text(
            hint,
            style: GoogleFonts.spaceGrotesk(
              color: _textLight,
              fontSize: 14,
            ),
          ),
          isExpanded: true,
          icon: Icon(
            Icons.keyboard_arrow_down_rounded,
            color: value != null ? _green : _textLight,
          ),
          style: GoogleFonts.spaceGrotesk(
            fontSize: 15,
            fontWeight: FontWeight.w500,
            color: _textDark,
          ),
          items: items
              .map((e) => DropdownMenuItem(value: e, child: Text(e)))
              .toList(),
          onChanged: onChanged,
        ),
      ),
    );
  }
}

class _TextField extends StatelessWidget {
  final TextEditingController controller;
  final String hint;
  final TextInputType keyboardType;
  final List<TextInputFormatter>? inputFormatters;

  const _TextField({
    required this.controller,
    required this.hint,
    this.keyboardType = TextInputType.text,
    this.inputFormatters,
  });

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
        keyboardType: keyboardType,
        inputFormatters: inputFormatters,
        style: GoogleFonts.spaceGrotesk(
          fontSize: 15,
          fontWeight: FontWeight.w500,
          color: _textDark,
        ),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: GoogleFonts.spaceGrotesk(
            color: _textLight,
            fontSize: 14,
          ),
          border: InputBorder.none,
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        ),
      ),
    );
  }
}

class _ConcessionaireCard extends StatelessWidget {
  final String district;
  final String concessionaire;

  const _ConcessionaireCard({
    required this.district,
    required this.concessionaire,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: _container,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: _green.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(Icons.local_shipping_outlined,
                color: _green, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  concessionaire,
                  style: GoogleFonts.spaceGrotesk(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: _textDark,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Licensed operator — $district district',
                  style: GoogleFonts.spaceGrotesk(
                    fontSize: 12,
                    color: _textLight,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding:
                const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: _green,
              borderRadius: BorderRadius.circular(4),
            ),
            child: Text(
              'Assigned',
              style: GoogleFonts.spaceGrotesk(
                fontSize: 10,
                fontWeight: FontWeight.w700,
                color: Colors.white,
                letterSpacing: 0.3,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _BinTypeSelector extends StatelessWidget {
  final String? selected;
  final ValueChanged<String> onChanged;

  const _BinTypeSelector({
    required this.selected,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: _binTypes.map((type) {
        final isSelected = selected == type;
        return GestureDetector(
          onTap: () => onChanged(type),
          child: Container(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: isSelected ? _container : _card,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: isSelected ? _green : _border,
                width: isSelected ? 2 : 1.5,
              ),
            ),
            child: Row(
              children: [
                Icon(
                  type == 'Standard Household'
                      ? Icons.home_outlined
                      : Icons.apartment_outlined,
                  color: isSelected ? _green : _textLight,
                  size: 20,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    type,
                    style: GoogleFonts.spaceGrotesk(
                      fontSize: 14,
                      fontWeight:
                          isSelected ? FontWeight.w700 : FontWeight.w500,
                      color: isSelected ? _green : _textDark,
                    ),
                  ),
                ),
                if (isSelected)
                  Icon(Icons.check_circle, color: _green, size: 20),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }
}

class _Divider extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(height: 1, color: _border);
  }
}

class _SaveButton extends StatelessWidget {
  final bool saving;
  final VoidCallback onTap;

  const _SaveButton({required this.saving, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: ElevatedButton(
        onPressed: saving ? null : onTap,
        style: ElevatedButton.styleFrom(
          backgroundColor: _green,
          disabledBackgroundColor: _green.withValues(alpha: 0.6),
          foregroundColor: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: saving
            ? const SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(
                  color: Colors.white,
                  strokeWidth: 2.5,
                ),
              )
            : Text(
                'Confirm & Continue',
                style: GoogleFonts.spaceGrotesk(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                ),
              ),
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
        color: AppColors.redLight,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.red.withValues(alpha: 0.4)),
      ),
      child: Row(
        children: [
          Icon(Icons.error_outline, color: AppColors.red, size: 16),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              message,
              style: GoogleFonts.spaceGrotesk(
                fontSize: 13,
                color: AppColors.red,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
