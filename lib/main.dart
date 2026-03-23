import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'utils/notification_service.dart';
import 'utils/auth_service.dart';
import 'database/db_helper.dart';
import 'screens/main_navigation.dart';
import 'screens/login_screen.dart';
import 'utils/theme_provider.dart';
import 'database/database_init.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  initializeDatabaseFactory(); // Initialize FFI for Windows/Desktop

  // Khởi tạo Firebase
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  await initializeDateFormatting(
    'vi',
    null,
  ); // Khởi tạo dữ liệu locale cho tiếng Việt

  // Khởi tạo Theme Provider - PHẢI await để load preferences
  final themeProvider = ThemeProvider();
  await themeProvider.initialize();

  // Khởi tạo Notification Service
  final notificationService = NotificationService();
  await notificationService.initialize();

  // Register current user in local DB (if logged in)
  final auth = AuthService();
  if (auth.isLoggedIn) {
    final db = DatabaseHelper();
    await db.insertUser({
      'uid': auth.uid,
      'email': auth.email ?? '',
      'displayName': auth.displayName,
    });
  }

  runApp(
    ChangeNotifierProvider.value(value: themeProvider, child: const MyApp()),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<ThemeProvider>(
      builder: (context, themeProvider, child) {
        // Build dynamic light theme with current fontSize
        final lightTheme = ThemeData(
          brightness: Brightness.light,
          primarySwatch: Colors.blue,
          useMaterial3: true,
          scaffoldBackgroundColor: Colors.white,
          appBarTheme: AppBarTheme(backgroundColor: Colors.blue, elevation: 2),
          textTheme: TextTheme(
            bodyLarge: TextStyle(
              fontSize: themeProvider.fontSize,
              color: Colors.black,
            ),
            bodyMedium: TextStyle(
              fontSize: themeProvider.fontSize - 2,
              color: Colors.black87,
            ),
            titleLarge: TextStyle(
              fontSize: themeProvider.fontSize + 4,
              fontWeight: FontWeight.bold,
              color: Colors.black,
            ),
          ),
        );

        // Build dynamic dark theme with current fontSize
        final darkTheme = ThemeData(
          brightness: Brightness.dark,
          primarySwatch: Colors.blue,
          useMaterial3: true,
          scaffoldBackgroundColor: const Color(0xFF1E1E1E),
          appBarTheme: AppBarTheme(backgroundColor: Colors.black, elevation: 2),
          textTheme: TextTheme(
            bodyLarge: TextStyle(
              fontSize: themeProvider.fontSize,
              color: Colors.white,
            ),
            bodyMedium: TextStyle(
              fontSize: themeProvider.fontSize - 2,
              color: Colors.white70,
            ),
            titleLarge: TextStyle(
              fontSize: themeProvider.fontSize + 4,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
        );

        final authService = AuthService();

        return MaterialApp(
          title: 'Quản Lý Lịch Học',
          debugShowCheckedModeBanner: false,
          theme: lightTheme,
          darkTheme: darkTheme,
          themeMode: themeProvider.isDarkMode
              ? ThemeMode.dark
              : ThemeMode.light,
          home: authService.isLoggedIn
              ? const MainNavigation()
              : const LoginScreen(),
        );
      },
    );
  }
}
