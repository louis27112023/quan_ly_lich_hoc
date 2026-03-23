import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/grade.dart';
import '../database/db_helper.dart';
import '../utils/storage_adapter.dart';
import '../utils/app_theme.dart';
import '../utils/role_service.dart';
import '../utils/auth_service.dart';

class GradeScreen extends StatefulWidget {
  const GradeScreen({super.key});

  @override
  State<GradeScreen> createState() => _GradeScreenState();
}

class _GradeScreenState extends State<GradeScreen> {
  final _dbHelper = DatabaseHelper();
  final _storage = StorageAdapter();
  final _auth = AuthService();
  List<Grade> _grades = [];
  Map<String, List<Grade>> _groupedGrades = {};
  List<String> _existingSubjects = [];

  // User management for admin
  List<Map<String, dynamic>> _users = [];
  String? _selectedUserId; // null = show all (admin only)

  @override
  void initState() {
    super.initState();
    _initData();
  }

  Future<void> _initData() async {
    if (RoleService().isAdmin) {
      await _loadUsers();
    } else {
      _selectedUserId = _auth.uid;
    }
    _loadGrades();
    _loadExistingSubjects();
  }

  Future<void> _loadUsers() async {
    final users = await _storage.getUsers();
    if (mounted) {
      setState(() => _users = users);
    }
  }

  void _loadExistingSubjects() async {
    final schedules = await _storage.getSchedules();
    final subjects = schedules.map((s) => s.title).toSet().toList();
    if (mounted) {
      setState(() => _existingSubjects = subjects);
    }
  }

  void _loadGrades() async {
    final grades = await _dbHelper.getGrades(userId: _selectedUserId);
    final grouped = <String, List<Grade>>{};
    for (var grade in grades) {
      grouped.putIfAbsent(grade.subjectName, () => []);
      grouped[grade.subjectName]!.add(grade);
    }
    if (mounted) {
      setState(() {
        _grades = grades;
        _groupedGrades = grouped;
      });
    }
  }

  double get _overallGPA {
    if (_grades.isEmpty) return 0;
    double totalWeightedScore = 0;
    double totalWeight = 0;
    for (var grade in _grades) {
      totalWeightedScore += grade.gpa4 * grade.weight;
      totalWeight += grade.weight;
    }
    return totalWeight > 0 ? totalWeightedScore / totalWeight : 0;
  }

  double get _overallScore10 {
    if (_grades.isEmpty) return 0;
    double total = 0;
    for (var grade in _grades) {
      total += grade.scoreOn10;
    }
    return total / _grades.length;
  }

  void _showAddGradeDialog() {
    String selectedSubject = _existingSubjects.isNotEmpty
        ? _existingSubjects.first
        : '';
    final scoreController = TextEditingController();
    final maxScoreController = TextEditingController(text: '10');
    final customSubjectController = TextEditingController();
    GradeType selectedType = GradeType.assignment;
    bool useCustomSubject = _existingSubjects.isEmpty;

    // Admin: pick which user to assign grade to
    String? assignToUserId =
        _selectedUserId ??
        (_users.isNotEmpty ? _users.first['uid'] : _auth.uid);
    String? selectedMajorFilter = 'Tất cả';

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: const Text('Thêm điểm'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Admin: User filter & picker
                if (RoleService().isAdmin && _users.isNotEmpty) ...[
                  DropdownButtonFormField<String>(
                    isExpanded: true,
                    value: selectedMajorFilter,
                    decoration: InputDecoration(
                      labelText: 'Lọc theo ngành',
                      prefixIcon: const Icon(Icons.filter_list),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(AppTheme.radiusS),
                      ),
                    ),
                    items: ['Tất cả', ..._users.map((u) => u['major'] as String? ?? 'Chưa phân loại').toSet().toList()..sort()]
                        .map((m) => DropdownMenuItem(value: m, child: Text(m, overflow: TextOverflow.ellipsis)))
                        .toList(),
                    onChanged: (v) {
                      setDialogState(() {
                        selectedMajorFilter = v;
                        final filtered = selectedMajorFilter == 'Tất cả' 
                            ? _users 
                            : _users.where((u) => (u['major'] ?? 'Chưa phân loại') == selectedMajorFilter).toList();
                        if (filtered.isNotEmpty && !filtered.any((u) => u['uid'] == assignToUserId)) {
                          assignToUserId = filtered.first['uid'];
                        } else if (filtered.isEmpty) {
                          assignToUserId = null;
                        }
                      });
                    },
                  ),
                  const SizedBox(height: 12),
                  Builder(builder: (context) {
                    final filteredUsers = selectedMajorFilter == 'Tất cả' 
                        ? _users 
                        : _users.where((u) => (u['major'] ?? 'Chưa phân loại') == selectedMajorFilter).toList();
                    
                    if (filteredUsers.isEmpty) {
                      return const Padding(
                        padding: EdgeInsets.only(bottom: 12),
                        child: Text('Không có sinh viên thuộc ngành này', style: TextStyle(color: Colors.red, fontSize: 13)),
                      );
                    }
                    
                    return Column(
                      children: [
                        DropdownButtonFormField<String>(
                          isExpanded: true,
                          value: filteredUsers.any((u) => u['uid'] == assignToUserId) ? assignToUserId : filteredUsers.first['uid'],
                          decoration: InputDecoration(
                            labelText: 'Cho sinh viên',
                            prefixIcon: const Icon(Icons.person_outline),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(AppTheme.radiusS),
                            ),
                          ),
                          items: filteredUsers
                              .map((u) => DropdownMenuItem(
                                  value: u['uid'] as String,
                                  child: Text('${u['displayName']} (${u['email']})', overflow: TextOverflow.ellipsis),
                                ))
                              .toList(),
                          onChanged: (v) => setDialogState(() => assignToUserId = v),
                        ),
                        const SizedBox(height: 12),
                      ],
                    );
                  }),
                ],

