import 'dart:html' as html;

/// Web implementation using localStorage for persistent settings
class WebSettingsStorageImpl {
  static const String _fontSizeKey = 'app_font_size';
  static const String _darkModeKey = 'app_is_dark_mode';

  static Future<void> saveFontSize(double size) async {
    html.window.localStorage[_fontSizeKey] = size.toString();
    print('✅ WebSettings: Saved fontSize=$size');
  }

  static double loadFontSize() {
    final value = html.window.localStorage[_fontSizeKey];
    if (value != null) {
      return double.tryParse(value) ?? 16.0;
    }
    return 16.0;
  }

  static Future<void> saveDarkMode(bool isDark) async {
    html.window.localStorage[_darkModeKey] = isDark.toString();
    print('✅ WebSettings: Saved isDarkMode=$isDark');
  }

  static bool loadDarkMode() {
    final value = html.window.localStorage[_darkModeKey];
    if (value != null) {
      return value == 'true';
    }
    return false;
  }

  static Future<void> clearAll() async {
    html.window.localStorage.remove(_fontSizeKey);
    html.window.localStorage.remove(_darkModeKey);
  }
}
