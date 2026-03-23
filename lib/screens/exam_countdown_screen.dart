import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/exam.dart';
import '../database/db_helper.dart';
import '../utils/storage_adapter.dart';
import '../utils/app_theme.dart';
import '../utils/role_service.dart';
import '../utils/auth_service.dart';

class ExamCountdownScreen extends StatefulWidget {
  const ExamCountdownScreen({super.key});

  @override
  State<ExamCountdownScreen> createState() => _ExamCountdownScreenState();
}

class _ExamCountdownScreenState extends State<ExamCountdownScreen> {
  final _dbHelper = DatabaseHelper();
  final _storage = StorageAdapter();
  final _auth = AuthService();
  List<Exam> _exams = [];
  List<String> _existingSubjects = [];
  List<Map<String, dynamic>> _users = [];
  String? _selectedUserId;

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
    _loadExams();
    _loadExistingSubjects();
  }

  Future<void> _loadUsers() async {
    final users = await _dbHelper.getUsers();
    if (mounted) setState(() => _users = users);
  }

  void _loadExistingSubjects() async {
    final schedules = await _storage.getSchedules();
    final subjects = schedules.map((s) => s.title).toSet().toList();
    if (mounted) {
      setState(() => _existingSubjects = subjects);
    }
  }

  void _loadExams() async {
    final exams = await _dbHelper.getExams(userId: _selectedUserId);
    exams.sort((a, b) => a.dateTime.compareTo(b.dateTime));
    if (mounted) {
      setState(() => _exams = exams);
    }
  }

  void _showAddExamDialog() {
    String selectedSubject = _existingSubjects.isNotEmpty
        ? _existingSubjects.first
        : '';
    final customSubjectController = TextEditingController();
    final locationController = TextEditingController();
    final notesController = TextEditingController();
    DateTime selectedDate = DateTime.now().add(const Duration(days: 7));
    TimeOfDay selectedTime = const TimeOfDay(hour: 8, minute: 0);
    ExamType selectedType = ExamType.midterm;
    bool useCustomSubject = _existingSubjects.isEmpty;
    String? assignToUserId =
        _selectedUserId ??
        (_users.isNotEmpty ? _users.first['uid'] : _auth.uid);
    String? selectedMajorFilter = 'Tất cả';

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: const Text('Thêm lịch thi'),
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
                      labelText: 'Chọn môn thi',
                      prefixIcon: const Icon(Icons.school_outlined),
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
                      labelText: 'Tên môn thi',
                      prefixIcon: const Icon(Icons.school_outlined),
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
                      child: OutlinedButton.icon(
                        onPressed: () async {
                          final date = await showDatePicker(
                            context: ctx,
                            initialDate: selectedDate,
                            firstDate: DateTime.now(),
                            lastDate: DateTime.now().add(
                              const Duration(days: 365),
                            ),
                          );
                          if (date != null) {
                            setDialogState(() => selectedDate = date);
                          }
                        },
                        icon: const Icon(Icons.calendar_today, size: 16),
                        label: Text(
                          DateFormat('dd/MM/yyyy').format(selectedDate),
                          style: const TextStyle(fontSize: 13),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () async {
                          final time = await showTimePicker(
                            context: ctx,
                            initialTime: selectedTime,
                          );
                          if (time != null) {
                            setDialogState(() => selectedTime = time);
                          }
                        },
                        icon: const Icon(Icons.access_time, size: 16),
                        label: Text(
                          '${selectedTime.hour.toString().padLeft(2, '0')}:${selectedTime.minute.toString().padLeft(2, '0')}',
                          style: const TextStyle(fontSize: 13),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<ExamType>(
                  isExpanded: true,
                  initialValue: selectedType,
                  decoration: InputDecoration(
                    labelText: 'Loại kỳ thi',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(AppTheme.radiusS),
                    ),
                  ),
                  items: ExamType.values
                      .map(
                        (type) => DropdownMenuItem(
                          value: type,
                          child: Text(type.displayName, overflow: TextOverflow.ellipsis),
                        ),
                      )
                      .toList(),
                  onChanged: (v) =>
                      setDialogState(() => selectedType = v ?? selectedType),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: locationController,
                  decoration: InputDecoration(
                    labelText: 'Phòng thi (tùy chọn)',
                    prefixIcon: const Icon(Icons.location_on_outlined),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(AppTheme.radiusS),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: notesController,
                  maxLines: 2,
                  decoration: InputDecoration(
                    labelText: 'Ghi chú (tùy chọn)',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(AppTheme.radiusS),
                    ),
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
                if (subject.isEmpty) return;

                final exam = Exam(
                  subjectName: subject,
                  examDate:
                      '${selectedDate.day}/${selectedDate.month}/${selectedDate.year}',
                  examTime:
                      '${selectedTime.hour.toString().padLeft(2, '0')}:${selectedTime.minute.toString().padLeft(2, '0')}',
                  location: locationController.text.trim().isEmpty
                      ? null
                      : locationController.text.trim(),
                  notes: notesController.text.trim().isEmpty
                      ? null
                      : notesController.text.trim(),
                  type: selectedType,
                  userId: assignToUserId ?? _auth.uid,
                );
                await _dbHelper.insertExam(exam);
                _loadExams();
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
    final upcomingExams = _exams.where((e) => !e.isPast).toList();
    final pastExams = _exams.where((e) => e.isPast).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Đếm Ngược Thi'),
        backgroundColor: AppTheme.primaryDark,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: Column(
        children: [
          // Admin: User filter
          if (RoleService().isAdmin && _users.isNotEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 4,
                ),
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
                      _loadExams();
                    },
                  ),
                ),
              ),
            ),
          Expanded(
            child: _exams.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.event_note_outlined,
                          size: 64,
                          color: Colors.grey[400],
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'Chưa có lịch thi',
                          style: AppTheme.bodyMedium.copyWith(
                            color: Colors.grey,
                          ),
                        ),
                        Text(
                          RoleService().canEdit
                              ? 'Nhấn + để thêm lịch thi mới'
                              : 'Chưa có lịch thi được gán cho bạn',
                          style: AppTheme.bodySmall.copyWith(
                            color: Colors.grey,
                          ),
                        ),
                      ],
                    ),
                  )
                : ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      if (upcomingExams.isNotEmpty) ...[
                        _sectionHeader(
                          '📌 Sắp thi',
                          '${upcomingExams.length} kỳ thi',
                        ),
                        const SizedBox(height: 8),
                        ...upcomingExams.map((e) => _buildExamCard(e, isDark)),
                      ],
                      if (pastExams.isNotEmpty) ...[
                        const SizedBox(height: 20),
                        _sectionHeader(
                          'Đã thi',
                          '${pastExams.length} kỳ thi',
                        ),
                        const SizedBox(height: 8),
                        ...pastExams.map((e) => _buildExamCard(e, isDark)),
                      ],
                    ],
                  ),
          ),
        ],
      ),
      floatingActionButton: RoleService().canEdit
          ? FloatingActionButton(
              onPressed: _showAddExamDialog,
              backgroundColor: AppTheme.primaryColor,
              child: const Icon(Icons.add, color: Colors.white),
            )
          : null,
    );
  }

  Widget _sectionHeader(String title, String subtitle) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: AppTheme.bodyMedium.copyWith(fontWeight: FontWeight.w700),
        ),
        Text(subtitle, style: AppTheme.bodySmall),
      ],
    );
  }

  Widget _buildExamCard(Exam exam, bool isDark) {
    final remaining = exam.timeRemaining;
    final days = remaining.inDays;
    final hours = remaining.inHours % 24;

    Color urgencyColor;
    switch (exam.urgencyLevel) {
      case 0:
        urgencyColor = Colors.grey;
        break;
      case 1:
        urgencyColor = const Color(0xFFF44336);
        break;
      case 2:
        urgencyColor = const Color(0xFFFF9800);
        break;
      default:
        urgencyColor = const Color(0xFF4CAF50);
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: isDark ? AppTheme.darkCard : Colors.white,
        borderRadius: BorderRadius.circular(AppTheme.radiusM),
        border: Border(left: BorderSide(color: urgencyColor, width: 4)),
        boxShadow: isDark ? [] : AppTheme.cardShadow,
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            // Countdown circle
            Container(
              width: 70,
              height: 70,
              decoration: BoxDecoration(
                color: urgencyColor.withOpacity(0.1),
                shape: BoxShape.circle,
                border: Border.all(
                  color: urgencyColor.withOpacity(0.3),
                  width: 2,
                ),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    exam.isPast ? '✓' : '$days',
                    style: TextStyle(
                      fontSize: exam.isPast ? 24 : 22,
                      fontWeight: FontWeight.w800,
                      color: urgencyColor,
                    ),
                  ),
                  if (!exam.isPast)
                    Text(
                      'ngày',
                      style: TextStyle(
                        fontSize: 10,
                        color: urgencyColor,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(width: 16),
            // Exam info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: urgencyColor.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          exam.type.displayName,
                          style: TextStyle(
                            fontSize: 10,
                            color: urgencyColor,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      const Spacer(),
                      if (!exam.isPast)
                        Text(
                          '${days}d ${hours}h',
                          style: TextStyle(
                            fontSize: 12,
                            color: urgencyColor,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    exam.subjectName,
                    style: AppTheme.bodyMedium.copyWith(
                      fontWeight: FontWeight.w700,
                      decoration: exam.isPast
                          ? TextDecoration.lineThrough
                          : null,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(
                        Icons.calendar_today,
                        size: 12,
                        color: Colors.grey[500],
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '${exam.examDate} · ${exam.examTime}',
                        style: AppTheme.bodySmall.copyWith(
                          color: Colors.grey[600],
                        ),
                      ),
                      if (exam.location != null) ...[
                        const SizedBox(width: 8),
                        Icon(
                          Icons.location_on,
                          size: 12,
                          color: Colors.grey[500],
                        ),
                        const SizedBox(width: 2),
                        Flexible(
                          child: Text(
                            exam.location!,
                            style: AppTheme.bodySmall.copyWith(
                              color: Colors.grey[600],
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
            // Delete button
            IconButton(
              icon: Icon(
                Icons.delete_outline,
                size: 20,
                color: Colors.red[300],
              ),
              onPressed: () async {
                await _dbHelper.deleteExam(exam.id!);
                _loadExams();
              },
            ),
          ],
        ),
      ),
    );
  }
}
