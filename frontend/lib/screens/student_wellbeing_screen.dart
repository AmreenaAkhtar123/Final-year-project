import 'package:flutter/material.dart';
import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/config/api_config.dart';
import '../core/constants/app_colors.dart';
import 'ai_chat_screen.dart';
import 'assessments/assessments_screen.dart';
import 'mood_screen.dart';
import 'emotion_screen.dart';
import 'progress_screen.dart';
import 'exercise/calm_grounding_screen.dart';
import 'exercise/exam_pressure_reset_screen.dart';
import 'exercise/focus_reset_screen.dart';
import 'exercise/sleep_wind_down_screen.dart';
import 'exercise/stress_release_screen.dart';
import 'exercise/thought_reset_screen.dart';
import 'insights_screen.dart';

import '../../core/services/student_wellbeing_calculator.dart';

/// Layout breakpoints
/// - mobile : < 720   -> single column, 2-column option grids
/// - tablet : 720-1079 -> single column, wider grids
/// - desktop: >= 1080 -> two panes (form on the left, live results on the right)
class _Bp {
  static const double tablet = 720;
  static const double desktop = 1080;
  static const double maxWidth = 1280;
}

class StudentWellbeingScreen extends StatefulWidget {
  final VoidCallback? onBackToHome;

  const StudentWellbeingScreen({
    super.key,
    this.onBackToHome,
  });

  @override
  State<StudentWellbeingScreen> createState() =>
      _StudentWellbeingScreenState();
}

class _StudentWellbeingScreenState extends State<StudentWellbeingScreen> {
  // ---------------------------------------------------------------------------
  // COLORS
  // ---------------------------------------------------------------------------

  static const Color _navy = AppColors.navy;

  // Alert (snackbar) color - change here to restyle every alert on this screen.
  // Alert colors (same as the Sign Up screen)
  static const Color _alertSuccess = AppColors.mint;
  static const Color _alertError = Color(0xFFC96F5C);

  // Navy is only used for the hero, insight card, alerts and primary buttons.
  static const Color _ink = Color(0xFF293438);
  static const Color _muted = Color(0xFF738084);
  static const Color _softText = Color(0xFF96A1A4);

  static const Color _mint = AppColors.mint;
  static const Color _lightMint = AppColors.lightMint;
  static const Color _border = AppColors.borderMint;

  static const Color _page = Color(0xFFFAFBFB);
  static const Color _white = Colors.white;

  static const Color _softGrey = Color(0xFFF4F7F6);
  static const Color _warningBg = Color(0xFFFFF8E8);
  static const Color _warning = Color(0xFFB88921);

  // ---------------------------------------------------------------------------
  // STUDENT INPUT
  // ---------------------------------------------------------------------------

  final Set<String> _struggles = {};
  final Set<String> _effects = {};
  final Set<String> _pressureSources = {};

  final TextEditingController _somethingElseController =
  TextEditingController();

  bool _showResults = false;
  bool _isSaving = false;

  // ---------------------------------------------------------------------------
  // ANALYTICS DATA (defaults until the student checks in / data is loaded)
  // ---------------------------------------------------------------------------

  double _studentPulse = 72;
  double _pressureIndex = 58;
  double _focusReadiness = 64;
  double _recoveryIndex = 55;
  double _overloadIndex = 46;

  double _academicHealth = 6.7;
  double _mentalHealth = 7.2;
  double _lifestyleHealth = 7.4;

  double _stress = 6;
  double _examPressure = 7;
  double _burnout = 5;
  double _sleep = 5;
  double _energy = 6;
  double _workload = 7;
  double _socialConnection = 6;
  double _motivation = 6;

  // ---------------------------------------------------------------------------
  // OPTIONS
  // ---------------------------------------------------------------------------

  final List<_StudentOption> _struggleOptions = const [
    _StudentOption(
      id: 'assignments',
      title: 'Assignments',
      subtitle: 'Coursework & tasks',
      icon: Icons.menu_book_rounded,
    ),
    _StudentOption(
      id: 'exams',
      title: 'Exams',
      subtitle: 'Tests & preparation',
      icon: Icons.fact_check_rounded,
    ),
    _StudentOption(
      id: 'deadlines',
      title: 'Deadlines',
      subtitle: 'Time pressure',
      icon: Icons.schedule_rounded,
    ),
    _StudentOption(
      id: 'projects',
      title: 'Projects / FYP',
      subtitle: 'Long-term work',
      icon: Icons.laptop_mac_rounded,
    ),
    _StudentOption(
      id: 'workload',
      title: 'Workload',
      subtitle: 'Too much to manage',
      icon: Icons.layers_rounded,
    ),
    _StudentOption(
      id: 'concentration',
      title: 'Concentration',
      subtitle: 'Staying focused',
      icon: Icons.center_focus_strong_rounded,
    ),
    _StudentOption(
      id: 'sleep',
      title: 'Sleep / Energy',
      subtitle: 'Rest & energy',
      icon: Icons.bedtime_rounded,
    ),
    _StudentOption(
      id: 'personal',
      title: 'Personal / Social',
      subtitle: 'Life outside study',
      icon: Icons.people_alt_rounded,
    ),
    _StudentOption(
      id: 'something_else',
      title: 'Something else',
      subtitle: 'Tell MindMate',
      icon: Icons.edit_note_rounded,
    ),
  ];

  final List<_StudentOption> _effectOptions = const [
    _StudentOption(
      id: 'stress',
      title: 'Stress',
      subtitle: 'Feeling tense',
      icon: Icons.bolt_rounded,
    ),
    _StudentOption(
      id: 'overwhelmed',
      title: 'Overwhelmed',
      subtitle: 'Too much at once',
      icon: Icons.waves_rounded,
    ),
    _StudentOption(
      id: 'exhausted',
      title: 'Exhausted',
      subtitle: 'Mentally or physically',
      icon: Icons.battery_2_bar_rounded,
    ),
    _StudentOption(
      id: 'low_motivation',
      title: 'Low motivation',
      subtitle: 'Hard to get started',
      icon: Icons.trending_down_rounded,
    ),
    _StudentOption(
      id: 'cant_focus',
      title: "Can't focus",
      subtitle: 'Mind keeps drifting',
      icon: Icons.filter_center_focus_rounded,
    ),
    _StudentOption(
      id: 'poor_sleep',
      title: 'Poor sleep',
      subtitle: 'Rest is affected',
      icon: Icons.nightlight_round,
    ),
    _StudentOption(
      id: 'overthinking',
      title: 'Overthinking',
      subtitle: 'Thoughts keep looping',
      icon: Icons.psychology_alt_rounded,
    ),
    _StudentOption(
      id: 'emotionally_drained',
      title: 'Emotionally drained',
      subtitle: 'Low emotional energy',
      icon: Icons.sentiment_dissatisfied_rounded,
    ),
    _StudentOption(
      id: 'okay',
      title: 'Feeling okay',
      subtitle: 'Managing fairly well',
      icon: Icons.sentiment_satisfied_alt_rounded,
    ),
  ];

