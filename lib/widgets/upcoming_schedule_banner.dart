import 'package:flutter/material.dart';
import '../models/schedule.dart';
import '../utils/app_theme.dart';

/// Widget hiển thị lịch học sắp tới/hôm nay
class UpcomingScheduleBanner extends StatelessWidget {
  final List<Schedule> schedules;
  final VoidCallback onTap;

  const UpcomingScheduleBanner({
    super.key,
    required this.schedules,
    required this.onTap,
  });

  // Lấy lịch học của hôm nay
  List<Schedule> _getTodaySchedules() {
    final today = DateTime.now();
    final todayStr = '${today.day}/${today.month}/${today.year}';
    return schedules
        .where((s) => s.date == todayStr)
        .toList()
      ..sort((a, b) => a.time.compareTo(b.time));
  }

  // Lấy lịch học sắp tới (trong 7 ngày tới)
  List<Schedule> _getUpcomingSchedules() {
    final today = DateTime.now();
    final nextWeek = today.add(Duration(days: 7));

    return schedules.where((s) {
      try {
        final parts = s.date.split('/');
        if (parts.length != 3) return false;
        final scheduleDate = DateTime(
          int.parse(parts[2]),
          int.parse(parts[1]),
          int.parse(parts[0]),
        );
        return scheduleDate.isAfter(today) && scheduleDate.isBefore(nextWeek);
      } catch (e) {
        return false;
      }
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final todaySchedules = _getTodaySchedules();
    final upcomingSchedules = _getUpcomingSchedules();

    // Ưu tiên hiển thị lịch hôm nay, nếu không có thì hiển thị sắp tới
    final hasToday = todaySchedules.isNotEmpty;
    final displaySchedules =
        hasToday ? todaySchedules.take(2).toList() : upcomingSchedules.take(2).toList();

    if (displaySchedules.isEmpty) {
      return SizedBox.shrink();
    }

    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppTheme.spacingM,
        vertical: AppTheme.spacingS,
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppTheme.radiusM),
        child: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                AppTheme.warningColor.withOpacity(0.15),
                AppTheme.primaryColor.withOpacity(0.1),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            border: Border.all(
              color: AppTheme.warningColor.withOpacity(0.3),
              width: 1.5,
            ),
            borderRadius: BorderRadius.circular(AppTheme.radiusM),
            boxShadow: [
              BoxShadow(
                color: AppTheme.warningColor.withOpacity(0.08),
                blurRadius: 8,
                offset: Offset(0, 2),
              )
            ],
          ),
          padding: const EdgeInsets.all(AppTheme.spacingM),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Row(
                children: [
                  Icon(
                    hasToday ? Icons.schedule : Icons.event_note,
                    color: AppTheme.warningColor,
                    size: 24,
                  ),
                  const SizedBox(width: AppTheme.spacingS),
                  Text(
                    hasToday ? 'Lịch học hôm nay' : 'Lịch học sắp tới',
                    style: AppTheme.h4.copyWith(
                      color: AppTheme.warningColor,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const Spacer(),
                  Icon(
                    Icons.arrow_forward_ios,
                    size: 14,
                    color: isDark
                        ? AppTheme.darkTextSecondary
                        : AppTheme.lightTextSecondary,
                  ),
                ],
              ),
              const SizedBox(height: AppTheme.spacingM),

              // Schedule list
              ...displaySchedules.asMap().entries.map((e) {
                final index = e.key;
                final schedule = e.value;
                return Column(
                  children: [
                    Row(
                      children: [
                        // Time
                        SizedBox(
                          width: 50,
                          child: Text(
                            schedule.time,
                            style: AppTheme.bodyMedium.copyWith(
                              fontWeight: FontWeight.w600,
                              color: isDark
                                  ? AppTheme.darkText
                                  : AppTheme.lightText,
                            ),
                          ),
                        ),
                        const SizedBox(width: AppTheme.spacingM),

                        // Content
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                schedule.title,
                                style: AppTheme.bodyMedium.copyWith(
                                  color: isDark
                                      ? AppTheme.darkText
                                      : AppTheme.lightText,
                                  fontWeight: FontWeight.w500,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 2),
                              Text(
                                schedule.category.displayName,
                                style: AppTheme.caption.copyWith(
                                  color: schedule.category.color,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ),

                        // Category color dot
                        Container(
                          width: 8,
                          height: 8,
                          decoration: BoxDecoration(
                            color: schedule.category.color,
                            shape: BoxShape.circle,
                          ),
                        ),
                      ],
                    ),
                    if (index < displaySchedules.length - 1) ...[
                      const SizedBox(height: AppTheme.spacingM),
                      Divider(
                        height: 0,
                        color: isDark
                            ? AppTheme.darkBorder
                            : AppTheme.lightBorder,
                      ),
                      const SizedBox(height: AppTheme.spacingM),
                    ]
                  ],
                );
              }),

              // Show more indicator
              if (!hasToday && upcomingSchedules.length > 2) ...[
                const SizedBox(height: AppTheme.spacingM),
                Center(
                  child: Text(
                    '+${upcomingSchedules.length - 2} lịch học khác',
                    style: AppTheme.caption.copyWith(
                      color: isDark
                          ? AppTheme.darkTextSecondary
                          : AppTheme.lightTextSecondary,
                    ),
                  ),
                ),
              ] else if (hasToday && todaySchedules.length > 2) ...[
                const SizedBox(height: AppTheme.spacingM),
                Center(
                  child: Text(
                    '+${todaySchedules.length - 2} lịch học khác hôm nay',
                    style: AppTheme.caption.copyWith(
                      color: isDark
                          ? AppTheme.darkTextSecondary
                          : AppTheme.lightTextSecondary,
                    ),
                  ),
                ),
              ]
            ],
          ),
        ),
      ),
    );
  }
}
