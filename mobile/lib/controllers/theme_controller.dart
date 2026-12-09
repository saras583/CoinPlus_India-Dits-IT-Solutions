import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ThemeController extends ChangeNotifier {
  static const _key = 'use_dark_theme';
  bool _isDark = true;
  bool get isDark => _isDark;

  Future<void> load() async {
    final preferences = await SharedPreferences.getInstance();
    _isDark = preferences.getBool(_key) ?? true;
    notifyListeners();
  }

  Future<void> toggle() async {
    _isDark = !_isDark;
    notifyListeners();
    final preferences = await SharedPreferences.getInstance();
    await preferences.setBool(_key, _isDark);
  }
}
