import 'dart:async';

import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import '../safety_support_screen.dart';

// Same breakpoints as the home and check-in screens.
const double _kTablet = 600;
const double _kDesktop = 900;

class GroundingScreen extends StatefulWidget {
  const GroundingScreen({super.key});

  @override
  State<GroundingScreen> createState() => _GroundingScreenState();
}

class _GroundingScreenState extends State<GroundingScreen> {
  static const int _stepSeconds = 30;

  int _currentSense = 0;

  int _groundingBefore = 3;
  int? _groundingAfter; // chosen by the user at the end, never assumed.

  bool _sessionStarted = false;
  bool _sessionComplete = false;

  Timer? _timer;
  int _secondsRemaining = _stepSeconds;

  final List<String> _senseNames = const [
    'See',
    'Touch',
    'Hear',
    'Smell',
    'Notice',
  ];

  final List<IconData> _senseIcons = const [
    Icons.visibility_rounded,
    Icons.pan_tool_alt_rounded,
    Icons.hearing_rounded,
    Icons.air_rounded,
    Icons.self_improvement_rounded,
  ];

  final List<String> _senseTitles = const [
    'Look around you',
    'Feel what is here',
    'Listen closely',
    'Notice the air',
    'Notice yourself',
  ];

  final List<String> _senseDescriptions = const [
    'Slowly look around and find three ordinary things you can see.',
    'Notice the physical sensations around you without changing them.',
    'Pause and identify two sounds — one nearby and one farther away.',
    'Notice one scent or simply pay attention to the air around you.',
    'Notice your breathing, posture, feet, and the space supporting you.',
  ];

  final List<String> _sensePrompts = const [
    'Find 3 things you can see.\n'
        'Notice their shape, colour, texture, or position.',
    'Find 2 things you can physically feel.\n'
        'For example: your feet on the floor or your hands touching something.',
    'Find 2 sounds.\n'
        'Notice which one is closest and which one is farther away.',
    'Find 1 smell or sensation in the air.\n'
        'There is no need to identify it perfectly.',
    'Take one slow breath.\n'
        'Notice your body being supported by the chair, floor, or bed.',
  ];

  final List<String?> _responses = [null, null, null, null, null];

  final List<String> _responseOptions = const [
    'I noticed something',
    'I found it easily',
    'It took some time',
    'I am not sure',
  ];

  int get _completedCount => _responses.where((r) => r != null).length;

  double get _progress => _completedCount / _responses.length;

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  // ==========================================================
  // LOGIC
  // ==========================================================

  void _startGrounding() {
    setState(() {
      _sessionStarted = true;
      _currentSense = 0;
      _secondsRemaining = _stepSeconds;
    });
    _startTimer();
  }

  void _startTimer() {
    _timer?.cancel();

    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }

      if (_secondsRemaining <= 1) {
        timer.cancel();
        setState(() => _secondsRemaining = 0);
        return;
      }

