import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../models/schedule.dart';
import '../utils/storage_adapter.dart';
import '../utils/app_theme.dart';

class StatisticsScreen extends StatefulWidget {
  const StatisticsScreen({super.key});

  @override
  State<StatisticsScreen> createState() => _StatisticsScreenState();
}

class _StatisticsScreenState extends State<StatisticsScreen>
    with SingleTickerProviderStateMixin {
  final storage = StorageAdapter();
  Map<SubjectCategory, int> _categoryStats = {};
  int _totalSchedules = 0;
  late AnimationController _animationController;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    );
    _animation = CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    );
    _loadStatistics();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  Future<void> _loadStatistics() async {
    final stats = await storage.getCategoryStatistics();
    final schedules = await storage.getSchedules();
    setState(() {
      _categoryStats = stats;
      _totalSchedules = schedules.length;
    });
    _animationController.forward();
  }

  List<PieChartSectionData> _getPieChartSections() {
    if (_totalSchedules == 0) return [];

    return _categoryStats.entries.where((e) => e.value > 0).map((entry) {
      final percentage = (entry.value / _totalSchedules * 100);
      return PieChartSectionData(
        color: entry.key.color,
        value: entry.value.toDouble(),
        title: '${percentage.toStringAsFixed(0)}%',
        radius: 100,
        titleStyle: AppTheme.bodyMedium.copyWith(
          color: Colors.white,
          fontWeight: FontWeight.bold,
        ),
      );
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          // Enhanced Gradient Header
          SliverAppBar(
            expandedHeight: 120,
            floating: false,
            pinned: true,
            elevation: 0,
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      AppTheme.accentColor,
                      AppTheme.successColor.withOpacity(0.8),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: AppTheme.accentColor.withOpacity(0.3),
                      blurRadius: 12,
                      offset: Offset(0, 4),
                    )
                  ],
                ),
                child: SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.all(AppTheme.spacingL),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Text(
                          'Thống Kê',
                          style: AppTheme.h2.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                          ),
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

          // Content
          _totalSchedules == 0
              ? SliverFillRemaining(
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.bar_chart,
                          size: 80,
                          color: Colors.grey.shade400,
                        ),
                        SizedBox(height: AppTheme.spacingL),
                        Text(
                          'Chưa có dữ liệu',
                          style: AppTheme.h3.copyWith(
                            color: Colors.grey.shade600,
                          ),
                        ),
                        SizedBox(height: AppTheme.spacingS),
                        Text(
                          'Thêm lịch học để xem thống kê',
                          style: AppTheme.bodyMedium.copyWith(
                            color: Colors.grey.shade500,
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              : SliverPadding(
                  padding: const EdgeInsets.all(AppTheme.spacingL),
                  sliver: SliverList(
                    delegate: SliverChildListDelegate([
                      // Total Card
                      Container(
                        padding: EdgeInsets.all(AppTheme.spacingXL),
                        decoration: BoxDecoration(
                          color: AppTheme.primaryColor,
                          borderRadius: BorderRadius.circular(AppTheme.radiusL),
                          boxShadow: AppTheme.cardShadow,
                        ),
                        child: Column(
                          children: [
                            Icon(Icons.school, size: 48, color: Colors.white),
                            SizedBox(height: AppTheme.spacingM),
                            Text(
                              'Tổng số môn học',
                              style: AppTheme.bodyLarge.copyWith(
                                color: Colors.white.withOpacity(0.9),
                              ),
                            ),
                            SizedBox(height: AppTheme.spacingS),
                            AnimatedBuilder(
                              animation: _animation,
                              builder: (context, child) {
                                return Text(
                                  '${(_totalSchedules * _animation.value).toInt()}',
                                  style: AppTheme.h1.copyWith(
                                    color: Colors.white,
                                    fontSize: 56,
                                  ),
                                );
                              },
                            ),
                          ],
                        ),
                      ),

                      SizedBox(height: AppTheme.spacingXL),

                      // Pie Chart
                      Text(
                        'Phân bố theo ngành',
                        style: AppTheme.h3.copyWith(
                          color: isDark
                              ? AppTheme.darkText
                              : AppTheme.lightText,
                        ),
                      ),
                      SizedBox(height: AppTheme.spacingL),

                      Container(
                        height: 250,
                        padding: EdgeInsets.all(AppTheme.spacingL),
                        decoration: BoxDecoration(
                          color: isDark ? AppTheme.darkCard : Colors.white,
                          borderRadius: BorderRadius.circular(AppTheme.radiusL),
                          boxShadow: AppTheme.cardShadow,
                        ),
                        child: AnimatedBuilder(
                          animation: _animation,
                          builder: (context, child) {
                            return PieChart(
                              PieChartData(
                                sections: _getPieChartSections(),
                                sectionsSpace: 2,
                                centerSpaceRadius: 40,
                                startDegreeOffset: -90,
                                pieTouchData: PieTouchData(
                                  touchCallback:
                                      (FlTouchEvent event, pieTouchResponse) {},
                                ),
                              ),
                            );
                          },
                        ),
                      ),

                      SizedBox(height: AppTheme.spacingXL),

                      // Category Breakdown
                      Text(
                        'Chi tiết theo ngành',
                        style: AppTheme.h3.copyWith(
                          color: isDark
                              ? AppTheme.darkText
                              : AppTheme.lightText,
                        ),
                      ),
                      SizedBox(height: AppTheme.spacingL),

                      ...SubjectCategory.values.map((category) {
                        final count = _categoryStats[category] ?? 0;
                        if (count == 0) return SizedBox.shrink();

                        final percentage = _totalSchedules > 0
                            ? (count / _totalSchedules * 100).toStringAsFixed(1)
                            : '0.0';

                        return Container(
                          margin: EdgeInsets.only(bottom: AppTheme.spacingM),
                          padding: EdgeInsets.all(AppTheme.spacingL),
                          decoration: BoxDecoration(
                            color: isDark ? AppTheme.darkCard : Colors.white,
                            borderRadius: BorderRadius.circular(
                              AppTheme.radiusM,
                            ),
                            boxShadow: AppTheme.cardShadow,
                            border: Border(
                              left: BorderSide(color: category.color, width: 4),
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Container(
                                    width: 40,
                                    height: 40,
                                    decoration: BoxDecoration(
                                      gradient: LinearGradient(
                                        colors: [
                                          category.color.withOpacity(0.2),
                                          category.color.withOpacity(0.1),
                                        ],
                                      ),
                                      borderRadius: BorderRadius.circular(
                                        AppTheme.radiusS,
                                      ),
                                    ),
                                    child: Icon(
                                      Icons.school,
                                      color: category.color,
                                      size: 20,
                                    ),
                                  ),
                                  SizedBox(width: AppTheme.spacingM),
                                  Expanded(
                                    child: Text(
                                      category.displayName,
                                      style: AppTheme.h4.copyWith(
                                        color: isDark
                                            ? AppTheme.darkText
                                            : AppTheme.lightText,
                                      ),
                                    ),
                                  ),
                                  Text(
                                    '$count môn',
                                    style: AppTheme.h4.copyWith(
                                      color: category.color,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                              SizedBox(height: AppTheme.spacingM),
                              AnimatedBuilder(
                                animation: _animation,
                                builder: (context, child) {
                                  return Stack(
                                    children: [
                                      Container(
                                        height: 8,
                                        decoration: BoxDecoration(
                                          color: Colors.grey.shade200,
                                          borderRadius: BorderRadius.circular(
                                            AppTheme.radiusS,
                                          ),
                                        ),
                                      ),
                                      FractionallySizedBox(
                                        widthFactor: _totalSchedules > 0
                                            ? (count / _totalSchedules) *
                                                  _animation.value
                                            : 0,
                                        child: Container(
                                          height: 8,
                                          decoration: BoxDecoration(
                                            gradient: LinearGradient(
                                              colors: [
                                                category.color,
                                                category.color.withOpacity(0.7),
                                              ],
                                            ),
                                            borderRadius: BorderRadius.circular(
                                              AppTheme.radiusS,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  );
                                },
                              ),
                              SizedBox(height: AppTheme.spacingS),
                              Text(
                                '$percentage% của tổng số',
                                style: AppTheme.caption.copyWith(
                                  color: isDark
                                      ? AppTheme.darkTextSecondary
                                      : AppTheme.lightTextSecondary,
                                ),
                              ),
                            ],
                          ),
                        );
                      }),

                      SizedBox(height: AppTheme.spacingXL),

                      // Summary Card
                      Container(
                        padding: EdgeInsets.all(AppTheme.spacingL),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              AppTheme.successColor.withOpacity(0.1),
                              AppTheme.successColor.withOpacity(0.05),
                            ],
                          ),
                          borderRadius: BorderRadius.circular(AppTheme.radiusM),
                          border: Border.all(
                            color: AppTheme.successColor.withOpacity(0.3),
                            width: 1,
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(
                                  Icons.info_outline,
                                  color: AppTheme.successColor,
                                ),
                                SizedBox(width: AppTheme.spacingS),
                                Text(
                                  'Thông tin thêm',
                                  style: AppTheme.h4.copyWith(
                                    color: AppTheme.successColor,
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(height: AppTheme.spacingM),
                            _buildInfoRow(
                              'Ngành có nhiều môn nhất',
                              _getMostPopularCategory(),
                              isDark,
                            ),
                            SizedBox(height: AppTheme.spacingS),
                            _buildInfoRow(
                              'Số ngành đang học',
                              '${_categoryStats.entries.where((e) => e.value > 0).length}/${SubjectCategory.values.length}',
                              isDark,
                            ),
                          ],
                        ),
                      ),

                      SizedBox(height: AppTheme.spacingXL),
                    ]),
                  ),
                ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value, bool isDark) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: AppTheme.bodyMedium.copyWith(
            color: isDark
                ? AppTheme.darkTextSecondary
                : AppTheme.lightTextSecondary,
          ),
        ),
        Text(
          value,
          style: AppTheme.bodyMedium.copyWith(
            color: AppTheme.successColor,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  String _getMostPopularCategory() {
    if (_categoryStats.isEmpty) return 'Không có';

    final maxEntry = _categoryStats.entries.reduce(
      (a, b) => a.value > b.value ? a : b,
    );

    if (maxEntry.value == 0) return 'Không có';

    return '${maxEntry.key.displayName} (${maxEntry.value})';
  }
}
