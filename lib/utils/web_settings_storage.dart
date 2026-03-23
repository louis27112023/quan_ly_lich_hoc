/// Platform-aware settings storage
/// Uses conditional import to load web or stub implementation
///
/// On web: Uses localStorage for persistent settings
/// On mobile/desktop: Returns defaults (SharedPreferences handles actual storage)
library;

export 'web_settings_storage_stub.dart'
    if (dart.library.html) 'web_settings_storage_web.dart';
