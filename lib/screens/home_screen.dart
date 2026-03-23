import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/schedule.dart';
import '../utils/storage_adapter.dart';
import '../utils/sample_data_helper.dart';
import '../utils/app_theme.dart';
import '../utils/role_service.dart';
import '../utils/notification_service.dart';
import '../utils/notification_preferences_helper.dart';
import '../widgets/category_chip.dart';
import '../widgets/upcoming_schedule_banner.dart';
import 'add_edit_schedule_screen.dart';
import 'calendar_screen.dart';
import 'schedule_detail_screen.dart';
import 'settings_screen.dart';
import 'statistics_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with TickerProviderStateMixin {
  final storage = StorageAdapter();
  List<Schedule> _schedules = [];
  List<Schedule> _filteredSchedules = [];
  final _searchController = TextEditingController();
  final String _sortBy = 'date';
  SubjectCategory? _filterCategory;
  late AnimationController _listAnimationController;

  @override
  void initState() {
    super.initState();
    _listAnimationController = AnimationController(
      duration: const Duration(milliseconds: 400),
      vsync: this,
    );
    _loadData();
  }

  @override
  void dispose() {
    _searchController.dispose();
    _listAnimationController.dispose();
    super.dispose();
  }

  void _loadData() async {
    final data = await storage.getSchedules();

    // Only auto-generate sample data for Admin (not students)
    // Students should see only schedules matching their assigned majors
    if (data.length < 5 && RoleService().isAdmin) {
      await storage.deleteAllSchedules();
      await SampleDataHelper.generateSampleData();
      final newData = await storage.getSchedules();
      setState(() {
        _schedules = newData;
        _applyFilters();
      });
      _listAnimationController.forward();

      // Lên lịch notification
      await _scheduleAllNotifications();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Đã tải 15 lịch học mẫu'),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } else {
      setState(() {
        _schedules = data;
        _applyFilters();
      });
      _listAnimationController.forward();

      // Lên lịch notification
      await _scheduleAllNotifications();
    }
  }

  Future<void> _scheduleAllNotifications() async {
    final notificationEnabled =
        await NotificationPreferencesHelper.isNotificationEnabled();
    if (!notificationEnabled) return;

    final minutesBefore =
        await NotificationPreferencesHelper.getMinutesBefore();
    final notificationService = NotificationService();

    for (final schedule in _schedules) {
      await notificationService.scheduleNotification(
        schedule: schedule,
        minutesBefore: minutesBefore,
      );
    }
  }

  void _applyFilters() {
    List<Schedule> filtered = _schedules;

    if (_filterCategory != null) {
      filtered = filtered.where((s) => s.category == _filterCategory).toList();
    }

    if (_searchController.text.isNotEmpty) {
      final query = _searchController.text.toLowerCase();
      filtered = filtered
          .where(
            (schedule) =>
                schedule.title.toLowerCase().contains(query) ||
                schedule.description.toLowerCase().contains(query),
          )
          .toList();
    }

    // Sort
    if (_sortBy == 'date') {
      filtered.sort((a, b) {
        final dateA = DateFormat('d/M/yyyy').parse(a.date);
        final dateB = DateFormat('d/M/yyyy').parse(b.date);
        return dateA.compareTo(dateB);
      });
    } else {
      filtered.sort((a, b) => a.title.compareTo(b.title));
    }

    setState(() {
      _filteredSchedules = filtered;
    });
  }

  void _deleteSchedule(int id) async {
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

  Map<SubjectCategory, int> _getCategoryCounts() {
    Map<SubjectCategory, int> counts = {};
    for (var category in SubjectCategory.values) {
      counts[category] = _schedules.where((s) => s.category == category).length;
    }
    return counts;
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final categoryCounts = _getCategoryCounts();
    final totalCount = _schedules.length;

    return Scaffold(
      appBar: PreferredSize(
        preferredSize: Size.fromHeight(80),
        child: Material(
          elevation: 0,
          child: Container(
            decoration: BoxDecoration(
              color: AppTheme.primaryDark,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.15),
                  blurRadius: 4,
                  offset: Offset(0, 2),
                ),
              ],
            ),
            child: SafeArea(
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: AppTheme.spacingM,
                  vertical: AppTheme.spacingS,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            'Lịch Học',
                            style: AppTheme.h2.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          Text(
                            '$totalCount môn học',
                            style: AppTheme.bodySmall.copyWith(
                              color: Colors.white.withOpacity(0.8),
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: Icon(
                        Icons.calendar_month_outlined,
                        color: Colors.white,
                      ),
                      tooltip: 'Lịch',
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const CalendarScreen(),
                          ),
                        );
                      },
                    ),
                    IconButton(
                      icon: Icon(Icons.bar_chart_rounded, color: Colors.white),
                      tooltip: 'Thống kê',
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const StatisticsScreen(),
                          ),
                        );
                      },
                    ),
                    IconButton(
                      icon: Icon(Icons.settings_outlined, color: Colors.white),
                      tooltip: 'Cài đặt',
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const SettingsScreen(),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
      body: Column(
        children: [
          // Enhanced Search Bar
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppTheme.spacingM,
              AppTheme.spacingM,
              AppTheme.spacingM,
              AppTheme.spacingS,
            ),
            child: Container(
              decoration: BoxDecoration(
                boxShadow: [
                  BoxShadow(
                    color: AppTheme.primaryColor.withOpacity(0.15),
                    blurRadius: 8,
                    offset: Offset(0, 2),
                  ),
                ],
              ),
              child: TextField(
                controller: _searchController,
                onChanged: (value) => _applyFilters(),
                decoration: InputDecoration(
                  hintText: 'Tìm kiếm môn học...',
                  prefixIcon: Padding(
                    padding: EdgeInsets.only(
                      left: AppTheme.spacingM,
                      right: AppTheme.spacingS,
                    ),
                    child: Icon(
                      Icons.search_outlined,
                      color: AppTheme.primaryColor,
                    ),
                  ),
                  prefixIconConstraints: BoxConstraints(
                    minWidth: 0,
                    minHeight: 0,
                  ),
                  suffixIcon: _searchController.text.isNotEmpty
                      ? Padding(
                          padding: EdgeInsets.only(right: AppTheme.spacingS),
                          child: IconButton(
                            icon: Icon(Icons.clear_outlined, size: 20),
                            onPressed: () {
                              _searchController.clear();
                              _applyFilters();
                            },
                          ),
                        )
                      : null,
                  contentPadding: EdgeInsets.symmetric(
                    horizontal: AppTheme.spacingM,
                    vertical: AppTheme.spacingM,
                  ),
                  filled: true,
                  fillColor: isDark ? AppTheme.darkCard : Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppTheme.radiusM),
                    borderSide: BorderSide.none,
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppTheme.radiusM),
                    borderSide: BorderSide(
                      color: isDark
                          ? AppTheme.darkBorder
                          : AppTheme.lightBorder,
                      width: 1,
                    ),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppTheme.radiusM),
                    borderSide: BorderSide(
                      color: AppTheme.primaryColor,
                      width: 2,
                    ),
                  ),
                  hintStyle: AppTheme.bodyMedium.copyWith(
                    color: isDark
                        ? AppTheme.darkTextSecondary
                        : AppTheme.lightTextSecondary,
                  ),
                ),
              ),
            ),
          ),

          // Category Filters
          if (totalCount > 0)
            SizedBox(
              height: 44,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: EdgeInsets.symmetric(horizontal: AppTheme.spacingM),
                children: [
                  CategoryChip(
                    category: null,
                    count: totalCount,
                    isSelected: _filterCategory == null,
                    onTap: () {
                      setState(() => _filterCategory = null);
                      _applyFilters();
                    },
                  ),
                  SizedBox(width: AppTheme.spacingS),
                  ...SubjectCategory.values.map((category) {
                    final count = categoryCounts[category] ?? 0;
                    if (count == 0) return SizedBox.shrink();
                    return Padding(
                      padding: EdgeInsets.only(right: AppTheme.spacingS),
                      child: CategoryChip(
                        category: category,
                        count: count,
                        isSelected: _filterCategory == category,
                        onTap: () {
                          setState(() => _filterCategory = category);
                          _applyFilters();
                        },
                      ),
                    );
                  }),
                ],
              ),
            ),

          // Upcoming Schedule Banner
          UpcomingScheduleBanner(
            schedules: _schedules,
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const CalendarScreen()),
              );
            },
          ),

          SizedBox(height: AppTheme.spacingS),

          // Schedule List - Grouped by Category
          Expanded(
            child: _filteredSchedules.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.event_note_outlined,
                          size: 64,
                          color: isDark
                              ? AppTheme.darkTextSecondary
                              : AppTheme.lightTextSecondary,
                        ),
                        SizedBox(height: AppTheme.spacingL),
                        Text(
                          'Chưa có lịch học',
                          style: AppTheme.h3.copyWith(
                            color: isDark
                                ? AppTheme.darkTextSecondary
                                : AppTheme.lightTextSecondary,
                          ),
                        ),
                        SizedBox(height: AppTheme.spacingS),
                        Text(
                          'Nhấn nút + để thêm lịch học mới',
                          style: AppTheme.bodyMedium.copyWith(
                            color: isDark
                                ? AppTheme.darkTextSecondary
                                : AppTheme.lightTextSecondary,
                          ),
                        ),
                      ],
                    ),
                  )
                : ListView(
                    padding: EdgeInsets.symmetric(
                      horizontal: AppTheme.spacingM,
                    ),
                    children: _buildGroupedSchedules(isDark),
                  ),
          ),
        ],
      ),

      // Enhanced FAB - Admin only
      floatingActionButton: RoleService().canEdit
          ? FloatingActionButton.extended(
              onPressed: () async {
                await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const AddEditScheduleScreen(),
                  ),
                );
                _loadData();
              },
              backgroundColor: AppTheme.primaryColor,
              foregroundColor: Colors.white,
              elevation: 8,
              icon: Icon(Icons.add_rounded, size: 26),
              label: Text(
                'Thêm lịch',
                style: AppTheme.bodyMedium.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
            )
          : null,
    );
  }

  // Build grouped schedule sections by category
  List<Widget> _buildGroupedSchedules(bool isDark) {
    // Group schedules by category
    final Map<SubjectCategory, List<Schedule>> grouped = {};
    for (var schedule in _filteredSchedules) {
      grouped.putIfAbsent(schedule.category, () => []);
      grouped[schedule.category]!.add(schedule);
    }

    // Sort each group by date
    for (var list in grouped.values) {
      list.sort((a, b) {
        try {
          final dateA = DateFormat('d/M/yyyy').parse(a.date);
          final dateB = DateFormat('d/M/yyyy').parse(b.date);
          return dateA.compareTo(dateB);
        } catch (e) {
          return 0;
        }
      });
    }

    return grouped.entries.map((entry) {
      final category = entry.key;
      final schedules = entry.value;

      return Container(
        margin: EdgeInsets.only(bottom: AppTheme.spacingS),
        decoration: BoxDecoration(
          color: isDark ? AppTheme.darkCard : AppTheme.lightCard,
          borderRadius: BorderRadius.circular(AppTheme.radiusM),
          border: Border.all(
            color: isDark ? AppTheme.darkBorder : AppTheme.lightBorder,
          ),
          boxShadow: isDark ? [] : AppTheme.cardShadow,
        ),
        child: Theme(
          data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
          child: ExpansionTile(
            leading: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: category.color.withOpacity(0.15),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Center(
                child: Icon(
                  _getCategoryIcon(category),
                  color: category.color,
                  size: 20,
                ),
              ),
            ),
            title: Text(
              category.displayName,
              style: AppTheme.bodyMedium.copyWith(
                fontWeight: FontWeight.w700,
                color: isDark ? AppTheme.darkText : AppTheme.lightText,
              ),
            ),
            subtitle: Text(
              '${schedules.length} môn học',
              style: AppTheme.bodySmall.copyWith(
                color: isDark
                    ? AppTheme.darkTextSecondary
                    : AppTheme.lightTextSecondary,
              ),
            ),
            childrenPadding: EdgeInsets.only(
              left: AppTheme.spacingS,
              right: AppTheme.spacingS,
              bottom: AppTheme.spacingS,
            ),
            children: schedules.map((schedule) {
              return _buildCompactScheduleItem(schedule, isDark);
            }).toList(),
          ),
        ),
      );
    }).toList();
  }

  // Compact schedule item inside a grouped section
  Widget _buildCompactScheduleItem(Schedule schedule, bool isDark) {
    return Container(
      margin: EdgeInsets.only(bottom: 4),
      decoration: BoxDecoration(
        color: isDark
            ? Colors.white.withOpacity(0.05)
            : Colors.grey.withOpacity(0.06),
        borderRadius: BorderRadius.circular(AppTheme.radiusS),
      ),
      child: ListTile(
        dense: true,
        visualDensity: VisualDensity.compact,
        contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 2),
        leading: Container(
          padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: AppTheme.primaryColor.withOpacity(0.1),
            borderRadius: BorderRadius.circular(6),
          ),
          child: Text(
            schedule.time,
            style: AppTheme.bodySmall.copyWith(
              color: AppTheme.primaryColor,
              fontWeight: FontWeight.w600,
              fontSize: 12,
            ),
          ),
        ),
        title: Text(
          schedule.title,
          style: AppTheme.bodyMedium.copyWith(
            color: isDark ? AppTheme.darkText : AppTheme.lightText,
            fontWeight: FontWeight.w500,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        subtitle: Text(
          schedule.date,
          style: AppTheme.bodySmall.copyWith(
            color: isDark
                ? AppTheme.darkTextSecondary
                : AppTheme.lightTextSecondary,
            fontSize: 11,
          ),
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (schedule.isRecurring)
              Padding(
                padding: EdgeInsets.only(right: 4),
                child: Icon(
                  Icons.repeat,
                  size: 14,
                  color: AppTheme.accentColor,
                ),
              ),
            if (schedule.hasIncompleteHomework)
              Padding(
                padding: EdgeInsets.only(right: 4),
                child: Icon(
                  Icons.assignment_outlined,
                  size: 14,
                  color: Colors.orange,
                ),
              ),
            if (RoleService().canEdit)
              PopupMenuButton<String>(
                iconSize: 18,
                padding: EdgeInsets.zero,
                icon: Icon(
                  Icons.more_vert,
                  size: 18,
                  color: isDark
                      ? AppTheme.darkTextSecondary
                      : AppTheme.lightTextSecondary,
                ),
                onSelected: (value) {
                  if (value == 'delete') {
                    _deleteSchedule(schedule.id!);
                  }
                },
                itemBuilder: (context) => [
                  PopupMenuItem(
                    value: 'delete',
                    child: Row(
                      children: [
                        Icon(Icons.delete_outline, size: 18, color: Colors.red),
                        SizedBox(width: 8),
                        Text('Xóa'),
                      ],
                    ),
                  ),
                ],
              ),
          ],
        ),
        onTap: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => ScheduleDetailScreen(schedule: schedule),
            ),
          );
          _loadData();
        },
      ),
    );
  }

  // Get icon for each category
  IconData _getCategoryIcon(SubjectCategory category) {
    switch (category) {
      case SubjectCategory.technology:
        return Icons.computer;
      case SubjectCategory.business:
        return Icons.business;
      case SubjectCategory.medical:
        return Icons.medical_services;
      case SubjectCategory.arts:
        return Icons.palette;
      case SubjectCategory.science:
        return Icons.science;
      case SubjectCategory.language:
        return Icons.translate;
      case SubjectCategory.other:
        return Icons.more_horiz;
    }
  }
}
