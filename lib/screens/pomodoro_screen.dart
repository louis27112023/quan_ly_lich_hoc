import 'dart:async';
import 'package:flutter/material.dart';
import 'dart:math' as math;
import '../models/study_session.dart';
import '../database/db_helper.dart';
import '../utils/storage_adapter.dart';
import '../utils/app_theme.dart';
import '../utils/auth_service.dart';

class PomodoroScreen extends StatefulWidget {
  const PomodoroScreen({super.key});

  @override
  State<PomodoroScreen> createState() => _PomodoroScreenState();
}

class _PomodoroScreenState extends State<PomodoroScreen>
    with TickerProviderStateMixin {
  final _dbHelper = DatabaseHelper();
  final _storage = StorageAdapter();
  final _auth = AuthService();

  SessionType _currentType = SessionType.focus;
  int _totalSeconds = 25 * 60;
  int _remainingSeconds = 25 * 60;
  bool _isRunning = false;
  Timer? _timer;
  int _completedSessions = 0;
  int _todayMinutes = 0;
  String _selectedSubject = 'Chung';
  DateTime? _sessionStartTime;
  List<String> _subjectList = ['Chung'];

  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    );
    _pulseAnimation = Tween<double>(begin: 1.0, end: 1.05).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
    _pulseController.repeat(reverse: true);
    _loadTodayStats();
    _loadSubjects();
  }

  void _loadSubjects() async {
    final schedules = await _storage.getSchedules();
    final subjects = schedules.map((s) => s.title).toSet().toList();
    if (mounted) {
      setState(() {
        _subjectList = ['Chung', ...subjects];
        if (!_subjectList.contains(_selectedSubject)) {
          _selectedSubject = 'Chung';
        }
      });
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _pulseController.dispose();
    super.dispose();
  }

  void _loadTodayStats() async {
    final uid = _auth.uid;
    final minutes = await _dbHelper.getTotalStudyMinutesToday(userId: uid);
    final sessions = await _dbHelper.getTodayStudySessions(userId: uid);
    if (mounted) {
      setState(() {
        _todayMinutes = minutes;
        _completedSessions = sessions
            .where((s) => s.type == SessionType.focus)
            .length;
      });
    }
  }

  void _selectMode(SessionType type) {
    if (_isRunning) return;
    setState(() {
      _currentType = type;
      _totalSeconds = type.defaultMinutes * 60;
      _remainingSeconds = _totalSeconds;
    });
  }

  void _toggleTimer() {
    if (_isRunning) {
      _pauseTimer();
    } else {
      _startTimer();
    }
  }

  void _startTimer() {
    _sessionStartTime ??= DateTime.now();
    setState(() => _isRunning = true);
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_remainingSeconds > 0) {
        setState(() => _remainingSeconds--);
      } else {
        _onTimerComplete();
      }
    });
  }

  void _pauseTimer() {
    _timer?.cancel();
    setState(() => _isRunning = false);
  }

  void _resetTimer() {
    _timer?.cancel();
    setState(() {
      _isRunning = false;
      _remainingSeconds = _totalSeconds;
      _sessionStartTime = null;
    });
  }

  void _onTimerComplete() async {
    _timer?.cancel();
    setState(() => _isRunning = false);

    // Save session to database
    if (_sessionStartTime != null) {
      final session = StudySession(
        subjectName: _selectedSubject,
        startTime: _sessionStartTime!,
        endTime: DateTime.now(),
        durationMinutes: _currentType.defaultMinutes,
        type: _currentType,
        userId: _auth.uid,
      );
      await _dbHelper.insertStudySession(session);
      _loadTodayStats();
    }

    _sessionStartTime = null;

    // Auto-switch mode
    if (_currentType == SessionType.focus) {
      setState(() => _completedSessions++);
      if (_completedSessions % 4 == 0) {
        _selectMode(SessionType.longBreak);
      } else {
        _selectMode(SessionType.shortBreak);
      }
    } else {
      _selectMode(SessionType.focus);
    }

    // Show completion dialog
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Hoàn thành phiên ${_currentType == SessionType.focus ? "nghỉ" : "học"}!',
          ),
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 3),
        ),
      );
    }
  }

  String _formatTime(int seconds) {
    final minutes = seconds ~/ 60;
    final secs = seconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${secs.toString().padLeft(2, '0')}';
  }

  double get _progress => _totalSeconds > 0
      ? (_totalSeconds - _remainingSeconds) / _totalSeconds
      : 0;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    Color timerColor;
    switch (_currentType) {
      case SessionType.focus:
        timerColor = const Color(0xFF4CAF50);
        break;
      case SessionType.shortBreak:
        timerColor = const Color(0xFFFF9800);
        break;
      case SessionType.longBreak:
        timerColor = const Color(0xFF2196F3);
        break;
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('⏱️ Pomodoro Timer'),
        backgroundColor: timerColor,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              timerColor.withOpacity(0.15),
              isDark ? AppTheme.darkBackground : AppTheme.lightBackground,
            ],
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                // Mode Selector Tabs
                _buildModeSelector(isDark, timerColor),
                const SizedBox(height: 30),

                // Subject Selector
                _buildSubjectSelector(isDark),
                const SizedBox(height: 30),

                // Timer Circle
                _buildTimerCircle(timerColor, isDark),
                const SizedBox(height: 30),

                // Control Buttons
                _buildControls(timerColor),
                const SizedBox(height: 30),

                // Today's Stats
                _buildTodayStats(isDark, timerColor),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildModeSelector(bool isDark, Color activeColor) {
    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppTheme.darkCard : Colors.white,
        borderRadius: BorderRadius.circular(AppTheme.radiusM),
        boxShadow: isDark ? [] : AppTheme.cardShadow,
      ),
      padding: const EdgeInsets.all(4),
      child: Row(
        children: SessionType.values.map((type) {
          final isActive = type == _currentType;
          return Expanded(
            child: GestureDetector(
              onTap: () => _selectMode(type),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(vertical: 12),
                decoration: BoxDecoration(
                  color: isActive ? activeColor : Colors.transparent,
                  borderRadius: BorderRadius.circular(AppTheme.radiusS),
                ),
                child: Column(
                  children: [
                    Text(
                      type.displayName,
                      style: AppTheme.bodySmall.copyWith(
                        color: isActive
                            ? Colors.white
                            : (isDark
                                  ? AppTheme.darkTextSecondary
                                  : AppTheme.lightTextSecondary),
                        fontWeight: isActive
                            ? FontWeight.w700
                            : FontWeight.normal,
                      ),
                    ),
                    Text(
                      '${type.defaultMinutes} phút',
                      style: TextStyle(
                        fontSize: 10,
                        color: isActive
                            ? Colors.white70
                            : (isDark
                                  ? AppTheme.darkTextSecondary
                                  : AppTheme.lightTextSecondary),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildSubjectSelector(bool isDark) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      decoration: BoxDecoration(
        color: isDark ? AppTheme.darkCard : Colors.white,
        borderRadius: BorderRadius.circular(AppTheme.radiusS),
        boxShadow: isDark ? [] : AppTheme.cardShadow,
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: _selectedSubject,
          isExpanded: true,
          icon: Icon(Icons.arrow_drop_down, color: AppTheme.primaryColor),
          items: _subjectList
              .map((s) => DropdownMenuItem(value: s, child: Text('📖 $s')))
              .toList(),
          onChanged: (v) => setState(() => _selectedSubject = v ?? 'Chung'),
        ),
      ),
    );
  }

  Widget _buildTimerCircle(Color color, bool isDark) {
    return ScaleTransition(
      scale: _isRunning ? _pulseAnimation : const AlwaysStoppedAnimation(1.0),
      child: SizedBox(
        width: 260,
        height: 260,
        child: Stack(
          alignment: Alignment.center,
          children: [
            // Background circle
            SizedBox(
              width: 260,
              height: 260,
              child: CustomPaint(
                painter: _TimerPainter(
                  progress: _progress,
                  color: color,
                  backgroundColor: isDark
                      ? Colors.white.withOpacity(0.1)
                      : Colors.grey.withOpacity(0.15),
                ),
              ),
            ),
            // Time display
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  _formatTime(_remainingSeconds),
                  style: TextStyle(
                    fontSize: 56,
                    fontWeight: FontWeight.w300,
                    color: isDark ? Colors.white : Colors.black87,
                    letterSpacing: 4,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  _currentType.displayName,
                  style: AppTheme.bodyMedium.copyWith(
                    color: color,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildControls(Color color) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        // Reset button
        IconButton(
          onPressed: _resetTimer,
          icon: const Icon(Icons.replay_rounded),
          iconSize: 32,
          color: Colors.grey,
        ),
        const SizedBox(width: 20),
        // Play/Pause button
        GestureDetector(
          onTap: _toggleTimer,
          child: Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: color.withOpacity(0.4),
                  blurRadius: 16,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Icon(
              _isRunning ? Icons.pause_rounded : Icons.play_arrow_rounded,
              size: 40,
              color: Colors.white,
            ),
          ),
        ),
        const SizedBox(width: 20),
        // Skip button
        IconButton(
          onPressed: () {
            _timer?.cancel();
            setState(() {
              _isRunning = false;
              _remainingSeconds = 0;
            });
            _onTimerComplete();
          },
          icon: const Icon(Icons.skip_next_rounded),
          iconSize: 32,
          color: Colors.grey,
        ),
      ],
    );
  }

  Widget _buildTodayStats(bool isDark, Color color) {
    final hours = _todayMinutes ~/ 60;
    final mins = _todayMinutes % 60;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isDark ? AppTheme.darkCard : Colors.white,
        borderRadius: BorderRadius.circular(AppTheme.radiusM),
        boxShadow: isDark ? [] : AppTheme.cardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Hôm nay',
            style: AppTheme.bodyMedium.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              _buildStatItem(
                icon: Icons.timer_outlined,
                value: hours > 0 ? '${hours}h ${mins}m' : '${mins}m',
                label: 'Thời gian học',
                color: const Color(0xFF4CAF50),
                isDark: isDark,
              ),
              const SizedBox(width: 16),
              _buildStatItem(
                icon: Icons.check_circle_outline,
                value: '$_completedSessions',
                label: 'Phiên hoàn thành',
                color: const Color(0xFFFF9800),
                isDark: isDark,
              ),
              const SizedBox(width: 16),
              _buildStatItem(
                icon: Icons.local_fire_department,
                value: '${(_completedSessions * 25)}',
                label: 'Phút tập trung',
                color: const Color(0xFFF44336),
                isDark: isDark,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem({
    required IconData icon,
    required String value,
    required String label,
    required Color color,
    required bool isDark,
  }) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(AppTheme.radiusS),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 24),
            const SizedBox(height: 6),
            Text(
              value,
              style: AppTheme.bodyMedium.copyWith(
                fontWeight: FontWeight.w700,
                color: color,
              ),
            ),
            Text(
              label,
              style: TextStyle(
                fontSize: 10,
                color: isDark
                    ? AppTheme.darkTextSecondary
                    : AppTheme.lightTextSecondary,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

// Custom Painter for circular timer progress
class _TimerPainter extends CustomPainter {
  final double progress;
  final Color color;
  final Color backgroundColor;

  _TimerPainter({
    required this.progress,
    required this.color,
    required this.backgroundColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 12;

    // Background circle
    final bgPaint = Paint()
      ..color = backgroundColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 10
      ..strokeCap = StrokeCap.round;
    canvas.drawCircle(center, radius, bgPaint);

    // Progress arc
    final progressPaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 10
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2,
      2 * math.pi * progress,
      false,
      progressPaint,
    );

    // Glow dot at progress tip
    if (progress > 0) {
      final angle = -math.pi / 2 + 2 * math.pi * progress;
      final dotCenter = Offset(
        center.dx + radius * math.cos(angle),
        center.dy + radius * math.sin(angle),
      );
      final glowPaint = Paint()
        ..color = color.withOpacity(0.5)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8);
      canvas.drawCircle(dotCenter, 6, glowPaint);
      canvas.drawCircle(dotCenter, 4, Paint()..color = Colors.white);
    }
  }

  @override
  bool shouldRepaint(covariant _TimerPainter oldDelegate) =>
      oldDelegate.progress != progress;
}
