import 'package:flutter/material.dart';
import '../utils/app_theme.dart';
import 'home_screen.dart';
import 'timetable_screen.dart';
import 'pomodoro_screen.dart';
import 'grade_screen.dart';
import 'exam_countdown_screen.dart';
import 'settings_screen.dart';
import 'user_management_screen.dart';
import '../utils/role_service.dart';

class MainNavigation extends StatefulWidget {
  const MainNavigation({super.key});

  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation>
    with TickerProviderStateMixin {
  int _currentIndex = 0;
  int _previousIndex = 0;
  late AnimationController _fadeController;
  late AnimationController _slideController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  final List<Widget> _screens = const [
    HomeScreen(),
    TimetableScreen(),
    PomodoroScreen(),
    GradeScreen(),
    _MoreScreen(),
  ];

  @override
  void initState() {
    super.initState();
    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 250),
      vsync: this,
    );
    _slideController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _fadeAnimation = CurvedAnimation(
      parent: _fadeController,
      curve: Curves.easeInOut,
    );
    _slideAnimation = Tween<Offset>(
      begin: const Offset(0.03, 0),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _slideController,
      curve: Curves.easeOutCubic,
    ));
    _fadeController.value = 1.0;
    _slideController.value = 1.0;
  }

  @override
  void dispose() {
    _fadeController.dispose();
    _slideController.dispose();
    super.dispose();
  }

  void _onTabTapped(int index) {
    if (index == _currentIndex) return;
    setState(() {
      _previousIndex = _currentIndex;
      _currentIndex = index;
    });

    // Determine slide direction based on tab position
    final goingRight = index > _previousIndex;
    _slideAnimation = Tween<Offset>(
      begin: Offset(goingRight ? 0.04 : -0.04, 0),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _slideController,
      curve: Curves.easeOutCubic,
    ));

    _fadeController.value = 0.0;
    _slideController.value = 0.0;
    _fadeController.forward();
    _slideController.forward();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: FadeTransition(
        opacity: _fadeAnimation,
        child: SlideTransition(
          position: _slideAnimation,
          child: IndexedStack(index: _currentIndex, children: _screens),
        ),
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: isDark ? AppTheme.darkCard : Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.08),
              blurRadius: 8,
              offset: const Offset(0, -1),
            ),
          ],
        ),
        child: BottomNavigationBar(
          currentIndex: _currentIndex,
          onTap: _onTabTapped,
          type: BottomNavigationBarType.fixed,
          backgroundColor: isDark ? AppTheme.darkCard : Colors.white,
          selectedItemColor: isDark ? AppTheme.primaryLight : AppTheme.primaryColor,
          unselectedItemColor: isDark
              ? AppTheme.darkTextSecondary
              : AppTheme.lightTextSecondary,
          selectedFontSize: 11,
          unselectedFontSize: 10,
          iconSize: 24,
          elevation: 0,
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.home_outlined),
              activeIcon: Icon(Icons.home_rounded),
              label: 'Trang chủ',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.calendar_view_week_outlined),
              activeIcon: Icon(Icons.calendar_view_week),
              label: 'Thời khóa biểu',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.timer_outlined),
              activeIcon: Icon(Icons.timer),
              label: 'Pomodoro',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.school_outlined),
              activeIcon: Icon(Icons.school),
              label: 'Điểm',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.menu_rounded),
              activeIcon: Icon(Icons.menu_rounded),
              label: 'Tiện ích',
            ),
          ],
        ),
      ),
    );
  }
}

/// Clean "More" screen with staggered card animations
class _MoreScreen extends StatefulWidget {
  const _MoreScreen();

  @override
  State<_MoreScreen> createState() => _MoreScreenState();
}

