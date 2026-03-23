/// Conditional export for database initialization
///
/// On Web: Uses database_init_web.dart (No-op)
/// On Mobile/Desktop (IO): Uses database_init_native.dart (Inits FFI if Desktop)
/// Default: Uses database_init_stub.dart
library;

export 'database_init_stub.dart'
    if (dart.library.html) 'database_init_web.dart'
    if (dart.library.io) 'database_init_native.dart';
