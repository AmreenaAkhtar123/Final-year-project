import 'dart:async';

import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import '../safety_support_screen.dart';

// Same breakpoints as the home, check-in and grounding screens.
const double _kTablet = 600;
const double _kDesktop = 900;

class BoxBreathingScreen extends StatefulWidget {
  const BoxBreathingScreen({super.key});

  @override
  State<BoxBreathingScreen> createState() => _BoxBreathingScreenState();
}

class _BoxBreathingScreenState extends State<BoxBreathingScreen>
    with SingleTickerProviderStateMixin {
  static const int _phaseSeconds = 4;

  Timer? _timer;
  late final AnimationController _breathingController;

  int _selectedRounds = 4;
  int _currentRound = 1;
  int _phaseIndex = 0;
  int _secondsRemaining = _phaseSeconds;

  int _beforeLevel = 3;
  int? _afterLevel; // chosen by the user at the end, never assumed.

  bool _sessionStarted = false;
  bool _sessionComplete = false;
  bool _paused = false;

  final List<String> _phases = const ['Inhale', 'Hold', 'Exhale', 'Hold'];

  final List<String> _phaseInstructions = const [
    'Slowly breathe in',
    'Gently hold your breath',
    'Slowly breathe out',
    'Rest before the next breath',
  ];

  final List<IconData> _phaseIcons = const [
    Icons.arrow_upward_rounded,
    Icons.pause_rounded,
    Icons.arrow_downward_rounded,
    Icons.pause_rounded,
  ];

  @override
  void initState() {
    super.initState();
    _breathingController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: _phaseSeconds),
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    _breathingController.dispose();
    super.dispose();
  }

  // ==========================================================
  // LOGIC
  // ==========================================================

  double get _progress {
    if (_sessionComplete) return 1;
    if (!_sessionStarted) return 0;
    final phasesDone = (_currentRound - 1) * 4 + _phaseIndex;
    return phasesDone / (_selectedRounds * 4);
  }

  void _startExercise() {
    setState(() {
      _sessionStarted = true;
      _sessionComplete = false;
      _paused = false;
      _currentRound = 1;
      _phaseIndex = 0;
      _secondsRemaining = _phaseSeconds;
    });

    _startPhaseAnimation();
    _startTimer();
  }

  void _startPhaseAnimation() {
    _breathingController
      ..stop()
      ..reset()
      ..forward();
  }

  void _startTimer() {
    _timer?.cancel();

    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }

      if (_secondsRemaining > 1) {
        setState(() => _secondsRemaining--);
        return;
      }

      _moveToNextPhase();
    });
  }

  void _moveToNextPhase() {
    if (_phaseIndex < 3) {
      setState(() {
        _phaseIndex++;
        _secondsRemaining = _phaseSeconds;
      });
      _startPhaseAnimation();
      return;
    }

    if (_currentRound < _selectedRounds) {
      setState(() {
        _currentRound++;
        _phaseIndex = 0;
        _secondsRemaining = _phaseSeconds;
      });
      _startPhaseAnimation();
      return;
    }

    _finishExercise();
  }

  void _finishExercise() {
    _timer?.cancel();
    _breathingController.stop();

    setState(() {
      _sessionStarted = false;
      _sessionComplete = true;
      _paused = false;
      _afterLevel = null;
    });
  }

  void _togglePause() {
    if (_paused) {
      setState(() => _paused = false);
      _breathingController.forward();
      _startTimer();
    } else {
      _timer?.cancel();
      _breathingController.stop();
      setState(() => _paused = true);
    }
  }

  void _restartExercise() {
    _timer?.cancel();
    _breathingController
      ..stop()
      ..reset();

    setState(() {
      _currentRound = 1;
      _phaseIndex = 0;
      _secondsRemaining = _phaseSeconds;
      _beforeLevel = 3;
      _afterLevel = null;
      _sessionStarted = false;
      _sessionComplete = false;
      _paused = false;
    });
  }

  void _openSafetySupport() {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const SafetySupportScreen()),
    );
  }

  void _handleBack() {
    if (_sessionStarted) {
      _showLeaveDialog();
    } else {
      Navigator.pop(context);
    }
  }

  void _showLeaveDialog() {
    final wasPaused = _paused;
    _timer?.cancel();
    _breathingController.stop();

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          title: const Text(
            'Leave breathing exercise?',
            style: TextStyle(
              color: AppColors.navy,
              fontWeight: FontWeight.w800,
            ),
          ),
          content: Text(
            'Your current breathing session will be lost.',
            style: TextStyle(
              color: AppColors.navy.withValues(alpha: 0.65),
              fontSize: 14,
              height: 1.5,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext);
                // Resume exactly where the person left off.
                if (!wasPaused) {
                  _breathingController.forward();
                  _startTimer();
                }
              },
              child: const Text(
                'Stay',
                style: TextStyle(
                  color: AppColors.mint,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext);
                Navigator.pop(context);
              },
              child: const Text(
                'Leave',
                style: TextStyle(
                  color: Colors.redAccent,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  // ==========================================================
  // SHARED BUILDING BLOCKS
  // ==========================================================

  Widget _card({required Widget child, EdgeInsets? padding}) {
    return Container(
      width: double.infinity,
      padding: padding ?? const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.borderMint),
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

  Widget _cardHeader(IconData icon, String title, String subtitle,
      {Widget? trailing}) {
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

  Widget _valueChip(String text, {required bool active}) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 160),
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

  Widget _primaryButton({
    required String label,
    required IconData icon,
    required VoidCallback? onPressed,
  }) {
    return SizedBox(
      width: double.infinity,
      height: 56,
      child: ElevatedButton.icon(
        onPressed: onPressed,
        icon: Icon(icon, size: 20),
        label: Text(label),
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.mint,
          foregroundColor: Colors.white,
          disabledBackgroundColor: AppColors.borderMint,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(17),
          ),
          textStyle: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
    );
  }

  Widget _secondaryButton({
    required String label,
    required VoidCallback onPressed,
    IconData icon = Icons.arrow_back_rounded,
  }) {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: OutlinedButton.icon(
        onPressed: onPressed,
        icon: Icon(icon, size: 18, color: AppColors.navy),
        label: Text(
          label,
          style: const TextStyle(
            color: AppColors.navy,
            fontWeight: FontWeight.w800,
            fontSize: 14,
          ),
        ),
        style: OutlinedButton.styleFrom(
          side: const BorderSide(color: AppColors.borderMint),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(17),
          ),
        ),
      ),
    );
  }

  Widget _levelSelector({
    required int? value,
    required ValueChanged<int>? onSelect,
  }) {
    return Row(
      children: List.generate(5, (index) {
        final level = index + 1;
        final selected = value == level;

        return Expanded(
          child: Padding(
            padding: EdgeInsets.only(right: index == 4 ? 0 : 8),
            child: MouseRegion(
              cursor: onSelect == null
                  ? SystemMouseCursors.basic
                  : SystemMouseCursors.click,
              child: GestureDetector(
                onTap: onSelect == null ? null : () => onSelect(level),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  height: 50,
                  decoration: BoxDecoration(
                    color: selected ? AppColors.mint : AppColors.background,
                    borderRadius: BorderRadius.circular(15),
                    border: Border.all(
                      color: selected ? AppColors.mint : AppColors.borderMint,
                      width: selected ? 1.4 : 1,
                    ),
                  ),
                  child: Center(
                    child: Text(
                      '$level',
                      style: TextStyle(
                        color: selected
                            ? Colors.white
                            : AppColors.navy
                            .withValues(alpha: onSelect == null ? 0.4 : 1),
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      }),
    );
  }

  Widget _levelLabels() {
    final style = TextStyle(
      color: AppColors.navy.withValues(alpha: 0.4),
      fontSize: 11,
    );

    return Padding(
      padding: const EdgeInsets.only(top: 9, left: 2, right: 2),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text('Restless', style: style),
          Text('Very settled', style: style),
        ],
      ),
    );
  }

  Widget _noteBox({required IconData icon, required String text}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.lightMint.withValues(alpha: 0.65),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.borderMint),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: AppColors.mint, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                color: AppColors.navy.withValues(alpha: 0.7),
                fontSize: 12.5,
                height: 1.55,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _scroll({required EdgeInsets padding, required Widget child}) {
    return ScrollConfiguration(
      behavior: ScrollConfiguration.of(context).copyWith(scrollbars: false),
      child: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: padding,
        child: child,
      ),
    );
  }

  // ==========================================================
  // SHELL
  // ==========================================================

  Widget _shell({
    required String title,
    required String subtitle,
    required IconData topIcon,
    required String topChip,
    required Widget Function(double hPad) wideBody,
    required Widget Function(double hPad, bool medium) narrowBody,
  }) {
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
                      child: _buildTopBar(title, subtitle, topIcon, topChip),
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
                    Expanded(
                      child: wide ? wideBody(hPad) : narrowBody(hPad, medium),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildTopBar(
      String title, String subtitle, IconData icon, String chip) {
    return Row(
      children: [
        MouseRegion(
          cursor: SystemMouseCursors.click,
          child: Material(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            child: InkWell(
              onTap: _handleBack,
              borderRadius: BorderRadius.circular(14),
              child: Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.borderMint),
                ),
                child: Icon(
                  _sessionComplete
                      ? Icons.close_rounded
                      : Icons.arrow_back_ios_new_rounded,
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
              Text(
                title,
                style: const TextStyle(
                  color: AppColors.navy,
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.2,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                subtitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: AppColors.navy.withValues(alpha: 0.5),
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 9),
          decoration: BoxDecoration(
            color: AppColors.lightMint,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.borderMint),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, color: AppColors.mint, size: 15),
              const SizedBox(width: 7),
              Text(
                chip,
                style: const TextStyle(
                  color: AppColors.navy,
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ==========================================================
  // INTRO / PROGRESS / HOW IT WORKS
  // ==========================================================

  Widget _buildIntro({required bool wide}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          wide ? 'Create a\nsteady rhythm.' : 'Create a steady rhythm.',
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
          'Box breathing follows four equal steps. Let the animation guide '
              'your attention instead of counting in your head.',
          style: TextStyle(
            color: AppColors.navy.withValues(alpha: 0.6),
            fontSize: 14,
            height: 1.5,
          ),
        ),
      ],
    );
  }

  Widget _buildProgressCompact() {
    final progress = _progress;
    final label = _sessionStarted
        ? 'Round $_currentRound of $_selectedRounds'
        : 'Four equal 4-second phases';

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.navy, Color(0xFF29495A)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: AppColors.navy.withValues(alpha: 0.14),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          SizedBox(
            width: 54,
            height: 54,
            child: Stack(
              alignment: Alignment.center,
              children: [
                SizedBox(
                  width: 54,
                  height: 54,
                  child: CircularProgressIndicator(
                    value: progress,
                    strokeWidth: 5,
                    strokeCap: StrokeCap.round,
                    backgroundColor: Colors.white.withValues(alpha: 0.12),
                    valueColor:
                    const AlwaysStoppedAnimation<Color>(AppColors.mint),
                  ),
                ),
                Text(
                  '${(progress * 100).round()}%',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Your breathing session',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  label,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.68),
                    fontSize: 12,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Desktop side panel: progress ring plus the four-phase checklist.
  Widget _buildProgressPanel() {
    final progress = _progress;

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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              SizedBox(
                width: 64,
                height: 64,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    SizedBox(
                      width: 64,
                      height: 64,
                      child: CircularProgressIndicator(
                        value: progress,
                        strokeWidth: 6,
                        strokeCap: StrokeCap.round,
                        backgroundColor: Colors.white.withValues(alpha: 0.12),
                        valueColor: const AlwaysStoppedAnimation<Color>(
                            AppColors.mint),
                      ),
                    ),
                    Text(
                      '${(progress * 100).round()}%',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'How it works',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      _sessionStarted
                          ? 'Round $_currentRound of $_selectedRounds'
                          : 'Four equal phases per round',
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.65),
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Container(height: 1, color: Colors.white.withValues(alpha: 0.1)),
          const SizedBox(height: 14),
          for (int i = 0; i < 4; i++)
            Builder(builder: (_) {
              final active = _sessionStarted && i == _phaseIndex;

              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 7),
                child: Row(
                  children: [
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 180),
                      width: 30,
                      height: 30,
                      decoration: BoxDecoration(
                        color: active
                            ? AppColors.mint
                            : Colors.white.withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: active
                              ? AppColors.mint
                              : Colors.white.withValues(alpha: 0.2),
                        ),
                      ),
                      child: Icon(_phaseIcons[i],
                          color: Colors.white, size: 16),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${i + 1}. ${_phases[i]}',
                            style: TextStyle(
                              color: Colors.white
                                  .withValues(alpha: active ? 1 : 0.8),
                              fontSize: 13.5,
                              fontWeight:
                              active ? FontWeight.w800 : FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '$_phaseSeconds seconds — ${_phaseInstructions[i].toLowerCase()}',
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.55),
                              fontSize: 11.5,
                              height: 1.35,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            }),
        ],
      ),
    );
  }

  /// Mobile / tablet version of the four steps.
  Widget _buildHowItWorks() {
    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _cardHeader(
            Icons.help_outline_rounded,
            'How box breathing works',
            'Four equal phases, repeated for each round.',
          ),
          const SizedBox(height: 16),
          for (int i = 0; i < 4; i++) ...[
            Row(
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: AppColors.lightMint,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(_phaseIcons[i], color: AppColors.mint, size: 20),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${i + 1}. ${_phases[i]}',
                        style: const TextStyle(
                          color: AppColors.navy,
                          fontSize: 13.5,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '$_phaseSeconds seconds — ${_phaseInstructions[i].toLowerCase()}.',
                        style: TextStyle(
                          color: AppColors.navy.withValues(alpha: 0.55),
                          fontSize: 12,
                          height: 1.35,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            if (i < 3)
              Container(
                margin: const EdgeInsets.only(left: 18, top: 4, bottom: 4),
                height: 12,
                width: 2,
                color: AppColors.borderMint,
              ),
          ],
        ],
      ),
    );
  }

  Widget _buildSafetyNote({bool showSupportLink = false}) {
    return Column(
      children: [
        _noteBox(
          icon: Icons.info_outline_rounded,
          text: 'Breathe comfortably and do not force your breath. If you '
              'feel dizzy, uncomfortable, or unwell, stop and return to '
              'normal breathing. MindMate exercises are general wellbeing '
              'tools and are not a substitute for professional care.',
        ),
        if (showSupportLink) ...[
          const SizedBox(height: 10),
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              onPressed: _openSafetySupport,
              icon: const Icon(Icons.support_agent_rounded,
                  color: AppColors.mint, size: 18),
              label: const Text(
                'Need more support? Open Safety Support',
                style: TextStyle(
                  color: AppColors.mint,
                  fontWeight: FontWeight.w800,
                  fontSize: 13,
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }

  // ==========================================================
  // BEFORE CHECK / PREPARATION
  // ==========================================================

  Widget _buildBeforeCheck() {
    final locked = _sessionStarted;

    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _cardHeader(
            Icons.favorite_border_rounded,
            'Before we begin',
            'How settled does your body feel right now?',
            trailing: _valueChip('$_beforeLevel/5', active: true),
          ),
          const SizedBox(height: 16),
          _levelSelector(
            value: _beforeLevel,
            onSelect: locked ? null : (v) => setState(() => _beforeLevel = v),
          ),
          _levelLabels(),
        ],
      ),
    );
  }

  Widget _buildPreparationCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(26),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.navy, Color(0xFF29495A)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(26),
        boxShadow: [
          BoxShadow(
            color: AppColors.navy.withValues(alpha: 0.14),
            blurRadius: 22,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            width: 76,
            height: 76,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.07),
              shape: BoxShape.circle,
              border: Border.all(
                color: AppColors.mint.withValues(alpha: 0.35),
              ),
            ),
            child: const Icon(
              Icons.self_improvement_rounded,
              color: AppColors.mint,
              size: 39,
            ),
          ),
          const SizedBox(height: 18),
          const Text(
            'Ready to find your rhythm?',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.3,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            'You will complete $_selectedRounds rounds, about '
                '${_formatDuration(_selectedRounds * 4 * _phaseSeconds)} in total. '
                'You can pause at any time.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.75),
              fontSize: 13.5,
              height: 1.55,
            ),
          ),
          const SizedBox(height: 22),
          _buildRoundSelector(),
          const SizedBox(height: 22),
          _primaryButton(
            label: 'Begin box breathing',
            icon: Icons.play_arrow_rounded,
            onPressed: _startExercise,
          ),
        ],
      ),
    );
  }

  Widget _buildRoundSelector() {
    const rounds = [2, 4, 6, 8];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Number of rounds',
          style: TextStyle(
            color: Colors.white.withValues(alpha: 0.7),
            fontSize: 12.5,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 10),
        Row(
          children: rounds.map((round) {
            final selected = _selectedRounds == round;

            return Expanded(
              child: Padding(
                padding: EdgeInsets.only(right: round == rounds.last ? 0 : 8),
                child: MouseRegion(
                  cursor: SystemMouseCursors.click,
                  child: GestureDetector(
                    onTap: () => setState(() => _selectedRounds = round),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 180),
                      height: 46,
                      decoration: BoxDecoration(
                        color: selected
                            ? AppColors.mint
                            : Colors.white.withValues(alpha: 0.07),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: selected
                              ? AppColors.mint
                              : Colors.white.withValues(alpha: 0.12),
                        ),
                      ),
                      child: Center(
                        child: Text(
                          '$round',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 14,
                            fontWeight:
                            selected ? FontWeight.w800 : FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  String _formatDuration(int totalSeconds) {
    final m = totalSeconds ~/ 60;
    final s = totalSeconds % 60;
    if (m == 0) return '$s seconds';
    if (s == 0) return m == 1 ? '1 minute' : '$m minutes';
    return '$m min $s sec';
  }

  // ==========================================================
  // BREATHING EXERCISE
  // ==========================================================

  Widget _buildMainPanel() {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 220),
      child: KeyedSubtree(
        key: ValueKey(_sessionStarted),
        child: _sessionStarted
            ? _buildBreathingExercise()
            : _buildPreparationCard(),
      ),
    );
  }

  Widget _buildBreathingExercise() {
    return _card(
      padding: const EdgeInsets.fromLTRB(20, 22, 20, 22),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Your breathing rhythm',
                      style: TextStyle(
                        color: AppColors.navy.withValues(alpha: 0.5),
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      'Round $_currentRound of $_selectedRounds',
                      style: const TextStyle(
                        color: AppColors.navy,
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.3,
                      ),
                    ),
                  ],
                ),
              ),
              _valueChip('$_currentRound / $_selectedRounds', active: true),
            ],
          ),
          const SizedBox(height: 18),
          LayoutBuilder(builder: (context, c) {
            final size = c.maxWidth.clamp(220.0, 320.0);
            return _buildBreathingVisual(size);
          }),
          const SizedBox(height: 18),
          Text(
            _paused ? 'Paused' : _phases[_phaseIndex],
            style: const TextStyle(
              color: AppColors.mint,
              fontSize: 18,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.3,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            _paused
                ? 'Take your time. Resume when you are ready.'
                : _phaseInstructions[_phaseIndex],
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppColors.navy,
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '$_secondsRemaining',
            style: const TextStyle(
              color: AppColors.navy,
              fontSize: 30,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 18),
          _buildPhaseIndicator(),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: _primaryButton(
                  label: _paused ? 'Resume' : 'Pause',
                  icon: _paused
                      ? Icons.play_arrow_rounded
                      : Icons.pause_rounded,
                  onPressed: _togglePause,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _secondaryButton(
                  label: 'End session',
                  icon: Icons.stop_rounded,
                  onPressed: _showLeaveDialog,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBreathingVisual(double size) {
    final outer = size * 0.84;
    final box = size * 0.58;

    return SizedBox(
      width: size,
      height: size,
      child: AnimatedBuilder(
        animation: _breathingController,
        builder: (context, child) {
          final t = Curves.easeInOut.transform(_breathingController.value);

          double scale;
          switch (_phaseIndex) {
            case 0:
              scale = 0.72 + (t * 0.28);
              break;
            case 1:
              scale = 1.0;
              break;
            case 2:
              scale = 1.0 - (t * 0.28);
              break;
            default:
              scale = 0.72;
          }

          return Stack(
            alignment: Alignment.center,
            children: [
              Container(
                width: outer,
                height: outer,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.lightMint.withValues(alpha: 0.45),
                ),
              ),
              Transform.scale(
                scale: scale,
                child: Container(
                  width: box,
                  height: box,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(box * 0.2),
                    gradient: const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [AppColors.mint, AppColors.navy],
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.mint.withValues(alpha: 0.22),
                        blurRadius: 28,
                        spreadRadius: 5,
                      ),
                    ],
                  ),
                  child: CustomPaint(
                    painter: _BoxBreathingPainter(),
                    child: Center(
                      child: Icon(
                        _paused
                            ? Icons.pause_rounded
                            : _phaseIcons[_phaseIndex],
                        color: Colors.white,
                        size: 34,
                      ),
                    ),
                  ),
                ),
              ),
              Positioned(
                top: 0,
                child: _cornerLabel('Inhale', _phaseIndex == 0),
              ),
              Positioned(
                right: 0,
                child: RotatedBox(
                  quarterTurns: 1,
                  child: _cornerLabel('Hold', _phaseIndex == 1),
                ),
              ),
              Positioned(
                bottom: 0,
                child: _cornerLabel('Exhale', _phaseIndex == 2),
              ),
              Positioned(
                left: 0,
                child: RotatedBox(
                  quarterTurns: 3,
                  child: _cornerLabel('Hold', _phaseIndex == 3),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _cornerLabel(String text, bool active) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
      decoration: BoxDecoration(
        color: active ? AppColors.mint : AppColors.lightMint,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: active ? Colors.white : AppColors.navy.withValues(alpha: 0.6),
          fontSize: 11,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }

  Widget _buildPhaseIndicator() {
    return Row(
      children: List.generate(4, (index) {
        final active = index == _phaseIndex;
        final done = index < _phaseIndex;

        return Expanded(
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            height: 6,
            margin: EdgeInsets.only(right: index == 3 ? 0 : 5),
            decoration: BoxDecoration(
              color: active || done
                  ? AppColors.mint.withValues(alpha: active ? 1 : 0.45)
                  : AppColors.borderMint,
              borderRadius: BorderRadius.circular(10),
            ),
          ),
        );
      }),
    );
  }

  // ==========================================================
  // RESULT
  // ==========================================================

  Widget _buildResultHero({required bool wide}) {
    return Column(
      crossAxisAlignment:
      wide ? CrossAxisAlignment.start : CrossAxisAlignment.center,
      children: [
        Container(
          width: 92,
          height: 92,
          decoration: BoxDecoration(
            color: AppColors.mint.withValues(alpha: 0.13),
            shape: BoxShape.circle,
          ),
          child: Container(
            margin: const EdgeInsets.all(10),
            decoration: const BoxDecoration(
              color: AppColors.mint,
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.air_rounded, color: Colors.white, size: 42),
          ),
        ),
        const SizedBox(height: 20),
        Text(
          'You found your rhythm.',
          textAlign: wide ? TextAlign.left : TextAlign.center,
          style: TextStyle(
            color: AppColors.navy,
            fontSize: wide ? 34 : 26,
            fontWeight: FontWeight.w800,
            height: 1.15,
            letterSpacing: -0.6,
          ),
        ),
        const SizedBox(height: 10),
        Text(
          'You gave yourself a few quiet minutes to slow down and follow '
              'one steady pattern.',
          textAlign: wide ? TextAlign.left : TextAlign.center,
          style: TextStyle(
            color: AppColors.navy.withValues(alpha: 0.6),
            fontSize: 14,
            height: 1.5,
          ),
        ),
      ],
    );
  }

  Widget _buildResultSummary() {
    final after = _afterLevel;
    final diff = after == null ? null : after - _beforeLevel;

    String message;
    if (diff == null) {
      message = 'Rate how settled you feel now to see your change.';
    } else if (diff > 0) {
      message = 'You feel more settled than when you started.';
    } else if (diff == 0) {
      message = 'Your level stayed the same. That is okay — try again '
          'whenever it helps.';
    } else {
      message = 'You feel less settled right now. If this continues, '
          'consider reaching out for support.';
    }

    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _cardHeader(
            Icons.insights_rounded,
            'Your breathing session',
            'A summary of what you completed.',
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _buildMetric(
                  icon: Icons.loop_rounded,
                  title: 'Rounds',
                  value: '$_selectedRounds',
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildMetric(
                  icon: Icons.timer_outlined,
                  title: 'Time',
                  value: _formatDuration(_selectedRounds * 4 * _phaseSeconds),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildMetric(
                  icon: Icons.grid_view_rounded,
                  title: 'Pattern',
                  value: '4 × 4',
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          const Text(
            'How settled does your body feel now?',
            style: TextStyle(
              color: AppColors.navy,
              fontSize: 14.5,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 12),
          _levelSelector(
            value: after,
            onSelect: (v) => setState(() => _afterLevel = v),
          ),
          _levelLabels(),
          const SizedBox(height: 16),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.lightMint,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                Icon(
                  diff == null || diff >= 0
                      ? Icons.favorite_border_rounded
                      : Icons.support_agent_rounded,
                  color: AppColors.mint,
                  size: 21,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    after == null
                        ? message
                        : 'Settledness: $_beforeLevel → $after / 5. $message',
                    style: const TextStyle(
                      color: AppColors.navy,
                      fontSize: 12.5,
                      height: 1.45,
                      fontWeight: FontWeight.w700,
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

  Widget _buildMetric({
    required IconData icon,
    required String title,
    required String value,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.lightMint,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: AppColors.mint, size: 22),
          const SizedBox(height: 9),
          Text(
            title,
            style: TextStyle(
              color: AppColors.navy.withValues(alpha: 0.5),
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: AppColors.navy,
              fontSize: 16,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReminder() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.navy, Color(0xFF29495A)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
      ),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.spa_rounded, color: AppColors.mint, size: 22),
              SizedBox(width: 10),
              Text(
                'A small reminder',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          SizedBox(height: 12),
          Text(
            'You do not have to make your mind completely quiet. Sometimes '
                'giving your attention one simple rhythm is enough for a pause.',
            style: TextStyle(
              color: Colors.white,
              fontSize: 13.5,
              height: 1.6,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildResultActions() {
    return Column(
      children: [
        _primaryButton(
          label: 'Breathe again',
          icon: Icons.refresh_rounded,
          onPressed: _restartExercise,
        ),
        const SizedBox(height: 12),
        _secondaryButton(
          label: 'Back to home',
          onPressed: () => Navigator.pop(context),
        ),
      ],
    );
  }

  Widget _buildResultShell() {
    return _shell(
      title: 'Breathing complete',
      subtitle: '$_selectedRounds rounds finished',
      topIcon: Icons.check_circle_outline_rounded,
      topChip: '$_selectedRounds/$_selectedRounds',
      wideBody: (hPad) => Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 360 + hPad,
            child: _scroll(
              padding: EdgeInsets.fromLTRB(hPad, 6, 22, 32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildResultHero(wide: true),
                  const SizedBox(height: 26),
                  _buildResultActions(),
                ],
              ),
            ),
          ),
          Expanded(
            child: _scroll(
              padding: EdgeInsets.fromLTRB(6, 6, hPad, 40),
              child: Column(
                children: [
                  _buildResultSummary(),
                  const SizedBox(height: 18),
                  _buildReminder(),
                  const SizedBox(height: 18),
                  _buildSafetyNote(showSupportLink: true),
                ],
              ),
            ),
          ),
        ],
      ),
      narrowBody: (hPad, medium) => _scroll(
        padding: EdgeInsets.fromLTRB(hPad, 16, hPad, 36),
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: Column(
              children: [
                _buildResultHero(wide: false),
                const SizedBox(height: 26),
                _buildResultSummary(),
                const SizedBox(height: 18),
                _buildReminder(),
                const SizedBox(height: 22),
                _buildResultActions(),
                const SizedBox(height: 20),
                _buildSafetyNote(showSupportLink: true),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ==========================================================
  // BUILD
  // ==========================================================

  Widget _buildExerciseShell() {
    return _shell(
      title: 'Box breathing',
      subtitle: 'Breathe in a steady four-part rhythm.',
      topIcon: Icons.loop_rounded,
      topChip: _sessionStarted
          ? '$_currentRound/$_selectedRounds'
          : '$_selectedRounds rounds',
      // Desktop: fixed left panel + independently scrolling exercise.
      wideBody: (hPad) => Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 360 + hPad,
            child: _scroll(
              padding: EdgeInsets.fromLTRB(hPad, 6, 22, 32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildIntro(wide: true),
                  const SizedBox(height: 26),
                  _buildProgressPanel(),
                  const SizedBox(height: 18),
                  _buildSafetyNote(),
                ],
              ),
            ),
          ),
          Expanded(
            child: _scroll(
              padding: EdgeInsets.fromLTRB(6, 6, hPad, 40),
              child: Column(
                children: [
                  _buildBeforeCheck(),
                  const SizedBox(height: 18),
                  _buildMainPanel(),
                ],
              ),
            ),
          ),
        ],
      ),
      // Mobile / tablet: single scrolling column.
      narrowBody: (hPad, medium) => _scroll(
        padding: EdgeInsets.fromLTRB(hPad, 4, hPad, 36),
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildIntro(wide: false),
                const SizedBox(height: 20),
                _buildProgressCompact(),
                const SizedBox(height: 22),
                if (!_sessionStarted) ...[
                  _buildBeforeCheck(),
                  const SizedBox(height: 18),
                ],
                _buildMainPanel(),
                const SizedBox(height: 18),
                _buildHowItWorks(),
                const SizedBox(height: 18),
                _buildSafetyNote(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !_sessionStarted,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _showLeaveDialog();
      },
      child: _sessionComplete ? _buildResultShell() : _buildExerciseShell(),
    );
  }
}

// ------------------------------------------------------------
// BREATHING BOX PAINTER
// ------------------------------------------------------------

class _BoxBreathingPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: 0.16)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;

    final inset = size.width * 0.13;
    final rect = Rect.fromLTWH(
      inset,
      inset,
      size.width - inset * 2,
      size.height - inset * 2,
    );

    canvas.drawRRect(
      RRect.fromRectAndRadius(rect, Radius.circular(size.width * 0.15)),
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