      setState(() => _secondsRemaining--);
    });
  }

  void _nextSense() {
    _timer?.cancel();

    if (_currentSense == _responses.length - 1) {
      setState(() {
        _sessionComplete = true;
        _groundingAfter = null;
      });
      return;
    }

    setState(() {
      _currentSense++;
      _secondsRemaining = _stepSeconds;
    });

    _startTimer();
  }

  void _restartExercise() {
    _timer?.cancel();

    setState(() {
      _currentSense = 0;
      _groundingBefore = 3;
      _groundingAfter = null;
      _sessionStarted = false;
      _sessionComplete = false;
      _secondsRemaining = _stepSeconds;

      for (int i = 0; i < _responses.length; i++) {
        _responses[i] = null;
      }
    });
  }

  void _openSafetySupport() {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const SafetySupportScreen()),
    );
  }

  void _showLeaveDialog() {
    _timer?.cancel();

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
            'Leave grounding?',
            style: TextStyle(
              color: AppColors.navy,
              fontWeight: FontWeight.w800,
            ),
          ),
          content: Text(
            'Your current grounding progress will be lost.',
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
                if (_secondsRemaining > 0) _startTimer();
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

  void _handleBack() {
    if (_sessionStarted && !_sessionComplete) {
      _showLeaveDialog();
    } else {
      Navigator.pop(context);
    }
  }

  // ==========================================================
  // SHARED BUILDING BLOCKS
  // ==========================================================

  /// White rounded card, identical to the check-in screen's card.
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
    double height = 56,
  }) {
    return SizedBox(
      width: double.infinity,
      height: height,
      child: ElevatedButton.icon(
        onPressed: onPressed,
        icon: Icon(icon, size: 20),
        label: Text(label),
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.mint,
          foregroundColor: Colors.white,
          disabledBackgroundColor: AppColors.borderMint,
          disabledForegroundColor: AppColors.navy.withValues(alpha: 0.4),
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
    IconData? icon,
  }) {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: OutlinedButton.icon(
        onPressed: onPressed,
        icon: Icon(icon ?? Icons.arrow_back_rounded,
            size: 18, color: AppColors.navy),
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

  /// Row of five 1–5 buttons that flex with the available width.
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
          Text('Disconnected', style: style),
          Text('Very grounded', style: style),
        ],
      ),
    );
  }

  // ==========================================================
  // SHELL (top bar + responsive body), shared by both states
  // ==========================================================

  Widget _shell({
    required String title,
    required String subtitle,
    required IconData leadIcon,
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
                      child: _buildTopBar(title, subtitle, leadIcon),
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

  Widget _buildTopBar(String title, String subtitle, IconData leadIcon) {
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
              Icon(leadIcon, color: AppColors.mint, size: 15),
              const SizedBox(width: 7),
              Text(
                '$_completedCount/${_responses.length}',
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
  // INTRO / PROGRESS
  // ==========================================================

  Widget _buildIntro({required bool wide}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          wide ? 'Find your way\nback to now.' : 'Find your way back to now.',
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
          'Grounding uses your senses to move your attention away from '
              'mental noise and toward what is happening around you right now.',
          style: TextStyle(
            color: AppColors.navy.withValues(alpha: 0.6),
            fontSize: 14,
            height: 1.5,
          ),
        ),
      ],
    );
  }

  /// Compact progress card for mobile / tablet.
  Widget _buildProgressCompact() {
    final progress = _progress;
    final label = _sessionStarted
        ? 'Step ${_currentSense + 1} of ${_responses.length}'
        : 'Five short sensory steps';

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
                    valueColor: const AlwaysStoppedAnimation<Color>(
                      AppColors.mint,
                    ),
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
                  'Your grounding session',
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

  /// Progress panel with checklist for the desktop side column.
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
                          AppColors.mint,
                        ),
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
              const Expanded(
                child: Text(
                  'Your progress',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Container(height: 1, color: Colors.white.withValues(alpha: 0.1)),
          const SizedBox(height: 14),
          for (int i = 0; i < _senseNames.length; i++)
            Builder(builder: (_) {
              final done = _responses[i] != null;
              final current = _sessionStarted && i == _currentSense && !done;

              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Row(
                  children: [
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 180),
                      width: 22,
                      height: 22,
                      decoration: BoxDecoration(
                        color: done
                            ? AppColors.mint
                            : Colors.white.withValues(alpha: 0.08),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: done || current
                              ? AppColors.mint
                              : Colors.white.withValues(alpha: 0.2),
                          width: current ? 1.6 : 1,
                        ),
                      ),
                      child: done
                          ? const Icon(Icons.check_rounded,
                          color: Colors.white, size: 14)
                          : null,
                    ),
                    const SizedBox(width: 12),
                    Text(
                      '${_senseNames[i]} — ${_senseTitles[i]}',
                      style: TextStyle(
                        color: Colors.white
                            .withValues(alpha: done || current ? 1 : 0.6),
                        fontSize: 13.5,
                        fontWeight:
                        done || current ? FontWeight.w700 : FontWeight.w500,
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

  // ==========================================================
  // BEFORE CHECK
  // ==========================================================

  Widget _buildGroundingCheck() {
    final locked = _sessionStarted;

    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _cardHeader(
            Icons.sensors_rounded,
            'Before we begin',
            'How grounded do you feel right now?',
            trailing: _valueChip('$_groundingBefore/5', active: true),
          ),
          const SizedBox(height: 16),
          _levelSelector(
            value: _groundingBefore,
            onSelect: locked
                ? null
                : (level) => setState(() => _groundingBefore = level),
          ),
          _levelLabels(),
        ],
      ),
    );
  }

  // ==========================================================
  // MAIN PANEL (start card / current sense)
  // ==========================================================

  Widget _buildMainPanel() {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 220),
      child: KeyedSubtree(
        key: ValueKey(_sessionStarted ? 'sense$_currentSense' : 'start'),
        child: _sessionStarted ? _buildCurrentSense() : _buildStartCard(),
      ),
    );
  }

  Widget _buildStartCard() {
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
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.08),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.sensors_rounded,
              color: AppColors.mint,
              size: 36,
            ),
          ),
          const SizedBox(height: 18),
          const Text(
            'Ready to ground yourself?',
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
            'You will move through five simple sensory steps, about 30 '
                'seconds each. There is nothing you need to do perfectly, and '
                'the timer is only a guide.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.75),
              fontSize: 13.5,
              height: 1.55,
            ),
          ),
          const SizedBox(height: 22),
          _primaryButton(
            label: 'Begin grounding',
            icon: Icons.play_arrow_rounded,
            onPressed: _startGrounding,
          ),
        ],
      ),
    );
  }

  Widget _buildCurrentSense() {
    final answered = _responses[_currentSense];
    final isLast = _currentSense == _responses.length - 1;

    return _card(
      padding: const EdgeInsets.all(22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: const BoxDecoration(
                  color: AppColors.lightMint,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  _senseIcons[_currentSense],
                  color: AppColors.mint,
                  size: 27,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Step ${_currentSense + 1} of ${_responses.length}',
                      style: TextStyle(
                        color: AppColors.navy.withValues(alpha: 0.5),
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      _senseTitles[_currentSense],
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
              const SizedBox(width: 10),
              _buildTimerCircle(),
            ],
          ),
          const SizedBox(height: 18),
          Text(
            _senseDescriptions[_currentSense],
            style: TextStyle(
              color: AppColors.navy.withValues(alpha: 0.65),
              fontSize: 14,
              height: 1.55,
            ),
          ),
          const SizedBox(height: 18),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: AppColors.navy,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    Icon(Icons.tips_and_updates_outlined,
                        color: AppColors.mint, size: 16),
                    SizedBox(width: 7),
                    Text(
                      'Try this',
                      style: TextStyle(
                        color: AppColors.mint,
                        fontSize: 12.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 9),
                Text(
                  _sensePrompts[_currentSense],
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 14.5,
                    height: 1.6,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),
          const Text(
            'How did that feel?',
            style: TextStyle(
              color: AppColors.navy,
              fontSize: 14.5,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 9,
            runSpacing: 10,
            children: _responseOptions.map((option) {
              final selected = answered == option;

              return MouseRegion(
                cursor: SystemMouseCursors.click,
                child: GestureDetector(
                  onTap: () =>
                      setState(() => _responses[_currentSense] = option),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 160),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 15,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: selected ? AppColors.lightMint : Colors.white,
                      borderRadius: BorderRadius.circular(22),
                      border: Border.all(
                        color:
                        selected ? AppColors.mint : AppColors.borderMint,
                        width: selected ? 1.4 : 1,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (selected) ...[
                          const Icon(Icons.check_rounded,
                              color: AppColors.mint, size: 15),
                          const SizedBox(width: 5),
                        ],
                        Text(
                          option,
                          style: TextStyle(
                            color: selected
                                ? AppColors.navy
                                : AppColors.navy.withValues(alpha: 0.65),
                            fontSize: 12.5,
                            fontWeight:
                            selected ? FontWeight.w700 : FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
          if (answered == null)
            Padding(
              padding: const EdgeInsets.only(top: 12, left: 2),
              child: Row(
                children: [
                  Icon(Icons.info_outline_rounded,
                      color: AppColors.navy.withValues(alpha: 0.45), size: 15),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      'Choose how this step felt to continue.',
                      style: TextStyle(
                        color: AppColors.navy.withValues(alpha: 0.5),
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 22),
          _primaryButton(
            label: isLast ? 'Finish grounding' : 'Next step',
            icon: isLast ? Icons.check_rounded : Icons.arrow_forward_rounded,
            onPressed: answered == null ? null : _nextSense,
          ),
        ],
      ),
    );
  }

  Widget _buildTimerCircle() {
    final finished = _secondsRemaining == 0;

    return SizedBox(
      width: 50,
      height: 50,
      child: Stack(
        alignment: Alignment.center,
        children: [
          SizedBox(
            width: 50,
            height: 50,
            child: CircularProgressIndicator(
              value: _secondsRemaining / _stepSeconds,
              strokeWidth: 4,
              strokeCap: StrokeCap.round,
              backgroundColor: AppColors.lightMint,
              valueColor: const AlwaysStoppedAnimation<Color>(AppColors.mint),
            ),
          ),
          finished
              ? const Icon(Icons.check_rounded,
              color: AppColors.mint, size: 20)
              : Text(
            '$_secondsRemaining',
            style: const TextStyle(
              color: AppColors.navy,
              fontSize: 12,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================================
  // NOTES
  // ==========================================================

  Widget _buildTip() {
    return _noteBox(
      icon: Icons.lightbulb_outline_rounded,
      text: 'Grounding is not about making every thought disappear. It is '
          'about giving your attention something real and present to '
          'connect with.',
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

  Widget _buildSafetyNote() {
    return Column(
      children: [
        _noteBox(
          icon: Icons.info_outline_rounded,
          text: 'MindMate exercises are general wellbeing tools and are not '
              'a substitute for professional mental-health care. If you feel '
              'unsafe or are in immediate danger, seek emergency or '
              'professional support.',
        ),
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
    );
  }

  // ==========================================================
  // RESULT
  // ==========================================================

  Widget _buildResultHero({required bool wide}) {
    return Column(
      crossAxisAlignment: wide ? CrossAxisAlignment.start : CrossAxisAlignment.center,
      children: [
        Container(
          width: 84,
          height: 84,
          decoration: BoxDecoration(
            color: AppColors.mint.withValues(alpha: 0.14),
            shape: BoxShape.circle,
          ),
          child: const Icon(
            Icons.explore_rounded,
            color: AppColors.mint,
            size: 46,
          ),
        ),
        const SizedBox(height: 20),
        Text(
          'You are back in the moment.',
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
          'You slowed down and gave your senses a chance to reconnect you '
              'with what is happening right now.',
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
    final after = _groundingAfter;
    final diff = after == null ? null : after - _groundingBefore;

    String changeText;
    if (diff == null) {
      changeText = 'Rate how grounded you feel now to see your change.';
    } else if (diff > 0) {
      changeText = 'You feel more grounded than when you started.';
    } else if (diff == 0) {
      changeText = 'Your level stayed the same. That is okay — try again '
          'whenever it helps.';
    } else {
      changeText = 'You feel less grounded right now. If this continues, '
          'consider reaching out for support.';
    }

    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _cardHeader(
            Icons.insights_rounded,
            'Your grounding check-in',
            'Compare how you felt before and after.',
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _buildMetric(
                  icon: Icons.sensors_rounded,
                  title: 'Before',
                  value: '$_groundingBefore / 5',
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildMetric(
                  icon: Icons.check_circle_outline_rounded,
                  title: 'After',
                  value: after == null ? '— / 5' : '$after / 5',
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          const Text(
            'How grounded do you feel now?',
            style: TextStyle(
              color: AppColors.navy,
              fontSize: 14.5,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 12),
          _levelSelector(
            value: after,
            onSelect: (level) => setState(() => _groundingAfter = level),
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
                  diff == null
                      ? Icons.check_circle_rounded
                      : diff >= 0
                      ? Icons.trending_up_rounded
                      : Icons.favorite_border_rounded,
                  color: AppColors.mint,
                  size: 21,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    diff == null
                        ? 'You completed all 5 grounding steps. $changeText'
                        : changeText,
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
      padding: const EdgeInsets.all(15),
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
            style: const TextStyle(
              color: AppColors.navy,
              fontSize: 18,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGroundingReminder() {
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
                'Carry this with you',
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
            'When your mind feels far away, return to something simple: look '
                'around, feel the ground, listen, breathe, and notice where you '
                'are.',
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
          label: 'Ground again',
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
      title: 'Grounding complete',
      subtitle: 'All 5 steps finished',
      leadIcon: Icons.check_circle_outline_rounded,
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
                  _buildGroundingReminder(),
                  const SizedBox(height: 18),
                  _buildSafetyNote(),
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
                _buildGroundingReminder(),
                const SizedBox(height: 22),
                _buildResultActions(),
                const SizedBox(height: 20),
                _buildSafetyNote(),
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
      title: 'Grounding',
      subtitle: 'Come back to the moment you are in.',
      leadIcon: Icons.explore_rounded,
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
                  _buildTip(),
                ],
              ),
            ),
          ),
          Expanded(
            child: _scroll(
              padding: EdgeInsets.fromLTRB(6, 6, hPad, 40),
              child: Column(
                children: [
                  _buildGroundingCheck(),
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
                  _buildGroundingCheck(),
                  const SizedBox(height: 18),
                ],
                _buildMainPanel(),
                const SizedBox(height: 18),
                _buildTip(),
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
      canPop: !_sessionStarted || _sessionComplete,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _showLeaveDialog();
      },
      child: _sessionComplete ? _buildResultShell() : _buildExerciseShell(),
    );
  }
}
