/// Stub implementation for non-web platforms
/// Settings are handled by SharedPreferences on mobile/desktop
library;

class WebSettingsStorageImpl {
  static Future<void> saveFontSize(double size) async {}
  static double loadFontSize() => 16.0;
  static Future<void> saveDarkMode(bool isDark) async {}
  static bool loadDarkMode() => false;
  static Future<void> clearAll() async {}
}
