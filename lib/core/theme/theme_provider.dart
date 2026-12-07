import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'app_colors.dart';

const _themeKey = 'dark_mode';

Future<void> loadSavedTheme() async {
  final prefs = await SharedPreferences.getInstance();
  AppColors.dark = prefs.getBool(_themeKey) ?? false;
}

class ThemeNotifier extends Notifier<bool> {
  @override
  bool build() => AppColors.dark;

  Future<void> setDark(bool value) async {
    AppColors.dark = value;
    state = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_themeKey, value);
  }
}

final themeProvider = NotifierProvider<ThemeNotifier, bool>(ThemeNotifier.new);
