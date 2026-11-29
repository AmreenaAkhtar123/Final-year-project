import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../core/constants/app_colors.dart';
import '../core/services/progress_service.dart';

// Same responsive breakpoints as the other MindMate screens.
const double _kTablet = 600;
const double _kDesktop = 900;

class ProgressScreen extends StatefulWidget {
  const ProgressScreen({super.key});

  @override
  State<ProgressScreen> createState() => _ProgressScreenState();
}

class _ProgressScreenState extends State<ProgressScreen> {
  // ---------------------------------------------------------------------------
  // REAL PROGRESS DATA (logic unchanged)
  // ---------------------------------------------------------------------------

  ProgressData? _progress;

  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadProgress();
  }

  Future<void> _loadProgress() async {
    try {
      final progress = await ProgressService.getProgress();

      if (!mounted) return;

      setState(() {
        _progress = progress;
        _isLoading = false;
        _errorMessage = null;
      });
    } catch (error) {
      if (!mounted) return;

      setState(() {
        _isLoading = false;
        _errorMessage = 'Unable to load your progress.';
      });
    }
  }

  // ---------------------------------------------------------------------------
  // BUILD
  // ---------------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final w = constraints.maxWidth;
            final wide = w >= _kDesktop;
            final medium = !wide && w >= _kTablet;

            final hPad = wide
                ? 40.0
                : medium
                ? 28.0
                : 20.0;

            return Align(
              alignment: Alignment.topCenter,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1200),
                child: Column(
                  children: [
                    Padding(
                      padding: EdgeInsets.fromLTRB(
                        hPad,
                        wide ? 28 : 16,
                        hPad,
                        wide ? 16 : 12,
                      ),
                      child: _buildTopBar(wide: wide),
                    ),
                    Container(
                      height: 1.5,
                      margin: EdgeInsets.symmetric(horizontal: hPad),
                      decoration: BoxDecoration(
                        color: AppColors.mint.withValues(alpha: 0.55),
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Expanded(child: _buildBody(wide, medium, hPad)),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildBody(bool wide, bool medium, double hPad) {
    if (_isLoading) {
      return _buildLoadingState();
    }

    if (_progress == null) {
      return _buildErrorState(hPad);
    }

    return wide ? _buildWideBody(hPad) : _buildNarrowBody(hPad, medium);
  }

  // ---------------------------------------------------------------------------
  // HEADER
  // ---------------------------------------------------------------------------

  Widget _buildTopBar({required bool wide}) {
    final progress = _progress;

    return Row(
      children: [
        MouseRegion(
          cursor: SystemMouseCursors.click,
          child: Material(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            child: InkWell(
              onTap: () => Navigator.of(context).maybePop(),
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
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Your Progress',
                style: TextStyle(
                  color: AppColors.navy,
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.2,
                ),
              ),
              if (!wide) ...[
                const SizedBox(height: 3),
                Text(
                  'Your growth journey 🌱',
                  style: TextStyle(
                    color: AppColors.navy.withValues(alpha: 0.5),
                    fontSize: 12,
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  int _score(ProgressData p) => p.journeyScore.clamp(0, 100).toInt();

  // ---------------------------------------------------------------------------
  // LOADING + ERROR
  // ---------------------------------------------------------------------------

  Widget _buildLoadingState() {
    return const Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: 34,
            height: 34,
            child: CircularProgressIndicator(
              color: AppColors.mint,
              strokeWidth: 2.8,
            ),
          ),
          SizedBox(height: 16),
          Text(
            'Loading your journey…',
            style: TextStyle(
              color: AppColors.navy,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState(double hPad) {
    return Center(
      child: SingleChildScrollView(
        padding: EdgeInsets.symmetric(horizontal: hPad, vertical: 24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 460),
          child: _card(
            padding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
            borderColor: Colors.red.withValues(alpha: 0.4),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 66,
                  height: 66,
                  decoration: BoxDecoration(
                    color: AppColors.lightMint,
                    shape: BoxShape.circle,
                    border: Border.all(color: AppColors.borderMint),
                  ),
                  child: const Icon(
                    Icons.cloud_off_rounded,
                    color: AppColors.mint,
                    size: 30,
                  ),
                ),
                const SizedBox(height: 17),
                const Text(
                  'Unable to load your progress',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: AppColors.navy,
                    fontSize: 19,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.2,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  _errorMessage ??
                      'Please check your connection and try again.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: AppColors.navy.withValues(alpha: 0.6),
                    fontSize: 13,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 22),
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      setState(() {
                        _isLoading = true;
                      });

                      _loadProgress();
                    },
                    icon: const Icon(Icons.refresh_rounded, size: 19),
                    label: const Text(
                      'Try again',
                      style: TextStyle(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.mint,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // LAYOUTS
  // ---------------------------------------------------------------------------

  /// Desktop: fixed left summary panel + independently scrolling right panel.
  Widget _buildWideBody(double hPad) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 420 + hPad,
          child: ScrollConfiguration(
            behavior: ScrollConfiguration.of(context).copyWith(
              scrollbars: false,
            ),
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(hPad, 6, 22, 32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildIntro(wide: true),
                  const SizedBox(height: 26),
                  _buildJourneyScore(),
                  const SizedBox(height: 18),
                  _buildStatsGrid(columns: 2),
                  const SizedBox(height: 18),
                  _buildNextMilestone(),
                ],
              ),
            ),
          ),
        ),
        Expanded(
          child: ScrollConfiguration(
            behavior: ScrollConfiguration.of(context).copyWith(
              scrollbars: false,
            ),
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: EdgeInsets.fromLTRB(6, 6, hPad, 40),
              child: Column(
                children: [
                  _buildConsistencyChart(),
                  const SizedBox(height: 18),
                  _pair(_buildPersonalRecords(), _buildSelfAwareness(), true),
                  const SizedBox(height: 18),
                  _pair(
                    _buildMilestoneRoadmap(),
                    _buildJourneyTimeline(),
                    true,
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  /// Mobile / tablet: single scrolling column (two columns on tablet).
  Widget _buildNarrowBody(double hPad, bool medium) {
    return ScrollConfiguration(
      behavior: ScrollConfiguration.of(context).copyWith(scrollbars: false),
      child: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: EdgeInsets.fromLTRB(hPad, 4, hPad, 36),
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 820),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildIntro(wide: false),
                const SizedBox(height: 20),
                _buildJourneyScore(),
                const SizedBox(height: 18),
                _buildStatsGrid(columns: medium ? 4 : 2),
                const SizedBox(height: 18),
                _buildNextMilestone(),
                const SizedBox(height: 18),
                _buildConsistencyChart(),
                const SizedBox(height: 18),
                _pair(_buildPersonalRecords(), _buildSelfAwareness(), medium),
                const SizedBox(height: 18),
                _pair(
                  _buildMilestoneRoadmap(),
                  _buildJourneyTimeline(),
                  medium,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Two cards side by side when there is room, otherwise stacked.
  Widget _pair(Widget a, Widget b, bool twoCol) {
    if (!twoCol) {
      return Column(children: [a, const SizedBox(height: 18), b]);
    }

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(child: a),
          const SizedBox(width: 18),
          Expanded(child: b),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // SHARED BUILDING BLOCKS
  // ---------------------------------------------------------------------------

  Widget _card({
    required Widget child,
    EdgeInsets? padding,
    Color? borderColor,
  }) {
    return Container(
      width: double.infinity,
      padding: padding ?? const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: borderColor ?? AppColors.borderMint,
          width: borderColor != null ? 1.4 : 1,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.navy.withValues(alpha: 0.03),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: child,
    );
  }

  Widget _cardHeader(
      IconData icon,
      String title,
      String subtitle, {
        Widget? trailing,
      }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            color: AppColors.lightMint,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: AppColors.mint, size: 20),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  color: AppColors.navy,
                  fontSize: 16.5,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.2,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                subtitle,
                style: TextStyle(
                  color: AppColors.navy.withValues(alpha: 0.55),
                  fontSize: 12.5,
                  height: 1.4,
                ),
              ),
            ],
          ),
        ),
        if (trailing != null) ...[
          const SizedBox(width: 10),
          trailing,
        ],
      ],
    );
  }

  Widget _valueChip(String text, {bool active = true}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: active ? AppColors.mint : AppColors.lightMint,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: active ? Colors.white : AppColors.navy,
          fontSize: 12,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // INTRO
  // ---------------------------------------------------------------------------

  Widget _buildIntro({required bool wide}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          wide ? 'Your growth\njourney.' : 'Your growth journey.',
          style: TextStyle(
            color: AppColors.navy,
            fontSize: wide ? 34 : 27,
            height: 1.12,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.8,
          ),
        ),
        const SizedBox(height: 10),
        Text(
          'See how your MindMate journey has evolved over time.',
          style: TextStyle(
            color: AppColors.navy.withValues(alpha: 0.6),
            fontSize: 14,
            height: 1.5,
          ),
        ),
      ],
    );
  }

  // ---------------------------------------------------------------------------
  // JOURNEY SCORE
  // ---------------------------------------------------------------------------

  String _momentumMessage(int score) {
    if (score >= 70) return 'Great momentum — keep building your journey.';
    if (score >= 30) return 'You are making steady progress. Keep going.';
    return 'Every check-in helps your journey grow.';
  }

  Widget _buildJourneyScore() {
    final score = _score(_progress!);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.navy, Color(0xFF29495A)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(26),
        boxShadow: [
          BoxShadow(
            color: AppColors.navy.withValues(alpha: 0.16),
            blurRadius: 26,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'YOUR JOURNEY',
                      style: TextStyle(
                        color: AppColors.mint,
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.4,
                      ),
                    ),
                    const SizedBox(height: 7),
                    const Text(
                      'Journey Score',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 21,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.3,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'A snapshot of your overall engagement with MindMate.',
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.65),
                        fontSize: 12.5,
                        height: 1.45,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              SizedBox(
                width: 104,
                height: 104,
                child: CustomPaint(
                  painter: _ScorePainter(
                    progress: score / 100,
                    backgroundColor: Colors.white.withValues(alpha: 0.14),
                    progressColor: AppColors.mint,
                  ),
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          '$score',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 28,
                            fontWeight: FontWeight.w800,
                            height: 1,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'OUT OF 100',
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.55),
                            fontSize: 7.5,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.8,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(15),
              border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
            ),
            child: Row(
              children: [
                Container(
                  width: 8,
                  height: 8,
                  decoration: const BoxDecoration(
                    color: AppColors.mint,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    _momentumMessage(score),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                      height: 1.35,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // QUICK STATS
  // ---------------------------------------------------------------------------

  Widget _buildStatsGrid({required int columns}) {
    final p = _progress!;

    final tiles = <Widget>[
      _statTile(
        value: '${p.totalCheckIns}',
        label: 'Check-ins',
        icon: Icons.edit_note_rounded,
      ),
      _statTile(
        value: '${p.longestStreak}',
        label: 'Best streak',
        icon: Icons.local_fire_department_rounded,
      ),
      _statTile(
        value: '${p.aiInsightsReceived}',
        label: 'Insights',
        icon: Icons.auto_awesome_rounded,
      ),
      _statTile(
        value: '${p.mostReflectiveWeek}',
        label: 'Best week',
        icon: Icons.calendar_view_week_rounded,
      ),
    ];

    final rows = <Widget>[];

    for (int i = 0; i < tiles.length; i += columns) {
      final slice = tiles.skip(i).take(columns).toList();

      rows.add(
        Padding(
          padding: EdgeInsets.only(bottom: i + columns >= tiles.length ? 0 : 12),
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (int j = 0; j < slice.length; j++) ...[
                  Expanded(child: slice[j]),
                  if (j != slice.length - 1) const SizedBox(width: 12),
                ],
              ],
            ),
          ),
        ),
      );
    }

    return Column(children: rows);
  }

  Widget _statTile({
    required String value,
    required String label,
    required IconData icon,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.borderMint),
        boxShadow: [
          BoxShadow(
            color: AppColors.navy.withValues(alpha: 0.03),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: AppColors.lightMint,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: AppColors.mint, size: 20),
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    value,
                    style: const TextStyle(
                      color: AppColors.navy,
                      fontSize: 21,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.4,
                    ),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: AppColors.navy.withValues(alpha: 0.52),
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // NEXT MILESTONE
  // ---------------------------------------------------------------------------

  String _buildNextMilestoneDescription() {
    switch (_progress!.nextMilestone) {
      case 'firstCheckIn':
        return 'Complete your first check-in.';

      case 'thirtyCheckIns':
        final remaining =
            _progress!.nextMilestoneTarget - _progress!.nextMilestoneCurrent;

        return '$remaining more check-ins to reach 30.';

      case 'thirtyDayConsistency':
        final remaining =
            _progress!.nextMilestoneTarget - _progress!.nextMilestoneCurrent;

        return '$remaining more days to reach a 30-day streak.';

      case 'journeyMastery':
        return 'Keep building your MindMate journey.';

      default:
        return 'Keep building your MindMate journey.';
    }
  }

  String _getNextMilestoneTitle() {
    switch (_progress!.nextMilestone) {
      case 'firstCheckIn':
        return 'First Check-in';

      case 'thirtyCheckIns':
        return '30 Check-ins';

      case 'thirtyDayConsistency':
        return '30-Day Consistency';

      case 'journeyMastery':
        return 'Journey Mastery';

      default:
        return 'Next Milestone';
    }
  }

  Widget _buildNextMilestone() {
    final target = _progress!.nextMilestoneTarget;

    final completed = _progress!.nextMilestoneCurrent.clamp(0, target);

    final progress = _progress!.nextMilestoneProgress.clamp(0.0, 1.0);

    final remaining = math.max(0, target - completed);

    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _cardHeader(
            Icons.rocket_launch_rounded,
            'Next milestone',
            'Your next step on the journey.',
            trailing: _valueChip(
              remaining > 0 ? '$remaining to go' : 'Unlocked',
              active: remaining <= 0,
            ),
          ),
          const SizedBox(height: 18),
          Text(
            _getNextMilestoneTitle(),
            style: const TextStyle(
              color: AppColors.navy,
              fontSize: 23,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.4,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '$completed / $target completed',
            style: TextStyle(
              color: AppColors.navy.withValues(alpha: 0.55),
              fontSize: 12.5,
            ),
          ),
          const SizedBox(height: 16),
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 9,
              backgroundColor: AppColors.lightMint,
              valueColor: const AlwaysStoppedAnimation<Color>(AppColors.mint),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Text(
                '${(progress * 100).round()}%',
                style: const TextStyle(
                  color: AppColors.mint,
                  fontSize: 12.5,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const Spacer(),
              Text(
                remaining > 0
                    ? '$remaining more to unlock'
                    : 'Milestone unlocked',
                style: TextStyle(
                  color: AppColors.navy.withValues(alpha: 0.5),
                  fontSize: 11.5,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(13),
            decoration: BoxDecoration(
              color: AppColors.lightMint.withValues(alpha: 0.6),
              borderRadius: BorderRadius.circular(15),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(
                  Icons.flag_outlined,
                  color: AppColors.mint,
                  size: 18,
                ),
                const SizedBox(width: 9),
                Expanded(
                  child: Text(
                    _buildNextMilestoneDescription(),
                    style: TextStyle(
                      color: AppColors.navy.withValues(alpha: 0.7),
                      fontSize: 12.5,
                      height: 1.45,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // CONSISTENCY CHART
  // ---------------------------------------------------------------------------

  Widget _buildConsistencyChart() {
    final weeklyCheckIns = _progress!.weeklyCheckIns;

    final int highest =
    weeklyCheckIns.isEmpty ? 0 : weeklyCheckIns.reduce(math.max);

    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _cardHeader(
            Icons.show_chart_rounded,
            'Consistency journey',
            'Your check-in rhythm over recent weeks.',
            trailing: _valueChip(
              'Last ${weeklyCheckIns.length} weeks',
              active: false,
            ),
          ),
          const SizedBox(height: 22),
          if (weeklyCheckIns.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 28),
              child: Center(
                child: Text(
                  'Your weekly rhythm will appear here after a few check-ins.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: AppColors.navy.withValues(alpha: 0.55),
                    fontSize: 12.5,
                  ),
                ),
              ),
            )
          else
            SizedBox(
              height: 190,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: List.generate(weeklyCheckIns.length, (index) {
                  final value = weeklyCheckIns[index];
                  final isHighest = highest > 0 && value == highest;

                  final double barHeight = highest == 0
                      ? 3
                      : math.max(3.0, 120 * (value / highest));

                  return Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 6),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          Text(
                            '$value',
                            style: TextStyle(
                              color: isHighest
                                  ? AppColors.mint
                                  : AppColors.navy.withValues(alpha: 0.55),
                              fontSize: 12,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 7),
                          Expanded(
                            child: Align(
                              alignment: Alignment.bottomCenter,
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 500),
                                constraints:
                                const BoxConstraints(maxWidth: 44),
                                height: barHeight,
                                decoration: BoxDecoration(
                                  color: isHighest
                                      ? AppColors.mint
                                      : AppColors.mint.withValues(alpha: 0.28),
                                  borderRadius: const BorderRadius.vertical(
                                    top: Radius.circular(10),
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'W${index + 1}',
                            style: TextStyle(
                              color: AppColors.navy.withValues(alpha: 0.45),
                              fontSize: 10.5,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }),
              ),
            ),
          const SizedBox(height: 16),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 11),
            decoration: BoxDecoration(
              color: AppColors.lightMint.withValues(alpha: 0.7),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.trending_up_rounded,
                  color: AppColors.mint,
                  size: 18,
                ),
                const SizedBox(width: 9),
                Expanded(
                  child: Text(
                    'Your most active week had $highest check-ins.',
                    style: const TextStyle(
                      color: AppColors.navy,
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // PERSONAL RECORDS
  // ---------------------------------------------------------------------------

  Widget _buildPersonalRecords() {
    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _cardHeader(
            Icons.emoji_events_rounded,
            'Personal records',
            'The milestones that define your journey.',
          ),
          const SizedBox(height: 10),
          _buildRecordRow(
            icon: Icons.local_fire_department_rounded,
            title: 'Longest streak',
            value: '${_progress!.longestStreak} days',
          ),
          _buildDivider(),
          _buildRecordRow(
            icon: Icons.edit_note_rounded,
            title: 'Most reflections in a week',
            value: '${_progress!.mostReflectiveWeek}',
          ),
          _buildDivider(),
          _buildRecordRow(
            icon: Icons.calendar_month_rounded,
            title: 'Most active period',
            value: _progress!.mostActiveMonth ?? 'Not enough data',
          ),
          _buildDivider(),
          _buildRecordRow(
            icon: Icons.auto_awesome_rounded,
            title: 'MindMate insights',
            value: '${_progress!.aiInsightsReceived}',
          ),
        ],
      ),
    );
  }

  Widget _buildRecordRow({
    required IconData icon,
    required String title,
    required String value,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 11),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: AppColors.lightMint,
              borderRadius: BorderRadius.circular(11),
            ),
            child: Icon(icon, color: AppColors.mint, size: 18),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              title,
              style: TextStyle(
                color: AppColors.navy.withValues(alpha: 0.75),
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: const TextStyle(
                color: AppColors.navy,
                fontSize: 13,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDivider() {
    return Divider(
      height: 1,
      thickness: 1,
      color: AppColors.borderMint.withValues(alpha: 0.65),
    );
  }

  // ---------------------------------------------------------------------------
  // SELF-AWARENESS
  // ---------------------------------------------------------------------------

  Widget _buildSelfAwareness() {
    final consistency = _progress!.totalCheckIns == 0
        ? 0.0
        : math.min(1.0, _progress!.longestStreak / 30);

    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _cardHeader(
            Icons.psychology_alt_rounded,
            'Self-awareness',
            'How your reflection habits are developing.',
          ),
          const SizedBox(height: 20),
          _buildProgressMetric(
            icon: Icons.edit_note_rounded,
            title: 'Reflection habit',
            value: _progress!.reflectionRate,
          ),
          const SizedBox(height: 18),
          _buildProgressMetric(
            icon: Icons.event_repeat_rounded,
            title: 'Check-in consistency',
            value: consistency,
          ),
          const SizedBox(height: 18),
          _buildProgressMetric(
            icon: Icons.psychology_alt_rounded,
            title: 'Self-awareness',
            value: _progress!.selfAwarenessRate,
          ),
        ],
      ),
    );
  }

  Widget _buildProgressMetric({
    required IconData icon,
    required String title,
    required double value,
  }) {
    final safeValue = value.clamp(0.0, 1.0);
    final percentage = (safeValue * 100).round();

    return Column(
      children: [
        Row(
          children: [
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: AppColors.lightMint,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: AppColors.mint, size: 18),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                title,
                style: const TextStyle(
                  color: AppColors.navy,
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            Text(
              '$percentage%',
              style: const TextStyle(
                color: AppColors.mint,
                fontSize: 13,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
        const SizedBox(height: 9),
        ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: LinearProgressIndicator(
            value: safeValue,
            minHeight: 8,
            backgroundColor: AppColors.lightMint,
            valueColor: const AlwaysStoppedAnimation<Color>(AppColors.mint),
          ),
        ),
      ],
    );
  }

  // ---------------------------------------------------------------------------
  // MILESTONE ROADMAP
  // ---------------------------------------------------------------------------

  Widget _buildMilestoneRoadmap() {
    final milestones = [
      _Milestone(
        title: 'First check-in',
        subtitle: 'You started your MindMate journey',
        icon: Icons.flag_rounded,
        completed: _progress!.milestones.firstCheckIn,
      ),
      _Milestone(
        title: '7-day streak',
        subtitle: 'You built your first consistency streak',
        icon: Icons.local_fire_department_rounded,
        completed: _progress!.milestones.sevenDayStreak,
      ),
      _Milestone(
        title: '10 reflections',
        subtitle: 'You made space for personal reflection',
        icon: Icons.edit_note_rounded,
        completed: _progress!.milestones.tenReflections,
      ),
      _Milestone(
        title: 'First assessment',
        subtitle: 'You explored your wellbeing further',
        icon: Icons.assignment_rounded,
        completed: _progress!.milestones.firstAssessment,
      ),
      _Milestone(
        title: '30 check-ins',
        subtitle: '${_progress!.totalCheckIns.clamp(0, 30)} / 30 completed',
        icon: Icons.rocket_launch_rounded,
        completed: _progress!.milestones.thirtyCheckIns,
      ),
      _Milestone(
        title: '30-day consistency',
        subtitle: 'Keep returning to your journey',
        icon: Icons.calendar_month_rounded,
        completed: _progress!.milestones.thirtyDayConsistency,
      ),
    ];

    final done = milestones.where((m) => m.completed).length;

    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _cardHeader(
            Icons.map_outlined,
            'Milestone roadmap',
            'Small achievements that build your journey.',
            trailing: _valueChip(
              '$done/${milestones.length}',
              active: done > 0,
            ),
          ),
          const SizedBox(height: 20),
          ...List.generate(milestones.length, (index) {
            return _buildMilestoneItem(
              milestones[index],
              index == milestones.length - 1,
            );
          }),
        ],
      ),
    );
  }

  Widget _buildMilestoneItem(_Milestone milestone, bool isLast) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 36,
            child: Column(
              children: [
                Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    color: milestone.completed
                        ? AppColors.mint
                        : AppColors.lightMint,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: milestone.completed
                          ? AppColors.mint
                          : AppColors.borderMint,
                    ),
                  ),
                  child: Icon(
                    milestone.completed ? Icons.check_rounded : milestone.icon,
                    color: milestone.completed ? Colors.white : AppColors.mint,
                    size: 17,
                  ),
                ),
                if (!isLast)
                  Expanded(
                    child: Container(
                      width: 1.5,
                      margin: const EdgeInsets.symmetric(vertical: 4),
                      color: milestone.completed
                          ? AppColors.mint.withValues(alpha: 0.45)
                          : AppColors.borderMint,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(top: 2, bottom: isLast ? 0 : 18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    milestone.title,
                    style: TextStyle(
                      color: milestone.completed
                          ? AppColors.navy
                          : AppColors.navy.withValues(alpha: 0.7),
                      fontSize: 13.5,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    milestone.subtitle,
                    style: TextStyle(
                      color: AppColors.navy.withValues(alpha: 0.52),
                      fontSize: 11.5,
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // JOURNEY TIMELINE
  // ---------------------------------------------------------------------------

  Widget _buildJourneyTimeline() {
    final milestones = _progress!.milestones;

    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _cardHeader(
            Icons.timeline_rounded,
            'Your journey',
            'Important moments from your MindMate experience.',
          ),
          const SizedBox(height: 20),
          _buildTimelineItem(
            icon: Icons.flag_rounded,
            title: 'Started your MindMate journey',
            description: 'You completed your first check-in.',
            completed: milestones.firstCheckIn,
            isLast: false,
          ),
          _buildTimelineItem(
            icon: Icons.assignment_rounded,
            title: 'Explored self-awareness',
            description: 'You completed your first assessment.',
            completed: milestones.firstAssessment,
            isLast: false,
          ),
          _buildTimelineItem(
            icon: Icons.local_fire_department_rounded,
            title: 'Built a consistent habit',
            description: 'You reached a 7-day streak.',
            completed: milestones.sevenDayStreak,
            isLast: false,
          ),
          _buildTimelineItem(
            icon: Icons.emoji_events_rounded,
            title: 'Reached your longest streak',
            description:
            'Your personal record is ${_progress!.longestStreak} days.',
            completed: _progress!.longestStreak > 0,
            isLast: false,
          ),
          _buildTimelineItem(
            icon: Icons.rocket_launch_rounded,
            title: 'Your next milestone',
            description: _buildNextMilestoneDescription(),
            completed: false,
            isLast: true,
          ),
        ],
      ),
    );
  }

  Widget _buildTimelineItem({
    required IconData icon,
    required String title,
    required String description,
    required bool completed,
    required bool isLast,
  }) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 36,
            child: Column(
              children: [
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: completed ? AppColors.lightMint : Colors.white,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: completed ? AppColors.mint : AppColors.borderMint,
                      width: 1.5,
                    ),
                  ),
                  child: Icon(
                    icon,
                    color: completed
                        ? AppColors.mint
                        : AppColors.navy.withValues(alpha: 0.35),
                    size: 16,
                  ),
                ),
                if (!isLast)
                  Expanded(
                    child: Container(
                      width: 1.5,
                      margin: const EdgeInsets.symmetric(vertical: 4),
                      color: AppColors.borderMint,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(top: 2, bottom: isLast ? 0 : 18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      color: completed
                          ? AppColors.navy
                          : AppColors.navy.withValues(alpha: 0.6),
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    description,
                    style: TextStyle(
                      color: AppColors.navy.withValues(alpha: 0.5),
                      fontSize: 11.5,
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }


}

// =============================================================================
// SCORE PAINTER
// =============================================================================

class _ScorePainter extends CustomPainter {
  final double progress;
  final Color backgroundColor;
  final Color progressColor;

  _ScorePainter({
    required this.progress,
    required this.backgroundColor,
    required this.progressColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);

    final radius = math.min(size.width, size.height) / 2 - 7;

    final backgroundPaint = Paint()
      ..color = backgroundColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 9
      ..strokeCap = StrokeCap.round;

    final progressPaint = Paint()
      ..color = progressColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 9
      ..strokeCap = StrokeCap.round;

    canvas.drawCircle(center, radius, backgroundPaint);

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2,
      math.pi * 2 * progress,
      false,
      progressPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _ScorePainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.backgroundColor != backgroundColor ||
        oldDelegate.progressColor != progressColor;
  }
}

// =============================================================================
// MILESTONE MODEL
// =============================================================================

class _Milestone {
  final String title;
  final String subtitle;
  final IconData icon;
  final bool completed;

  const _Milestone({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.completed,
  });
}
