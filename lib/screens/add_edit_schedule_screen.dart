import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/schedule.dart';
import '../utils/storage_adapter.dart';
import '../utils/app_theme.dart';
import '../utils/notification_service.dart';
import '../utils/notification_preferences_helper.dart';
import '../utils/role_service.dart';
import '../widgets/gradient_button.dart';
import 'user_management_screen.dart';

class AddEditScheduleScreen extends StatefulWidget {
  final Schedule? schedule;
  final String? initialDate; // Pre-fill date from calendar

  const AddEditScheduleScreen({super.key, this.schedule, this.initialDate});

  @override
  State<AddEditScheduleScreen> createState() => _AddEditScheduleScreenState();
}

class _AddEditScheduleScreenState extends State<AddEditScheduleScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final storage = StorageAdapter();

  DateTime? _selectedDate;
  TimeOfDay? _selectedTime;
  SubjectCategory _selectedCategory = SubjectCategory.other;
  RecurrenceType _recurrenceType = RecurrenceType.none;
  List<int> _recurrenceDays = [];
  bool _isSaving = false;
  Set<String> _selectedTargetMajors = {};

  @override
  void initState() {
    super.initState();
    if (widget.schedule != null) {
      _titleController.text = widget.schedule!.title;
      _descriptionController.text = widget.schedule!.description;

      try {
        _selectedDate = DateFormat('d/M/yyyy').parse(widget.schedule!.date);
      } catch (e) {
        _selectedDate = DateTime.now();
      }

      try {
        final timeParts = widget.schedule!.time.split(':');
        _selectedTime = TimeOfDay(
          hour: int.parse(timeParts[0]),
          minute: int.parse(timeParts[1]),
        );
      } catch (e) {
        _selectedTime = TimeOfDay.now();
      }

      _selectedCategory = widget.schedule!.category;
      _recurrenceType = widget.schedule!.recurrenceType;
      _recurrenceDays = List<int>.from(widget.schedule!.recurrenceDays);
      _selectedTargetMajors = Set<String>.from(widget.schedule!.targetMajors);
    } else if (widget.initialDate != null) {
      // Pre-fill date from calendar
      try {
        _selectedDate = DateFormat('d/M/yyyy').parse(widget.initialDate!);
      } catch (e) {
        _selectedDate = DateTime.now();
      }
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(
              primary: AppTheme.primaryColor,
              onPrimary: Colors.white,
              surface: Colors.white,
              onSurface: Colors.black,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() => _selectedDate = picked);
    }
  }

  Future<void> _pickTime() async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: _selectedTime ?? TimeOfDay.now(),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(
              primary: AppTheme.primaryColor,
              onPrimary: Colors.white,
              surface: Colors.white,
              onSurface: Colors.black,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() => _selectedTime = picked);
    }
  }

  void _saveSchedule() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedDate == null || _selectedTime == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Vui lòng chọn ngày và giờ'),
          backgroundColor: AppTheme.errorColor,
        ),
      );
      return;
    }

    setState(() => _isSaving = true);

    final schedule = Schedule(
      id: widget.schedule?.id,
      title: _titleController.text,
      time:
          '${_selectedTime!.hour.toString().padLeft(2, '0')}:${_selectedTime!.minute.toString().padLeft(2, '0')}',
      date: DateFormat('d/M/yyyy').format(_selectedDate!),
      description: _descriptionController.text,
      category: _selectedCategory,
      recurrenceType: _recurrenceType,
      recurrenceDays: _recurrenceDays,
      // Preserve existing notes and homework when editing
      notes: widget.schedule?.notes ?? '',
      homework: widget.schedule?.homework ?? [],
      attachmentUrl: widget.schedule?.attachmentUrl,
      targetMajors: _selectedTargetMajors.toList(),
    );

    try {
      if (widget.schedule == null) {
        await storage.insertSchedule(schedule);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Row(
                children: [
                  Icon(Icons.check_circle, color: Colors.white),
                  SizedBox(width: 12),
                  Text('Đã thêm lịch học mới'),
                ],
              ),
              backgroundColor: AppTheme.successColor,
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppTheme.radiusM),
              ),
            ),
          );
        }
      } else {
        await storage.updateSchedule(schedule);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Row(
                children: [
                  Icon(Icons.check_circle, color: Colors.white),
                  SizedBox(width: 12),
                  Text('Đã cập nhật lịch học'),
                ],
              ),
              backgroundColor: AppTheme.successColor,
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppTheme.radiusM),
              ),
            ),
          );
        }
      }

      // Lên lịch notification
      final notificationEnabled =
          await NotificationPreferencesHelper.isNotificationEnabled();
      if (notificationEnabled) {
        final minutesBefore =
            await NotificationPreferencesHelper.getMinutesBefore();
        final notificationService = NotificationService();
        await notificationService.scheduleNotification(
          schedule: schedule,
          minutesBefore: minutesBefore,
        );
      }

      if (mounted) {
        Navigator.pop(context);
      }
    } catch (e) {
      setState(() => _isSaving = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Lỗi: $e'),
            backgroundColor: AppTheme.errorColor,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isEdit = widget.schedule != null;

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          // Gradient AppBar
          SliverAppBar(
            expandedHeight: 120,
            floating: false,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: BoxDecoration(color: AppTheme.primaryDark),
                child: SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.all(AppTheme.spacingL),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Text(
                          isEdit ? 'Sửa Lịch Học' : 'Thêm Lịch Học',
                          style: AppTheme.h2.copyWith(color: Colors.white),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            leading: IconButton(
              icon: Icon(Icons.arrow_back, color: Colors.white),
              onPressed: () => Navigator.pop(context),
            ),
          ),

          // Form Content
          SliverPadding(
            padding: const EdgeInsets.all(AppTheme.spacingL),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Title Input
                      Text(
                        'Tên môn học',
                        style: AppTheme.h4.copyWith(
                          color: isDark
                              ? AppTheme.darkText
                              : AppTheme.lightText,
                        ),
                      ),
                      SizedBox(height: AppTheme.spacingS),
                      Container(
                        decoration: BoxDecoration(
                          color: isDark ? AppTheme.darkCard : Colors.white,
                          borderRadius: BorderRadius.circular(AppTheme.radiusM),
                          boxShadow: AppTheme.cardShadow,
                        ),
                        child: TextFormField(
                          controller: _titleController,
                          decoration: InputDecoration(
                            hintText: 'VD: Lập trình Mobile',
                            prefixIcon: Icon(
                              Icons.book,
                              color: AppTheme.primaryColor,
                            ),
                            border: InputBorder.none,
                            contentPadding: EdgeInsets.all(AppTheme.spacingM),
                          ),
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Vui lòng nhập tên môn học';
                            }
                            return null;
                          },
                        ),
                      ),

                      SizedBox(height: AppTheme.spacingL),

                      // Date & Time Row
                      Row(
                        children: [
                          // Date Picker
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Ngày học',
                                  style: AppTheme.h4.copyWith(
                                    color: isDark
                                        ? AppTheme.darkText
                                        : AppTheme.lightText,
                                  ),
                                ),
                                SizedBox(height: AppTheme.spacingS),
                                GestureDetector(
                                  onTap: _pickDate,
                                  child: Container(
                                    padding: EdgeInsets.all(AppTheme.spacingM),
                                    decoration: BoxDecoration(
                                      color: isDark
                                          ? AppTheme.darkCard
                                          : Colors.white,
                                      borderRadius: BorderRadius.circular(
                                        AppTheme.radiusM,
                                      ),
                                      boxShadow: AppTheme.cardShadow,
                                    ),
                                    child: Row(
                                      children: [
                                        Icon(
                                          Icons.calendar_today,
                                          color: AppTheme.primaryColor,
                                        ),
                                        SizedBox(width: AppTheme.spacingS),
                                        Text(
                                          _selectedDate == null
                                              ? 'Chọn ngày'
                                              : DateFormat(
                                                  'd/M/yyyy',
                                                ).format(_selectedDate!),
                                          style: AppTheme.bodyMedium.copyWith(
                                            color: _selectedDate == null
                                                ? Colors.grey
                                                : (isDark
                                                      ? AppTheme.darkText
                                                      : AppTheme.lightText),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),

                          SizedBox(width: AppTheme.spacingM),

                          // Time Picker
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Giờ học',
                                  style: AppTheme.h4.copyWith(
                                    color: isDark
                                        ? AppTheme.darkText
                                        : AppTheme.lightText,
                                  ),
                                ),
                                SizedBox(height: AppTheme.spacingS),
                                GestureDetector(
                                  onTap: _pickTime,
                                  child: Container(
                                    padding: EdgeInsets.all(AppTheme.spacingM),
                                    decoration: BoxDecoration(
                                      color: isDark
                                          ? AppTheme.darkCard
                                          : Colors.white,
                                      borderRadius: BorderRadius.circular(
                                        AppTheme.radiusM,
                                      ),
                                      boxShadow: AppTheme.cardShadow,
                                    ),
                                    child: Row(
                                      children: [
                                        Icon(
                                          Icons.access_time,
                                          color: AppTheme.primaryColor,
                                        ),
                                        SizedBox(width: AppTheme.spacingS),
                                        Text(
                                          _selectedTime == null
                                              ? 'Chọn giờ'
                                              : '${_selectedTime!.hour.toString().padLeft(2, '0')}:${_selectedTime!.minute.toString().padLeft(2, '0')}',
                                          style: AppTheme.bodyMedium.copyWith(
                                            color: _selectedTime == null
                                                ? Colors.grey
                                                : (isDark
                                                      ? AppTheme.darkText
                                                      : AppTheme.lightText),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),

                      SizedBox(height: AppTheme.spacingL),

                      // Category Selection
                      Text(
                        'Ngành học',
                        style: AppTheme.h4.copyWith(
                          color: isDark
                              ? AppTheme.darkText
                              : AppTheme.lightText,
                        ),
                      ),
                      SizedBox(height: AppTheme.spacingM),
                      GridView.builder(
                        shrinkWrap: true,
                        physics: NeverScrollableScrollPhysics(),
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: AppTheme.spacingM,
                          mainAxisSpacing: AppTheme.spacingM,
                          childAspectRatio: 2.5,
                        ),
                        itemCount: SubjectCategory.values.length,
                        itemBuilder: (context, index) {
                          final category = SubjectCategory.values[index];
                          final isSelected = _selectedCategory == category;

                          return GestureDetector(
                            onTap: () =>
                                setState(() => _selectedCategory = category),
                            child: AnimatedContainer(
                              duration: Duration(milliseconds: 200),
                              padding: EdgeInsets.all(AppTheme.spacingM),
                              decoration: BoxDecoration(
                                gradient: isSelected
                                    ? LinearGradient(
                                        colors: [
                                          category.color,
                                          category.color.withOpacity(0.7),
                                        ],
                                      )
                                    : null,
                                color: isSelected
                                    ? null
                                    : (isDark
                                          ? AppTheme.darkCard
                                          : category.color.withOpacity(0.1)),
                                borderRadius: BorderRadius.circular(
                                  AppTheme.radiusM,
                                ),
                                border: Border.all(
                                  color: isSelected
                                      ? Colors.transparent
                                      : category.color.withOpacity(0.3),
                                  width: 2,
                                ),
                                boxShadow: isSelected
                                    ? [
                                        BoxShadow(
                                          color: category.color.withOpacity(
                                            0.4,
                                          ),
                                          blurRadius: 12,
                                          offset: Offset(0, 4),
                                        ),
                                      ]
                                    : null,
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.school,
                                    color: isSelected
                                        ? Colors.white
                                        : category.color,
                                    size: 20,
                                  ),
                                  SizedBox(width: AppTheme.spacingS),
                                  Flexible(
                                    child: Text(
                                      category.displayName,
                                      style: AppTheme.bodyMedium.copyWith(
                                        color: isSelected
                                            ? Colors.white
                                            : (isDark
                                                  ? AppTheme.darkText
                                                  : category.color),
                                        fontWeight: isSelected
                                            ? FontWeight.w600
                                            : FontWeight.w500,
                                      ),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),

                      SizedBox(height: AppTheme.spacingL),

                      // Target Majors (Admin only)
                      if (RoleService().isAdmin) ...[
                        Text(
                          'Dành cho ngành',
                          style: AppTheme.h4.copyWith(
                            color: isDark
                                ? AppTheme.darkText
                                : AppTheme.lightText,
                          ),
                        ),
                        SizedBox(height: 4),
                        Text(
                          'Bỏ trống = Môn chung (hiện cho tất cả)',
                          style: AppTheme.bodySmall.copyWith(
                            color: Colors.grey,
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                        SizedBox(height: AppTheme.spacingS),
                        Wrap(
                          spacing: 8,
                          runSpacing: 4,
                          children: kAllMajors.map((major) {
                            final isSelected = _selectedTargetMajors.contains(major);
                            return FilterChip(
                              label: Text(major, style: TextStyle(fontSize: 12)),
                              selected: isSelected,
                              selectedColor: AppTheme.primaryColor.withOpacity(0.2),
                              checkmarkColor: AppTheme.primaryColor,
                              onSelected: (checked) {
                                setState(() {
                                  if (checked) {
                                    _selectedTargetMajors.add(major);
                                  } else {
                                    _selectedTargetMajors.remove(major);
                                  }
                                });
                              },
                            );
                          }).toList(),
                        ),
                        SizedBox(height: AppTheme.spacingL),
                      ],

                      // Recurring Schedule
                      Text(
                        'Lịch lặp lại',
                        style: AppTheme.h4.copyWith(
                          color: isDark
                              ? AppTheme.darkText
                              : AppTheme.lightText,
                        ),
                      ),
                      SizedBox(height: AppTheme.spacingS),
                      Container(
                        decoration: BoxDecoration(
                          color: isDark ? AppTheme.darkCard : Colors.white,
                          borderRadius: BorderRadius.circular(AppTheme.radiusM),
                          boxShadow: AppTheme.cardShadow,
                        ),
                        child: Padding(
                          padding: EdgeInsets.all(AppTheme.spacingM),
                          child: Column(
                            children: [
                              DropdownButtonFormField<RecurrenceType>(
                                initialValue: _recurrenceType,
                                decoration: InputDecoration(
                                  prefixIcon: Icon(
                                    Icons.repeat,
                                    color: AppTheme.primaryColor,
                                  ),
                                  border: InputBorder.none,
                                  contentPadding: EdgeInsets.symmetric(
                                    horizontal: 8,
                                  ),
                                ),
                                items: RecurrenceType.values.map((type) {
                                  return DropdownMenuItem(
                                    value: type,
                                    child: Text(type.displayName),
                                  );
                                }).toList(),
                                onChanged: (value) {
                                  setState(() {
                                    _recurrenceType =
                                        value ?? RecurrenceType.none;
                                    if (_recurrenceType ==
                                            RecurrenceType.weekly &&
                                        _recurrenceDays.isEmpty) {
                                      // Default: current day of week
                                      _recurrenceDays = [
                                        _selectedDate?.weekday ??
                                            DateTime.now().weekday,
                                      ];
                                    }
                                  });
                                },
                              ),
                              // Day selector for weekly recurrence
                              if (_recurrenceType == RecurrenceType.weekly) ...[
                                SizedBox(height: AppTheme.spacingM),
                                Wrap(
                                  spacing: 8,
                                  children: [
                                    for (int i = 1; i <= 7; i++)
                                      FilterChip(
                                        label: Text(
                                          [
                                            'T2',
                                            'T3',
                                            'T4',
                                            'T5',
                                            'T6',
                                            'T7',
                                            'CN',
                                          ][i - 1],
                                          style: TextStyle(fontSize: 12),
                                        ),
                                        selected: _recurrenceDays.contains(i),
                                        selectedColor: AppTheme.primaryColor
                                            .withOpacity(0.2),
                                        checkmarkColor: AppTheme.primaryColor,
                                        onSelected: (selected) {
                                          setState(() {
                                            if (selected) {
                                              _recurrenceDays.add(i);
                                            } else {
                                              _recurrenceDays.remove(i);
                                            }
                                          });
                                        },
                                      ),
                                  ],
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),

                      SizedBox(height: AppTheme.spacingL),

                      // Description Input
                      Text(
                        'Ghi chú (tùy chọn)',
                        style: AppTheme.h4.copyWith(
                          color: isDark
                              ? AppTheme.darkText
                              : AppTheme.lightText,
                        ),
                      ),
                      SizedBox(height: AppTheme.spacingS),
                      Container(
                        decoration: BoxDecoration(
                          color: isDark ? AppTheme.darkCard : Colors.white,
                          borderRadius: BorderRadius.circular(AppTheme.radiusM),
                          boxShadow: AppTheme.cardShadow,
                        ),
                        child: TextFormField(
                          controller: _descriptionController,
                          maxLines: 4,
                          decoration: InputDecoration(
                            hintText: 'Thêm ghi chú về lịch học...',
                            border: InputBorder.none,
                            contentPadding: EdgeInsets.all(AppTheme.spacingM),
                          ),
                        ),
                      ),

                      SizedBox(height: AppTheme.spacingXL),

                      // Save Button
                      GradientButton(
                        text: isEdit ? 'Cập nhật' : 'Thêm lịch học',
                        icon: isEdit ? Icons.check : Icons.add,
                        onPressed: _isSaving ? null : _saveSchedule,
                        isLoading: _isSaving,
                        width: double.infinity,
                        color: AppTheme.successColor,
                      ),

                      SizedBox(height: AppTheme.spacingXL),
                    ],
                  ),
                ),
              ]),
            ),
          ),
        ],
      ),
    );
  }
}