class _MoreScreenState extends State<_MoreScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _staggerController;

  @override
  void initState() {
    super.initState();
    _staggerController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );
    _staggerController.forward();
  }

  @override
  void dispose() {
    _staggerController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final items = _buildItems(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Tiện ích'),
        backgroundColor: AppTheme.primaryDark,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: items.length,
        itemBuilder: (context, index) {
          final delay = index * 0.15; // 150ms between each card
          return AnimatedBuilder(
            animation: _staggerController,
            builder: (context, child) {
              final t = ((_staggerController.value - delay) / 0.4).clamp(0.0, 1.0);
              final progress = Curves.easeOutCubic.transform(t);
              return Opacity(
                opacity: progress,
                child: Transform.translate(
                  offset: Offset(0, 20 * (1 - progress)),
                  child: child,
                ),
              );
            },
            child: items[index],
          );
        },
      ),
    );
  }

  List<Widget> _buildItems(BuildContext context) {
    return [
      _buildFeatureCard(
        context,
        icon: Icons.event_note_outlined,
        title: 'Đếm ngược thi',
        subtitle: 'Theo dõi lịch thi sắp tới',
        onTap: () => Navigator.push(
          context,
          _createRoute(const ExamCountdownScreen()),
        ),
      ),
      if (RoleService().isAdmin)
        _buildFeatureCard(
          context,
          icon: Icons.people_outline_rounded,
          title: 'Quản lý Sinh Viên',
          subtitle: 'Phân ngành và tài khoản',
          onTap: () => Navigator.push(
            context,
            _createRoute(const UserManagementScreen()),
          ),
        ),
      _buildFeatureCard(
        context,
        icon: Icons.settings_outlined,
        title: 'Cài đặt',
        subtitle: 'Giao diện, thông báo',
        onTap: () => Navigator.push(
          context,
          _createRoute(const SettingsScreen()),
        ),
      ),
      _buildFeatureCard(
        context,
        icon: Icons.info_outline_rounded,
        title: 'Về ứng dụng',
        subtitle: 'Cổng Thông Tin Sinh Viên v2.0',
        onTap: () {
          showAboutDialog(
            context: context,
            applicationName: 'Cổng Thông Tin Sinh Viên',
            applicationVersion: '2.0.0',
            applicationIcon: Icon(
              Icons.account_balance_rounded,
              size: 48,
              color: AppTheme.primaryColor,
            ),
            children: [
              const Text(
                'Ứng dụng quản lý lịch học với bảng điểm GPA, thời khóa biểu, Pomodoro Timer và đếm ngược kỳ thi.',
              ),
            ],
          );
        },
      ),
    ];
  }

  /// Smooth page transition for navigation
  static Route _createRoute(Widget page) {
    return PageRouteBuilder(
      pageBuilder: (context, animation, secondaryAnimation) => page,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        final fadeAnim = CurvedAnimation(parent: animation, curve: Curves.easeInOut);
        final slideAnim = Tween<Offset>(
          begin: const Offset(0.05, 0),
          end: Offset.zero,
        ).animate(CurvedAnimation(parent: animation, curve: Curves.easeOutCubic));

        return FadeTransition(
          opacity: fadeAnim,
          child: SlideTransition(position: slideAnim, child: child),
        );
      },
      transitionDuration: const Duration(milliseconds: 300),
    );
  }

  Widget _buildFeatureCard(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: isDark ? AppTheme.darkCard : Colors.white,
        borderRadius: BorderRadius.circular(AppTheme.radiusM),
        border: Border.all(
          color: isDark ? AppTheme.darkBorder : AppTheme.lightBorder,
          width: 1,
        ),
        boxShadow: isDark ? [] : AppTheme.cardShadow,
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(AppTheme.radiusM),
          onTap: onTap,
          splashColor: AppTheme.primaryColor.withOpacity(0.08),
          highlightColor: AppTheme.primaryColor.withOpacity(0.04),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: (isDark ? AppTheme.primaryLight : AppTheme.primaryColor)
                        .withOpacity(0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    icon,
                    color: isDark ? AppTheme.primaryLight : AppTheme.primaryColor,
                    size: 22,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: AppTheme.bodyMedium.copyWith(fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        subtitle,
                        style: AppTheme.bodySmall.copyWith(
                          color: isDark ? AppTheme.darkTextSecondary : AppTheme.lightTextSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  Icons.chevron_right,
                  color: isDark ? AppTheme.darkTextSecondary : Colors.grey[400],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
