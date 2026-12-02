import 'dart:async';

import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';

// Same breakpoints as the home and check-in screens.
const double _kTablet = 600;
const double _kDesktop = 900;

class FocusResetScreen extends StatefulWidget {
  const FocusResetScreen({super.key});

  @override
  State<FocusResetScreen> createState() => _FocusResetScreenState();
}

class _FocusResetScreenState extends State<FocusResetScreen> {
  final _taskController = TextEditingController();
  final _nextStepController = TextEditingController();
  final _distractionController = TextEditingController();

  Timer? _focusTimer;

  int _selectedMinutes = 2;
  int _secondsRemaining = 120;
  int _totalSeconds = 120;

  int _beforeFocus = 3;
  int _afterFocus = 3;

  bool _isRunning = false;
  bool _sessionComplete = false;

  String? _selectedDistraction;

  // Inline validation errors.
  String? _taskError;
  String? _nextStepError;

  final List<String> _distractions = [];

  final List<int> _focusDurations = const [1, 2, 5, 10, 15, 25];

  final List<String> _distractionReasons = const [
    'Too many thoughts',
    'Phone or social media',
    'Study or work pressure',
    'Stress or worry',
    'Tiredness',
    'I feel mentally scattered',
  ];

  @override
  void dispose() {
    _focusTimer?.cancel();
    _taskController.dispose();
    _nextStepController.dispose();
    _distractionController.dispose();
    super.dispose();
  }

  // ==========================================================
  // LOGIC
  // ==========================================================

