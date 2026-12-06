import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../scheduler/domain/models/user_model.dart';

const _green = Color(0xFF15803D);
const _greenDark = Color(0xFF166534);
const _surface = Color(0xFFF8F9FF);
const _card = Color(0xFFFFFFFF);
const _border = Color(0xFFE5E7EB);
const _textDark = Color(0xFF111827);
const _textMid = Color(0xFF374151);
const _textLight = Color(0xFF6B7280);
const _amber = Color(0xFFD97706);
const _amberLight = Color(0xFFFEF3C7);

const _concessionaireInfo = {
  'Agruni Ltd': {
    'district': 'Gasabo',
    'phone': '+250 788 000 001',
    'email': 'info@agruni.rw',
    'coverage': 'All 15 sectors of Gasabo district',
    'schedule': 'Tuesday & Friday · 7:00 AM – 11:00 AM',
  },
  'COPED Rwanda': {
    'district': 'Kicukiro',
    'phone': '+250 788 000 002',
    'email': 'contact@coped.rw',
    'coverage': 'All 10 sectors of Kicukiro district',
    'schedule': 'Monday & Thursday · 7:00 AM – 11:00 AM',
  },
  'Baheza': {
    'district': 'Nyarugenge',
    'phone': '+250 788 000 003',
    'email': 'info@baheza.rw',
    'coverage': 'All 10 sectors of Nyarugenge district',
    'schedule': 'Wednesday & Saturday · 7:00 AM – 11:00 AM',
  },
};

class ConcessionaireScreen extends StatefulWidget {
  const ConcessionaireScreen({super.key});

  @override
  State<ConcessionaireScreen> createState() => _ConcessionaireScreenState();
}

class _ConcessionaireScreenState extends State<ConcessionaireScreen> {
  AppUser? _user;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadUser();
  }

  Future<void> _loadUser() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;
    final doc = await FirebaseFirestore.instance.collection('users').doc(uid).get();
    if (doc.exists && mounted) {
      setState(() {
        _user = AppUser.fromMap(doc.data()!, doc.id);
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _surface,
      body: Column(
        children: [
          _Header(onBack: () => Navigator.pop(context)),
          if (_loading)
            const Expanded(child: Center(child: CircularProgressIndicator(color: _green)))
          else
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (_user?.concessionaire != null) ...[
                      _YourOperatorCard(user: _user!),
                      const SizedBox(height: 20),
                    ],
                    Text(
                      'All licensed operators',
                      style: GoogleFonts.spaceGrotesk(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: _textDark,
                        letterSpacing: -0.2,
                      ),
                    ),
                    const SizedBox(height: 12),
                    ..._concessionaireInfo.entries.map(
                      (e) => Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: _ConcessionaireTile(
                          name: e.key,
                          info: e.value,
                          isYours: e.key == _user?.concessionaire,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    _RemaNote(),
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
  final VoidCallback onBack;
  const _Header({required this.onBack});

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
                'Concessionaire Info',
                style: GoogleFonts.spaceGrotesk(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.3,
                ),
              ),
              Text(
                'Licensed waste collection operators',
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

class _YourOperatorCard extends StatelessWidget {
  final AppUser user;
  const _YourOperatorCard({required this.user});

  @override
  Widget build(BuildContext context) {
    final info = _concessionaireInfo[user.concessionaire] ?? {};
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [_greenDark, _green],
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.verified_outlined, color: Colors.white, size: 16),
              const SizedBox(width: 6),
              Text(
                'Your assigned operator',
                style: GoogleFonts.spaceGrotesk(
                  color: Colors.white.withValues(alpha: 0.85),
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            user.concessionaire ?? '',
            style: GoogleFonts.spaceGrotesk(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.4,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            info['coverage'] ?? '',
            style: GoogleFonts.spaceGrotesk(
              color: Colors.white.withValues(alpha: 0.8),
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 14),
          Container(height: 1, color: Colors.white.withValues(alpha: 0.2)),
          const SizedBox(height: 12),
          Row(
            children: [
              const Icon(Icons.calendar_today_outlined, color: Colors.white, size: 14),
              const SizedBox(width: 6),
              Text(
                info['schedule'] ?? '',
                style: GoogleFonts.spaceGrotesk(
                  color: Colors.white.withValues(alpha: 0.85),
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

class _ConcessionaireTile extends StatelessWidget {
  final String name;
  final Map<String, String> info;
  final bool isYours;

  const _ConcessionaireTile({
    required this.name,
    required this.info,
    required this.isYours,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _card,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: isYours ? _green : _border, width: isYours ? 2 : 1),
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
                  color: const Color(0xFFDCFCE7),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.local_shipping_outlined, color: _green, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      style: GoogleFonts.spaceGrotesk(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: _textDark,
                      ),
                    ),
                    Text(
                      info['district'] ?? '',
                      style: GoogleFonts.spaceGrotesk(fontSize: 12, color: _textLight),
                    ),
                  ],
                ),
              ),
              if (isYours)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: _green,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    'Yours',
                    style: GoogleFonts.spaceGrotesk(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          Container(height: 1, color: _border),
          const SizedBox(height: 12),
          _InfoRow(icon: Icons.location_on_outlined, text: info['coverage'] ?? ''),
          const SizedBox(height: 6),
          _InfoRow(icon: Icons.calendar_today_outlined, text: info['schedule'] ?? ''),
          const SizedBox(height: 6),
          _InfoRow(icon: Icons.phone_outlined, text: info['phone'] ?? ''),
          const SizedBox(height: 6),
          _InfoRow(icon: Icons.email_outlined, text: info['email'] ?? ''),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String text;
  const _InfoRow({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 14, color: _textLight),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: GoogleFonts.spaceGrotesk(fontSize: 13, color: _textMid),
          ),
        ),
      ],
    );
  }
}

class _RemaNote extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: _amberLight,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFFDE68A)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.info_outline, color: _amber, size: 16),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              'All operators are licensed by REMA and the City of Kigali under the Integrated Solid Waste Management policy.',
              style: GoogleFonts.spaceGrotesk(
                fontSize: 12,
                color: const Color(0xFF92400E),
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
