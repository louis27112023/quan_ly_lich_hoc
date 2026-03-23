import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/schedule.dart';
import '../utils/storage_adapter.dart';
import '../utils/app_theme.dart';
import 'schedule_detail_screen.dart';

class TimetableScreen extends StatefulWidget {
  const TimetableScreen({super.key});

  @override
  State<TimetableScreen> createState() => _TimetableScreenState();
}

class _TimetableScreenState extends State<TimetableScreen> {
  final storage = StorageAdapter();
  List<Schedule> _schedules = [];
  DateTime _currentWeekStart = _getWeekStart(DateTime.now());

  static DateTime _getWeekStart(DateTime date) {
    final weekday = date.weekday; // 1=Monday
    return DateTime(date.year, date.month, date.day - (weekday - 1));
  }

  final List<String> _dayLabels = ['T2', 'T3', 'T4', 'T5', 'T6', 'T7', 'CN'];
  final List<int> _hours = List.generate(15, (i) => i + 7); // 7:00 - 21:00

  @override
  void initState() {
    super.initState();
    _loadSchedules();
  }

  void _loadSchedules() async {
    final data = await storage.getSchedules();
    if (mounted) {
      setState(() => _schedules = data);
    }
  }

  void _previousWeek() {
    setState(() {
      _currentWeekStart = _currentWeekStart.subtract(const Duration(days: 7));
    });
  }

  void _nextWeek() {
    setState(() {
      _currentWeekStart = _currentWeekStart.add(const Duration(days: 7));
    });
  }

  void _goToToday() {
    setState(() {
      _currentWeekStart = _getWeekStart(DateTime.now());
    });
  }

  // Get schedules for a specific day column
  List<Schedule> _getSchedulesForDay(int dayIndex) {
    final dayDate = _currentWeekStart.add(Duration(days: dayIndex));
    final dateStr = '${dayDate.day}/${dayDate.month}/${dayDate.year}';

    return _schedules.where((s) {
      if (s.date == dateStr) return true;
      // Also check recurring schedules
      if (s.recurrenceType == RecurrenceType.daily) return true;
      if (s.recurrenceType == RecurrenceType.weekly) {
        return s.recurrenceDays.contains(dayIndex + 1);
      }
      return false;
    }).toList();
  }

  int? _parseHour(String time) {
    try {
      final parts = time.split(':');
      return int.parse(parts[0]);
    } catch (e) {
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final today = DateTime.now();
    final isCurrentWeek = _currentWeekStart.isAtSameMomentAs(
      _getWeekStart(today),
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('Thời Khóa Biểu'),
        backgroundColor: AppTheme.primaryDark,
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          if (!isCurrentWeek)
            TextButton(
              onPressed: _goToToday,
              child: const Text(
                'Hôm nay',
                style: TextStyle(color: Colors.white),
              ),
            ),
        ],
      ),
      body: Column(
        children: [
          // Week Navigator
          _buildWeekNavigator(isDark),

          // Timetable Grid
          Expanded(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: SizedBox(
                width: 650, // 50px time col + 7*85px day cols
                child: Column(
                  children: [
                    // Day Headers
                    _buildDayHeaders(isDark),
                    // Grid
                    Expanded(
                      child: SingleChildScrollView(child: _buildGrid(isDark)),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWeekNavigator(bool isDark) {
    final endOfWeek = _currentWeekStart.add(const Duration(days: 6));
    final weekLabel =
        '${DateFormat('dd/MM').format(_currentWeekStart)} - ${DateFormat('dd/MM').format(endOfWeek)}';

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      color: const Color(0xFF673AB7).withOpacity(0.05),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
            onPressed: _previousWeek,
            icon: const Icon(Icons.chevron_left),
          ),
          Text(
            'Tuần: $weekLabel',
            style: AppTheme.bodyMedium.copyWith(fontWeight: FontWeight.w600),
          ),
          IconButton(
            onPressed: _nextWeek,
            icon: const Icon(Icons.chevron_right),
          ),
        ],
      ),
    );
  }

  Widget _buildDayHeaders(bool isDark) {
    final today = DateTime.now();

    return Row(
      children: [
        // Time column header
        Container(
          width: 50,
          height: 50,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: isDark ? AppTheme.darkCard : Colors.grey[100],
            border: Border.all(color: Colors.grey.withOpacity(0.2)),
          ),
          child: const Icon(Icons.access_time, size: 16, color: Colors.grey),
        ),
        // Day columns
        ...List.generate(7, (i) {
          final dayDate = _currentWeekStart.add(Duration(days: i));
          final isToday =
              dayDate.day == today.day &&
              dayDate.month == today.month &&
              dayDate.year == today.year;

          return Expanded(
            child: Container(
              height: 50,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: isToday
                    ? const Color(0xFF673AB7).withOpacity(0.15)
                    : (isDark ? AppTheme.darkCard : Colors.grey[100]),
                border: Border.all(color: Colors.grey.withOpacity(0.2)),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    _dayLabels[i],
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: isToday ? FontWeight.w800 : FontWeight.w600,
                      color: isToday ? const Color(0xFF673AB7) : null,
                    ),
                  ),
                  Text(
                    '${dayDate.day}',
                    style: TextStyle(
                      fontSize: 11,
                      color: isToday ? const Color(0xFF673AB7) : Colors.grey,
                    ),
                  ),
                ],
              ),
            ),
          );
        }),
      ],
    );
  }

  Widget _buildGrid(bool isDark) {
    return Column(
      children: _hours.map((hour) {
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Time label
            Container(
              width: 50,
              height: 60,
              alignment: Alignment.topCenter,
              padding: const EdgeInsets.only(top: 4),
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey.withOpacity(0.15)),
              ),
              child: Text(
                '${hour.toString().padLeft(2, '0')}:00',
                style: TextStyle(fontSize: 10, color: Colors.grey[500]),
              ),
            ),
            // Day cells
            ...List.generate(7, (dayIndex) {
              final daySchedules = _getSchedulesForDay(dayIndex);
              final cellSchedules = daySchedules.where((s) {
                final h = _parseHour(s.time);
                return h != null && h == hour;
              }).toList();

              return Expanded(
                child: GestureDetector(
                  onTap: cellSchedules.isNotEmpty
                      ? () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => ScheduleDetailScreen(
                                schedule: cellSchedules.first,
                              ),
                            ),
                          );
                        }
                      : null,
                  child: Container(
                    height: 60,
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey.withOpacity(0.1)),
                      color: cellSchedules.isNotEmpty
                          ? cellSchedules.first.category.color.withOpacity(0.2)
                          : null,
                    ),
                    child: cellSchedules.isNotEmpty
                        ? Padding(
                            padding: const EdgeInsets.all(2),
                            child: Container(
                              padding: const EdgeInsets.all(3),
                              decoration: BoxDecoration(
                                color: cellSchedules.first.category.color
                                    .withOpacity(0.85),
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Text(
                                cellSchedules.first.title,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 9,
                                  fontWeight: FontWeight.w600,
                                ),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          )
                        : null,
                  ),
                ),
              );
            }),
          ],
        );
      }).toList(),
    );
  }
}
