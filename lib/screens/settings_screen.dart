import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../utils/theme_provider.dart';
import '../utils/app_theme.dart';
import '../utils/auth_service.dart';
import '../utils/role_service.dart';
import '../utils/notification_preferences_helper.dart';
import 'login_screen.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _notificationsEnabled = true; // Default value
  int _minutesBefore = 15; // Default value

  @override
  void initState() {
    super.initState();
    _loadNotificationPreferences();
  }

  Future<void> _loadNotificationPreferences() async {
    final enabled = await NotificationPreferencesHelper.isNotificationEnabled();
    final minutes = await NotificationPreferencesHelper.getMinutesBefore();
    setState(() {
      _notificationsEnabled = enabled;
      _minutesBefore = minutes;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(80),
        child: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.white),
            onPressed: () => Navigator.pop(context),
          ),
          title: const Text(
            '⚙️ CÀI ĐẶT',
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w700,
              fontSize: 20,
              letterSpacing: 1.5,
            ),
          ),
          flexibleSpace: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  AppTheme.primaryColor,
                  AppTheme.accentColor.withOpacity(0.8),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
          ),
        ),
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 100),

            // ACCOUNT SECTION
            _buildAccountSection(),

            const SizedBox(height: 24),

            // THEME SETTINGS
            _buildSectionHeader('🎨 GIAO DIỆN'),

            // Dark Mode Toggle
            Consumer<ThemeProvider>(
              builder: (context, themeProvider, _) {
                return _buildSettingCard(
                  title: 'Chế độ tối',
                  subtitle: 'Bảo vệ mắt vào buổi tối',
                  icon: Icons.dark_mode,
                  iconColor: Colors.indigo,
                  trailing: Switch(
                    value: themeProvider.isDarkMode,
                    onChanged: (value) async {
                      await themeProvider.toggleDarkMode(value);
                      _showNotification(
                        value
                            ? '🌙 Chế độ tối đã bật'
                            : '☀️ Chế độ sáng đã bật',
                      );
                    },
                  ),
                );
              },
            ),

            // Font Size
            Consumer<ThemeProvider>(
              builder: (context, themeProvider, _) {
                return _buildSettingCard(
                  title: 'Kích thước chữ',
                  subtitle: 'Hiện tại: ${themeProvider.fontSize.toInt()}px',
                  icon: Icons.text_fields,
                  iconColor: Colors.orange,
                  trailing: SizedBox(
                    width: 150,
                    child: Slider(
                      value: themeProvider.fontSize,
                      min: 12.0,
                      max: 24.0,
                      divisions: 12,
                      label: themeProvider.fontSize.toInt().toString(),
                      onChanged: (value) async {
                        await themeProvider.setFontSize(value);
                        _showNotification('Kích thước chữ: ${value.toInt()}');
                      },
                    ),
                  ),
                );
              },
            ),

            const SizedBox(height: 24),

            // NOTIFICATION SETTINGS
            _buildSectionHeader('THÔNG BÁO'),

            // Notifications Toggle
            _buildSettingCard(
              title: 'Kích hoạt thông báo',
              subtitle: 'Nhận nhắc nhở về lớp học sắp tới',
              icon: Icons.notifications,
              iconColor: Colors.red,
              trailing: Switch(
                value: _notificationsEnabled,
                onChanged: (value) async {
                  await NotificationPreferencesHelper.setNotificationEnabled(
                    value,
                  );
                  setState(() {
                    _notificationsEnabled = value;
                  });
                  _showNotification(
                    value ? 'Thông báo đã bật' : 'Thông báo đã tắt',
                  );
                },
              ),
            ),

            // Notification Time
            if (_notificationsEnabled)
              _buildSettingCard(
                title: 'Nhận thông báo trước',
                subtitle: 'Hiện tại: $_minutesBefore phút',
                icon: Icons.schedule,
                iconColor: Colors.green,
                trailing: SizedBox(
                  width: 150,
                  child: Slider(
                    value: _minutesBefore.toDouble(),
                    min: 5.0,
                    max: 60.0,
                    divisions: 11,
                    label: '$_minutesBefore phút',
                    onChanged: (value) async {
                      final newMinutes = value.toInt();
                      await NotificationPreferencesHelper.setMinutesBefore(
                        newMinutes,
                      );
                      setState(() {
                        _minutesBefore = newMinutes;
                      });
                      _showNotification('Nhắc nhở trước: $newMinutes phút');
                    },
                  ),
                ),
              ),

            const SizedBox(height: 24),

            // ABOUT SECTION
            _buildSectionHeader('ℹ️ VỀ ỨNG DỤNG'),

            _buildSettingCard(
              title: 'Phiên bản',
              subtitle: '1.0.0',
              icon: Icons.info,
              iconColor: Colors.purple,
              trailing: const SizedBox.shrink(),
            ),

            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildAccountSection() {
    final auth = AuthService();
    final isDark = Theme.of(context).brightness == Brightness.dark;

    if (!auth.isLoggedIn) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionHeader('👤 TÀI KHOẢN'),
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF2D2D2D) : Colors.white,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              children: [
                const Text('Chưa đăng nhập', style: TextStyle(fontSize: 15)),
                const SizedBox(height: 12),
                ElevatedButton.icon(
                  onPressed: () {
                    Navigator.of(context).pushAndRemoveUntil(
                      MaterialPageRoute(builder: (_) => const LoginScreen()),
                      (route) => false,
                    );
                  },
                  icon: const Icon(Icons.login),
                  label: const Text('Đăng nhập ngay'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primaryColor,
                    foregroundColor: Colors.white,
                  ),
                ),
              ],
            ),
          ),
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeader('👤 TÀI KHOẢN'),
        Container(
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF2D2D2D) : Colors.white,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              CircleAvatar(
                radius: 28,
                backgroundColor: AppTheme.primaryColor.withOpacity(0.2),
                backgroundImage: auth.photoURL != null
                    ? NetworkImage(auth.photoURL!)
                    : null,
                child: auth.photoURL == null
                    ? Icon(Icons.person, color: AppTheme.primaryColor, size: 28)
                    : null,
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      auth.displayName,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: RoleService().isAdmin
                                ? Colors.red.withOpacity(0.1)
                                : Colors.blue.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: RoleService().isAdmin
                                  ? Colors.red.withOpacity(0.3)
                                  : Colors.blue.withOpacity(0.3),
                            ),
                          ),
                          child: Text(
                            RoleService().roleName,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: RoleService().isAdmin
                                  ? Colors.red
                                  : Colors.blue,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      auth.email ?? '',
                      style: TextStyle(fontSize: 13, color: Colors.grey[500]),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        // Sign Out Button
        Container(
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          child: SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () async {
                final confirm = await showDialog<bool>(
                  context: context,
                  builder: (ctx) => AlertDialog(
                    title: const Text('Xác nhận đăng xuất'),
                    content: const Text('Bạn có chắc muốn đăng xuất không?'),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(ctx, false),
                        child: const Text('Hủy'),
                      ),
                      ElevatedButton(
                        onPressed: () => Navigator.pop(ctx, true),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.red,
                          foregroundColor: Colors.white,
                        ),
                        child: const Text('Đăng xuất'),
                      ),
                    ],
                  ),
                );
                if (confirm == true && mounted) {
                  await auth.signOut();
                  if (mounted) {
                    Navigator.of(context).pushAndRemoveUntil(
                      MaterialPageRoute(builder: (_) => const LoginScreen()),
                      (route) => false,
                    );
                  }
                }
              },
              icon: const Icon(Icons.logout, color: Colors.red),
              label: const Text(
                'Đăng xuất',
                style: TextStyle(color: Colors.red),
              ),
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: Colors.red),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w700,
          color: AppTheme.primaryColor,
          letterSpacing: 1.2,
        ),
      ),
    );
  }

  Widget _buildSettingCard({
    required String title,
    required String subtitle,
    required IconData icon,
    required Color iconColor,
    required Widget trailing,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF2D2D2D) : Colors.white,
        border: Border(
          bottom: BorderSide(
            color: isDark ? Colors.grey.shade700 : Colors.grey.shade200,
          ),
        ),
      ),
      child: Row(
        children: [
          Icon(icon, color: iconColor, size: 24),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: isDark ? Colors.white : Colors.black,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: 13,
                    color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
                  ),
                ),
              ],
            ),
          ),
          trailing,
        ],
      ),
    );
  }

  void _showNotification(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        duration: const Duration(seconds: 2),
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.fromLTRB(16, 0, 16, 80),
      ),
    );
  }
}