  final List<_StudentOption> _pressureOptions = const [
    _StudentOption(
      id: 'academic',
      title: 'Academic workload',
      subtitle: 'Study demands',
      icon: Icons.school_rounded,
    ),
    _StudentOption(
      id: 'deadlines',
      title: 'Deadlines',
      subtitle: 'Limited time',
      icon: Icons.timer_rounded,
    ),
    _StudentOption(
      id: 'expectations',
      title: 'Expectations',
      subtitle: 'Pressure to perform',
      icon: Icons.track_changes_rounded,
    ),
    _StudentOption(
      id: 'personal',
      title: 'Personal',
      subtitle: 'Life circumstances',
      icon: Icons.person_outline_rounded,
    ),
    _StudentOption(
      id: 'financial',
      title: 'Financial',
      subtitle: 'Money concerns',
      icon: Icons.account_balance_wallet_outlined,
    ),
    _StudentOption(
      id: 'relationships',
      title: 'Relationships',
      subtitle: 'People & connections',
      icon: Icons.favorite_border_rounded,
    ),
    _StudentOption(
      id: 'other',
      title: 'Other',
      subtitle: 'Something different',
      icon: Icons.more_horiz_rounded,
    ),
  ];

  // ---------------------------------------------------------------------------
  // DERIVED STATE
  // ---------------------------------------------------------------------------

  bool get _hasInput =>
      _struggles.isNotEmpty ||
          _effects.isNotEmpty ||
          _pressureSources.isNotEmpty;

  int get _answeredSections => [
    _struggles,
    _effects,
    _pressureSources,
  ].where((s) => s.isNotEmpty).length;

  bool get _hasHighStress =>
      _effects.contains('stress') || _effects.contains('overwhelmed');

  bool get _hasLowRecovery =>
      _effects.contains('exhausted') ||
          _effects.contains('poor_sleep') ||
          _effects.contains('emotionally_drained');

  bool get _hasFocusIssue =>
      _effects.contains('cant_focus') || _struggles.contains('concentration');

  bool get _hasMotivationIssue => _effects.contains('low_motivation');

  bool get _hasOverthinking => _effects.contains('overthinking');

  bool get _hasAcademicPressure =>
      _struggles.contains('assignments') ||
          _struggles.contains('exams') ||
          _struggles.contains('deadlines') ||
          _struggles.contains('projects') ||
          _struggles.contains('workload') ||
          _pressureSources.contains('academic') ||
          _pressureSources.contains('deadlines');

  int get _strainSignals {
    int score = 0;

    if (_hasHighStress) score++;
    if (_hasLowRecovery) score++;
    if (_hasFocusIssue) score++;
    if (_hasMotivationIssue) score++;
    if (_hasOverthinking) score++;
    if (_hasAcademicPressure) score++;
    if (_effects.contains('emotionally_drained')) score++;

    return score;
  }

  String get _monitorTitle {
    if (_strainSignals >= 5) return 'High Strain';
    if (_strainSignals >= 3) return 'Needs Attention';
    return 'Stable';
  }

  String get _monitorDescription {
    if (_strainSignals >= 5) {
      return 'Your current responses suggest that several areas are putting pressure on your wellbeing.';
    }

    if (_strainSignals >= 3) {
      return 'You have reported a few areas that may benefit from some attention and support.';
    }

    return 'Your current responses do not show a strong overload signal.';
  }

  String get _primarySignal {
    if (_hasLowRecovery) return 'Recovery needs attention';
    if (_hasHighStress) return 'Stress is elevated';
    if (_hasFocusIssue) return 'Focus may need support';
    if (_hasMotivationIssue) return 'Motivation may be affected';
    if (_hasOverthinking) return 'Your mind may need a reset';
    if (_hasAcademicPressure) return 'Academic pressure is present';

    return 'Your wellbeing looks fairly balanced';
  }

  String get _aiInsight {
    final parts = <String>[];

    if (_hasAcademicPressure) {
      parts.add(
          'You have identified academic demands as part of your current situation.');
    }

    if (_hasHighStress) {
      parts.add('You are also reporting stress or feeling overwhelmed.');
    }

    if (_hasLowRecovery) {
      parts.add(
          'Recovery appears to be an important area to protect right now.');
    }

    if (_hasFocusIssue) {
      parts.add(
          'Difficulty maintaining focus may be connected with the pressure you described.');
    }

    if (parts.isEmpty) {
      return 'Your responses suggest that you currently have a manageable situation. Keep checking in with yourself as your student life changes.';
    }

    return '${parts.join(' ')} This is a wellbeing reflection based on your responses, not a diagnosis.';
  }

  // ---------------------------------------------------------------------------
  // ACTIONS
  // ---------------------------------------------------------------------------

  Future<void> _generateWellbeingSnapshot() async {
    if (!_hasInput) {
      _toast('Tell MindMate a little about your situation first.', isError: true);
      return;
    }

    final result = StudentWellbeingCalculator.calculate(
      struggles: _struggles,
      effects: _effects,
      pressureSources: _pressureSources,
    );

    setState(() {
      _studentPulse = result.studentPulse;
      _pressureIndex = result.pressureIndex;
      _focusReadiness = result.focusReadiness;
      _recoveryIndex = result.recoveryIndex;
      _overloadIndex = result.overloadIndex;

      _academicHealth = result.academicHealth;
      _mentalHealth = result.mentalHealth;
      _lifestyleHealth = result.lifestyleHealth;

      _stress = result.stress;
      _examPressure = result.examPressure;
      _burnout = result.burnout;
      _sleep = result.sleep;
      _energy = result.energy;
      _workload = result.workload;
      _socialConnection = result.socialConnection;
      _motivation = result.motivation;

      _showResults = true;
      _isSaving = true;
    });

    // NEW: on phones/tablets the results open on their own screen.
    if (MediaQuery.of(context).size.width < _Bp.desktop) {
      _openResultsScreen();
    }

    await _saveWellbeingSnapshot();

    if (mounted) setState(() => _isSaving = false);
  }

  void _resetCheckpoint() {
    setState(() {
      _struggles.clear();
      _effects.clear();
      _pressureSources.clear();
      _somethingElseController.clear();
      _showResults = false;
    });
  }

  // ---------------------------------------------------------------------------
  // NAVIGATION
  // ---------------------------------------------------------------------------

