import 'package:flutter/material.dart';

class AppColors {
  static bool dark = false;

  static Color _pick(int light, int night) => Color(dark ? night : light);

  static Color get green => _pick(0xFF15803D, 0xFF16A34A);
  static Color get greenDark => _pick(0xFF166534, 0xFF166534);
  static Color get greenLight => _pick(0xFFDCFCE7, 0xFF14352A);
  static Color get surface => _pick(0xFFF8F9FF, 0xFF0E1511);
  static Color get card => _pick(0xFFFFFFFF, 0xFF182019);
  static Color get container => _pick(0xFFEFF4FF, 0xFF212B24);
  static Color get amber => _pick(0xFFD97706, 0xFFF59E0B);
  static Color get amberLight => _pick(0xFFFEF3C7, 0xFF3A2F10);
  static Color get border => _pick(0xFFE5E7EB, 0xFF2D3A31);
  static Color get textDark => _pick(0xFF111827, 0xFFF3F4F6);
  static Color get textMid => _pick(0xFF374151, 0xFFD1D5DB);
  static Color get textLight => _pick(0xFF6B7280, 0xFF9CA3AF);
  static Color get red => _pick(0xFFDC2626, 0xFFF87171);
  static Color get redLight => _pick(0xFFFEE2E2, 0xFF3D1C1C);
  static Color get blue => _pick(0xFF2563EB, 0xFF60A5FA);
}
