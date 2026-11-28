import 'package:flutter/material.dart';

import '../core/constants/app_colors.dart';
import '../core/services/check_in_service.dart';
import '../models/check_in.dart';
import '../core/services/assessment_service.dart';

/// Layout breakpoints
/// - mobile : < 720    -> single column
/// - tablet : 720-1079 -> single column (max 820px wide), wider grids
/// - desktop: >= 1080  -> two columns
class _Bp {
  static const double tablet = 720;
  static const double desktop = 1080;
  static const double maxWidth = 1280;
  static const double tabletMaxWidth = 820;

}


class InsightsScreen extends StatefulWidget {
  final VoidCallback onBackToHome;

  const InsightsScreen({
    super.key,
    required this.onBackToHome,
  });

  @override
  State<InsightsScreen> createState() => _InsightsScreenState();
}

class _InsightsScreenState extends State<InsightsScreen> {
  // ============================================================
  // COLORS
  // ============================================================

  // Alert colors (same as the Sign Up screen)
  static const Color _alertSuccess = AppColors.mint;
  static const Color _alertError = Color(0xFFC96F5C);

  // ============================================================
  // STATE
  // ============================================================

  int _selectedPeriod = 0;

  List<CheckIn> _checkIns = [];
  bool _isLoadingCheckIns = true;
  Map<String, dynamic>? _predictiveRiskAnalysis;
  bool _isLoadingPredictiveRisk = true;
  String? _predictiveRiskError;

  List<Map<String, dynamic>> _allAssessmentResults = [];
  bool _isLoadingAllAssessmentResults = true;
  String? _allAssessmentResultsError;

  String? _checkInError;

  final List<String> _periods = [
    '7 Days',
    '30 Days',
    '3 Months',
  ];

  // ============================================================
  // PERIOD HELPERS
  // ============================================================

  DateTime _periodStart() {
    final now = DateTime.now();

    switch (_selectedPeriod) {
      case 0:
        return now.subtract(const Duration(days: 7));
      case 1:
        return now.subtract(const Duration(days: 30));
      default:
        return now.subtract(const Duration(days: 90));
    }
  }

  /// Check-ins inside the selected period, oldest first.
  List<CheckIn> _periodCheckIns() {
    final start = _periodStart();

    return _checkIns
        .where((checkIn) => !checkIn.createdAt.isBefore(start))
        .toList()
      ..sort((a, b) => a.createdAt.compareTo(b.createdAt));
  }

  // ============================================================
  // INSIGHTS FROM CHECK-INS
  // ============================================================

  _InsightsData _buildInsightsFromCheckIns() {
    final periodCheckIns = _periodCheckIns();

    if (periodCheckIns.isEmpty) {
      return _insightsData[_selectedPeriod];
    }

    final moodAverage = periodCheckIns
        .map((checkIn) => _moodToValue(checkIn.mood))
        .reduce((a, b) => a + b) /
        periodCheckIns.length;

    final energyAverage = periodCheckIns
        .map((checkIn) => checkIn.energyLevel.toDouble())
        .reduce((a, b) => a + b) /
        periodCheckIns.length;

    final sleepAverage = periodCheckIns
        .map((checkIn) => checkIn.sleepQuality.toDouble())
        .reduce((a, b) => a + b) /
        periodCheckIns.length;

    final score = (moodAverage + energyAverage + sleepAverage) / 3;

    double overallScoreChange = 0;

    if (periodCheckIns.length >= 2) {
      final firstCheckIn = periodCheckIns.first;
      final lastCheckIn = periodCheckIns.last;

      final firstScore = (_moodToValue(firstCheckIn.mood) +
          firstCheckIn.energyLevel +
          firstCheckIn.sleepQuality) /
          3;

      final lastScore = (_moodToValue(lastCheckIn.mood) +
          lastCheckIn.energyLevel +
          lastCheckIn.sleepQuality) /
          3;

      overallScoreChange = lastScore - firstScore;
    }

    final moodValues =
    periodCheckIns.map((checkIn) => _moodToValue(checkIn.mood)).toList();

    final energyValues = periodCheckIns
        .map((checkIn) => checkIn.energyLevel.toDouble())
        .toList();

    final chartLabels = periodCheckIns.map((checkIn) {
      final date = checkIn.createdAt;

      if (_selectedPeriod == 0) {
        const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
        return days[date.weekday - 1];
      }

      if (_selectedPeriod == 1) {
        return '${date.day}';
      }

      return _monthName(date.month);
    }).toList();

    final emotionCounts = <String, int>{};

    for (final checkIn in periodCheckIns) {
      for (final emotion in checkIn.emotions) {
        emotionCounts[emotion] = (emotionCounts[emotion] ?? 0) + 1;
      }
    }

    final totalEmotionSelections = emotionCounts.values.fold(
      0,
          (sum, value) => sum + value,
    );

    final sortedEmotions = emotionCounts.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    final emotions = sortedEmotions.take(4).map((entry) {
      final percentage = totalEmotionSelections == 0
          ? 0.0
          : entry.value / totalEmotionSelections;

      return _EmotionData(
        name: entry.key,
        value: percentage,
        icon: _emotionIcon(entry.key),
        negative: _isNegativeEmotion(entry.key),
      );
    }).toList();

    while (emotions.length < 4) {
      emotions.add(
        const _EmotionData(
          name: 'No data',
          value: 0,
          icon: Icons.remove_circle_outline,
        ),
      );
    }

    final streak = _calculateStreak();

    return _InsightsData(
      score: score,
      change: overallScoreChange >= 0
          ? '+${overallScoreChange.toStringAsFixed(1)}'
          : overallScoreChange.toStringAsFixed(1),
      mood: moodAverage,
      energy: energyAverage,
      sleep: sleepAverage,
      scoreMessage: _scoreMessage(score),
      chartLabels: chartLabels,
      moodValues: moodValues,
      energyValues: energyValues,
      emotions: emotions,
      insightTitle: _insightTitle(score),
      insightText: _insightText(moodAverage, energyAverage, sleepAverage),
      streak: streak,
      streakGoal: _selectedPeriod == 0
          ? 7
          : _selectedPeriod == 1
          ? 30
          : 90,
      streakMessage: _streakMessage(streak),
      streakDays: _buildStreakDays(),
      streakLabels: _buildStreakLabels(),
    );
  }

  double _moodToValue(String mood) {
    switch (mood.toLowerCase()) {
      case 'low':
        return 2.0;
      case 'okay':
        return 4.0;
      case 'neutral':
        return 5.0;
      case 'good':
        return 7.0;
      case 'great':
        return 9.0;
      default:
        return 5.0;
    }
  }