                if (_existingSubjects.isNotEmpty && !useCustomSubject) ...[
                  DropdownButtonFormField<String>(
                    isExpanded: true,
                    initialValue: _existingSubjects.contains(selectedSubject)
                        ? selectedSubject
                        : _existingSubjects.first,
                    decoration: InputDecoration(
                      labelText: 'Chọn môn học',
                      prefixIcon: const Icon(Icons.book_outlined),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(AppTheme.radiusS),
                      ),
                    ),
                    items: _existingSubjects
                        .map(
                          (s) => DropdownMenuItem(
                            value: s,
                            child: Text(s, overflow: TextOverflow.ellipsis),
                          ),
                        )
                        .toList(),
                    onChanged: (v) => setDialogState(
                      () => selectedSubject = v ?? selectedSubject,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton.icon(
                      onPressed: () =>
                          setDialogState(() => useCustomSubject = true),
                      icon: const Icon(Icons.add, size: 16),
                      label: const Text(
                        'Nhập môn khác',
                        style: TextStyle(fontSize: 12),
                      ),
                    ),
                  ),
                ] else ...[
                  TextField(
                    controller: customSubjectController,
                    decoration: InputDecoration(
                      labelText: 'Tên môn học',
                      prefixIcon: const Icon(Icons.book_outlined),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(AppTheme.radiusS),
                      ),
                    ),
                  ),
                  if (_existingSubjects.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton.icon(
                        onPressed: () =>
                            setDialogState(() => useCustomSubject = false),
                        icon: const Icon(Icons.list, size: 16),
                        label: const Text(
                          'Chọn từ danh sách',
                          style: TextStyle(fontSize: 12),
                        ),
                      ),
                    ),
                  ],
                ],
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: scoreController,
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(
                          labelText: 'Điểm',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(
                              AppTheme.radiusS,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 8),
                      child: Text('/', style: TextStyle(fontSize: 24)),
                    ),
                    Expanded(
                      child: TextField(
                        controller: maxScoreController,
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(
                          labelText: 'Tối đa',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(
                              AppTheme.radiusS,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<GradeType>(
                  isExpanded: true,
                  initialValue: selectedType,
                  decoration: InputDecoration(
                    labelText: 'Loại đánh giá',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(AppTheme.radiusS),
                    ),
                  ),
                  items: GradeType.values
                      .map(
                        (type) => DropdownMenuItem(
                          value: type,
                          child: Text(type.displayName, overflow: TextOverflow.ellipsis),
                        ),
                      )
                      .toList(),
                  onChanged: (v) => setDialogState(
                    () => selectedType = v ?? selectedType,
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Hủy'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primaryColor,
                foregroundColor: Colors.white,
              ),
              onPressed: () async {
                final subject = useCustomSubject
                    ? customSubjectController.text.trim()
                    : selectedSubject;
                final score = double.tryParse(scoreController.text.trim()) ?? 0;
                final maxScore =
                    double.tryParse(maxScoreController.text.trim()) ?? 10;
                if (subject.isEmpty || score <= 0) return;

                final grade = Grade(
                  subjectName: subject,
                  score: score,
                  maxScore: maxScore,
                  type: selectedType,
                  date: DateFormat('d/M/yyyy').format(DateTime.now()),
                  weight: selectedType.defaultWeight,
                  userId: assignToUserId ?? _auth.uid,
                );
                await _dbHelper.insertGrade(grade);
                _loadGrades();
                if (ctx.mounted) Navigator.pop(ctx);
              },
              child: const Text('Lưu'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Bảng Điểm & GPA'),
        backgroundColor: AppTheme.primaryDark,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Admin: User filter dropdown
            if (RoleService().isAdmin && _users.isNotEmpty) ...[
              _buildUserFilter(isDark),
              const SizedBox(height: 12),
            ],

            // GPA Overview Card
            _buildGPACard(isDark),
            const SizedBox(height: 16),

            // Subject grades list
            if (_groupedGrades.isEmpty)
              Container(
                padding: const EdgeInsets.all(40),
                child: Column(
                  children: [
                    Icon(
                      Icons.school_outlined,
                      size: 64,
                      color: Colors.grey[400],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Chưa có điểm nào',
                      style: AppTheme.bodyMedium.copyWith(color: Colors.grey),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      RoleService().canEdit
                          ? 'Nhấn + để thêm điểm mới'
                          : 'Chưa có điểm được gán cho bạn',
                      style: AppTheme.bodySmall.copyWith(color: Colors.grey),
                    ),
                  ],
                ),
              )
            else
              ..._groupedGrades.entries.map((entry) {
                return _buildSubjectCard(entry.key, entry.value, isDark);
              }),
          ],
        ),
      ),
      floatingActionButton: RoleService().canEdit
          ? FloatingActionButton(
              onPressed: _showAddGradeDialog,
              backgroundColor: AppTheme.primaryColor,
              child: const Icon(Icons.add, color: Colors.white),
            )
          : null,
    );
  }

  /// Admin user filter dropdown
  Widget _buildUserFilter(bool isDark) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: isDark ? AppTheme.darkCard : Colors.white,
        borderRadius: BorderRadius.circular(AppTheme.radiusM),
        border: Border.all(
          color: isDark ? AppTheme.darkBorder : AppTheme.lightBorder,
        ),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String?>(
          value: _selectedUserId,
          isExpanded: true,
          icon: const Icon(Icons.filter_list),
          hint: const Text('👥 Tất cả sinh viên'),
          items: [
            const DropdownMenuItem<String?>(
              value: null,
              child: Text('👥 Tất cả sinh viên'),
            ),
            ..._users.map(
              (u) => DropdownMenuItem<String?>(
                value: u['uid'] as String,
                child: Text('${u['displayName']} (${u['email']})'),
              ),
            ),
          ],
          onChanged: (v) {
            setState(() => _selectedUserId = v);
            _loadGrades();
          },
        ),
      ),
    );
  }

  Widget _buildGPACard(bool isDark) {
    final gpa = _overallGPA;
    final score10 = _overallScore10;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [AppTheme.primaryColor, AppTheme.accentColor],
        ),
        borderRadius: BorderRadius.circular(AppTheme.radiusL),
        boxShadow: [
          BoxShadow(
            color: AppTheme.primaryColor.withOpacity(0.3),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        children: [
          // GPA Circle
          Container(
            width: 90,
            height: 90,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white.withOpacity(0.2),
              border: Border.all(
                color: Colors.white.withOpacity(0.5),
                width: 3,
              ),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  gpa.toStringAsFixed(1),
                  style: const TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                  ),
                ),
                const Text(
                  'GPA',
                  style: TextStyle(
                    fontSize: 11,
                    color: Colors.white70,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Tổng quan học tập',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                _gpaInfoRow('Hệ 10', score10.toStringAsFixed(1)),
                _gpaInfoRow('Hệ 4', gpa.toStringAsFixed(2)),
                _gpaInfoRow('Số điểm', '${_grades.length}'),
                _gpaInfoRow('Số môn', '${_groupedGrades.length}'),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _gpaInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 2),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(color: Colors.white70, fontSize: 12),
          ),
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSubjectCard(String subject, List<Grade> grades, bool isDark) {
    double avg = 0;
    for (var g in grades) {
      avg += g.scoreOn10;
    }
    avg = grades.isNotEmpty ? avg / grades.length : 0;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: isDark ? AppTheme.darkCard : Colors.white,
        borderRadius: BorderRadius.circular(AppTheme.radiusM),
        boxShadow: isDark ? [] : AppTheme.cardShadow,
      ),
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          leading: Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: _getGradeColor(avg).withOpacity(0.15),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Center(
              child: Text(
                avg.toStringAsFixed(1),
                style: TextStyle(
                  color: _getGradeColor(avg),
                  fontWeight: FontWeight.w800,
                  fontSize: 16,
                ),
              ),
            ),
          ),
          title: Text(
            subject,
            style: AppTheme.bodyMedium.copyWith(fontWeight: FontWeight.w600),
          ),
          subtitle: Text(
            '${grades.length} điểm · TB: ${avg.toStringAsFixed(1)}/10',
            style: AppTheme.bodySmall,
          ),
          children: grades.map((g) {
            return ListTile(
              dense: true,
              leading: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: _getGradeColor(g.scoreOn10).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  g.letterGrade,
                  style: TextStyle(
                    color: _getGradeColor(g.scoreOn10),
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              title: Text('${g.score}/${g.maxScore} · ${g.type.displayName}'),
              subtitle: Text(g.date),
              trailing: RoleService().canEdit
                  ? IconButton(
                      icon: Icon(
                        Icons.delete_outline,
                        size: 18,
                        color: Colors.red[300],
                      ),
                      onPressed: () async {
                        await _dbHelper.deleteGrade(g.id!);
                        _loadGrades();
                      },
                    )
                  : null,
            );
          }).toList(),
        ),
      ),
    );
  }

  Color _getGradeColor(double score) {
    if (score >= 8.5) return const Color(0xFF4CAF50);
    if (score >= 7.0) return const Color(0xFF2196F3);
    if (score >= 5.5) return const Color(0xFFFF9800);
    if (score >= 4.0) return const Color(0xFFFF5722);
    return const Color(0xFFF44336);
  }
}