  String get _formattedTime {
    final minutes = (_secondsRemaining ~/ 60).toString().padLeft(2, '0');
    final seconds = (_secondsRemaining % 60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  double get _progress {
    if (_totalSeconds == 0) return 0;
    return 1 - (_secondsRemaining / _totalSeconds);
  }

  /// 0 = preparing, 1 = ready, 2 = focusing, 3 = checking in.
  int get _currentStep {
    if (_sessionComplete) return 3;
    if (_isRunning) return 2;
    if (_taskController.text.trim().isNotEmpty) return 1;
    return 0;
  }

  void _selectFocusDuration(int minutes) {
    if (_isRunning) return;

    setState(() {
      _selectedMinutes = minutes;
      _totalSeconds = minutes * 60;
      _secondsRemaining = minutes * 60;
      _sessionComplete = false;
    });
  }

  void _startFocusSprint() {
    FocusScope.of(context).unfocus();

    final taskEmpty = _taskController.text.trim().isEmpty;
    final stepEmpty = _nextStepController.text.trim().isEmpty;

    if (taskEmpty || stepEmpty) {
      setState(() {
        _taskError = taskEmpty ? 'Choose one task to focus on.' : null;
        _nextStepError =
        stepEmpty ? 'Write one small next step.' : null;
      });
      _showMessage('Choose one task and write one small next step first.');
      return;
    }

    if (_isRunning) return;

    final durationInSeconds = _selectedMinutes * 60;

    setState(() {
      _taskError = null;
      _nextStepError = null;
      _isRunning = true;
      _sessionComplete = false;
      _totalSeconds = durationInSeconds;
      _secondsRemaining = durationInSeconds;
    });

    _focusTimer?.cancel();

    _focusTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }

      if (_secondsRemaining <= 1) {
        timer.cancel();

        setState(() {
          _secondsRemaining = 0;
          _isRunning = false;
          _sessionComplete = true;
        });

        _showCompletionMessage();
        return;
      }

      setState(() {
        _secondsRemaining--;
      });
    });
  }

  /// Stops a running sprint and resets the clock.
  void _stopSprint() {
    _focusTimer?.cancel();

    setState(() {
      _isRunning = false;
      _sessionComplete = false;
      _secondsRemaining = _selectedMinutes * 60;
      _totalSeconds = _selectedMinutes * 60;
    });
  }

  void _restartSprint() {
    _focusTimer?.cancel();

    final durationInSeconds = _selectedMinutes * 60;

    setState(() {
      _totalSeconds = durationInSeconds;
      _secondsRemaining = durationInSeconds;
      _isRunning = false;
      _sessionComplete = false;
      _distractions.clear();
    });
  }

  void _addDistraction() {
    final distraction = _distractionController.text.trim();
    if (distraction.isEmpty) return;

    setState(() {
      _distractions.add(distraction);
      _distractionController.clear();
    });
  }

  void _removeDistraction(int index) {
    setState(() {
      _distractions.removeAt(index);
    });
  }

  void _handleBack() {
    if (_isRunning) {
      _showMessage('Finish or stop the focus sprint before leaving.');
      return;
    }
    Navigator.pop(context);
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.navy,
      ),
    );
  }

  void _showCompletionMessage() {
    Future.delayed(const Duration(milliseconds: 250), () {
      if (!mounted) return;

      showDialog(
        context: context,
        builder: (dialogContext) {
          return Dialog(
            backgroundColor: Colors.white,
            insetPadding: const EdgeInsets.all(20),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(28),
            ),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 26, 24, 22),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 68,
                      height: 68,
                      decoration: BoxDecoration(
                        color: AppColors.lightMint,
                        shape: BoxShape.circle,
                        border: Border.all(color: AppColors.borderMint),
                      ),
                      child: const Icon(
                        Icons.check_rounded,
                        color: AppColors.mint,
                        size: 34,
                      ),
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'Focus sprint complete',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: AppColors.navy,
                        fontSize: 21,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.3,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'You gave one task your attention for '
                          '$_selectedMinutes minute${_selectedMinutes == 1 ? '' : 's'}. '
                          'Now take a moment to notice how you feel.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: AppColors.navy.withValues(alpha: 0.65),
                        fontSize: 13.5,
                        height: 1.55,
                      ),
                    ),
                    const SizedBox(height: 22),
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton(
                        onPressed: () => Navigator.pop(dialogContext),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.mint,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(15),
                          ),
                        ),
                        child: const Text(
                          'Continue',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      );
    });
  }

  // ==========================================================
  // SHARED BUILDING BLOCKS
  // ==========================================================

  /// White rounded card. Border turns red when [hasError] is true.
  Widget _card({required Widget child, bool hasError = false}) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: hasError
              ? Colors.red.withValues(alpha: 0.55)
              : AppColors.borderMint,
          width: hasError ? 1.4 : 1,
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

  Widget _inlineError(String? error) {
    if (error == null) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.only(top: 8, left: 2),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.error_outline_rounded, color: Colors.red, size: 16),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              error,
              style: const TextStyle(
                color: Colors.red,
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _fieldLabel(String text) {
    return Text(
      text,
      style: const TextStyle(
        color: AppColors.navy,
        fontSize: 14,
        fontWeight: FontWeight.w700,
      ),
    );
  }

  InputDecoration _inputDecoration({
    required String hintText,
    required IconData prefixIcon,
    bool error = false,
  }) {
    final borderColor =
    error ? Colors.red.withValues(alpha: 0.55) : AppColors.borderMint;

    return InputDecoration(
      hintText: hintText,
      hintStyle: TextStyle(
        color: AppColors.navy.withValues(alpha: 0.35),
        fontSize: 13,
      ),
      prefixIcon: Icon(prefixIcon, color: AppColors.mint, size: 20),
      filled: true,
      fillColor: AppColors.background,
      counterStyle: TextStyle(
        color: AppColors.navy.withValues(alpha: 0.35),
        fontSize: 11,
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 15),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: borderColor),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: borderColor),
      ),
      disabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: borderColor),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: AppColors.mint, width: 1.5),
      ),
    );
  }

  /// Row of 1-5 buttons that stretch to the available width.
  Widget _levelSelector({
    required int value,
    required ValueChanged<int> onChanged,
    bool enabled = true,
  }) {
    return Column(
      children: [
        Row(
          children: List.generate(5, (index) {
            final level = index + 1;
            final selected = value == level;

            return Expanded(
              child: Padding(
                padding: EdgeInsets.only(right: index == 4 ? 0 : 9),
                child: MouseRegion(
                  cursor: enabled
                      ? SystemMouseCursors.click
                      : SystemMouseCursors.basic,
                  child: GestureDetector(
                    onTap: enabled ? () => onChanged(level) : null,
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 180),
                      height: 52,
                      decoration: BoxDecoration(
                        color: selected
                            ? AppColors.lightMint
                            : AppColors.background,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: selected
                              ? AppColors.mint
                              : AppColors.borderMint,
                          width: selected ? 1.6 : 1,
                        ),
                        boxShadow: selected
                            ? [
                          BoxShadow(
                            color: AppColors.mint.withValues(alpha: 0.18),
                            blurRadius: 12,
                            offset: const Offset(0, 4),
                          ),
                        ]
                            : null,
                      ),
                      child: Center(
                        child: Text(
                          '$level',
                          style: TextStyle(
                            color: selected
                                ? AppColors.navy
                                : AppColors.navy.withValues(alpha: 0.55),
                            fontSize: 16,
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
        ),
        const SizedBox(height: 10),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Very scattered',
                style: TextStyle(
                  color: AppColors.navy.withValues(alpha: 0.4),
                  fontSize: 11,
                ),
              ),
              Text(
                'Very focused',
                style: TextStyle(
                  color: AppColors.navy.withValues(alpha: 0.4),
                  fontSize: 11,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ==========================================================
  // TOP BAR / INTRO / STEPPER
  // ==========================================================

  Widget _buildTopBar({required bool wide}) {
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
                'Focus Reset',
                style: TextStyle(
                  color: AppColors.navy,
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.2,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                'Clear the noise. Return to one thing.',
                style: TextStyle(
                  color: AppColors.navy.withValues(alpha: 0.5),
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),
        AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 9),
          decoration: BoxDecoration(
            color: _isRunning ? AppColors.mint : AppColors.lightMint,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: _isRunning ? AppColors.mint : AppColors.borderMint,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                _isRunning
                    ? Icons.timer_rounded
                    : Icons.timer_outlined,
                color: _isRunning ? Colors.white : AppColors.mint,
                size: 15,
              ),
              const SizedBox(width: 7),
              Text(
                _isRunning ? _formattedTime : '$_selectedMinutes min',
                style: TextStyle(
                  color: _isRunning ? Colors.white : AppColors.navy,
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

  Widget _buildIntro({required bool wide}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          wide ? 'Bring your\nattention back.' : 'Bring your attention back.',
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
          'When everything feels important, focusing on one small action '
              'can make starting feel easier.',
          style: TextStyle(
            color: AppColors.navy.withValues(alpha: 0.6),
            fontSize: 14,
            height: 1.5,
          ),
        ),
      ],
    );
  }

  Widget _buildStepper({bool onDark = false}) {
    final step = _currentStep;
    final labels = ['Prepare', 'Focus', 'Check'];
    // Which stepper node each label is active at.
    final activeAt = [0, 2, 3];

    final textColor = onDark ? Colors.white : AppColors.navy;
    final idleCircle =
    onDark ? Colors.white.withValues(alpha: 0.1) : AppColors.lightMint;
    final idleLine =
    onDark ? Colors.white.withValues(alpha: 0.15) : AppColors.borderMint;

    Widget node(int i) {
      final active = step >= activeAt[i];
      return Column(
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 250),
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: active ? AppColors.mint : idleCircle,
              shape: BoxShape.circle,
            ),
            child: Center(
              child: active && step > activeAt[i]
                  ? const Icon(Icons.check_rounded,
                  color: Colors.white, size: 17)
                  : Text(
                '${i + 1}',
                style: TextStyle(
                  color: active ? Colors.white : textColor,
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            labels[i],
            style: TextStyle(
              color: textColor.withValues(alpha: active ? 1 : 0.6),
              fontSize: 11,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      );
    }

    Widget line(bool active) {
      return Expanded(
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          height: 2,
          margin: const EdgeInsets.only(left: 6, right: 6, bottom: 21),
          color: active ? AppColors.mint : idleLine,
        ),
      );
    }

    return Row(
      children: [
        node(0),
        line(step >= 1),
        node(1),
        line(step >= 3),
        node(2),
      ],
    );
  }

  /// Compact stepper card for mobile / tablet.
  Widget _buildStepperCard() {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 4),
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
      child: _buildStepper(onDark: true),
    );
  }

  // ==========================================================
  // FORM SECTIONS
  // ==========================================================

  Widget _buildFocusLevelCard() {
    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _cardHeader(
            Icons.psychology_alt_outlined,
            'Check in',
            'How focused do you feel right now?',
            trailing: _valueChip('$_beforeFocus / 5', active: true),
          ),
          const SizedBox(height: 18),
          _levelSelector(
            value: _beforeFocus,
            enabled: !_isRunning,
            onChanged: (level) => setState(() => _beforeFocus = level),
          ),
          const SizedBox(height: 22),
          _fieldLabel('What is pulling your attention?'),
          const SizedBox(height: 12),
          Wrap(
            spacing: 9,
            runSpacing: 10,
            children: _distractionReasons.map((reason) {
              final selected = _selectedDistraction == reason;

              return MouseRegion(
                cursor: SystemMouseCursors.click,
                child: GestureDetector(
                  onTap: () {
                    setState(() {
                      _selectedDistraction = selected ? null : reason;
                    });
                  },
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
                          reason,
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
        ],
      ),
    );
  }

  Widget _buildTaskCard() {
    return _card(
      hasError: _taskError != null || _nextStepError != null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _cardHeader(
            Icons.task_alt_rounded,
            'Choose one thing',
            'Make the next step small enough to begin immediately.',
          ),
          const SizedBox(height: 18),
          _fieldLabel('What is the ONE thing you want to focus on?'),
          const SizedBox(height: 8),
          TextField(
            controller: _taskController,
            enabled: !_isRunning,
            maxLength: 80,
            textCapitalization: TextCapitalization.sentences,
            style: const TextStyle(color: AppColors.navy, fontSize: 14),
            decoration: _inputDecoration(
              hintText: 'e.g. Review one lecture topic',
              prefixIcon: Icons.task_alt_rounded,
              error: _taskError != null,
            ),
            onChanged: (_) {
              setState(() {
                if (_taskController.text.trim().isNotEmpty) {
                  _taskError = null;
                }
              });
            },
          ),
          _inlineError(_taskError),
          const SizedBox(height: 14),
          _fieldLabel('What is the smallest next action?'),
          const SizedBox(height: 8),
          TextField(
            controller: _nextStepController,
            enabled: !_isRunning,
            maxLength: 100,
            textCapitalization: TextCapitalization.sentences,
            style: const TextStyle(color: AppColors.navy, fontSize: 14),
            decoration: _inputDecoration(
              hintText: 'e.g. Read the first two pages',
              prefixIcon: Icons.play_arrow_rounded,
              error: _nextStepError != null,
            ),
            onChanged: (_) {
              if (_nextStepError != null &&
                  _nextStepController.text.trim().isNotEmpty) {
                setState(() => _nextStepError = null);
              }
            },
          ),
          _inlineError(_nextStepError),
          const SizedBox(height: 10),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                Icons.info_outline_rounded,
                size: 14,
                color: AppColors.navy.withValues(alpha: 0.4),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  'Keep it specific. You are not finishing everything — '
                      'you are simply starting.',
                  style: TextStyle(
                    color: AppColors.navy.withValues(alpha: 0.45),
                    fontSize: 11.5,
                    height: 1.4,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// Dark timer card with duration picker, ring timer and controls.
  Widget _buildSprintCard({required bool wide}) {
    final ringSize = wide ? 210.0 : 190.0;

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
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.center_focus_strong_rounded,
                  color: AppColors.mint,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Focus sprint',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16.5,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.2,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      'Choose how long you want to stay with one task.',
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.6),
                        fontSize: 12.5,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            alignment: WrapAlignment.center,
            children: _focusDurations.map((minutes) {
              final isSelected = _selectedMinutes == minutes;

              return MouseRegion(
                cursor: _isRunning
                    ? SystemMouseCursors.basic
                    : SystemMouseCursors.click,
                child: GestureDetector(
                  onTap: _isRunning ? null : () => _selectFocusDuration(minutes),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 15,
                      vertical: 9,
                    ),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? AppColors.mint
                          : Colors.white.withValues(alpha: 0.10),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: isSelected
                            ? AppColors.mint
                            : Colors.white.withValues(alpha: 0.20),
                      ),
                    ),
                    child: Text(
                      '$minutes min',
                      style: TextStyle(
                        color: Colors.white
                            .withValues(alpha: _isRunning && !isSelected ? 0.5 : 1),
                        fontSize: 12,
                        fontWeight:
                        isSelected ? FontWeight.w800 : FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 26),
          SizedBox(
            width: ringSize,
            height: ringSize,
            child: Stack(
              alignment: Alignment.center,
              children: [
                SizedBox(
                  width: ringSize,
                  height: ringSize,
                  child: CircularProgressIndicator(
                    value: _sessionComplete ? 1 : _progress,
                    strokeWidth: 9,
                    strokeCap: StrokeCap.round,
                    backgroundColor: Colors.white.withValues(alpha: 0.12),
                    valueColor: const AlwaysStoppedAnimation<Color>(
                      AppColors.mint,
                    ),
                  ),
                ),
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      _formattedTime,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 44,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      _isRunning
                          ? 'FOCUSING'
                          : _sessionComplete
                          ? 'COMPLETE'
                          : 'READY',
                      style: TextStyle(
                        color: AppColors.mint,
                        fontSize: 10.5,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.4,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),
          Text(
            _isRunning
                ? 'Stay with your chosen action. '
                'If another thought appears, park it.'
                : _sessionComplete
                ? 'Sprint complete. Take a moment to check in.'
                : 'For the next $_selectedMinutes minute'
                '${_selectedMinutes == 1 ? '' : 's'}, '
                'give one thing your full attention.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.82),
              fontSize: 13,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 20),
          if (_sessionComplete)
            SizedBox(
              width: double.infinity,
              height: 52,
              child: OutlinedButton.icon(
                onPressed: _restartSprint,
                icon: const Icon(Icons.refresh_rounded, color: AppColors.mint),
                label: const Text(
                  'Try Another Sprint',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                style: OutlinedButton.styleFrom(
                  side: BorderSide(
                    color: AppColors.mint.withValues(alpha: 0.8),
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
              ),
            )
          else if (_isRunning)
            SizedBox(
              width: double.infinity,
              height: 52,
              child: OutlinedButton.icon(
                onPressed: _stopSprint,
                icon: const Icon(Icons.stop_rounded, color: Colors.white),
                label: const Text(
                  'Stop Sprint',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                style: OutlinedButton.styleFrom(
                  side: BorderSide(
                    color: Colors.white.withValues(alpha: 0.35),
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
              ),
            )
          else
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton.icon(
                onPressed: _startFocusSprint,
                icon: const Icon(Icons.play_arrow_rounded),
                label: const Text(
                  'Start Focus Sprint',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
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
    );
  }

  Widget _buildDistractionParkingCard() {
    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _cardHeader(
            Icons.inbox_rounded,
            'Distraction parking',
            'Notice it. Park it. Return to your task.',
            trailing: _valueChip(
              '${_distractions.length} parked',
              active: _distractions.isNotEmpty,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _distractionController,
                  style: const TextStyle(color: AppColors.navy, fontSize: 14),
                  decoration: _inputDecoration(
                    hintText: 'Something distracting you?',
                    prefixIcon: Icons.push_pin_outlined,
                  ),
                  onSubmitted: (_) => _addDistraction(),
                ),
              ),
              const SizedBox(width: 10),
              MouseRegion(
                cursor: SystemMouseCursors.click,
                child: Material(
                  color: AppColors.mint,
                  borderRadius: BorderRadius.circular(14),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(14),
                    onTap: _addDistraction,
                    child: const SizedBox(
                      width: 52,
                      height: 52,
                      child: Icon(Icons.add_rounded, color: Colors.white),
                    ),
                  ),
                ),
              ),
            ],
          ),
          if (_distractions.isNotEmpty) ...[
            const SizedBox(height: 14),
            ...List.generate(_distractions.length, (index) {
              return Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 11,
                ),
                decoration: BoxDecoration(
                  color: AppColors.lightMint,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.borderMint),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.bookmark_border_rounded,
                      size: 17,
                      color: AppColors.mint,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        _distractions[index],
                        style: const TextStyle(
                          color: AppColors.navy,
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    MouseRegion(
                      cursor: SystemMouseCursors.click,
                      child: GestureDetector(
                        onTap: () => _removeDistraction(index),
                        child: Icon(
                          Icons.close_rounded,
                          size: 18,
                          color: AppColors.navy.withValues(alpha: 0.4),
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }),
          ],
        ],
      ),
    );
  }

  Widget _buildAfterFocusCard() {
    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _cardHeader(
            Icons.fact_check_outlined,
            'Check in again',
            'There is no right answer. Just notice your current state.',
            trailing: _valueChip('$_afterFocus / 5', active: true),
          ),
          const SizedBox(height: 18),
          const Text(
            'How focused do you feel now?',
            style: TextStyle(
              color: AppColors.navy,
              fontSize: 14,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 12),
          _levelSelector(
            value: _afterFocus,
            onChanged: (level) => setState(() => _afterFocus = level),
          ),
        ],
      ),
    );
  }

  Widget _buildResultBox({required String title, required String value}) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 6),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.borderMint),
      ),
      child: Column(
        children: [
          Text(
            title.toUpperCase(),
            style: TextStyle(
              color: AppColors.navy.withValues(alpha: 0.5),
              fontSize: 9.5,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.8,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: const TextStyle(
              color: AppColors.navy,
              fontSize: 15,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCompletionCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: AppColors.lightMint,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.borderMint),
      ),
      child: Column(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: const BoxDecoration(
              color: AppColors.mint,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.check_rounded,
              color: Colors.white,
              size: 30,
            ),
          ),
          const SizedBox(height: 14),
          const Text(
            'Focus reset complete',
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
            'You practiced returning your attention to one clear next '
                'step. That is the purpose of this reset.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: AppColors.navy.withValues(alpha: 0.65),
              fontSize: 13,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              Expanded(
                child: _buildResultBox(
                  title: 'Before',
                  value: '$_beforeFocus / 5',
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _buildResultBox(
                  title: 'After',
                  value: '$_afterFocus / 5',
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _buildResultBox(
                  title: 'Sprint',
                  value: '$_selectedMinutes min',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildReminderCard() {
    return _card(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: AppColors.lightMint,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.lightbulb_outline_rounded,
              color: AppColors.mint,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'A useful reminder',
                  style: TextStyle(
                    color: AppColors.navy,
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Focus is not about never getting distracted. It is about '
                      'noticing when your attention moves and gently returning it.',
                  style: TextStyle(
                    color: AppColors.navy.withValues(alpha: 0.65),
                    fontSize: 13,
                    height: 1.55,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSafetyNote() {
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
          const Icon(
            Icons.info_outline_rounded,
            color: AppColors.mint,
            size: 20,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'MindMate exercises are general wellbeing tools and are not a '
                  'substitute for professional mental-health care. If you feel '
                  'unsafe or are in immediate danger, seek appropriate emergency '
                  'or professional support.',
              style: TextStyle(
                color: AppColors.navy.withValues(alpha: 0.6),
                fontSize: 11.5,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Puts two cards side by side when there is room, otherwise stacks them.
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

  // ==========================================================
  // BUILD
  // ==========================================================

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !_isRunning,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) {
          _showMessage('Finish or stop the focus sprint before leaving.');
        }
      },
      child: Scaffold(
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
                      Expanded(
                        child: wide
                            ? _buildWideBody(hPad)
                            : _buildNarrowBody(hPad, medium),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  /// Desktop: fixed left panel (intro, steps, timer) + scrolling form.
  Widget _buildWideBody(double hPad) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 400 + hPad,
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
                  const SizedBox(height: 24),
                  _card(child: _buildStepper()),
                  const SizedBox(height: 18),
                  _buildSprintCard(wide: true),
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
                  _buildFocusLevelCard(),
                  const SizedBox(height: 18),
                  _buildTaskCard(),
                  const SizedBox(height: 18),
                  _buildDistractionParkingCard(),
                  if (_sessionComplete) ...[
                    const SizedBox(height: 18),
                    _pair(_buildAfterFocusCard(), _buildCompletionCard(), true),
                  ],
                  const SizedBox(height: 18),
                  _pair(_buildReminderCard(), _buildSafetyNote(), true),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  /// Mobile / tablet: single scrolling column of cards.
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
                _buildStepperCard(),
                const SizedBox(height: 22),
                _buildFocusLevelCard(),
                const SizedBox(height: 18),
                _buildTaskCard(),
                const SizedBox(height: 18),
                _buildSprintCard(wide: false),
                const SizedBox(height: 18),
                _buildDistractionParkingCard(),
                if (_sessionComplete) ...[
                  const SizedBox(height: 18),
                  _buildAfterFocusCard(),
                  const SizedBox(height: 18),
                  _buildCompletionCard(),
                ],
                const SizedBox(height: 18),
                _pair(_buildReminderCard(), _buildSafetyNote(), medium),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
