import 'package:firebase_auth/firebase_auth.dart';

/// Role-based access control service.
///
/// Admin: full CRUD (add, edit, delete schedules, grades, exams)
/// User: view-only + Pomodoro timer
class RoleService {
  static final RoleService _instance = RoleService._internal();
  factory RoleService() => _instance;
  RoleService._internal();

  // Admin email list — add your admin emails here
  static const List<String> _adminEmails = [
    'admin@admin.com',
    // Add more admin emails as needed
  ];

  /// Check if current user is admin
  bool get isAdmin {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return false;
    final email = user.email?.toLowerCase() ?? '';
    return _adminEmails.contains(email);
  }

  /// Check if current user is a regular user (logged in but not admin)
  bool get isUser {
    final user = FirebaseAuth.instance.currentUser;
    return user != null && !isAdmin;
  }

  /// Check if no user is logged in (guest)
  bool get isGuest {
    return FirebaseAuth.instance.currentUser == null;
  }

  /// Get role display name
  String get roleName {
    if (isAdmin) return 'Quản trị viên';
    if (isUser) return 'Người dùng';
    return 'Khách';
  }

  /// Check if user can add/edit/delete data
  bool get canEdit => isAdmin;

  /// Check if user can use Pomodoro
  bool get canUsePomodoro => true; // Everyone can use Pomodoro

  /// Add an admin email at runtime
  static void addAdminEmail(String email) {
    if (!_adminEmails.contains(email.toLowerCase())) {
      _adminEmails.add(email.toLowerCase());
    }
  }
}
