import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'web_settings_storage.dart';

class ThemeProvider extends ChangeNotifier {
  double _fontSize = 16.0;
  bool _isDarkMode = false;
  late SharedPreferences _prefs;

  double get fontSize => _fontSize;
  bool get isDarkMode => _isDarkMode;

  // Initialize preferences once at startup
  Future<void> initialize() async {
    if (kIsWeb) {
      // On web, use localStorage directly
      _fontSize = WebSettingsStorageImpl.loadFontSize();
      _isDarkMode = WebSettingsStorageImpl.loadDarkMode();
      print(
        '✅ ThemeProvider (WEB): Loaded fontSize=$_fontSize, isDarkMode=$_isDarkMode',
      );
    } else {
      // On mobile/desktop, use SharedPreferences
      try {
        _prefs = await SharedPreferences.getInstance();
        _fontSize = _prefs.getDouble('font_size') ?? 16.0;
        _isDarkMode = _prefs.getBool('is_dark_mode') ?? false;
        print(
          '✅ ThemeProvider (MOBILE): Loaded fontSize=$_fontSize, isDarkMode=$_isDarkMode',
        );
      } catch (e) {
        print('❌ ERROR initializing SharedPreferences: $e');
      }
    }
    notifyListeners();
  }

  // Update font size
  Future<void> setFontSize(double size) async {
    _fontSize = size;
    notifyListeners();

    if (kIsWeb) {
      await WebSettingsStorageImpl.saveFontSize(size);
    } else {
      try {
        await _prefs.setDouble('font_size', size);
        print('✅ Saved fontSize=$size (MOBILE)');
      } catch (e) {
        print('❌ ERROR saving font size: $e');
      }
    }
  }

  // Toggle dark mode
  Future<void> toggleDarkMode(bool value) async {
    _isDarkMode = value;
    notifyListeners();

    if (kIsWeb) {
      await WebSettingsStorageImpl.saveDarkMode(value);
    } else {
      try {
        await _prefs.setBool('is_dark_mode', value);
        print('✅ Saved isDarkMode=$value (MOBILE)');
      } catch (e) {
        print('❌ ERROR saving dark mode: $e');
      }
    }
  }

  // Get theme data
  ThemeData getThemeData() {
    return ThemeData(
      brightness: _isDarkMode ? Brightness.dark : Brightness.light,
      primarySwatch: Colors.blue,
      scaffoldBackgroundColor: _isDarkMode
          ? const Color(0xFF1E1E1E)
          : Colors.white,
      appBarTheme: AppBarTheme(
        backgroundColor: _isDarkMode ? Colors.black : Colors.blue,
        elevation: 2,
      ),
      cardTheme: CardThemeData(
        color: _isDarkMode ? const Color(0xFF2D2D2D) : Colors.white,
        elevation: 2,
      ),
      textTheme: TextTheme(
        bodyLarge: TextStyle(
          fontSize: _fontSize,
          color: _isDarkMode ? Colors.white : Colors.black,
        ),
        bodyMedium: TextStyle(
          fontSize: _fontSize - 2,
          color: _isDarkMode ? Colors.white70 : Colors.black87,
        ),
        titleLarge: TextStyle(
          fontSize: _fontSize + 4,
          fontWeight: FontWeight.bold,
          color: _isDarkMode ? Colors.white : Colors.black,
        ),
      ),
      useMaterial3: true,
    );
  }
}