  String _monthName(int month) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];

    return months[month - 1];
  }

  IconData _emotionIcon(String emotion) {
    switch (emotion.toLowerCase()) {
      case 'calm':
        return Icons.spa_outlined;
      case 'happy':
        return Icons.sentiment_satisfied_alt_outlined;
      case 'motivated':
        return Icons.rocket_launch_outlined;
      case 'anxious':
        return Icons.psychology_outlined;
      case 'sad':
        return Icons.sentiment_dissatisfied_outlined;
      case 'stressed':
        return Icons.warning_amber_outlined;
      case 'angry':
        return Icons.mood_bad_outlined;
      case 'lonely':
        return Icons.person_outline;
      case 'overwhelmed':
        return Icons.psychology_alt_outlined;
      case 'hopeful':
        return Icons.wb_sunny_outlined;
      default:
        return Icons.mood_outlined;
    }
  }

  bool _isNegativeEmotion(String emotion) {
    const negativeEmotions = {
      'anxious',
      'sad',
      'stressed',
      'angry',
      'lonely',
      'overwhelmed',
    };

    return negativeEmotions.contains(emotion.toLowerCase());
  }

  String _scoreMessage(double score) {
    if (score >= 8) {
      return 'Your recent wellbeing has been strong.';
    }

    if (score >= 6) {
      return 'Your recent wellbeing is looking steady.';
    }

    if (score >= 4) {
      return 'Your wellbeing has some room for care and attention.';
    }

    return 'Your recent check-ins suggest you may need some extra care.';
  }

  String _insightTitle(double score) {
    if (score >= 8) {
      return 'You’re building a positive pattern';
    }

    if (score >= 6) {
      return 'Your patterns are becoming clearer';
    }

    if (score >= 4) {
      return 'Your check-ins reveal useful patterns';
    }

    return 'Your check-ins are worth paying attention to';
  }

  String _insightText(double mood, double energy, double sleep) {
    if (energy >= 7 && sleep >= 7) {
      return 'Your recent check-ins show that your energy and sleep '
          'have been relatively strong. Keep making space for rest '
          'and activities that help you feel balanced.';
    }

    if (sleep < 5) {
      return 'Your recent sleep ratings have been lower. Giving '
          'yourself more opportunities for rest may help support '
          'your overall wellbeing.';
    }

    if (energy < 5) {
      return 'Your recent energy ratings have been lower. Small '
          'breaks, rest, and manageable activities may help you '
          'take care of yourself.';
    }

    return 'Your check-ins are helping reveal how your mood, '
        'energy, and sleep relate over time.';
  }

  String _streakMessage(int streak) {
    if (streak == 0) {
      return 'Start checking in to build your streak';
    }

    if (streak == 1) {
      return 'Keep checking in tomorrow';
    }

    return 'Keep checking in to build your streak';
  }

  int _calculateStreak() {
    if (_checkIns.isEmpty) {
      return 0;
    }

    final dates = _checkIns
        .map(
          (checkIn) => DateTime(
        checkIn.createdAt.year,
        checkIn.createdAt.month,
        checkIn.createdAt.day,
      ),
    )
        .toSet()
        .toList()
      ..sort((a, b) => b.compareTo(a));

    if (dates.isEmpty) {
      return 0;
    }

    final today = DateTime(
      DateTime.now().year,
      DateTime.now().month,
      DateTime.now().day,
    );

    // If the user has not checked in today, start from yesterday.
    DateTime currentDate;

    if (dates.first == today) {
      currentDate = today;
    } else if (dates.first == today.subtract(const Duration(days: 1))) {
      currentDate = today.subtract(const Duration(days: 1));
    } else {
      return 0;
    }

    int streak = 0;

    for (final date in dates) {
      if (date == currentDate) {
        streak++;
        currentDate = currentDate.subtract(const Duration(days: 1));
      } else if (date.isBefore(currentDate)) {
        break;
      }
    }

    return streak;
  }

  List<bool> _buildStreakDays() {
    final now = DateTime.now();
    const numberOfDays = 7;

    final today = DateTime(now.year, now.month, now.day);

    final checkInDates = _checkIns
        .map(
          (checkIn) => DateTime(
        checkIn.createdAt.year,
        checkIn.createdAt.month,
        checkIn.createdAt.day,
      ),
    )
        .toSet();

    return List.generate(numberOfDays, (index) {
      final date = today.subtract(Duration(days: numberOfDays - 1 - index));

      return checkInDates.contains(date);
    });
  }

  List<String> _buildStreakLabels() {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    return List.generate(7, (index) {
      final date = today.subtract(Duration(days: 6 - index));

      if (_selectedPeriod == 0) {
        const days = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
        return days[date.weekday - 1];
      }

      if (_selectedPeriod == 1) {
        return '${date.day}';
      }

      return _monthName(date.month);
    });
  }

  // ============================================================
  // PERIOD DATA (sample data shown until real check-ins exist)
  // ============================================================

  final List<_InsightsData> _insightsData = [
    // 7 DAYS
    _InsightsData(
      score: 7.4,
      change: '+8%',
      mood: 7.4,
      energy: 6.8,
      sleep: 7.1,
      scoreMessage: 'Your wellbeing score is looking positive.',
      chartLabels: ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'],
      moodValues: [5.8, 6.7, 6.2, 7.5, 7.1, 8.0, 8.3],
      energyValues: [5.2, 5.9, 6.6, 6.1, 6.9, 7.2, 7.4],
      emotions: [
        _EmotionData(
          name: 'Calm',
          value: 0.82,
          icon: Icons.spa_outlined,
        ),
        _EmotionData(
          name: 'Happy',
          value: 0.68,
          icon: Icons.sentiment_satisfied_alt_outlined,
        ),
        _EmotionData(
          name: 'Motivated',
          value: 0.56,
          icon: Icons.rocket_launch_outlined,
        ),
        _EmotionData(
          name: 'Anxious',
          value: 0.38,
          icon: Icons.psychology_outlined,
          negative: true,
        ),
      ],
      insightTitle: 'You’re finding your balance',
      insightText: 'Your mood has been more positive on days when your '
          'energy and sleep are higher. Keep giving yourself time '
          'to rest and recharge.',
      streak: 6,
      streakGoal: 7,
      streakMessage: 'Keep checking in to build your streak',
      streakDays: [true, true, true, true, false, true, true],
      streakLabels: ['M', 'T', 'W', 'T', 'F', 'S', 'S'],
    ),

    // 30 DAYS
    _InsightsData(
      score: 7.1,
      change: '+5%',
      mood: 7.1,
      energy: 6.5,
      sleep: 6.9,
      scoreMessage: 'Your overall wellbeing has remained fairly steady.',
      chartLabels: ['1', '5', '10', '15', '20', '25', '30'],
      moodValues: [6.1, 6.4, 6.8, 7.0, 6.7, 7.4, 7.6],
      energyValues: [5.8, 6.0, 6.2, 6.4, 6.1, 6.8, 7.0],
      emotions: [
        _EmotionData(
          name: 'Calm',
          value: 0.76,
          icon: Icons.spa_outlined,
        ),
        _EmotionData(
          name: 'Happy',
          value: 0.64,
          icon: Icons.sentiment_satisfied_alt_outlined,
        ),
        _EmotionData(
          name: 'Motivated',
          value: 0.51,
          icon: Icons.rocket_launch_outlined,
        ),
        _EmotionData(
          name: 'Anxious',
          value: 0.44,
          icon: Icons.psychology_outlined,
          negative: true,
        ),
      ],
      insightTitle: 'Your patterns are becoming clearer',
      insightText: 'Across the last 30 days, calmer days have appeared '
          'more often when your energy and sleep were higher. '
          'Your overall pattern has stayed relatively consistent.',
      streak: 18,
      streakGoal: 30,
      streakMessage: 'You have checked in regularly this month',
      streakDays: [true, true, true, false, true, true, true],
      streakLabels: ['1', '5', '10', '15', '20', '25', '30'],
    ),

    // 3 MONTHS
    _InsightsData(
      score: 7.6,
      change: '+11%',
      mood: 7.6,
      energy: 7.0,
      sleep: 7.3,
      scoreMessage:
      'Your longer-term wellbeing pattern is trending positively.',
      chartLabels: ['Jul', 'Mid Jul', 'Aug', 'Mid Aug', 'Sep', 'Now'],
      moodValues: [6.2, 6.5, 6.9, 7.1, 7.5, 8.0],
      energyValues: [5.7, 6.1, 6.4, 6.6, 6.9, 7.2],
      emotions: [
        _EmotionData(
          name: 'Calm',
          value: 0.84,
          icon: Icons.spa_outlined,
        ),
        _EmotionData(
          name: 'Happy',
          value: 0.72,
          icon: Icons.sentiment_satisfied_alt_outlined,
        ),
        _EmotionData(
          name: 'Motivated',
          value: 0.63,
          icon: Icons.rocket_launch_outlined,
        ),
        _EmotionData(
          name: 'Anxious',
          value: 0.31,
          icon: Icons.psychology_outlined,
          negative: true,
        ),
      ],
      insightTitle: 'Your longer-term pattern is improving',
      insightText: 'Looking across three months, your wellbeing scores '
          'show gradual improvement. Positive emotions have '
          'become more frequent while anxious feelings appear '
          'less often in your recent check-ins.',
      streak: 42,
      streakGoal: 60,
      streakMessage: 'You have built a consistent long-term check-in habit',
      streakDays: [true, true, true, true, true, true, false],
      streakLabels: ['W1', 'W2', 'W3', 'W4', 'W5', 'W6', 'W7'],
    ),
  ];

  _InsightsData get _currentData {
    if (_checkIns.isEmpty) {
      return _insightsData[_selectedPeriod];
    }

    return _buildInsightsFromCheckIns();
  }

  // ============================================================
  // LOADING
  // ============================================================

  @override
  void initState() {
    super.initState();

    _loadCheckIns();
    _loadPredictiveRiskAnalysis();
    _loadAllAssessmentResults();
  }

  Future<void> _loadCheckIns() async {
    try {
      final checkIns = await CheckInService.getCheckIns();

      if (!mounted) return;

      setState(() {
        _checkIns = checkIns;
        _isLoadingCheckIns = false;
        _checkInError = null;
      });
    } catch (error) {
      if (!mounted) return;

      setState(() {
        _isLoadingCheckIns = false;
        _checkInError = error.toString();
      });

      _toast('Unable to load your check-ins.', isError: true);
    }
  }

  Future<void> _loadAllAssessmentResults() async {
    if (!mounted) return;

    setState(() {
      _isLoadingAllAssessmentResults = true;
      _allAssessmentResultsError = null;
    });

    try {
      final results = await AssessmentService.fetchAllAssessmentResults();

      if (!mounted) return;

      setState(() {
        _allAssessmentResults = results;
        _isLoadingAllAssessmentResults = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _allAssessmentResultsError =
        'Unable to load assessment results. Please try again.';
        _isLoadingAllAssessmentResults = false;
      });
    }
  }

  Future<void> _loadPredictiveRiskAnalysis() async {
    if (!mounted) return;

    setState(() {
      _isLoadingPredictiveRisk = true;
      _predictiveRiskError = null;
    });

    try {
      final result = await AssessmentService.fetchPredictiveRiskAnalysis();

      if (!mounted) return;

      setState(() {
        _predictiveRiskAnalysis = result;
        _isLoadingPredictiveRisk = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _predictiveRiskError = e.toString();
        _isLoadingPredictiveRisk = false;
      });
    }
  }

  /// Manual refresh buttons: reload, then confirm with an alert.
  Future<void> _refreshRiskAnalysis() async {
    await _loadPredictiveRiskAnalysis();

    if (!mounted) return;

    if (_predictiveRiskError == null) {
      _toast('Risk analysis updated.');
    } else {
      _toast('Unable to refresh the risk analysis.', isError: true);
    }
  }

  Future<void> _refreshAssessmentResults() async {
    await _loadAllAssessmentResults();

    if (!mounted) return;

    if (_allAssessmentResultsError == null) {
      _toast('Assessment results updated.');
    } else {
      _toast('Unable to refresh assessment results.', isError: true);
    }
  }

  // ============================================================
  // ALERTS (same style as the Sign Up screen)
  // ============================================================

  void _toast(String message, {bool isError = false}) {
    if (!mounted) return;

    final color = isError ? _alertError : _alertSuccess;
    final isWide = MediaQuery.of(context).size.width > 600;

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Row(
            children: [
              Icon(
                isError
                    ? Icons.error_outline_rounded
                    : Icons.check_circle_rounded,
                color: Colors.white,
                size: 22,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  message,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                  ),
                ),
              ),
            ],
          ),
          backgroundColor: color,
          behavior: SnackBarBehavior.floating,
          elevation: 4,
          // SnackBar does not allow width and margin together.
          width: isWide ? 420 : null,
          margin: isWide ? null : const EdgeInsets.all(16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: BorderSide(color: color, width: 1),
          ),
        ),
      );
  }

  // ============================================================
  // SMALL UI HELPERS
  // ============================================================

  String _cap(String s) =>
      s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);

  Widget _card({
    required Widget child,
    EdgeInsets padding = const EdgeInsets.all(18),
    Color color = Colors.white,
    double radius = 22,
    Color? borderColor,
  }) {
    return Container(
      width: double.infinity,
      padding: padding,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: borderColor ?? AppColors.borderMint),
      ),
      child: child,
    );
  }

  Widget _iconBox(
      IconData icon, {
        double size = 42,
        double iconSize = 21,
        Color iconColor = AppColors.mint,
        Color? background,
      }) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: background ?? AppColors.lightMint,
        borderRadius: BorderRadius.circular(size * 0.3),
      ),
      child: Icon(icon, color: iconColor, size: iconSize),
    );
  }

  Widget _section({
    required String title,
    required String subtitle,
    required Widget child,
    double top = 28,
  }) {
    return Padding(
      padding: EdgeInsets.only(top: top),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: AppColors.textDark,
              fontSize: 18,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.2,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            subtitle,
            style: const TextStyle(
              color: Colors.black45,
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 14),
          child,
        ],
      ),
    );
  }

  String get _moodSubtitle => _selectedPeriod == 0
      ? 'See how your mood has changed this week'
      : _selectedPeriod == 1
      ? 'See how your mood has changed this month'
      : 'See how your mood has changed over time';

  // ============================================================
  // BUILD
  // ============================================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        // Hides scrollbars on this screen (scrolling still works).
        child: ScrollConfiguration(
          behavior: ScrollConfiguration.of(context).copyWith(
            scrollbars: false,
          ),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final w = constraints.maxWidth;
              final isDesktop = w >= _Bp.desktop;
              final hPad = w >= _Bp.tablet ? 32.0 : 20.0;
              final contentMax =
              isDesktop ? _Bp.maxWidth : _Bp.tabletMaxWidth;

              return Column(
                children: [
                  // Fixed header with the mint line underneath.
                  _buildHeader(hPad, contentMax, isDesktop),
                  Expanded(
                    child: SingleChildScrollView(
                      physics: const BouncingScrollPhysics(),
                      child: Align(
                        alignment: Alignment.topCenter,
                        child: ConstrainedBox(
                          constraints: BoxConstraints(maxWidth: contentMax),
                          child: Padding(
                            padding: EdgeInsets.fromLTRB(hPad, 22, hPad, 44),
                            child: isDesktop
                                ? _buildDesktopBody()
                                : _buildStackedBody(),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  /// Phones & tablets: one column, original order.
  Widget _buildStackedBody() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildPeriodSelector(),
        const SizedBox(height: 18),
        _buildOverviewCard(),
        _section(
          title: 'Your mood pattern',
          subtitle: _moodSubtitle,
          child: _buildMoodChart(),
        ),
        _section(
          title: 'Wellbeing overview',
          subtitle: 'Your recent check-in patterns',
          child: _buildWellbeingGrid(),
        ),
        _section(
          title: 'Predictive risk analysis',
          subtitle: 'A supportive overview based on your assessment results',
          child: _buildPredictiveRiskCard(),
        ),
        _section(
          title: 'All assessment results',
          subtitle: 'Your latest results across all seven assessments',
          child: _buildAllAssessmentResultsCard(),
        ),
        _section(
          title: 'What you’ve been feeling',
          subtitle: 'Emotions appearing in your check-ins',
          child: _buildEmotionCard(),
        ),
        _section(
          title: 'MindMate insight',
          subtitle: 'A little reflection based on your check-ins',
          child: _buildInsightCard(),
        ),
        _section(
          title: 'Your milestones',
          subtitle: 'Small steps worth celebrating',
          child: _buildMilestonesCard(),
        ),
        _section(
          title: 'Your wellbeing streak',
          subtitle: 'Small steps add up',
          child: _buildStreakCard(),
        ),
      ],
    );
  }

  /// Desktop web: two balanced columns.
  Widget _buildDesktopBody() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          flex: 6,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildOverviewCard(),
              _section(
                title: 'Your mood pattern',
                subtitle: _moodSubtitle,
                child: _buildMoodChart(),
              ),
              _section(
                title: 'Wellbeing overview',
                subtitle: 'Your recent check-in patterns',
                child: _buildWellbeingGrid(),
              ),
              _section(
                title: 'What you’ve been feeling',
                subtitle: 'Emotions appearing in your check-ins',
                child: _buildEmotionCard(),
              ),
              _section(
                title: 'MindMate insight',
                subtitle: 'A little reflection based on your check-ins',
                child: _buildInsightCard(),
              ),
              _section(
                title: 'Your wellbeing streak',
                subtitle: 'Small steps add up',
                child: _buildStreakCard(),
              ),
            ],
          ),
        ),
        const SizedBox(width: 28),
        Expanded(
          flex: 5,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _section(
                top: 0,
                title: 'Predictive risk analysis',
                subtitle:
                'A supportive overview based on your assessment results',
                child: _buildPredictiveRiskCard(),
              ),
              _section(
                title: 'All assessment results',
                subtitle: 'Your latest results across all seven assessments',
                child: _buildAllAssessmentResultsCard(),
              ),
              _section(
                title: 'Your milestones',
                subtitle: 'Small steps worth celebrating',
                child: _buildMilestonesCard(),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ============================================================
  // HEADER (no back button, mint line below)
  // ============================================================

  Widget _buildHeader(double hPad, double contentMax, bool isDesktop) {
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: contentMax),
        child: Padding(
          padding: EdgeInsets.fromLTRB(hPad, 16, hPad, 0),
          child: Column(
            children: [
              Row(
                children: [
                  // Back button: mobile & tablet only (same as Check-in screen)
                  if (!isDesktop) ...[
                    _buildBackButton(),
                    const SizedBox(width: 14),
                  ],
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Your Insights',
                          style: TextStyle(
                            color: AppColors.textDark,
                            fontSize: 21,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.3,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          _isLoadingCheckIns
                              ? 'Loading check-ins...'
                              : _checkInError != null
                              ? 'Check-ins unavailable right now'
                              : '${_checkIns.length} check-in${_checkIns.length == 1 ? '' : 's'} recorded',
                          style: const TextStyle(
                            color: Colors.black54,
                            fontSize: 12.5,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (isDesktop) ...[
                    const SizedBox(width: 20),
                    SizedBox(
                      width: 340,
                      child: _buildPeriodSelector(),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 14),
              Container(
                height: 1.5,
                width: double.infinity,
                color: AppColors.mint.withValues(alpha: 0.55),
              ),
            ],
          ),
        ),
      ),
    );
  }


  Widget _buildBackButton() {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          onTap: widget.onBackToHome,
          borderRadius: BorderRadius.circular(14),
          child: Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.borderMint),
            ),
            child: const Icon(
              Icons.arrow_back_ios_new_rounded,
              color: AppColors.navy,
              size: 18,
            ),
          ),
        ),
      ),
    );
  }

  // ============================================================
  // PERIOD SELECTOR
  // ============================================================

  Widget _buildPeriodSelector() {
    return Container(
      height: 46,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.lightMint,
        borderRadius: BorderRadius.circular(15),
      ),
      child: Row(
        children: List.generate(_periods.length, (index) {
          final selected = _selectedPeriod == index;

          return Expanded(
            child: MouseRegion(
              cursor: SystemMouseCursors.click,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () {
                  if (_selectedPeriod == index) return;

                  setState(() {
                    _selectedPeriod = index;
                  });
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 220),
                  decoration: BoxDecoration(
                    color: selected ? Colors.white : Colors.transparent,
                    borderRadius: BorderRadius.circular(11),
                    boxShadow: selected
                        ? [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.05),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ]
                        : null,
                  ),
                  alignment: Alignment.center,
                  child: AnimatedDefaultTextStyle(
                    duration: const Duration(milliseconds: 180),
                    style: TextStyle(
                      color: selected ? AppColors.navy : Colors.black54,
                      fontSize: 12.5,
                      fontWeight:
                      selected ? FontWeight.w700 : FontWeight.w500,
                    ),
                    child: Text(_periods[index]),
                  ),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }

  // ============================================================
  // OVERVIEW CARD
  // ============================================================

  // Replace the whole existing `_buildOverviewCard()` method in
// insights_screen.dart with this one. Nothing else needs to change.

  Widget _buildOverviewCard() {
    final data = _currentData;

    // Negative change gets a down arrow and a soft coral colour.
    final isNegative = data.change.startsWith('-');
    final changeColor = isNegative ? const Color(0xFFE6A18A) : AppColors.mint;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            AppColors.navy,
            Color(0xFF294253),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppColors.navy.withValues(alpha: 0.12),
            blurRadius: 22,
            offset: const Offset(0, 8),
          ),
        ],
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
                  color: AppColors.mint.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.insights_rounded,
                  color: AppColors.mint,
                  size: 21,
                ),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Text(
                  'Overall wellbeing',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: changeColor.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      isNegative
                          ? Icons.trending_down_rounded
                          : Icons.trending_up_rounded,
                      color: changeColor,
                      size: 14,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      data.change,
                      style: TextStyle(
                        color: changeColor,
                        fontSize: 11.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 22),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                data.score.toStringAsFixed(1),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 44,
                  fontWeight: FontWeight.w800,
                  height: 1,
                ),
              ),
              const SizedBox(width: 8),
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Text(
                  '/ 10',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.5),
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            data.scoreMessage,
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.7),
              fontSize: 12.5,
            ),
          ),
          const SizedBox(height: 18),
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: LinearProgressIndicator(
              value: (data.score / 10).clamp(0.0, 1.0),
              minHeight: 7,
              backgroundColor: Colors.white.withValues(alpha: 0.10),
              valueColor: const AlwaysStoppedAnimation(AppColors.mint),
            ),
          ),
        ],
      ),
    );
  }


  // ============================================================
  // MOOD CHART
  // ============================================================

  Widget _buildMoodChart() {
    final data = _currentData;
    final chartHeight =
    MediaQuery.of(context).size.width >= _Bp.tablet ? 230.0 : 180.0;

    return _card(
      radius: 22,
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 14),
      child: Column(
        children: [
          Row(
            children: [
              _buildLegendDot(AppColors.mint, 'Mood'),
              const SizedBox(width: 14),
              _buildLegendDot(AppColors.navy, 'Energy'),
              const Spacer(),
              Text(
                _selectedPeriod == 0
                    ? 'Daily average / 10'
                    : _selectedPeriod == 1
                    ? '30-day trend / 10'
                    : '3-month trend / 10',
                style: const TextStyle(
                  color: Colors.black45,
                  fontSize: 10.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          SizedBox(
            height: chartHeight,
            width: double.infinity,
            child: CustomPaint(
              painter: _MoodChartPainter(
                moodValues: data.moodValues,
                energyValues: data.energyValues,
              ),
            ),
          ),
          const SizedBox(height: 10),
          _buildChartLabels(data.chartLabels),
        ],
      ),
    );
  }

  /// Labels are thinned out and placed under their data points so
  /// many check-ins never overflow the row.
  Widget _buildChartLabels(List<String> labels) {
    if (labels.isEmpty) {
      return const SizedBox(height: 14);
    }

    return LayoutBuilder(
      builder: (context, c) {
        final count = labels.length;
        final maxLabels = c.maxWidth >= 520 ? 10 : 6;
        final step = count <= maxLabels
            ? 1
            : ((count - 1) / (maxLabels - 1)).ceil();

        final children = <Widget>[];

        for (int i = 0; i < count; i += step) {
          final x = count == 1 ? c.maxWidth / 2 : i * c.maxWidth / (count - 1);

          children.add(
            Positioned(
              left: x,
              top: 0,
              child: FractionalTranslation(
                translation: const Offset(-0.5, 0),
                child: Text(
                  labels[i],
                  style: const TextStyle(
                    color: Colors.black38,
                    fontSize: 10,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ),
          );
        }

        return SizedBox(
          height: 14,
          width: c.maxWidth,
          child: Stack(
            clipBehavior: Clip.none,
            children: children,
          ),
        );
      },
    );
  }

  Widget _buildLegendDot(Color color, String label) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 5),
        Text(
          label,
          style: const TextStyle(
            color: Colors.black54,
            fontSize: 11,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  // ============================================================
  // WELLBEING GRID
  // ============================================================

  Widget _buildWellbeingGrid() {
    final data = _currentData;

    return Row(
      children: [
        Expanded(
          child: _buildMetricCard(
            icon: Icons.favorite_outline_rounded,
            title: 'Mood',
            value: data.mood.toStringAsFixed(1),
            change: _getMetricChange('mood'),
            positive: _getMetricChangeValue('mood') >= 0,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildMetricCard(
            icon: Icons.bolt_outlined,
            title: 'Energy',
            value: data.energy.toStringAsFixed(1),
            change: _getMetricChange('energy'),
            positive: _getMetricChangeValue('energy') >= 0,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildMetricCard(
            icon: Icons.bedtime_outlined,
            title: 'Sleep',
            value: data.sleep.toStringAsFixed(1),
            change: _getMetricChange('sleep'),
            positive: _getMetricChangeValue('sleep') >= 0,
          ),
        ),
      ],
    );
  }

  double _getMetricChangeValue(String type) {
    final list = _periodCheckIns();

    if (list.length < 2) {
      return 0;
    }

    double pick(CheckIn checkIn) {
      switch (type) {
        case 'mood':
          return _moodToValue(checkIn.mood);
        case 'energy':
          return checkIn.energyLevel.toDouble();
        case 'sleep':
          return checkIn.sleepQuality.toDouble();
        default:
          return 0;
      }
    }

    return pick(list.last) - pick(list.first);
  }

  String _getMetricChange(String type) {
    final change = _getMetricChangeValue(type);

    return change >= 0
        ? '+${change.toStringAsFixed(1)}'
        : change.toStringAsFixed(1);
  }

  Widget _buildMetricCard({
    required IconData icon,
    required String title,
    required String value,
    required String change,
    required bool positive,
  }) {
    final changeColor = positive ? AppColors.mint : _alertError;

    return Container(
      padding: const EdgeInsets.fromLTRB(14, 15, 14, 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.borderMint),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _iconBox(icon, size: 36, iconSize: 18),
          const SizedBox(height: 14),
          Text(
            title,
            style: const TextStyle(
              color: Colors.black45,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            value,
            style: const TextStyle(
              color: AppColors.navy,
              fontSize: 23,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 3),
          Row(
            children: [
              Icon(
                positive
                    ? Icons.arrow_upward_rounded
                    : Icons.arrow_downward_rounded,
                color: changeColor,
                size: 12,
              ),
              const SizedBox(width: 2),
              Text(
                change,
                style: TextStyle(
                  color: changeColor,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ============================================================
  // PREDICTIVE RISK ANALYSIS
  // ============================================================

  Widget _buildPredictiveRiskCard() {
    if (_isLoadingPredictiveRisk) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: CircularProgressIndicator(color: AppColors.mint),
        ),
      );
    }

    if (_predictiveRiskError != null) {
      return _buildRiskMessage(
        'Unable to load risk analysis',
        'Please check your connection and try again.',
        Icons.info_outline_rounded,
        onRetry: _loadPredictiveRiskAnalysis,
      );
    }

    final analysis = _predictiveRiskAnalysis;

    if (analysis == null) {
      return const SizedBox.shrink();
    }

    final concernLevel =
        analysis['concernLevel']?.toString() ?? 'insufficient_data';

    final explanation = analysis['explanation']?.toString() ?? '';

    final assessments =
        analysis['assessments'] as Map<String, dynamic>? ?? {};

    final recommendations = analysis['recommendations'] as List<dynamic>? ?? [];

    final safetyFollowUpRequired = analysis['safetyFollowUpRequired'] == true;

    final isInsufficient = concernLevel == 'insufficient_data';

    final Color levelColor;
    final IconData levelIcon;

    switch (concernLevel.toLowerCase()) {
      case 'high':
        levelColor = Colors.red.shade700;
        levelIcon = Icons.priority_high_rounded;
        break;
      case 'moderate':
        levelColor = Colors.orange.shade700;
        levelIcon = Icons.warning_amber_rounded;
        break;
      case 'low':
        levelColor = AppColors.mint;
        levelIcon = Icons.check_circle_outline_rounded;
        break;
      default:
        levelColor = Colors.blueGrey;
        levelIcon = Icons.info_outline_rounded;
    }

    return _card(
      radius: 22,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _iconBox(
                Icons.insights_rounded,
                size: 42,
                iconSize: 21,
                iconColor: AppColors.navy,
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Predictive Risk Analysis',
                      style: TextStyle(
                        color: AppColors.navy,
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    SizedBox(height: 3),
                    Text(
                      'Based on your assessment results',
                      style: TextStyle(
                        color: Colors.black45,
                        fontSize: 11.5,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                onPressed: _refreshRiskAnalysis,
                icon: const Icon(
                  Icons.refresh_rounded,
                  color: AppColors.navy,
                ),
                tooltip: 'Refresh analysis',
              ),
            ],
          ),
          const SizedBox(height: 18),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: levelColor.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: levelColor.withValues(alpha: 0.25),
              ),
            ),
            child: Row(
              children: [
                Icon(levelIcon, color: levelColor, size: 25),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        isInsufficient
                            ? 'More assessments needed'
                            : '${_cap(concernLevel)} Concern Level',
                        style: TextStyle(
                          color: levelColor,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      if (isInsufficient)
                        const Padding(
                          padding: EdgeInsets.only(top: 2),
                          child: Text(
                            'Complete PHQ-9, GAD-7 and WHO-5 to receive an analysis.',
                            style: TextStyle(
                              color: AppColors.textDark,
                              fontSize: 12,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'Assessment scores',
            style: TextStyle(
              color: AppColors.navy,
              fontSize: 14,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 10),
          _buildRiskAssessmentRow('PHQ-9', assessments['phq9']),
          _buildRiskAssessmentRow('GAD-7', assessments['gad7']),
          _buildRiskAssessmentRow('WHO-5', assessments['who5']),
          if (explanation.isNotEmpty) ...[
            const SizedBox(height: 12),
            Text(
              explanation,
              style: const TextStyle(
                color: Colors.black54,
                fontSize: 11.5,
                height: 1.45,
              ),
            ),
          ],
          if (safetyFollowUpRequired) ...[
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.red.withValues(alpha: 0.06),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: Colors.red.withValues(alpha: 0.2),
                ),
              ),
              child: const Text(
                'Your PHQ-9 responses indicate that additional safety support is important. Please reach out promptly to a trusted person or qualified mental health professional. If you may be in immediate danger, contact local emergency services.',
                style: TextStyle(
                  color: AppColors.textDark,
                  fontSize: 12,
                  height: 1.5,
                ),
              ),
            ),
          ],
          if (recommendations.isNotEmpty) ...[
            const SizedBox(height: 16),
            const Text(
              'Recommendations',
              style: TextStyle(
                color: AppColors.navy,
                fontSize: 14,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            ...recommendations.map(
                  (recommendation) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      Icons.check_circle_outline_rounded,
                      color: AppColors.mint,
                      size: 17,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        recommendation.toString(),
                        style: const TextStyle(
                          color: AppColors.textDark,
                          fontSize: 12,
                          height: 1.45,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildRiskAssessmentRow(String title, dynamic assessment) {
    final data = assessment is Map<String, dynamic> ? assessment : {};

    final available = data['available'] == true;
    final score = data['latestScore'];
    final trend = data['trend']?.toString() ?? 'not_available';

    String trendLabel;

    switch (trend) {
      case 'worsening':
        trendLabel = 'Worsening';
        break;
      case 'improving':
        trendLabel = 'Improving';
        break;
      case 'stable':
        trendLabel = 'Stable';
        break;
      default:
        trendLabel = 'No previous result';
    }

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              style: const TextStyle(
                color: AppColors.textDark,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Text(
            available ? score.toString() : 'Not completed',
            style: const TextStyle(
              color: AppColors.navy,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(width: 12),
          SizedBox(
            width: 112,
            child: Text(
              available ? trendLabel : '—',
              textAlign: TextAlign.end,
              style: TextStyle(
                color: trend == 'worsening'
                    ? Colors.red.shade700
                    : trend == 'improving'
                    ? AppColors.mint
                    : Colors.black45,
                fontSize: 11.5,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRiskMessage(
      String title,
      String message,
      IconData icon, {
        VoidCallback? onRetry,
      }) {
    return _card(
      radius: 18,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: AppColors.navy),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    color: AppColors.navy,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            message,
            style: const TextStyle(
              color: Colors.black54,
              fontSize: 12,
            ),
          ),
          if (onRetry != null)
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: onRetry,
                child: const Text(
                  'Try again',
                  style: TextStyle(color: AppColors.mint),
                ),
              ),
            ),
        ],
      ),
    );
  }

  // ============================================================
  // ALL ASSESSMENT RESULTS
  // ============================================================

  Map<String, dynamic>? _getLatestAssessment(String assessmentType) {
    final matchingResults = _allAssessmentResults.where((result) {
      return result['assessmentType']?.toString() == assessmentType;
    }).toList();

    if (matchingResults.isEmpty) {
      return null;
    }

    matchingResults.sort((a, b) {
      final dateA = DateTime.tryParse(a['createdAt']?.toString() ?? '');
      final dateB = DateTime.tryParse(b['createdAt']?.toString() ?? '');

      if (dateA == null && dateB == null) return 0;
      if (dateA == null) return 1;
      if (dateB == null) return -1;

      return dateB.compareTo(dateA);
    });

    return matchingResults.first;
  }

  String _formatAssessmentDate(dynamic dateValue) {
    if (dateValue == null) {
      return 'Date unavailable';
    }

    final date = DateTime.tryParse(dateValue.toString());

    if (date == null) {
      return 'Date unavailable';
    }

    final localDate = date.toLocal();

    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];

    return '${localDate.day} ${months[localDate.month - 1]} ${localDate.year}';
  }

  Widget _buildAllAssessmentResultsCard() {
    if (_isLoadingAllAssessmentResults) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: CircularProgressIndicator(color: AppColors.mint),
        ),
      );
    }

    if (_allAssessmentResultsError != null) {
      return _buildRiskMessage(
        'Unable to load assessment results',
        _allAssessmentResultsError!,
        Icons.info_outline_rounded,
        onRetry: _loadAllAssessmentResults,
      );
    }

    const assessmentTypes = [
      {
        'type': 'anxiety_stress',
        'title': 'Anxiety & Stress',
        'subtitle': '20-question assessment',
        'icon': Icons.psychology_outlined,
      },
      {
        'type': 'depression_mood',
        'title': 'Depression & Mood',
        'subtitle': '20-question assessment',
        'icon': Icons.mood_bad_outlined,
      },
      {
        'type': 'student_wellbeing',
        'title': 'Student Wellbeing',
        'subtitle': '20-question assessment',
        'icon': Icons.school_outlined,
      },
      {
        'type': 'general_wellbeing',
        'title': 'General Wellbeing',
        'subtitle': '20-question assessment',
        'icon': Icons.favorite_outline_rounded,
      },
      {
        'type': 'phq9',
        'title': 'PHQ-9',
        'subtitle': 'Depression screening',
        'icon': Icons.assignment_outlined,
      },
      {
        'type': 'gad7',
        'title': 'GAD-7',
        'subtitle': 'Anxiety screening',
        'icon': Icons.air_outlined,
      },
      {
        'type': 'who5',
        'title': 'WHO-5',
        'subtitle': 'Wellbeing screening',
        'icon': Icons.health_and_safety_outlined,
      },
    ];

    final rows = assessmentTypes.map((assessment) {
      final type = assessment['type'] as String;
      final title = assessment['title'] as String;
      final subtitle = assessment['subtitle'] as String;
      final icon = assessment['icon'] as IconData;

      return _buildAssessmentResultRow(
        title: title,
        subtitle: subtitle,
        icon: icon,
        result: _getLatestAssessment(type),
        assessmentType: type,
      );
    }).toList();

    return _card(
      radius: 22,
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Row(
            children: [
              _iconBox(
                Icons.assignment_turned_in_outlined,
                size: 42,
                iconSize: 21,
                iconColor: AppColors.navy,
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Assessment History',
                      style: TextStyle(
                        color: AppColors.navy,
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    SizedBox(height: 3),
                    Text(
                      'Your latest results from all assessments',
                      style: TextStyle(
                        color: Colors.black45,
                        fontSize: 11.5,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                onPressed: _refreshAssessmentResults,
                tooltip: 'Refresh results',
                icon: const Icon(
                  Icons.refresh_rounded,
                  color: AppColors.navy,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          LayoutBuilder(
            builder: (context, c) {
              // Two columns when there is room (tablet), one on phones
              // and in the narrow desktop column.
              if (c.maxWidth >= 560) {
                final itemWidth = (c.maxWidth - 10) / 2;

                return Wrap(
                  spacing: 10,
                  children: rows
                      .map((row) => SizedBox(width: itemWidth, child: row))
                      .toList(),
                );
              }

              return Column(children: rows);
            },
          ),
        ],
      ),
    );
  }

  Widget _buildAssessmentResultRow({
    required String title,
    required String subtitle,
    required IconData icon,
    required Map<String, dynamic>? result,
    required String assessmentType,
  }) {
    final completed = result != null;

    final score = result?['totalScore'];
    final resultLevel = result?['resultLevel']?.toString();

    final scoreText = score == null ? '' : score.toString();

    final dateText =
    result == null ? '' : _formatAssessmentDate(result['createdAt']);

    String? percentageText;

    if (result != null && assessmentType == 'who5') {
      final percentage = result['percentageScore'];

      if (percentage != null) {
        percentageText = '${percentage.toString()}%';
      } else if (score is num) {
        percentageText = '${(score * 4).round()}%';
      }
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: completed
            ? AppColors.lightMint.withValues(alpha: 0.55)
            : const Color(0xFFF8FAF9),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.borderMint),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(11),
            ),
            child: Icon(icon, color: AppColors.mint, size: 19),
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: AppColors.navy,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  completed ? dateText : subtitle,
                  style: const TextStyle(
                    color: Colors.black45,
                    fontSize: 10.5,
                  ),
                ),
                if (completed && resultLevel != null) ...[
                  const SizedBox(height: 5),
                  Text(
                    resultLevel,
                    style: const TextStyle(
                      color: AppColors.navy,
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
                if (percentageText != null) ...[
                  const SizedBox(height: 3),
                  Text(
                    'Wellbeing: $percentageText',
                    style: const TextStyle(
                      color: AppColors.mint,
                      fontSize: 10.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                completed ? 'Score: $scoreText' : 'Not completed',
                style: TextStyle(
                  color: completed ? AppColors.navy : Colors.black45,
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 5),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 8,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: completed
                      ? AppColors.mint.withValues(alpha: 0.13)
                      : Colors.black.withValues(alpha: 0.04),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  completed ? 'Completed' : 'Pending',
                  style: TextStyle(
                    color: completed ? AppColors.mint : Colors.black45,
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ============================================================
  // EMOTIONS
  // ============================================================

  Widget _buildEmotionCard() {
    final emotions = _currentData.emotions;

    return _card(
      radius: 22,
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 6),
      child: Column(
        children: emotions.map((emotion) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 14),
            child: Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: emotion.negative
                        ? const Color(0xFFFFF4F0)
                        : AppColors.lightMint,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    emotion.icon,
                    size: 18,
                    color: emotion.negative
                        ? const Color(0xFFE68A69)
                        : AppColors.mint,
                  ),
                ),
                const SizedBox(width: 11),
                SizedBox(
                  width: 76,
                  child: Text(
                    emotion.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppColors.navy,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(20),
                    child: LinearProgressIndicator(
                      value: emotion.value,
                      minHeight: 7,
                      backgroundColor: AppColors.lightMint,
                      valueColor: AlwaysStoppedAnimation(
                        emotion.negative
                            ? const Color(0xFFE6A18A)
                            : AppColors.mint,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                SizedBox(
                  width: 34,
                  child: Text(
                    '${(emotion.value * 100).round()}%',
                    textAlign: TextAlign.right,
                    style: const TextStyle(
                      color: Colors.black45,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }

  // ============================================================
  // INSIGHT
  // ============================================================

  Widget _buildInsightCard() {
    final data = _currentData;

    return _card(
      color: AppColors.lightMint,
      radius: 22,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _iconBox(
            Icons.auto_awesome_rounded,
            size: 42,
            iconSize: 21,
            background: Colors.white,
          ),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  data.insightTitle,
                  style: const TextStyle(
                    color: AppColors.navy,
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 7),
                Text(
                  data.insightText,
                  style: const TextStyle(
                    color: Colors.black54,
                    fontSize: 12.5,
                    height: 1.55,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // MILESTONES
  // ============================================================

  Widget _buildMilestonesCard() {
    final periodCheckIns = _periodCheckIns();

    final checkInDates = periodCheckIns
        .map(
          (checkIn) => DateTime(
        checkIn.createdAt.year,
        checkIn.createdAt.month,
        checkIn.createdAt.day,
      ),
    )
        .toSet();

    final int completedDays = checkInDates.length;

    final List<_MilestoneData> milestones;

    switch (_selectedPeriod) {
    // 7 DAYS
      case 0:
        milestones = [
          _MilestoneData(
            icon: Icons.flag_rounded,
            title: 'First Day',
            subtitle: '1 day',
            unlocked: completedDays >= 1,
          ),
          _MilestoneData(
            icon: Icons.calendar_today_rounded,
            title: 'Getting Started',
            subtitle: '3 days',
            unlocked: completedDays >= 3,
          ),
          _MilestoneData(
            icon: Icons.local_fire_department_rounded,
            title: 'Consistent',
            subtitle: '5 days',
            unlocked: completedDays >= 5,
          ),
          _MilestoneData(
            icon: Icons.star_rounded,
            title: 'Full Week',
            subtitle: '7 days',
            unlocked: completedDays >= 7,
          ),
        ];
        break;

    // 30 DAYS
      case 1:
        milestones = [
          _MilestoneData(
            icon: Icons.flag_rounded,
            title: 'First Week',
            subtitle: '7 days',
            unlocked: completedDays >= 7,
          ),
          _MilestoneData(
            icon: Icons.local_fire_department_rounded,
            title: 'Two Weeks',
            subtitle: '14 days',
            unlocked: completedDays >= 14,
          ),
          _MilestoneData(
            icon: Icons.trending_up_rounded,
            title: 'Three Weeks',
            subtitle: '21 days',
            unlocked: completedDays >= 21,
          ),
          _MilestoneData(
            icon: Icons.star_rounded,
            title: 'Full Month',
            subtitle: '30 days',
            unlocked: completedDays >= 30,
          ),
        ];
        break;

    // 3 MONTHS
      default:
        milestones = [
          _MilestoneData(
            icon: Icons.flag_rounded,
            title: 'One Month',
            subtitle: '30 days',
            unlocked: completedDays >= 30,
          ),
          _MilestoneData(
            icon: Icons.local_fire_department_rounded,
            title: 'Two Months',
            subtitle: '60 days',
            unlocked: completedDays >= 60,
          ),
          _MilestoneData(
            icon: Icons.trending_up_rounded,
            title: '75 Days',
            subtitle: '75 days',
            unlocked: completedDays >= 75,
          ),
          _MilestoneData(
            icon: Icons.workspace_premium_rounded,
            title: 'Three Months',
            subtitle: '90 days',
            unlocked: completedDays >= 90,
          ),
        ];
        break;
    }

    final unlockedCount =
        milestones.where((milestone) => milestone.unlocked).length;

    final periodName = _selectedPeriod == 0
        ? '7-day'
        : _selectedPeriod == 1
        ? '30-day'
        : '3-month';

    return _card(
      radius: 22,
      padding: const EdgeInsets.all(17),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _iconBox(Icons.auto_awesome_rounded, size: 42, iconSize: 21),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Your milestones',
                      style: TextStyle(
                        color: AppColors.navy,
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      'Your $periodName journey',
                      style: const TextStyle(
                        color: Colors.black45,
                        fontSize: 11.5,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                '$unlockedCount/${milestones.length}',
                style: const TextStyle(
                  color: AppColors.mint,
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 17),
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: LinearProgressIndicator(
              value: milestones.isEmpty ? 0 : unlockedCount / milestones.length,
              minHeight: 6,
              backgroundColor: AppColors.lightMint,
              valueColor: const AlwaysStoppedAnimation(AppColors.mint),
            ),
          ),
          const SizedBox(height: 17),
          LayoutBuilder(
            builder: (context, c) {
              final cols = c.maxWidth >= 560 ? 4 : 2;

              return GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: milestones.length,
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: cols,
                  crossAxisSpacing: 10,
                  mainAxisSpacing: 10,
                  mainAxisExtent: 58,
                ),
                itemBuilder: (context, index) {
                  return _buildMilestone(milestones[index]);
                },
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildMilestone(_MilestoneData milestone) {
    final unlocked = milestone.unlocked;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: unlocked ? AppColors.lightMint : const Color(0xFFF8FAF9),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: unlocked
              ? AppColors.mint.withValues(alpha: 0.35)
              : AppColors.borderMint,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: unlocked ? Colors.white : const Color(0xFFF1F4F3),
              shape: BoxShape.circle,
            ),
            child: Icon(
              milestone.icon,
              color: unlocked
                  ? AppColors.mint
                  : AppColors.navy.withValues(alpha: 0.25),
              size: 16,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  milestone.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: unlocked
                        ? AppColors.navy
                        : AppColors.navy.withValues(alpha: 0.5),
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  unlocked ? 'Unlocked' : milestone.subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: unlocked ? AppColors.mint : Colors.black45,
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          if (unlocked)
            const Icon(
              Icons.check_circle_rounded,
              color: AppColors.mint,
              size: 16,
            )
          else
            Icon(
              Icons.lock_outline_rounded,
              color: AppColors.navy.withValues(alpha: 0.25),
              size: 14,
            ),
        ],
      ),
    );
  }

  // ============================================================
  // STREAK
  // ============================================================

  Widget _buildStreakCard() {
    final data = _currentData;

    return _card(
      radius: 22,
      child: Column(
        children: [
          Row(
            children: [
              _iconBox(
                Icons.local_fire_department_outlined,
                size: 43,
                iconSize: 22,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${data.streak} day streak',
                      style: const TextStyle(
                        color: AppColors.navy,
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      data.streakMessage,
                      style: const TextStyle(
                        color: Colors.black45,
                        fontSize: 11.5,
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                '${data.streak} / ${data.streakGoal}',
                style: const TextStyle(
                  color: AppColors.mint,
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: List.generate(
              data.streakDays.length,
                  (index) {
                final completed = data.streakDays[index];

                return Column(
                  children: [
                    Container(
                      width: 30,
                      height: 30,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color:
                        completed ? AppColors.mint : AppColors.lightMint,
                      ),
                      child: completed
                          ? const Icon(
                        Icons.check_rounded,
                        color: Colors.white,
                        size: 16,
                      )
                          : null,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      data.streakLabels[index],
                      style: const TextStyle(
                        color: Colors.black45,
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

// ================================================================
// INSIGHTS DATA MODEL
// ================================================================

class _InsightsData {
  final double score;
  final String change;

  final double mood;
  final double energy;
  final double sleep;

  final String scoreMessage;

  final List<String> chartLabels;
  final List<double> moodValues;
  final List<double> energyValues;

  final List<_EmotionData> emotions;

  final String insightTitle;
  final String insightText;

  final int streak;
  final int streakGoal;
  final String streakMessage;

  final List<bool> streakDays;
  final List<String> streakLabels;

  const _InsightsData({
    required this.score,
    required this.change,
    required this.mood,
    required this.energy,
    required this.sleep,
    required this.scoreMessage,
    required this.chartLabels,
    required this.moodValues,
    required this.energyValues,
    required this.emotions,
    required this.insightTitle,
    required this.insightText,
    required this.streak,
    required this.streakGoal,
    required this.streakMessage,
    required this.streakDays,
    required this.streakLabels,
  });
}

// ================================================================
// EMOTION DATA MODEL
// ================================================================

class _EmotionData {
  final String name;
  final double value;
  final IconData icon;
  final bool negative;

  const _EmotionData({
    required this.name,
    required this.value,
    required this.icon,
    this.negative = false,
  });
}

// ================================================================
// MILESTONE DATA MODEL
// ================================================================

class _MilestoneData {
  final IconData icon;
  final String title;
  final String subtitle;
  final bool unlocked;

  const _MilestoneData({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.unlocked,
  });
}

// ================================================================
// MOOD CHART PAINTER
// ================================================================

class _MoodChartPainter extends CustomPainter {
  final List<double> moodValues;
  final List<double> energyValues;

  _MoodChartPainter({
    required this.moodValues,
    required this.energyValues,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final gridPaint = Paint()
      ..color = const Color(0xFFEAF1EE)
      ..strokeWidth = 1;

    final moodPaint = Paint()
      ..color = AppColors.mint
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final energyPaint = Paint()
      ..color = AppColors.navy
      ..strokeWidth = 2.5
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final moodFillPaint = Paint()
      ..color = AppColors.mint.withValues(alpha: 0.08)
      ..style = PaintingStyle.fill;

    const horizontalLines = 4;

    for (int i = 0; i <= horizontalLines; i++) {
      final y = size.height * i / horizontalLines;

      canvas.drawLine(
        Offset(0, y),
        Offset(size.width, y),
        gridPaint,
      );
    }

    if (moodValues.isEmpty || energyValues.isEmpty) {
      return;
    }

    final count = moodValues.length;

    Offset pointFor(int index, double value) {
      final x = count == 1
          ? size.width / 2
          : index * size.width / (count - 1);

      final normalized = ((value - 1) / 9).clamp(0.0, 1.0);

      final y = size.height - normalized * size.height;

      return Offset(x, y);
    }

    final moodPath = Path();
    final energyPath = Path();
    final fillPath = Path();

    for (int i = 0; i < count; i++) {
      final moodPoint = pointFor(i, moodValues[i]);
      final energyPoint = pointFor(i, energyValues[i]);

      if (i == 0) {
        moodPath.moveTo(moodPoint.dx, moodPoint.dy);
        energyPath.moveTo(energyPoint.dx, energyPoint.dy);

        fillPath.moveTo(moodPoint.dx, size.height);
        fillPath.lineTo(moodPoint.dx, moodPoint.dy);
      } else {
        moodPath.lineTo(moodPoint.dx, moodPoint.dy);
        energyPath.lineTo(energyPoint.dx, energyPoint.dy);

        fillPath.lineTo(moodPoint.dx, moodPoint.dy);
      }
    }

    fillPath.lineTo(size.width, size.height);
    fillPath.close();

    canvas.drawPath(fillPath, moodFillPaint);
    canvas.drawPath(moodPath, moodPaint);
    canvas.drawPath(energyPath, energyPaint);

    // Mood points
    for (int i = 0; i < count; i++) {
      final point = pointFor(i, moodValues[i]);

      canvas.drawCircle(point, 4, Paint()..color = AppColors.mint);
      canvas.drawCircle(point, 2, Paint()..color = Colors.white);
    }

    // Baseline
    canvas.drawLine(
      Offset(0, size.height),
      Offset(size.width, size.height),
      gridPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _MoodChartPainter oldDelegate) {
    return oldDelegate.moodValues != moodValues ||
        oldDelegate.energyValues != energyValues;
  }
}