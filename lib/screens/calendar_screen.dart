import 'package:flutter/material.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:intl/intl.dart';
import '../models/schedule.dart';
import '../utils/storage_adapter.dart';
import '../utils/app_theme.dart';
import '../utils/role_service.dart';
import '../widgets/schedule_card.dart';
import 'add_edit_schedule_screen.dart';
import 'schedule_detail_screen.dart';

class CalendarScreen extends StatefulWidget {
  const CalendarScreen({super.key});

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  final storage = StorageAdapter();

  DateTime _focusedDay = DateTime.now();
  DateTime? _selectedDay;
  CalendarFormat _calendarFormat = CalendarFormat.month;

  List<Schedule> _selectedDaySchedules = [];
  List<DateTime> _scheduleDates = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _selectedDay = _focusedDay;
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);

    // Load schedules for selected day
    final schedules = await storage.getSchedulesByDate(_selectedDay!);

    // Load all dates with schedules in current month
    final dates = await storage.getScheduleDatesInMonth(
      _focusedDay.year,
      _focusedDay.month,
    );

    setState(() {
      _selectedDaySchedules = schedules;
      _scheduleDates = dates;
      _isLoading = false;
    });
  }

  Future<void> _onDaySelected(DateTime selectedDay, DateTime focusedDay) async {
    if (!isSameDay(_selectedDay, selectedDay)) {
      setState(() {
        _selectedDay = selectedDay;
        _focusedDay = focusedDay;
      });

      final schedules = await storage.getSchedulesByDate(selectedDay);
      setState(() {
        _selectedDaySchedules = schedules;
      });
    }
  }

  Future<void> _onPageChanged(DateTime focusedDay) async {
    _focusedDay = focusedDay;

    // Load dates for new month
    final dates = await storage.getScheduleDatesInMonth(
      focusedDay.year,
      focusedDay.month,
    );

    setState(() {
      _scheduleDates = dates;
    });
  }

  Future<void> _deleteSchedule(int id) async {
    await storage.deleteSchedule(id);
    _loadData();
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Đã xóa lịch học'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: PreferredSize(
        preferredSize: Size.fromHeight(60),
        child: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                AppTheme.accentColor,
                AppTheme.primaryColor.withOpacity(0.8),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            boxShadow: [
              BoxShadow(
                color: AppTheme.accentColor.withOpacity(0.3),
                blurRadius: 8,
                offset: Offset(0, 4),
              ),
            ],
          ),
          child: SafeArea(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: AppTheme.spacingM),
              child: Row(
                children: [
                  // Back button
                  IconButton(
                    icon: Icon(Icons.arrow_back, color: Colors.white),
                    tooltip: 'Quay lại',
                    onPressed: () => Navigator.pop(context),
                  ),
                  Expanded(
                    child: Text(
                      'Lịch Học',
                      style: AppTheme.h2.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  TextButton.icon(
                    onPressed: () {
                      setState(() {
                        _selectedDay = DateTime.now();
                        _focusedDay = DateTime.now();
                      });
                      _loadData();
                    },
                    icon: Icon(Icons.today, size: 18, color: Colors.white),
                    label: Text(
                      'Hôm nay',
                      style: TextStyle(color: Colors.white),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
      body: Column(
        children: [
          // Calendar
          Card(
            margin: EdgeInsets.all(AppTheme.spacingM),
            child: TableCalendar(
              firstDay: DateTime.utc(2020, 1, 1),
              lastDay: DateTime.utc(2030, 12, 31),
              focusedDay: _focusedDay,
              selectedDayPredicate: (day) => isSameDay(_selectedDay, day),
              calendarFormat: _calendarFormat,
              onDaySelected: _onDaySelected,
              onPageChanged: _onPageChanged,
              onFormatChanged: (format) {
                setState(() {
                  _calendarFormat = format;
                });
              },

              // Styling
              calendarStyle: CalendarStyle(
                // Today
                todayDecoration: BoxDecoration(
                  color: AppTheme.primaryColor.withOpacity(0.3),
                  shape: BoxShape.circle,
                ),
                todayTextStyle: TextStyle(
                  color: isDark ? AppTheme.darkText : AppTheme.lightText,
                  fontWeight: FontWeight.w600,
                ),

                // Selected day
                selectedDecoration: BoxDecoration(
                  color: AppTheme.primaryColor,
                  shape: BoxShape.circle,
                ),
                selectedTextStyle: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),

                // Default days
                defaultTextStyle: AppTheme.bodyMedium.copyWith(
                  color: isDark ? AppTheme.darkText : AppTheme.lightText,
                ),

                // Weekend days
                weekendTextStyle: AppTheme.bodyMedium.copyWith(
                  color: AppTheme.errorColor,
                ),

                // Outside days
                outsideTextStyle: AppTheme.bodyMedium.copyWith(
                  color: isDark
                      ? AppTheme.darkTextSecondary
                      : AppTheme.lightTextSecondary,
                ),

                // Markers for days with schedules
                markerDecoration: BoxDecoration(
                  color: AppTheme.accentColor,
                  shape: BoxShape.circle,
                ),
                markersMaxCount: 1,
              ),

              headerStyle: HeaderStyle(
                formatButtonVisible: true,
                titleCentered: true,
                formatButtonShowsNext: false,
                formatButtonDecoration: BoxDecoration(
                  color: AppTheme.primaryColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(AppTheme.radiusS),
                ),
                formatButtonTextStyle: AppTheme.bodySmall.copyWith(
                  color: AppTheme.primaryColor,
                  fontWeight: FontWeight.w600,
                ),
                titleTextStyle: AppTheme.h4.copyWith(
                  color: isDark ? AppTheme.darkText : AppTheme.lightText,
                ),
                leftChevronIcon: Icon(
                  Icons.chevron_left,
                  color: isDark ? AppTheme.darkText : AppTheme.lightText,
                ),
                rightChevronIcon: Icon(
                  Icons.chevron_right,
                  color: isDark ? AppTheme.darkText : AppTheme.lightText,
                ),
              ),

              daysOfWeekStyle: DaysOfWeekStyle(
                weekdayStyle: AppTheme.bodySmall.copyWith(
                  color: isDark
                      ? AppTheme.darkTextSecondary
                      : AppTheme.lightTextSecondary,
                  fontWeight: FontWeight.w600,
                ),
                weekendStyle: AppTheme.bodySmall.copyWith(
                  color: AppTheme.errorColor,
                  fontWeight: FontWeight.w600,
                ),
              ),

              // Event loader - show dots for days with schedules
              eventLoader: (day) {
                final hasSchedule = _scheduleDates.any(
                  (date) =>
                      date.year == day.year &&
                      date.month == day.month &&
                      date.day == day.day,
                );
                return hasSchedule ? [1] : [];
              },
            ),
          ),

          // Selected date header
          Padding(
            padding: EdgeInsets.symmetric(horizontal: AppTheme.spacingM),
            child: Row(
              children: [
                Icon(
                  Icons.event,
                  size: 20,
                  color: isDark
                      ? AppTheme.darkTextSecondary
                      : AppTheme.lightTextSecondary,
                ),
                SizedBox(width: 8),
                Text(
                  DateFormat('EEEE, d MMMM yyyy', 'vi').format(_selectedDay!),
                  style: AppTheme.h4.copyWith(
                    color: isDark ? AppTheme.darkText : AppTheme.lightText,
                  ),
                ),
                Spacer(),
                if (_selectedDaySchedules.isNotEmpty)
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: AppTheme.spacingS,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: AppTheme.primaryColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(AppTheme.radiusPill),
                    ),
                    child: Text(
                      '${_selectedDaySchedules.length} lịch',
                      style: AppTheme.bodySmall.copyWith(
                        color: AppTheme.primaryColor,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
              ],
            ),
          ),

          SizedBox(height: AppTheme.spacingM),

          // Schedules list for selected day
          Expanded(
            child: _isLoading
                ? Center(child: CircularProgressIndicator())
                : _selectedDaySchedules.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.event_busy_outlined,
                          size: 64,
                          color: isDark
                              ? AppTheme.darkTextSecondary
                              : AppTheme.lightTextSecondary,
                        ),
                        SizedBox(height: AppTheme.spacingL),
                        Text(
                          'Không có lịch học',
                          style: AppTheme.h4.copyWith(
                            color: isDark
                                ? AppTheme.darkTextSecondary
                                : AppTheme.lightTextSecondary,
                          ),
                        ),
                        SizedBox(height: AppTheme.spacingS),
                        Text(
                          'Nhấn nút + để thêm lịch học',
                          style: AppTheme.bodyMedium.copyWith(
                            color: isDark
                                ? AppTheme.darkTextSecondary
                                : AppTheme.lightTextSecondary,
                          ),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: EdgeInsets.symmetric(
                      horizontal: AppTheme.spacingM,
                    ),
                    itemCount: _selectedDaySchedules.length,
                    itemBuilder: (context, index) {
                      final schedule = _selectedDaySchedules[index];
                      return ScheduleCard(
                        schedule: schedule,
                        onTap: () async {
                          await Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) =>
                                  ScheduleDetailScreen(schedule: schedule),
                            ),
                          );
                          _loadData();
                        },
                        onDelete: RoleService().canEdit
                            ? () => _deleteSchedule(schedule.id!)
                            : null,
                      );
                    },
                  ),
          ),
        ],
      ),

      // FAB to add schedule for selected day - Admin only
      floatingActionButton: RoleService().canEdit
          ? FloatingActionButton.extended(
              onPressed: () async {
                final dateStr =
                    '${_selectedDay!.day}/${_selectedDay!.month}/${_selectedDay!.year}';
                await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) =>
                        AddEditScheduleScreen(initialDate: dateStr),
                  ),
                );
                _loadData();
              },
              icon: Icon(Icons.add),
              label: Text('Thêm lịch'),
            )
          : null,
    );
  }
}
