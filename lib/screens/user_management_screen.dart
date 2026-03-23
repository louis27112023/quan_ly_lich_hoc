import 'package:flutter/material.dart';
import '../utils/storage_adapter.dart';
import '../utils/app_theme.dart';
import '../utils/role_service.dart';

/// Shared list of all available majors across the app
const List<String> kAllMajors = [
  'Công nghệ thông tin',
  'Kinh tế',
  'Ngoại ngữ',
  'Thiết kế đồ họa',
  'Luật',
  'Điện tử viễn thông',
  'Y khoa',
  'Khác'
];

class UserManagementScreen extends StatefulWidget {
  const UserManagementScreen({super.key});

  @override
  State<UserManagementScreen> createState() => _UserManagementScreenState();
}

class _UserManagementScreenState extends State<UserManagementScreen> {
  final _storage = StorageAdapter();
  List<Map<String, dynamic>> _users = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    if (!RoleService().isAdmin) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        Navigator.of(context).pop();
      });
      return;
    }
    _loadUsers();
  }

  Future<void> _loadUsers() async {
    setState(() => _isLoading = true);
    final users = await _storage.getUsers();
    setState(() {
      _users = List<Map<String, dynamic>>.from(users);
      _isLoading = false;
    });
  }

  /// Parse comma-separated major string into a List
  List<String> _parseMajors(String? majorStr) {
    if (majorStr == null || majorStr.isEmpty || majorStr == 'Chưa phân loại') {
      return [];
    }
    return majorStr.split(',').where((m) => m.trim().isNotEmpty).toList();
  }

  /// Show multi-select dialog for choosing majors
  Future<void> _showMajorSelectionDialog(String uid, String? currentMajorStr) async {
    final currentMajors = _parseMajors(currentMajorStr);
    final selected = Set<String>.from(currentMajors);

    final result = await showDialog<Set<String>>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: const Text('Chọn ngành học'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: kAllMajors.map((major) {
                return CheckboxListTile(
                  title: Text(major, style: const TextStyle(fontSize: 14)),
                  value: selected.contains(major),
                  activeColor: AppTheme.primaryColor,
                  onChanged: (checked) {
                    setDialogState(() {
                      if (checked == true) {
                        selected.add(major);
                      } else {
                        selected.remove(major);
                      }
                    });
                  },
                );
              }).toList(),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Huỷ'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, selected),
              child: const Text('Lưu'),
            ),
          ],
        ),
      ),
    );

    if (result != null) {
      final newMajorStr = result.isEmpty ? '' : result.join(',');
      await _storage.updateUserMajor(uid, newMajorStr);

      if (mounted) {
        setState(() {
          final index = _users.indexWhere((u) => u['uid'] == uid);
          if (index != -1) {
            final updated = Map<String, dynamic>.from(_users[index]);
            updated['major'] = newMajorStr;
            _users[index] = updated;
          }
        });

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(result.isEmpty
                ? 'Đã xoá tất cả ngành học'
                : 'Đã cập nhật: ${result.join(", ")}'),
            backgroundColor: AppTheme.successColor,
            duration: const Duration(seconds: 2),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Quản Lý Sinh Viên'),
        backgroundColor: AppTheme.primaryDark,
        foregroundColor: Colors.white,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _users.isEmpty
              ? const Center(child: Text('Chưa có sinh viên nào đăng nhập.'))
              : ListView.builder(
                  padding: const EdgeInsets.all(AppTheme.spacingM),
                  itemCount: _users.length,
                  itemBuilder: (context, index) {
                    final user = _users[index];
                    final majorStr = user['major'] as String? ?? '';
                    final majors = _parseMajors(majorStr);

                    return Card(
                      margin: const EdgeInsets.only(bottom: AppTheme.spacingM),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppTheme.radiusM),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(AppTheme.spacingL),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                CircleAvatar(
                                  backgroundColor: AppTheme.primaryColor.withOpacity(0.1),
                                  child: const Icon(Icons.person, color: AppTheme.primaryColor),
                                ),
                                const SizedBox(width: AppTheme.spacingM),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        user['displayName'] ?? 'Người dùng',
                                        style: AppTheme.bodyLarge.copyWith(fontWeight: FontWeight.bold),
                                      ),
                                      Text(
                                        user['email'] ?? '',
                                        style: AppTheme.bodySmall.copyWith(color: Colors.grey[600]),
                                      ),
                                    ],
                                  ),
                                ),
                                if (user['email'] == 'admin@admin.com')
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                    decoration: BoxDecoration(
                                      color: Colors.red.withOpacity(0.1),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: const Text('Admin',
                                        style: TextStyle(color: Colors.red, fontSize: 12, fontWeight: FontWeight.bold)),
                                  ),
                              ],
                            ),
                            const Divider(height: 24),
                            // Show current majors as chips
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text('Ngành:', style: TextStyle(fontWeight: FontWeight.w500)),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: majors.isEmpty
                                      ? Text('Chưa phân loại',
                                          style: TextStyle(color: Colors.grey[500], fontStyle: FontStyle.italic))
                                      : Wrap(
                                          spacing: 4,
                                          runSpacing: 4,
                                          children: majors.map((m) {
                                            return Chip(
                                              label: Text(m, style: const TextStyle(fontSize: 12)),
                                              backgroundColor: AppTheme.primaryColor.withOpacity(0.1),
                                              materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                              padding: EdgeInsets.zero,
                                              visualDensity: VisualDensity.compact,
                                            );
                                          }).toList(),
                                        ),
                                ),
                                IconButton(
                                  icon: const Icon(Icons.edit, size: 20),
                                  tooltip: 'Sửa ngành học',
                                  onPressed: () => _showMajorSelectionDialog(user['uid'], majorStr),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
    );
  }
}
