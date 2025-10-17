import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ThemeProvider extends ChangeNotifier {
  bool _isDarkMode = true; // Default to dark mode
  static const String _themeKey = 'theme_mode';

  bool get isDarkMode => _isDarkMode;

  ThemeProvider() {
    _loadTheme();
  }

  void toggleTheme() {
    _isDarkMode = !_isDarkMode;
    _saveTheme();
    notifyListeners();
  }

  void setTheme(bool isDark) {
    _isDarkMode = isDark;
    _saveTheme();
    notifyListeners();
  }

  Future<void> _loadTheme() async {
    final prefs = await SharedPreferences.getInstance();
    _isDarkMode = prefs.getBool(_themeKey) ?? true;
    notifyListeners();
  }

  Future<void> _saveTheme() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_themeKey, _isDarkMode);
  }

  ThemeData get themeData {
    return ThemeData(
      brightness: _isDarkMode ? Brightness.dark : Brightness.light,
      primarySwatch: Colors.blue,
      scaffoldBackgroundColor:
          _isDarkMode ? const Color(0xFF1A1A1A) : const Color(0xFFF8FAFC),
      appBarTheme: AppBarTheme(
        backgroundColor:
            _isDarkMode ? const Color(0xFF1A1A1A) : const Color(0xFFFFFFFF),
        foregroundColor: _isDarkMode ? Colors.white : const Color(0xFF1E293B),
        elevation: 0,
      ),
      cardTheme: CardThemeData(
        color: _isDarkMode ? const Color(0xFF374151) : const Color(0xFFFFFFFF),
        elevation: 2,
      ),
      textTheme: TextTheme(
        bodyLarge: TextStyle(
          color: _isDarkMode ? Colors.white : const Color(0xFF1E293B),
        ),
        bodyMedium: TextStyle(
          color:
              _isDarkMode ? const Color(0xFF9CA3AF) : const Color(0xFF64748B),
        ),
      ),
    );
  }
}
