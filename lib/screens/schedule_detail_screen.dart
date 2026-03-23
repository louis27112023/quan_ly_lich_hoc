import 'package:flutter/material.dart';
import '../models/schedule.dart';
import '../utils/storage_adapter.dart';
import '../utils/app_theme.dart';
import '../utils/role_service.dart';
import 'add_edit_schedule_screen.dart';

class ScheduleDetailScreen extends StatefulWidget {
  final Schedule schedule;

  const ScheduleDetailScreen({super.key, required this.schedule});

  @override
  State<ScheduleDetailScreen> createState() => _ScheduleDetailScreenState();
}

class _ScheduleDetailScreenState extends State<ScheduleDetailScreen> {
  final storage = StorageAdapter();
  late Schedule _schedule;
  final _noteController = TextEditingController();
  final _homeworkController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _schedule = widget.schedule;
    _noteController.text = _schedule.notes;
  }

  @override
  void dispose() {
    _noteController.dispose();
    _homeworkController.dispose();
    super.dispose();
  }

  Future<void> _saveNotes() async {
    final updated = _schedule.copyWith(notes: _noteController.text);
    await storage.updateSchedule(updated);
    setState(() => _schedule = updated);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Đã lưu ghi chú'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  Future<void> _addHomework() async {
    final task = _homeworkController.text.trim();
    if (task.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('⚠️ Nhập nội dung bài tập trước'),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    try {
      final newItem = HomeworkItem(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        task: task,
      );

      final updatedHomework = [..._schedule.homework, newItem];
      final updated = _schedule.copyWith(homework: updatedHomework);
      await storage.updateSchedule(updated);

      setState(() {
        _schedule = updated;
        _homeworkController.clear();
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Đã thêm bài tập'),
            behavior: SnackBarBehavior.floating,
            duration: Duration(seconds: 1),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Lỗi: $e'),
            behavior: SnackBarBehavior.floating,
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _toggleHomework(int index) async {
    final item = _schedule.homework[index];
    final updatedItem = item.copyWith(isCompleted: !item.isCompleted);
    final updatedHomework = List<HomeworkItem>.from(_schedule.homework);
    updatedHomework[index] = updatedItem;

    final updated = _schedule.copyWith(homework: updatedHomework);
    await storage.updateSchedule(updated);
    setState(() => _schedule = updated);
  }

  Future<void> _deleteHomework(int index) async {
    final updatedHomework = List<HomeworkItem>.from(_schedule.homework);
    updatedHomework.removeAt(index);

    final updated = _schedule.copyWith(homework: updatedHomework);
    await storage.updateSchedule(updated);
    setState(() => _schedule = updated);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final completedCount = _schedule.completedHomeworkCount;
    final totalCount = _schedule.homework.length;

    return Scaffold(
      appBar: AppBar(
        title: Text('Chi tiết', style: AppTheme.h3),
        actions: [
          if (RoleService().canEdit)
            IconButton(
              icon: Icon(Icons.edit_outlined),
              tooltip: 'Sửa',
              onPressed: () async {
                await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) =>
                        AddEditScheduleScreen(schedule: _schedule),
                  ),
                );
                // Reload schedule after edit
                final schedules = await storage.getSchedules();
                final updated = schedules.firstWhere(
                  (s) => s.id == _schedule.id,
                  orElse: () => _schedule,
                );
                setState(() => _schedule = updated);
              },
            ),
          SizedBox(width: 8),
        ],
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(AppTheme.spacingM),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header card with title and category
            Container(
              width: double.infinity,
              padding: EdgeInsets.all(AppTheme.spacingL),
              decoration: BoxDecoration(
                color: isDark ? AppTheme.darkCard : AppTheme.lightCard,
                borderRadius: BorderRadius.circular(AppTheme.radiusM),
                border: Border.all(
                  color: isDark ? AppTheme.darkBorder : AppTheme.lightBorder,
                ),
                boxShadow: isDark ? [] : AppTheme.cardShadow,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Category badge
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: _schedule.category.color.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(AppTheme.radiusPill),
                      border: Border.all(
                        color: _schedule.category.color.withOpacity(0.3),
                      ),
                    ),
                    child: Text(
                      _schedule.category.displayName,
                      style: AppTheme.bodySmall.copyWith(
                        color: _schedule.category.color,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  SizedBox(height: AppTheme.spacingM),

                  // Title
                  Text(
                    _schedule.title,
                    style: AppTheme.h2.copyWith(
                      color: isDark ? AppTheme.darkText : AppTheme.lightText,
                    ),
                  ),
                  SizedBox(height: AppTheme.spacingM),

                  // Time & Date
                  Row(
                    children: [
                      _infoChip(Icons.access_time, _schedule.time, isDark),
                      SizedBox(width: AppTheme.spacingM),
                      _infoChip(Icons.calendar_today, _schedule.date, isDark),
                    ],
                  ),

                  // Recurrence info
                  if (_schedule.isRecurring) ...[
                    SizedBox(height: AppTheme.spacingS),
                    _infoChip(
                      Icons.repeat,
                      _schedule.recurrenceType.displayName,
                      isDark,
                    ),
                  ],

                  // Description
                  if (_schedule.description.isNotEmpty) ...[
                    SizedBox(height: AppTheme.spacingM),
                    Text(
                      _schedule.description,
                      style: AppTheme.bodyMedium.copyWith(
                        color: isDark
                            ? AppTheme.darkTextSecondary
                            : AppTheme.lightTextSecondary,
                      ),
                    ),
                  ],
                ],
              ),
            ),

            SizedBox(height: AppTheme.spacingL),

            // Notes section
            _sectionHeader('Ghi chú', isDark),
            SizedBox(height: AppTheme.spacingS),
            Container(
              decoration: BoxDecoration(
                color: isDark ? AppTheme.darkCard : AppTheme.lightCard,
                borderRadius: BorderRadius.circular(AppTheme.radiusM),
                border: Border.all(
                  color: isDark ? AppTheme.darkBorder : AppTheme.lightBorder,
                ),
              ),
              child: Column(
                children: [
                  TextField(
                    controller: _noteController,
                    maxLines: 4,
                    decoration: InputDecoration(
                      hintText: 'Thêm ghi chú cho buổi học...',
                      hintStyle: AppTheme.bodyMedium.copyWith(
                        color: isDark
                            ? AppTheme.darkTextSecondary
                            : AppTheme.lightTextSecondary,
                      ),
                      border: InputBorder.none,
                      contentPadding: EdgeInsets.all(AppTheme.spacingM),
                    ),
                    style: AppTheme.bodyMedium.copyWith(
                      color: isDark ? AppTheme.darkText : AppTheme.lightText,
                    ),
                  ),
                  Divider(height: 1),
                  Padding(
                    padding: EdgeInsets.all(AppTheme.spacingS),
                    child: Align(
                      alignment: Alignment.centerRight,
                      child: RoleService().canEdit
                          ? TextButton.icon(
                              onPressed: _saveNotes,
                              icon: Icon(Icons.save_outlined, size: 18),
                              label: Text('Lưu ghi chú'),
                            )
                          : null,
                    ),
                  ),
                ],
              ),
            ),

            SizedBox(height: AppTheme.spacingL),

            // Homework section
            Row(
              children: [
                _sectionHeader('📋 Bài tập', isDark),
                Spacer(),
                if (totalCount > 0)
                  Text(
                    '$completedCount/$totalCount',
                    style: AppTheme.bodySmall.copyWith(
                      color: completedCount == totalCount
                          ? AppTheme.successColor
                          : AppTheme.primaryColor,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
              ],
            ),
            SizedBox(height: AppTheme.spacingS),

            // Add homework input - Admin only
            if (RoleService().canEdit)
              Container(
                decoration: BoxDecoration(
                  color: isDark ? AppTheme.darkCard : AppTheme.lightCard,
                  borderRadius: BorderRadius.circular(AppTheme.radiusM),
                  border: Border.all(
                    color: isDark ? AppTheme.darkBorder : AppTheme.lightBorder,
                  ),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _homeworkController,
                        decoration: InputDecoration(
                          hintText: 'Thêm bài tập mới...',
                          hintStyle: AppTheme.bodyMedium.copyWith(
                            color: isDark
                                ? AppTheme.darkTextSecondary
                                : AppTheme.lightTextSecondary,
                          ),
                          border: InputBorder.none,
                          contentPadding: EdgeInsets.symmetric(
                            horizontal: AppTheme.spacingM,
                          ),
                        ),
                        style: AppTheme.bodyMedium.copyWith(
                          color: isDark
                              ? AppTheme.darkText
                              : AppTheme.lightText,
                        ),
                        onSubmitted: (_) => _addHomework(),
                      ),
                    ),
                    IconButton(
                      icon: Icon(
                        Icons.add_circle,
                        color: AppTheme.primaryColor,
                      ),
                      onPressed: _addHomework,
                    ),
                  ],
                ),
              ),

            SizedBox(height: AppTheme.spacingM),

            // Homework list
            if (_schedule.homework.isEmpty)
              Padding(
                padding: EdgeInsets.symmetric(vertical: AppTheme.spacingL),
                child: Center(
                  child: Text(
                    'Chưa có bài tập nào',
                    style: AppTheme.bodyMedium.copyWith(
                      color: isDark
                          ? AppTheme.darkTextSecondary
                          : AppTheme.lightTextSecondary,
                    ),
                  ),
                ),
              )
            else
              ...List.generate(_schedule.homework.length, (index) {
                final item = _schedule.homework[index];
                return Container(
                  margin: EdgeInsets.only(bottom: AppTheme.spacingS),
                  decoration: BoxDecoration(
                    color: isDark ? AppTheme.darkCard : AppTheme.lightCard,
                    borderRadius: BorderRadius.circular(AppTheme.radiusS),
                    border: Border.all(
                      color: isDark
                          ? AppTheme.darkBorder
                          : AppTheme.lightBorder,
                    ),
                  ),
                  child: ListTile(
                    leading: GestureDetector(
                      onTap: () => _toggleHomework(index),
                      child: AnimatedContainer(
                        duration: Duration(milliseconds: 200),
                        width: 24,
                        height: 24,
                        decoration: BoxDecoration(
                          color: item.isCompleted
                              ? AppTheme.successColor
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(
                            color: item.isCompleted
                                ? AppTheme.successColor
                                : (isDark
                                      ? AppTheme.darkBorder
                                      : AppTheme.lightBorder),
                            width: 2,
                          ),
                        ),
                        child: item.isCompleted
                            ? Icon(Icons.check, size: 16, color: Colors.white)
                            : null,
                      ),
                    ),
                    title: Text(
                      item.task,
                      style: AppTheme.bodyMedium.copyWith(
                        decoration: item.isCompleted
                            ? TextDecoration.lineThrough
                            : null,
                        color: item.isCompleted
                            ? (isDark
                                  ? AppTheme.darkTextSecondary
                                  : AppTheme.lightTextSecondary)
                            : (isDark ? AppTheme.darkText : AppTheme.lightText),
                      ),
                    ),
                    trailing: RoleService().canEdit
                        ? IconButton(
                            icon: Icon(Icons.close, size: 18),
                            onPressed: () => _deleteHomework(index),
                            color: isDark
                                ? AppTheme.darkTextSecondary
                                : AppTheme.lightTextSecondary,
                          )
                        : null,
                    dense: true,
                  ),
                );
              }),

            // Progress bar for homework
            if (_schedule.homework.isNotEmpty) ...[
              SizedBox(height: AppTheme.spacingM),
              ClipRRect(
                borderRadius: BorderRadius.circular(AppTheme.radiusPill),
                child: LinearProgressIndicator(
                  value: totalCount > 0 ? completedCount / totalCount : 0,
                  backgroundColor: isDark
                      ? AppTheme.darkBorder
                      : AppTheme.lightBorder,
                  valueColor: AlwaysStoppedAnimation<Color>(
                    completedCount == totalCount
                        ? AppTheme.successColor
                        : AppTheme.primaryColor,
                  ),
                  minHeight: 6,
                ),
              ),
            ],

            // Attachment URL
            if (_schedule.attachmentUrl != null &&
                _schedule.attachmentUrl!.isNotEmpty) ...[
              SizedBox(height: AppTheme.spacingL),
              _sectionHeader('🔗 Tài liệu', isDark),
              SizedBox(height: AppTheme.spacingS),
              Container(
                padding: EdgeInsets.all(AppTheme.spacingM),
                decoration: BoxDecoration(
                  color: isDark ? AppTheme.darkCard : AppTheme.lightCard,
                  borderRadius: BorderRadius.circular(AppTheme.radiusM),
                  border: Border.all(
                    color: isDark ? AppTheme.darkBorder : AppTheme.lightBorder,
                  ),
                ),
                child: Row(
                  children: [
                    Icon(Icons.link, color: AppTheme.primaryColor, size: 20),
                    SizedBox(width: AppTheme.spacingS),
                    Expanded(
                      child: Text(
                        _schedule.attachmentUrl!,
                        style: AppTheme.bodyMedium.copyWith(
                          color: AppTheme.primaryColor,
                          decoration: TextDecoration.underline,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
            ],

            SizedBox(height: AppTheme.spacingXL),
          ],
        ),
      ),
    );
  }

  Widget _infoChip(IconData icon, String text, bool isDark) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          icon,
          size: 16,
          color: isDark
              ? AppTheme.darkTextSecondary
              : AppTheme.lightTextSecondary,
        ),
        SizedBox(width: 4),
        Text(
          text,
          style: AppTheme.bodySmall.copyWith(
            color: isDark
                ? AppTheme.darkTextSecondary
                : AppTheme.lightTextSecondary,
          ),
        ),
      ],
    );
  }

  Widget _sectionHeader(String text, bool isDark) {
    return Text(
      text,
      style: AppTheme.h4.copyWith(
        color: isDark ? AppTheme.darkText : AppTheme.lightText,
      ),
    );
  }
}