  void _openScreen(Widget screen) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => screen),
    );
  }
  void _openInsights() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (routeContext) => InsightsScreen(
          // Back button on the Insights screen returns to this screen.
          onBackToHome: () => Navigator.pop(routeContext),
        ),
      ),
    );
  }

  void _openRecommendedAction() {
    if (_hasLowRecovery) {
      _openScreen(const SleepWindDownScreen());
      return;
    }

    if (_hasHighStress) {
      _openScreen(const StressReleaseScreen());
      return;
    }

    if (_hasOverthinking) {
      _openScreen(const ThoughtResetScreen());
      return;
    }

    if (_hasFocusIssue) {
      _openScreen(const FocusResetScreen());
      return;
    }

    if (_struggles.contains('exams')) {
      _openScreen(const ExamPressureResetScreen());
      return;
    }

    if (_effects.contains('okay')) {
      _openScreen(const CalmGroundingScreen());
      return;
    }

    _openScreen(const AiChatScreen());
  }

  @override
  void initState() {
    super.initState();
    _loadLatestWellbeing();
  }

  // ---------------------------------------------------------------------------
  // SMALL HELPERS
  // ---------------------------------------------------------------------------

  double _p(double v) => v.clamp(0.0, 1.0).toDouble();

  /// Pointer cursor on web/desktop + tap handling.
  Widget _clickable({required VoidCallback onTap, required Widget child}) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: child,
      ),
    );
  }

  Widget _card({
    required Widget child,
    EdgeInsets padding = const EdgeInsets.all(18),
    Color color = _white,
    double radius = 22,
    Color? borderColor,
  }) {
    return Container(
      width: double.infinity,
      padding: padding,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: borderColor ?? _border),
      ),
      child: child,
    );
  }

  Widget _iconBox(IconData icon, {double size = 40, double iconSize = 19}) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: _lightMint,
        borderRadius: BorderRadius.circular(size * 0.3),
      ),
      child: Icon(icon, color: _mint, size: iconSize),
    );
  }

  /// Two blocks side by side when there is room, stacked otherwise.
  Widget _twoUp(Widget a, Widget b) {
    return LayoutBuilder(
      builder: (context, c) {
        if (c.maxWidth >= 640) {
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: a),
              const SizedBox(width: 18),
              Expanded(child: b),
            ],
          );
        }
        return Column(
          children: [a, const SizedBox(height: 28), b],
        );
      },
    );
  }

  // ---------------------------------------------------------------------------
  // BUILD
  // ---------------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _page,
      body: SafeArea(
        // Hides scrollbars everywhere on this screen (scrolling still works).
        child: ScrollConfiguration(
          behavior: ScrollConfiguration.of(context).copyWith(
            scrollbars: false,
          ),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final w = constraints.maxWidth;
              final isDesktop = w >= _Bp.desktop;
              final isMobile = w < _Bp.tablet;
              final hPad = w >= _Bp.tablet ? 32.0 : 20.0;

              return Column(
                children: [
                  _buildHeader(hPad, isDesktop: isDesktop, isMobile: isMobile),
                  Expanded(
                    child: Align(
                      alignment: Alignment.topCenter,
                      child: ConstrainedBox(
                        constraints:
                        const BoxConstraints(maxWidth: _Bp.maxWidth),
                        child: isDesktop
                            ? _buildDesktop(hPad)
                            : _buildStacked(hPad),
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

  /// Phones & tablets: everything in one scrolling column.
  Widget _buildStacked(double hPad) {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: EdgeInsets.fromLTRB(hPad, 20, hPad, 40),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHero(),
          if (_showResults) ...[
            const SizedBox(height: 16),
            _buildLatestSnapshotCard(),
          ],
          const SizedBox(height: 24),
          _buildForm(),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // RESULTS SCREEN (phones & tablets)
  // ---------------------------------------------------------------------------

  /// Shown on the questions screen when a snapshot already exists.
  Widget _buildLatestSnapshotCard() {
    return _clickable(
      onTap: _openResultsScreen,
      child: _card(
        radius: 20,
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            _iconBox(Icons.insights_rounded, size: 44, iconSize: 20),
            const SizedBox(width: 12),
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Your latest snapshot',
                    style: TextStyle(
                      color: _ink,
                      fontSize: 13.5,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  SizedBox(height: 3),
                  Text(
                    'View the results from your last check-in.',
                    style: TextStyle(
                      color: _muted,
                      fontSize: 11.5,
                      height: 1.35,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.arrow_forward_ios_rounded,
                color: _mint, size: 14),
          ],
        ),
      ),
    );
  }

  void _openResultsScreen() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (routeContext) => _buildResultsPage(routeContext),
      ),
    );
  }

  Widget _buildResultsPage(BuildContext routeContext) {
    const double contentMax = 900;

    return Scaffold(
      backgroundColor: _page,
      body: SafeArea(
        child: ScrollConfiguration(
          behavior: ScrollConfiguration.of(routeContext).copyWith(
            scrollbars: false,
          ),
          child: LayoutBuilder(
            builder: (context, c) {
              final hPad = c.maxWidth >= _Bp.tablet ? 32.0 : 20.0;

              return Column(
                children: [
                  // Header with back button + mint line (same width as content)
                  Align(
                    alignment: Alignment.topCenter,
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: contentMax),
                      child: Padding(
                        padding: EdgeInsets.fromLTRB(hPad, 16, hPad, 0),
                        child: Column(
                          children: [
                            Row(
                              children: [
                                _clickable(
                                  onTap: () => Navigator.pop(routeContext),
                                  child: Container(
                                    width: 42,
                                    height: 42,
                                    decoration: BoxDecoration(
                                      color: _white,
                                      borderRadius: BorderRadius.circular(13),
                                      border: Border.all(color: _border),
                                    ),
                                    child: const Icon(
                                      Icons.arrow_back_ios_new_rounded,
                                      size: 17,
                                      color: _navy,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 14),
                                const Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                    CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Your Wellbeing Snapshot',
                                        style: TextStyle(
                                          color: _ink,
                                          fontSize: 21,
                                          fontWeight: FontWeight.w800,
                                          letterSpacing: -0.4,
                                        ),
                                      ),
                                      SizedBox(height: 2),
                                      Text(
                                        'Based on your latest check-in',
                                        style: TextStyle(
                                          color: _muted,
                                          fontSize: 12.5,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 14),
                            Container(
                              height: 1.5,
                              width: double.infinity,
                              color: _mint.withOpacity(0.55),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),

                  // Scrollable results
                  Expanded(
                    child: SingleChildScrollView(
                      physics: const BouncingScrollPhysics(),
                      child: Align(
                        alignment: Alignment.topCenter,
                        child: ConstrainedBox(
                          constraints:
                          const BoxConstraints(maxWidth: contentMax),
                          child: Padding(
                            padding: EdgeInsets.fromLTRB(hPad, 24, hPad, 40),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _buildResults(),
                                const SizedBox(height: 28),
                                SizedBox(
                                  width: double.infinity,
                                  height: 52,
                                  child: ElevatedButton.icon(
                                    onPressed: () =>
                                        Navigator.pop(routeContext),
                                    icon: const Icon(Icons.edit_rounded,
                                        size: 17),
                                    label: const Text(
                                      'Update my answers',
                                      style: TextStyle(
                                        fontWeight: FontWeight.w800,
                                        fontSize: 13.5,
                                      ),
                                    ),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: _lightMint,
                                      foregroundColor: _mint,
                                      elevation: 0,
                                      shape: RoundedRectangleBorder(
                                        borderRadius:
                                        BorderRadius.circular(16),
                                        side: const BorderSide(
                                            color: _border),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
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

  /// Desktop web: form on the left, live results on the right.
  Widget _buildDesktop(double hPad) {
    return Padding(
      padding: EdgeInsets.fromLTRB(hPad, 24, hPad, 0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 5,
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.only(bottom: 40),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildHero(),
                  const SizedBox(height: 22),
                  _buildForm(),
                ],
              ),
            ),
          ),
          const SizedBox(width: 32),
          Expanded(
            flex: 7,
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.only(bottom: 40),
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 250),
                child: _showResults
                    ? KeyedSubtree(
                  key: const ValueKey('results'),
                  child: _buildResults(),
                )
                    : KeyedSubtree(
                  key: const ValueKey('empty'),
                  child: _buildEmptyResults(),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // HEADER (no back button, mint line below)
  // ---------------------------------------------------------------------------

  Widget _buildHeader(
      double hPad, {
        required bool isDesktop,
        required bool isMobile,
      }) {
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: _Bp.maxWidth),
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
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Student Wellbeing',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: _ink,
                            fontSize: 21,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.4,
                          ),
                        ),
                        SizedBox(height: 2),
                        Text(
                          'Your personal student checkpoint',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: _muted,
                            fontSize: 12.5,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 10),
                  if (_showResults)
                    _clickable(
                      onTap: _resetCheckpoint,
                      child: Tooltip(
                        message: 'New check-in',
                        child: Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: isMobile ? 11 : 14,
                            vertical: 11,
                          ),
                          decoration: BoxDecoration(
                            color: _lightMint,
                            borderRadius: BorderRadius.circular(13),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.edit_rounded,
                                  color: _mint, size: 16),
                              // Label hidden on phones so the title has room
                              if (!isMobile) ...[
                                const SizedBox(width: 6),
                                const Text(
                                  'New check-in',
                                  style: TextStyle(
                                    color: _mint,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                    )
                  else
                    _iconBox(Icons.auto_awesome_rounded, size: 42, iconSize: 20),
                ],
              ),
              const SizedBox(height: 14),
              Container(
                height: 1.5,
                width: double.infinity,
                color: _mint.withOpacity(0.55),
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
        color: _white,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          // onBackToHome is optional on this screen, so fall back to a normal pop.
          onTap: widget.onBackToHome ?? () => Navigator.maybePop(context),
          borderRadius: BorderRadius.circular(14),
          child: Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: _border),
            ),
            child: const Icon(
              Icons.arrow_back_ios_new_rounded,
              color: _navy,
              size: 18,
            ),
          ),
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // HERO
  // ---------------------------------------------------------------------------

  Widget _buildHero() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: _navy,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: _navy.withOpacity(0.12),
            blurRadius: 22,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Understand what is\nhappening right now.',
            style: TextStyle(
              color: Colors.white,
              fontSize: 27,
              height: 1.14,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.7,
            ),
          ),
          const SizedBox(height: 12),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 440),
            child: Text(
              'Tell MindMate what you are dealing with and get a clearer picture of your pressure, focus and recovery.',
              style: TextStyle(
                color: Colors.white.withOpacity(0.74),
                fontSize: 13.5,
                height: 1.55,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }


  // ---------------------------------------------------------------------------
  // FORM
  // ---------------------------------------------------------------------------

  Widget _buildForm() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildProgressStrip(),
        const SizedBox(height: 16),
        _buildQuestionSection(
          number: '1',
          title: 'What are you dealing with?',
          subtitle: 'Choose anything that feels relevant right now.',
          options: _struggleOptions,
          selected: _struggles,
        ),
        if (_struggles.contains('something_else')) ...[
          const SizedBox(height: 12),
          _buildSomethingElseField(),
        ],
        const SizedBox(height: 16),
        _buildQuestionSection(
          number: '2',
          title: 'How is it affecting you?',
          subtitle: 'Select the experiences that describe how you feel.',
          options: _effectOptions,
          selected: _effects,
        ),
        const SizedBox(height: 16),
        _buildQuestionSection(
          number: '3',
          title: 'What is creating the most pressure?',
          subtitle: 'There can be more than one reason.',
          options: _pressureOptions,
          selected: _pressureSources,
        ),
        const SizedBox(height: 20),
        _buildUpdateButton(),
      ],
    );
  }

  Widget _buildProgressStrip() {
    final done = _answeredSections;

    return _card(
      radius: 18,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        children: [
          _iconBox(Icons.tune_rounded, size: 38, iconSize: 19),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  done == 0
                      ? 'A few answers personalize your snapshot'
                      : '$done of 3 sections answered',
                  style: const TextStyle(
                    color: _ink,
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(100),
                  child: LinearProgressIndicator(
                    value: done / 3,
                    minHeight: 5,
                    backgroundColor: _softGrey,
                    valueColor: const AlwaysStoppedAnimation<Color>(_mint),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuestionSection({
    required String number,
    required String title,
    required String subtitle,
    required List<_StudentOption> options,
    required Set<String> selected,
  }) {
    return _card(
      radius: 24,
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 32,
                height: 32,
                alignment: Alignment.center,
                decoration: const BoxDecoration(
                  color: _lightMint,
                  shape: BoxShape.circle,
                ),
                child: Text(
                  number,
                  style: const TextStyle(
                    color: _mint,
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        color: _ink,
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        color: _muted,
                        fontSize: 12,
                        height: 1.35,
                      ),
                    ),
                  ],
                ),
              ),
              if (selected.isNotEmpty)
                Container(
                  padding:
                  const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                  decoration: BoxDecoration(
                    color: _lightMint,
                    borderRadius: BorderRadius.circular(100),
                  ),
                  child: Text(
                    '${selected.length} selected',
                    style: const TextStyle(
                      color: _mint,
                      fontSize: 10.5,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 16),
          LayoutBuilder(
            builder: (context, c) {
              final cols = c.maxWidth >= 440 ? 3 : 2;
              return GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: options.length,
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: cols,
                  crossAxisSpacing: 10,
                  mainAxisSpacing: 10,
                  mainAxisExtent: 116,
                ),
                itemBuilder: (context, i) {
                  final option = options[i];
                  return _buildSelectableOption(
                    option: option,
                    selected: selected.contains(option.id),
                    onTap: () {
                      setState(() {
                        if (selected.contains(option.id)) {
                          selected.remove(option.id);
                        } else {
                          selected.add(option.id);
                        }
                      });
                    },
                  );
                },
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildSelectableOption({
    required _StudentOption option,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return _clickable(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          // Selected = light mint, never navy.
          color: selected ? _lightMint : _softGrey,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: selected ? _mint : Colors.transparent,
            width: 1.3,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    color: selected ? _mint.withOpacity(0.14) : _white,
                    borderRadius: BorderRadius.circular(11),
                  ),
                  child: Icon(option.icon, color: _mint, size: 18),
                ),
                const Spacer(),
                AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  width: 20,
                  height: 20,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: selected ? _mint : Colors.transparent,
                    border: Border.all(
                      color: selected ? _mint : _border,
                      width: 1.5,
                    ),
                  ),
                  child: selected
                      ? const Icon(Icons.check_rounded,
                      color: Colors.white, size: 13)
                      : null,
                ),
              ],
            ),
            const Spacer(),
            Text(
              option.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: _ink,
                fontSize: 13.5,
                fontWeight: selected ? FontWeight.w800 : FontWeight.w700,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              option.subtitle,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: _muted,
                fontSize: 11,
                height: 1.25,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSomethingElseField() {
    return _card(
      color: _lightMint,
      radius: 20,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.edit_note_rounded, color: _mint, size: 20),
              SizedBox(width: 8),
              Text(
                'Tell MindMate in your own words',
                style: TextStyle(
                  color: _ink,
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _somethingElseController,
            maxLines: 3,
            style: const TextStyle(color: _ink, fontSize: 13),
            decoration: InputDecoration(
              hintText:
              'For example: I am finding it difficult to balance university and other responsibilities...',
              hintStyle: TextStyle(
                color: _muted.withOpacity(0.75),
                fontSize: 12,
                height: 1.4,
              ),
              filled: true,
              fillColor: _white,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(15),
                borderSide: BorderSide.none,
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(15),
                borderSide: const BorderSide(color: _mint, width: 1.2),
              ),
              contentPadding: const EdgeInsets.all(14),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildUpdateButton() {
    return SizedBox(
      width: double.infinity,
      height: 54,
      child: ElevatedButton(
        onPressed: _isSaving ? null : _generateWellbeingSnapshot,
        style: ElevatedButton.styleFrom(
          backgroundColor: _navy,
          foregroundColor: Colors.white,
          disabledBackgroundColor: _navy.withOpacity(0.6),
          disabledForegroundColor: Colors.white70,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(17),
          ),
        ),
        child: _isSaving
            ? const SizedBox(
          width: 20,
          height: 20,
          child: CircularProgressIndicator(
            strokeWidth: 2.2,
            color: Colors.white,
          ),
        )
            : Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              _showResults
                  ? Icons.refresh_rounded
                  : Icons.auto_awesome_rounded,
              size: 19,
            ),
            const SizedBox(width: 9),
            Text(
              _showResults
                  ? 'Update my snapshot'
                  : 'See my wellbeing snapshot',
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // RESULTS
  // ---------------------------------------------------------------------------

  Widget _buildEmptyResults() {
    return _card(
      radius: 28,
      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 64),
      child: Column(
        children: [
          Container(
            width: 72,
            height: 72,
            decoration: const BoxDecoration(
              color: _lightMint,
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.insights_rounded, color: _mint, size: 32),
          ),
          const SizedBox(height: 22),
          const Text(
            'Your snapshot will appear here',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: _ink,
              fontSize: 19,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.3,
            ),
          ),
          const SizedBox(height: 8),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 360),
            child: const Text(
              'Answer the three questions on the left, then select "See my wellbeing snapshot" to view your pressure, focus and recovery.',
              textAlign: TextAlign.center,
              style: TextStyle(color: _muted, fontSize: 13, height: 1.5),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildResults() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildCurrentState(),
        const SizedBox(height: 28),
        _buildCoreMetrics(),
        const SizedBox(height: 28),
        _twoUp(_buildWellbeingAreas(), _buildBurnoutSection()),
        const SizedBox(height: 28),
        _twoUp(_buildMonitor(), _buildWhatChanged()),
        const SizedBox(height: 28),
        _buildAiInsight(),
        const SizedBox(height: 28),
        _buildRecommendedActions(),
        const SizedBox(height: 28),
        _buildExistingTools(),
        const SizedBox(height: 28),
        _buildHistorySection(),
      ],
    );
  }

  // --- Current state ---------------------------------------------------------

  Widget _buildCurrentState() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionHeading(title: 'What MindMate sees'),
        const SizedBox(height: 14),
        _card(
          radius: 26,
          padding: const EdgeInsets.all(22),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  SizedBox(
                    width: 104,
                    height: 104,
                    child: CustomPaint(
                      painter: _RingPainter(
                        progress: _p(_studentPulse / 100),
                        track: _lightMint,
                        color: _mint,
                        stroke: 10,
                      ),
                      child: Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              _studentPulse.round().toString(),
                              style: const TextStyle(
                                color: _ink,
                                fontSize: 26,
                                fontWeight: FontWeight.w800,
                                height: 1,
                              ),
                            ),
                            const SizedBox(height: 3),
                            const Text(
                              'Pulse',
                              style: TextStyle(
                                color: _muted,
                                fontSize: 10.5,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 20),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _primarySignal,
                          style: const TextStyle(
                            color: _ink,
                            fontSize: 18,
                            height: 1.2,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.2,
                          ),
                        ),
                        const SizedBox(height: 7),
                        Text(
                          _monitorDescription,
                          style: const TextStyle(
                            color: _muted,
                            fontSize: 12.5,
                            height: 1.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              if (_hasAcademicPressure ||
                  _hasHighStress ||
                  _hasLowRecovery ||
                  _hasFocusIssue ||
                  _hasOverthinking) ...[
                const SizedBox(height: 18),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    if (_hasAcademicPressure) _miniMintTag('Academic pressure'),
                    if (_hasHighStress) _miniMintTag('Stress'),
                    if (_hasLowRecovery) _miniMintTag('Recovery'),
                    if (_hasFocusIssue) _miniMintTag('Focus'),
                    if (_hasOverthinking) _miniMintTag('Overthinking'),
                  ],
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _miniMintTag(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
      decoration: BoxDecoration(
        color: _lightMint,
        borderRadius: BorderRadius.circular(100),
      ),
      child: Text(
        text,
        style: const TextStyle(
          color: _mint,
          fontSize: 11,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }

  // --- Core metrics ----------------------------------------------------------

  Widget _buildCoreMetrics() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionHeading(title: 'Your wellbeing signals'),
        const SizedBox(height: 14),
        LayoutBuilder(
          builder: (context, c) {
            final cols = c.maxWidth >= 520 ? 3 : 2;
            return GridView(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: cols,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                mainAxisExtent: 124,
              ),
              children: [
                _metricCard(
                  title: 'Student Pulse',
                  value: '${_studentPulse.round()}',
                  suffix: '/100',
                  icon: Icons.favorite_rounded,
                  progress: _studentPulse / 100,
                ),
                _metricCard(
                  title: 'Pressure Index',
                  value: '${_pressureIndex.round()}',
                  suffix: '/100',
                  icon: Icons.speed_rounded,
                  progress: _pressureIndex / 100,
                  highIsBad: true,
                ),
                _metricCard(
                  title: 'Focus Readiness',
                  value: '${_focusReadiness.round()}',
                  suffix: '/100',
                  icon: Icons.center_focus_strong_rounded,
                  progress: _focusReadiness / 100,
                ),
                _metricCard(
                  title: 'Recovery Index',
                  value: '${_recoveryIndex.round()}',
                  suffix: '/100',
                  icon: Icons.battery_charging_full_rounded,
                  progress: _recoveryIndex / 100,
                ),
                _metricCard(
                  title: 'Overload Index',
                  value: '${_overloadIndex.round()}',
                  suffix: '/100',
                  icon: Icons.stacked_bar_chart_rounded,
                  progress: _overloadIndex / 100,
                  highIsBad: true,
                ),
                _metricCard(
                  title: 'Burnout Signal',
                  value: _burnout.toStringAsFixed(1),
                  suffix: '/10',
                  icon: Icons.local_fire_department_outlined,
                  progress: _burnout / 10,
                  highIsBad: true,
                ),
              ],
            );
          },
        ),
      ],
    );
  }

  Widget _metricCard({
    required String title,
    required String value,
    required String suffix,
    required IconData icon,
    required double progress,
    bool highIsBad = false,
  }) {
    final warn = highIsBad && progress >= 0.65;

    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: _white,
        borderRadius: BorderRadius.circular(21),
        border: Border.all(color: warn ? _warning.withOpacity(0.35) : _border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: warn ? _warningBg : _lightMint,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: warn ? _warning : _mint, size: 17),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  textAlign: TextAlign.right,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: _muted,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    height: 1.2,
                  ),
                ),
              ),
            ],
          ),
          const Spacer(),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                value,
                style: const TextStyle(
                  color: _ink,
                  fontSize: 24,
                  height: 1,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(width: 3),
              Padding(
                padding: const EdgeInsets.only(bottom: 2),
                child: Text(
                  suffix,
                  style: const TextStyle(
                    color: _softText,
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 9),
          ClipRRect(
            borderRadius: BorderRadius.circular(100),
            child: LinearProgressIndicator(
              value: _p(progress),
              minHeight: 5,
              backgroundColor: warn ? _warningBg : _lightMint,
              valueColor:
              AlwaysStoppedAnimation<Color>(warn ? _warning : _mint),
            ),
          ),
        ],
      ),
    );
  }

  // --- Wellbeing areas -------------------------------------------------------

  Widget _buildWellbeingAreas() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionHeading(title: 'The bigger picture'),
        const SizedBox(height: 14),
        _areaCard(
          title: 'Academic',
          value: _academicHealth,
          icon: Icons.school_outlined,
          description: 'Workload, pressure and study demands.',
        ),
        const SizedBox(height: 10),
        _areaCard(
          title: 'Mental wellbeing',
          value: _mentalHealth,
          icon: Icons.psychology_outlined,
          description: 'Stress, emotions, motivation and mental load.',
        ),
        const SizedBox(height: 10),
        _areaCard(
          title: 'Lifestyle',
          value: _lifestyleHealth,
          icon: Icons.self_improvement_rounded,
          description: 'Sleep, energy, recovery and balance.',
        ),
      ],
    );
  }

  Widget _areaCard({
    required String title,
    required double value,
    required IconData icon,
    required String description,
  }) {
    return _card(
      radius: 20,
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          _iconBox(icon, size: 42, iconSize: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: _ink,
                    fontSize: 13.5,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  description,
                  style: const TextStyle(color: _muted, fontSize: 11),
                ),
                const SizedBox(height: 9),
                ClipRRect(
                  borderRadius: BorderRadius.circular(100),
                  child: LinearProgressIndicator(
                    value: _p(value / 10),
                    minHeight: 5,
                    backgroundColor: _lightMint,
                    valueColor: const AlwaysStoppedAnimation<Color>(_mint),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 14),
          Text(
            value.toStringAsFixed(1),
            style: const TextStyle(
              color: _ink,
              fontSize: 18,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }

  // --- Burnout ---------------------------------------------------------------

  Widget _buildBurnoutSection() {
    final burnoutHigh = _burnout >= 6.5;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionHeading(title: 'Energy, motivation & recovery'),
        const SizedBox(height: 14),
        _card(
          radius: 24,
          padding: const EdgeInsets.all(19),
          child: Column(
            children: [
              Row(
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: burnoutHigh ? _warningBg : _lightMint,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      burnoutHigh
                          ? Icons.warning_amber_rounded
                          : Icons.battery_5_bar_rounded,
                      color: burnoutHigh ? _warning : _mint,
                      size: 23,
                    ),
                  ),
                  const SizedBox(width: 13),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          burnoutHigh
                              ? 'Higher strain pattern'
                              : 'Current strain pattern',
                          style: const TextStyle(
                            color: _ink,
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 3),
                        const Text(
                          'A wellbeing signal, not a diagnosis.',
                          style: TextStyle(color: _muted, fontSize: 11),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    _burnout.toStringAsFixed(1),
                    style: const TextStyle(
                      color: _ink,
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              _burnoutRow(label: 'Energy', value: _energy),
              _burnoutRow(label: 'Motivation', value: _motivation),
              _burnoutRow(label: 'Mental exhaustion', value: _stress),
              _burnoutRow(label: 'Recovery', value: _sleep, isLast: true),
            ],
          ),
        ),
      ],
    );
  }

  Widget _burnoutRow({
    required String label,
    required double value,
    bool isLast = false,
  }) {
    return Padding(
      padding: EdgeInsets.only(bottom: isLast ? 0 : 13),
      child: Row(
        children: [
          SizedBox(
            width: 112,
            child: Text(
              label,
              style: const TextStyle(
                color: _muted,
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(100),
              child: LinearProgressIndicator(
                value: _p(value / 10),
                minHeight: 6,
                backgroundColor: _lightMint,
                valueColor: const AlwaysStoppedAnimation<Color>(_mint),
              ),
            ),
          ),
          const SizedBox(width: 10),
          SizedBox(
            width: 22,
            child: Text(
              value.toStringAsFixed(0),
              textAlign: TextAlign.right,
              style: const TextStyle(
                color: _ink,
                fontSize: 11.5,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // --- Monitor ---------------------------------------------------------------

  Widget _buildMonitor() {
    final high = _strainSignals >= 5;
    final Color statusColor = high ? _warning : _mint;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionHeading(title: 'MindMate Monitor'),
        const SizedBox(height: 14),
        _card(
          radius: 25,
          padding: const EdgeInsets.all(20),
          color: high ? _warningBg : _lightMint,
          borderColor: high ? _warning.withOpacity(0.25) : _border,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 45,
                    height: 45,
                    decoration: BoxDecoration(
                      color: _white.withOpacity(0.8),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      high
                          ? Icons.priority_high_rounded
                          : Icons.monitor_heart_rounded,
                      color: statusColor,
                      size: 22,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      _monitorTitle,
                      style: TextStyle(
                        color: statusColor,
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Text(
                _monitorDescription,
                style: const TextStyle(
                  color: _muted,
                  fontSize: 12.5,
                  height: 1.5,
                ),
              ),
              if (high) ...[
                const SizedBox(height: 13),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: _white.withOpacity(0.75),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Text(
                    'Your responses suggest you may need some additional support right now. Consider talking with someone you trust or using MindMate support tools.',
                    style: TextStyle(
                      color: _muted,
                      fontSize: 11.5,
                      height: 1.45,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  // --- What stands out -------------------------------------------------------

  Widget _buildWhatChanged() {
    final changes = <String>[];

    if (_hasHighStress) {
      changes.add('Stress signals are higher than your baseline snapshot.');
    }
    if (_hasLowRecovery) {
      changes.add('Recovery indicators are currently lower.');
    }
    if (_hasFocusIssue) {
      changes.add('Focus readiness may be affected by your current situation.');
    }
    if (_hasAcademicPressure) {
      changes
          .add('Academic demands are contributing to your current pressure.');
    }
    if (changes.isEmpty) {
      changes.add('No major strain signal was identified from this checkpoint.');
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionHeading(title: 'What stands out'),
        const SizedBox(height: 14),
        _card(
          radius: 23,
          child: Column(
            children: [
              for (int i = 0; i < changes.length; i++)
                Padding(
                  padding: EdgeInsets.only(
                      bottom: i == changes.length - 1 ? 0 : 13),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        margin: const EdgeInsets.only(top: 5),
                        width: 8,
                        height: 8,
                        decoration: const BoxDecoration(
                          color: _mint,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          changes[i],
                          style: const TextStyle(
                            color: _muted,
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
        ),
      ],
    );
  }

  // --- AI insight ------------------------------------------------------------

  Widget _buildAiInsight() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: _navy,
        borderRadius: BorderRadius.circular(26),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: _mint.withOpacity(0.16),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.auto_awesome_rounded,
                    color: _mint, size: 19),
              ),
              const SizedBox(width: 11),
              const Expanded(
                child: Text(
                  'MindMate Insight',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            _aiInsight,
            style: TextStyle(
              color: Colors.white.withOpacity(0.82),
              fontSize: 13,
              height: 1.6,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Your wellbeing can change from day to day. Check in again whenever your situation changes.',
            style: TextStyle(
              color: Colors.white.withOpacity(0.55),
              fontSize: 11,
              height: 1.45,
            ),
          ),
        ],
      ),
    );
  }

  // --- Recommended actions ---------------------------------------------------

  Widget _buildRecommendedActions() {
    final actions = <_ActionItem>[];

    if (_hasLowRecovery) {
      actions.add(const _ActionItem(
        title: 'Wind down & recover',
        subtitle: 'Create space for better sleep and recovery.',
        icon: Icons.bedtime_rounded,
        type: _ActionType.sleep,
      ));
    }
    if (_hasHighStress) {
      actions.add(const _ActionItem(
        title: 'Release some stress',
        subtitle: 'Try a short guided stress reset.',
        icon: Icons.spa_rounded,
        type: _ActionType.stress,
      ));
    }
    if (_hasFocusIssue) {
      actions.add(const _ActionItem(
        title: 'Reset your focus',
        subtitle: 'Take a short break and restart intentionally.',
        icon: Icons.center_focus_strong_rounded,
        type: _ActionType.focus,
      ));
    }
    if (_hasOverthinking) {
      actions.add(const _ActionItem(
        title: 'Quiet the mental loop',
        subtitle: 'Use a guided thought reset.',
        icon: Icons.psychology_alt_rounded,
        type: _ActionType.thought,
      ));
    }
    if (_struggles.contains('exams')) {
      actions.add(const _ActionItem(
        title: 'Exam pressure reset',
        subtitle: 'Work through exam-related pressure.',
        icon: Icons.fact_check_rounded,
        type: _ActionType.exam,
      ));
    }
    if (actions.isEmpty) {
      actions.add(const _ActionItem(
        title: 'Take a calm moment',
        subtitle: 'Use a short grounding exercise.',
        icon: Icons.self_improvement_rounded,
        type: _ActionType.calm,
      ));
    }

    final shown = actions.take(3).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionHeading(title: 'What could help right now?'),
        const SizedBox(height: 14),
        ...shown.map(
              (action) => Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: _buildActionCard(action),
          ),
        ),
        const SizedBox(height: 4),
        SizedBox(
          width: double.infinity,
          height: 50,
          child: ElevatedButton.icon(
            onPressed: () => _openScreen(const AiChatScreen()),
            icon: const Icon(Icons.chat_bubble_outline_rounded, size: 18),
            label: const Text(
              'Talk to MindMate',
              style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13.5),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: _navy,
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildActionCard(_ActionItem action) {
    return _clickable(
      onTap: () => _handleAction(action.type),
      child: _card(
        radius: 20,
        padding: const EdgeInsets.all(15),
        child: Row(
          children: [
            _iconBox(action.icon, size: 44, iconSize: 20),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    action.title,
                    style: const TextStyle(
                      color: _ink,
                      fontSize: 13.5,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    action.subtitle,
                    style: const TextStyle(
                      color: _muted,
                      fontSize: 11.5,
                      height: 1.35,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.arrow_forward_ios_rounded,
                color: _mint, size: 14),
          ],
        ),
      ),
    );
  }

  void _handleAction(_ActionType type) {
    switch (type) {
      case _ActionType.sleep:
        _openScreen(const SleepWindDownScreen());
        break;
      case _ActionType.stress:
        _openScreen(const StressReleaseScreen());
        break;
      case _ActionType.focus:
        _openScreen(const FocusResetScreen());
        break;
      case _ActionType.thought:
        _openScreen(const ThoughtResetScreen());
        break;
      case _ActionType.exam:
        _openScreen(const ExamPressureResetScreen());
        break;
      case _ActionType.calm:
        _openScreen(const CalmGroundingScreen());
        break;
    }
  }

  // --- Toolkit ---------------------------------------------------------------

  Widget _buildExistingTools() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionHeading(title: 'Explore more'),
        const SizedBox(height: 14),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            _toolButton('Mood check', Icons.mood_rounded,
                    () => _openScreen(const MoodScreen())),
            _toolButton('Emotions', Icons.emoji_emotions_outlined,
                    () => _openScreen(const EmotionScreen())),
            _toolButton('Assessments', Icons.assignment_outlined,
                    () => _openScreen(const AssessmentsScreen())),
            _toolButton('Focus reset', Icons.center_focus_strong_rounded,
                    () => _openScreen(const FocusResetScreen())),
            _toolButton('Calm', Icons.self_improvement_rounded,
                    () => _openScreen(const CalmGroundingScreen())),
            _toolButton('Talk', Icons.chat_bubble_outline_rounded,
                    () => _openScreen(const AiChatScreen())),
          ],
        ),
      ],
    );
  }

  Widget _toolButton(String title, IconData icon, VoidCallback onTap) {
    return _clickable(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: _white,
          borderRadius: BorderRadius.circular(15),
          border: Border.all(color: _border),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: _mint, size: 17),
            const SizedBox(width: 7),
            Text(
              title,
              style: const TextStyle(
                color: _ink,
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // --- History ---------------------------------------------------------------

  Widget _buildHistorySection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionHeading(title: 'Keep understanding yourself'),
        const SizedBox(height: 14),
        _twoUp(
          _historyCard(
            icon: Icons.show_chart_rounded,
            title: 'View progress',
            subtitle: 'See your longer-term wellbeing patterns and changes.',
            onTap: () => _openScreen(const ProgressScreen()),
          ),
          _historyCard(
            icon: Icons.calendar_month_rounded,
            title: 'View Insight',
            subtitle:
            'Review your weekly, monthly and yearly insights from your check-ins',
            onTap: _openInsights,
          ),
        ),
      ],
    );
  }

  Widget _historyCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return _clickable(
      onTap: onTap,
      child: _card(
        radius: 20,
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            _iconBox(icon, size: 44, iconSize: 20),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      color: _ink,
                      fontSize: 13.5,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      color: _muted,
                      fontSize: 11.5,
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.arrow_forward_ios_rounded,
                color: _mint, size: 14),
          ],
        ),
      ),
    );
  }

  // --- Section heading -------------------------------------------------------

  Widget _sectionHeading({required String title}) {
    return Text(
      title,
      style: const TextStyle(
        color: _ink,
        fontSize: 19,
        fontWeight: FontWeight.w800,
        letterSpacing: -0.35,
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // ALERTS (one consistent style for every message on this screen)
  // ---------------------------------------------------------------------------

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
          // Keeps the alert from stretching across wide web screens.
          // (SnackBar does not allow width and margin together.)
          width: isWide ? 420 : null,
          margin: isWide ? null : const EdgeInsets.all(16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: BorderSide(color: color, width: 1),
          ),
        ),
      );
  }


  // ---------------------------------------------------------------------------
  // BACKEND: SAVE
  // ---------------------------------------------------------------------------

  Future<void> _saveWellbeingSnapshot() async {
    try {
      final prefs = await SharedPreferences.getInstance();

      final savedEmail = prefs.getString('logged_in_email');

      if (savedEmail == null || savedEmail.trim().isEmpty) {
        debugPrint('Student wellbeing save failed: logged-in email not found.');
        _toast('Unable to identify your account.', isError: true);
        return;
      }

      final email = savedEmail.trim().toLowerCase();

      final response = await http.post(
        Uri.parse(ApiConfig.studentWellbeingUrl),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'email': email,

          // User selections
          'dealingWith': _struggles.toList(),
          'effects': _effects.toList(),
          'pressureSources': _pressureSources.toList(),

          // Actual text entered by the student
          'somethingElse': _somethingElseController.text.trim(),

          // Core metrics
          'studentPulse': _studentPulse,
          'pressureIndex': _pressureIndex,
          'focusReadiness': _focusReadiness,
          'recoveryIndex': _recoveryIndex,
          'overloadIndex': _overloadIndex,

          // Wellbeing indicators
          'stress': _stress,
          'examPressure': _examPressure,
          'burnout': _burnout,
          'sleep': _sleep,
          'energy': _energy,
          'workload': _workload,
          'socialConnection': _socialConnection,
          'motivation': _motivation,

          // Wellbeing areas
          'academicHealth': _academicHealth,
          'mentalHealth': _mentalHealth,
          'lifestyleHealth': _lifestyleHealth,

          // Current interpretation
          'monitorStatus': _monitorTitle,
          'primarySignal': _primarySignal,
          'aiInsight': _aiInsight,
        }),
      );

      debugPrint('Student wellbeing response: ${response.statusCode}');
      debugPrint('Student wellbeing response body: ${response.body}');

      if (response.statusCode == 201) {
        _toast('Your wellbeing snapshot has been saved.');           // mint (success)
      } else {
        _toast('Unable to save your wellbeing snapshot.', isError: true);
      }
    } catch (error) {
      debugPrint('Student wellbeing connection error: $error');
      _toast('Could not connect to the MindMate server.', isError: true);
    }
  }

  // ---------------------------------------------------------------------------
  // BACKEND: LOAD LATEST
  // ---------------------------------------------------------------------------

  Future<void> _loadLatestWellbeing() async {
    try {
      final prefs = await SharedPreferences.getInstance();

      final savedEmail = prefs.getString('logged_in_email');

      if (savedEmail == null || savedEmail.trim().isEmpty) {
        return;
      }

      final email = savedEmail.trim().toLowerCase();

      final response = await http.get(
        Uri.parse(
          '${ApiConfig.latestStudentWellbeingUrl}'
              '?email=${Uri.encodeComponent(email)}',
        ),
      );

      debugPrint('Latest student wellbeing response: ${response.statusCode}');
      debugPrint('Latest student wellbeing body: ${response.body}');

      if (!mounted) return;

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final wellbeing = data['wellbeing'];

        if (wellbeing == null) return;

        void fill(Set<String> target, dynamic raw) {
          if (raw is List) {
            target
              ..clear()
              ..addAll(raw.map((e) => e.toString()));
          }
        }

        setState(() {
          // Restore the saved selections so the tags, insight and
          // recommendations match the saved numbers.
          fill(_struggles, wellbeing['dealingWith']);
          fill(_effects, wellbeing['effects']);
          fill(_pressureSources, wellbeing['pressureSources']);

          final somethingElse = wellbeing['somethingElse'];
          if (somethingElse is String) {
            _somethingElseController.text = somethingElse;
          }

          _studentPulse =
              (wellbeing['studentPulse'] ?? _studentPulse).toDouble();
          _pressureIndex =
              (wellbeing['pressureIndex'] ?? _pressureIndex).toDouble();
          _focusReadiness =
              (wellbeing['focusReadiness'] ?? _focusReadiness).toDouble();
          _recoveryIndex =
              (wellbeing['recoveryIndex'] ?? _recoveryIndex).toDouble();
          _overloadIndex =
              (wellbeing['overloadIndex'] ?? _overloadIndex).toDouble();

          _academicHealth =
              (wellbeing['academicHealth'] ?? _academicHealth).toDouble();
          _mentalHealth =
              (wellbeing['mentalHealth'] ?? _mentalHealth).toDouble();
          _lifestyleHealth =
              (wellbeing['lifestyleHealth'] ?? _lifestyleHealth).toDouble();

          _stress = (wellbeing['stress'] ?? _stress).toDouble();
          _examPressure =
              (wellbeing['examPressure'] ?? _examPressure).toDouble();
          _burnout = (wellbeing['burnout'] ?? _burnout).toDouble();
          _sleep = (wellbeing['sleep'] ?? _sleep).toDouble();
          _energy = (wellbeing['energy'] ?? _energy).toDouble();
          _workload = (wellbeing['workload'] ?? _workload).toDouble();
          _socialConnection =
              (wellbeing['socialConnection'] ?? _socialConnection).toDouble();
          _motivation = (wellbeing['motivation'] ?? _motivation).toDouble();

          _showResults = true;
        });
      }
    } catch (error) {
      debugPrint('Load latest student wellbeing error: $error');
    }
  }

  @override
  void dispose() {
    _somethingElseController.dispose();
    super.dispose();
  }
}

// =============================================================================
// RING PAINTER
// =============================================================================

class _RingPainter extends CustomPainter {
  final double progress;
  final Color track;
  final Color color;
  final double stroke;

  _RingPainter({
    required this.progress,
    required this.track,
    required this.color,
    required this.stroke,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (math.min(size.width, size.height) - stroke) / 2;

    final trackPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..color = track;

    final arcPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round
      ..color = color;

    canvas.drawCircle(center, radius, trackPaint);
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2,
      2 * math.pi * progress,
      false,
      arcPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _RingPainter old) =>
      old.progress != progress || old.color != color || old.track != track;
}

// =============================================================================
// MODELS
// =============================================================================

class _StudentOption {
  final String id;
  final String title;
  final String subtitle;
  final IconData icon;

  const _StudentOption({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.icon,
  });
}

class _ActionItem {
  final String title;
  final String subtitle;
  final IconData icon;
  final _ActionType type;

  const _ActionItem({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.type,
  });
}

enum _ActionType {
  sleep,
  stress,
  focus,
  thought,
  exam,
  calm,
}