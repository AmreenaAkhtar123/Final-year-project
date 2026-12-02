import 'dart:async';

import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';

// Same breakpoints as the home and check-in screens.
const double _kTablet = 600;
const double _kDesktop = 900;

class DigitalDetoxScreen extends StatefulWidget {
  const DigitalDetoxScreen({super.key});

  @override
  State<DigitalDetoxScreen> createState() => _DigitalDetoxScreenState();
}

class _DigitalDetoxScreenState extends State<DigitalDetoxScreen> {
  Timer? _timer;
  DateTime? _endTime;

  // 0 = check-in, 1 = setup, 2 = challenge
  int _currentStep = 0;

  int? _screenTimeFeeling;
  String? _mainDistraction;
  int _selectedMinutes = 5;

  int _secondsRemaining = 300;

  bool _challengeStarted = false;
  bool _challengeComplete = false;

  // Inline validation errors (shown only after the user taps Continue).
  String? _feelingError;
  String? _distractionError;

  static const List<_Distraction> _distractions = [
    _Distraction('Social media', Icons.forum_outlined),
    _Distraction('Messages', Icons.chat_bubble_outline_rounded),
    _Distraction('Videos', Icons.play_circle_outline_rounded),
    _Distraction('Gaming', Icons.sports_esports_outlined),
    _Distraction('Constant checking', Icons.touch_app_outlined),
    _Distraction('Something else', Icons.more_horiz_rounded),
  ];

  static const List<_Feeling> _feelings = [
    _Feeling(1, Icons.sentiment_satisfied_alt_rounded, 'In control',
        'I use my phone intentionally.'),
    _Feeling(2, Icons.sentiment_neutral_rounded, 'A little distracted',
        'I check it more than I need to.'),
    _Feeling(3, Icons.sentiment_dissatisfied_rounded, 'Pulled toward it',
        'It is difficult to leave it alone.'),
    _Feeling(4, Icons.sync_problem_rounded, 'Constantly checking',
        'I reach for it almost automatically.'),
  ];

  // 25 min matches a standard focus session for studying.
  final List<int> _durations = const [2, 5, 10, 15, 25];

  static const List<String> _stepNames = [
    'Phone check-in',
    'Set up your detox',
    'Detox session',
  ];

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  // ==========================================================
  // TIMER (based on a wall-clock end time, so it stays accurate
  // even if the app is throttled in the background)
  // ==========================================================

  void _startChallenge() {
    setState(() {
      _challengeStarted = true;
      _secondsRemaining = _selectedMinutes * 60;
    });
    _runTimer();
  }

  void _runTimer() {
    _timer?.cancel();
    _endTime = DateTime.now().add(Duration(seconds: _secondsRemaining));

    _timer = Timer.periodic(const Duration(milliseconds: 500), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }

      final msLeft = _endTime!.difference(DateTime.now()).inMilliseconds;
      final secs = (msLeft / 1000).ceil();

      if (secs <= 0) {
        timer.cancel();
        setState(() => _secondsRemaining = 0);
        _finishChallenge();
        return;
      }

      if (secs != _secondsRemaining) {
        setState(() => _secondsRemaining = secs);
      }
    });
  }

  void _finishChallenge() {
    _timer?.cancel();

    setState(() {
      _challengeStarted = false;
      _challengeComplete = true;
    });
  }

  String _formatTime(int seconds) {
    final m = seconds ~/ 60;
    final s = seconds % 60;
    return '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }

  String _detoxMessage() {
    final total = _selectedMinutes * 60;

    if (_secondsRemaining > total * 0.75) {
      return 'The urge to check may appear. You do not have to act on it.';
    }
    if (_secondsRemaining > total * 0.45) {
      return 'Let your attention move somewhere else: your surroundings, your breath, or your thoughts.';
    }
    if (_secondsRemaining > total * 0.20) {
      return 'You are creating a small space between the impulse and the action.';
    }
    return 'Almost there. Stay with the moment you chose for yourself.';
  }

  // ==========================================================
  // NAVIGATION
  // ==========================================================

  void _continueFromCheckIn() {
    if (_screenTimeFeeling == null) {
      setState(() => _feelingError = 'Please choose how you feel before continuing.');
      return;
    }
    setState(() {
      _feelingError = null;
      _currentStep = 1;
    });
  }

  void _continueFromSetup() {
    if (_mainDistraction == null) {
      setState(() =>
      _distractionError = 'Choose what you want to step away from.');
      return;
    }
    setState(() {
      _distractionError = null;
      _secondsRemaining = _selectedMinutes * 60;
      _currentStep = 2;
    });
  }

  void _goBackOneStep() {
    if (_currentStep > 0) {
      setState(() => _currentStep--);
    }
  }

  void _handleBack() {
    if (_challengeStarted) {
      _showLeaveDialog();
    } else {
      Navigator.of(context).pop();
    }
  }

  void _restartExercise() {
    _timer?.cancel();

    setState(() {
      _currentStep = 0;
      _screenTimeFeeling = null;
      _mainDistraction = null;
      _feelingError = null;
      _distractionError = null;
      _selectedMinutes = 5;
      _secondsRemaining = 300;
      _challengeStarted = false;
      _challengeComplete = false;
    });
  }

  // ==========================================================
  // LEAVE DIALOG
  // ==========================================================

  void _showLeaveDialog() {
    // Pause while the dialog is open.
    _timer?.cancel();

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: Colors.white,
          insetPadding: const EdgeInsets.all(20),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          title: const Text(
            'End your detox?',
            style: TextStyle(
              color: AppColors.navy,
              fontWeight: FontWeight.w800,
              fontSize: 19,
            ),
          ),
          content: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 380),
            child: const Text(
              'Your current detox progress will be lost.',
              style: TextStyle(
                color: AppColors.textDark,
                fontSize: 14,
                height: 1.5,
              ),
            ),
          ),
          actionsPadding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(dialogContext).pop();
                if (_challengeStarted) _runTimer();
              },
              child: const Text(
                'Keep going',
                style: TextStyle(
                  color: AppColors.mint,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(dialogContext).pop();
                _timer?.cancel();
                setState(() => _challengeStarted = false);

                // Wait one frame so PopScope allows the pop.
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  if (mounted) Navigator.of(context).pop();
                });
              },
              child: const Text(
                'End detox',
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

  /// White rounded card. Border turns red when [error] is set.
  Widget _card({required Widget child, String? error}) {
    final hasError = error != null;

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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          child,
          if (hasError) _buildInlineError(error),
        ],
      ),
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

  Widget _buildInlineError(String? error) {
    if (error == null) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.only(top: 12, left: 2),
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

  Widget _primaryButton({
    required String text,
    required IconData icon,
    required VoidCallback onPressed,
  }) {
    return SizedBox(
      width: double.infinity,
      height: 56,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.mint,
          foregroundColor: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(17),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 20),
            const SizedBox(width: 9),
            Flexible(
              child: Text(
                text,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _secondaryButton({
    required String text,
    required VoidCallback onPressed,
    IconData? icon,
  }) {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          backgroundColor: Colors.white,
          side: const BorderSide(color: AppColors.borderMint),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (icon != null) ...[
              Icon(icon, color: AppColors.navy, size: 18),
              const SizedBox(width: 8),
            ],
            Text(
              text,
              style: const TextStyle(
                color: AppColors.navy,
                fontSize: 14,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _infoNote({required IconData icon, required String text}) {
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
              style: const TextStyle(
                color: AppColors.textDark,
                fontSize: 12.5,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetoxTip() => _infoNote(
    icon: Icons.lightbulb_outline_rounded,
    text: 'A digital detox does not have to mean avoiding technology '
        'completely. Even a few intentional minutes without checking can '
        'help you notice where your attention naturally goes. Try one '
        'before or after a study session.',
  );

  Widget _buildSafetyNote() => _infoNote(
    icon: Icons.info_outline_rounded,
    text: 'Digital detox is an optional wellbeing exercise. Keep your '
        'phone available if you need it for safety, work, caregiving, '
        'accessibility, or important communication.',
  );

  // ==========================================================
  // TOP BAR / INTRO / PROGRESS
  // ==========================================================

  Widget _buildTopBar({required bool wide}) {
    final stepNumber = _currentStep + 1;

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
                'Digital Detox',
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
                  _stepNames[_currentStep],
                  style: TextStyle(
                    color: AppColors.navy.withValues(alpha: 0.5),
                    fontSize: 12,
                  ),
                ),
              ],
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
              const Icon(
                Icons.timeline_rounded,
                color: AppColors.mint,
                size: 15,
              ),
              const SizedBox(width: 7),
              Text(
                '$stepNumber/${_stepNames.length}',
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

  Widget _buildIntro({required bool wide}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          wide ? 'Put the phone\ndown for a while.' : 'Put the phone down.',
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
          'This is not about quitting technology. It is about choosing a '
              'short moment where your attention belongs to you.',
          style: TextStyle(
            color: AppColors.navy.withValues(alpha: 0.6),
            fontSize: 14,
            height: 1.5,
          ),
        ),
      ],
    );
  }

  double get _progressValue {
    if (_challengeComplete) return 1;
    return _currentStep / _stepNames.length;
  }

  /// Compact progress card for mobile / tablet.
  Widget _buildProgressCompact() {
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
                    value: _progressValue == 0 ? 0.04 : _progressValue,
                    strokeWidth: 5,
                    strokeCap: StrokeCap.round,
                    backgroundColor: Colors.white.withValues(alpha: 0.12),
                    valueColor: const AlwaysStoppedAnimation<Color>(
                      AppColors.mint,
                    ),
                  ),
                ),
                Text(
                  '${_currentStep + 1}/${_stepNames.length}',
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
                Text(
                  _stepNames[_currentStep],
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'A few intentional minutes can make a difference.',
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

  /// Progress card with checklist for the desktop side panel.
  Widget _buildProgressPanel() {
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
                        value: _progressValue == 0 ? 0.04 : _progressValue,
                        strokeWidth: 6,
                        strokeCap: StrokeCap.round,
                        backgroundColor: Colors.white.withValues(alpha: 0.12),
                        valueColor: const AlwaysStoppedAnimation<Color>(
                          AppColors.mint,
                        ),
                      ),
                    ),
                    Text(
                      '${(_progressValue * 100).round()}%',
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
          for (var i = 0; i < _stepNames.length; i++)
            _progressRow(
              label: _stepNames[i],
              done: i < _currentStep,
              current: i == _currentStep,
            ),
        ],
      ),
    );
  }

  Widget _progressRow({
    required String label,
    required bool done,
    required bool current,
  }) {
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
                  : Colors.white.withValues(alpha: current ? 0.16 : 0.08),
              shape: BoxShape.circle,
              border: Border.all(
                color: done || current
                    ? AppColors.mint
                    : Colors.white.withValues(alpha: 0.2),
                width: current ? 1.6 : 1,
              ),
            ),
            child: done
                ? const Icon(Icons.check_rounded, color: Colors.white, size: 14)
                : null,
          ),
          const SizedBox(width: 12),
          Text(
            label,
            style: TextStyle(
              color: Colors.white.withValues(alpha: done || current ? 1 : 0.6),
              fontSize: 13.5,
              fontWeight: done || current ? FontWeight.w700 : FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================================
  // STEP 1: CHECK-IN
  // ==========================================================

  Widget _buildCheckInStep(bool roomy) {
    final options = _feelings.map(_buildFeelingOption).toList();

    return Column(
      key: const ValueKey('step-0'),
      children: [
        _card(
          error: _feelingError,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _cardHeader(
                Icons.phone_iphone_rounded,
                'How has your phone been feeling lately?',
                'There is no right answer. Choose what feels closest.',
              ),
              const SizedBox(height: 16),
              if (roomy)
                _twoColumnGrid(options)
              else
                Column(children: options),
            ],
          ),
        ),
        const SizedBox(height: 18),
        _primaryButton(
          text: 'Continue',
          icon: Icons.arrow_forward_rounded,
          onPressed: _continueFromCheckIn,
        ),
      ],
    );
  }

  Widget _twoColumnGrid(List<Widget> items) {
    final rows = <Widget>[];
    for (var i = 0; i < items.length; i += 2) {
      rows.add(
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(child: items[i]),
              const SizedBox(width: 12),
              Expanded(
                child: i + 1 < items.length ? items[i + 1] : const SizedBox(),
              ),
            ],
          ),
        ),
      );
    }
    return Column(children: rows);
  }

  Widget _buildFeelingOption(_Feeling f) {
    final selected = _screenTimeFeeling == f.value;

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: () {
          setState(() {
            _screenTimeFeeling = f.value;
            _feelingError = null;
          });
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: selected ? AppColors.lightMint : AppColors.background,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: selected ? AppColors.mint : AppColors.borderMint,
              width: selected ? 1.6 : 1,
            ),
            boxShadow: selected
                ? [
              BoxShadow(
                color: AppColors.mint.withValues(alpha: 0.18),
                blurRadius: 14,
                offset: const Offset(0, 5),
              ),
            ]
                : null,
          ),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: selected
                      ? AppColors.mint.withValues(alpha: 0.14)
                      : Colors.white,
                  borderRadius: BorderRadius.circular(13),
                ),
                child: Icon(
                  f.icon,
                  color: selected
                      ? AppColors.mint
                      : AppColors.navy.withValues(alpha: 0.55),
                  size: 23,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      f.title,
                      style: TextStyle(
                        color: AppColors.navy,
                        fontSize: 14,
                        fontWeight:
                        selected ? FontWeight.w800 : FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      f.subtitle,
                      style: TextStyle(
                        color: AppColors.navy.withValues(alpha: 0.55),
                        fontSize: 12,
                        height: 1.35,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Icon(
                selected
                    ? Icons.radio_button_checked_rounded
                    : Icons.radio_button_off_rounded,
                color: selected ? AppColors.mint : AppColors.borderMint,
                size: 22,
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ==========================================================
  // STEP 2: SETUP
  // ==========================================================

  Widget _buildSetupStep(bool roomy) {
    return Column(
      key: const ValueKey('step-1'),
      children: [
        _card(
          error: _distractionError,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _cardHeader(
                Icons.notifications_paused_outlined,
                'What usually pulls you back?',
                'Pick the main thing you want some distance from today.',
              ),
              const SizedBox(height: 16),
              Wrap(
                spacing: 9,
                runSpacing: 10,
                children: _distractions.map((item) {
                  final selected = _mainDistraction == item.label;

                  return MouseRegion(
                    cursor: SystemMouseCursors.click,
                    child: GestureDetector(
                      onTap: () {
                        setState(() {
                          _mainDistraction = item.label;
                          _distractionError = null;
                        });
                      },
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 160),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 15,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color:
                          selected ? AppColors.lightMint : Colors.white,
                          borderRadius: BorderRadius.circular(22),
                          border: Border.all(
                            color: selected
                                ? AppColors.mint
                                : AppColors.borderMint,
                            width: selected ? 1.4 : 1,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              selected ? Icons.check_rounded : item.icon,
                              color: selected
                                  ? AppColors.mint
                                  : AppColors.navy.withValues(alpha: 0.5),
                              size: 16,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              item.label,
                              style: TextStyle(
                                color: selected
                                    ? AppColors.navy
                                    : AppColors.navy.withValues(alpha: 0.65),
                                fontSize: 12.5,
                                fontWeight: selected
                                    ? FontWeight.w700
                                    : FontWeight.w500,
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
        ),
        const SizedBox(height: 18),
        _card(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _cardHeader(
                Icons.timer_outlined,
                'Choose your detox window',
                'Start small. You can always take another one.',
                trailing: _valueChip('$_selectedMinutes min', active: true),
              ),
              const SizedBox(height: 16),
              Row(
                children: List.generate(_durations.length, (index) {
                  final minutes = _durations[index];
                  final selected = _selectedMinutes == minutes;

                  return Expanded(
                    child: Padding(
                      padding: EdgeInsets.only(
                        right: index == _durations.length - 1
                            ? 0
                            : (roomy ? 10 : 6),
                      ),
                      child: MouseRegion(
                        cursor: SystemMouseCursors.click,
                        child: GestureDetector(
                          onTap: () {
                            setState(() {
                              _selectedMinutes = minutes;
                              _secondsRemaining = minutes * 60;
                            });
                          },
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 180),
                            height: roomy ? 58 : 52,
                            decoration: BoxDecoration(
                              color: selected
                                  ? AppColors.navy
                                  : AppColors.background,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: selected
                                    ? AppColors.navy
                                    : AppColors.borderMint,
                              ),
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  '$minutes',
                                  style: TextStyle(
                                    color: selected
                                        ? Colors.white
                                        : AppColors.navy,
                                    fontSize: roomy ? 18 : 16,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                Text(
                                  'min',
                                  style: TextStyle(
                                    color: selected
                                        ? Colors.white.withValues(alpha: 0.7)
                                        : AppColors.navy
                                        .withValues(alpha: 0.5),
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                }),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        _primaryButton(
          text: 'Set my detox',
          icon: Icons.arrow_forward_rounded,
          onPressed: _continueFromSetup,
        ),
        const SizedBox(height: 12),
        _secondaryButton(
          text: 'Back',
          icon: Icons.arrow_back_rounded,
          onPressed: _goBackOneStep,
        ),
      ],
    );
  }

  // ==========================================================
  // STEP 3: CHALLENGE
  // ==========================================================

  Widget _buildChallengeStep() {
    return Column(
      key: ValueKey('step-2-$_challengeStarted'),
      children: [
        _card(
          child: Column(
            children: [
              _cardHeader(
                Icons.phonelink_erase_rounded,
                'Phone down. Life on.',
                _challengeStarted
                    ? 'Stay away from your phone until the timer finishes.'
                    : 'Place your phone out of reach, then start your detox.',
              ),
              const SizedBox(height: 22),
              if (_challengeStarted)
                _buildTimerRing()
              else
                _buildPhoneVisual(),
              const SizedBox(height: 22),
              if (_challengeStarted)
                _buildActiveMessage()
              else
                _buildStartHint(),
            ],
          ),
        ),
        const SizedBox(height: 18),
        if (!_challengeStarted) ...[
          _primaryButton(
            text: 'Start $_selectedMinutes minute detox',
            icon: Icons.play_arrow_rounded,
            onPressed: _startChallenge,
          ),
          const SizedBox(height: 12),
          _secondaryButton(
            text: 'Back',
            icon: Icons.arrow_back_rounded,
            onPressed: _goBackOneStep,
          ),
        ] else
          _secondaryButton(
            text: 'End early',
            icon: Icons.stop_circle_outlined,
            onPressed: _showLeaveDialog,
          ),
      ],
    );
  }

  Widget _buildPhoneVisual() {
    return SizedBox(
      width: 210,
      height: 210,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: 200,
            height: 200,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.lightMint,
            ),
          ),
          Container(
            width: 105,
            height: 150,
            decoration: BoxDecoration(
              color: AppColors.navy,
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                BoxShadow(
                  color: AppColors.navy.withValues(alpha: 0.16),
                  blurRadius: 20,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                Positioned(
                  top: 10,
                  child: Container(
                    width: 30,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.25),
                      borderRadius: BorderRadius.circular(5),
                    ),
                  ),
                ),
                Container(
                  width: 55,
                  height: 55,
                  decoration: BoxDecoration(
                    color: AppColors.mint.withValues(alpha: 0.15),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.notifications_off_rounded,
                    color: AppColors.mint,
                    size: 27,
                  ),
                ),
                Positioned(
                  bottom: 9,
                  child: Container(
                    width: 22,
                    height: 3,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.25),
                      borderRadius: BorderRadius.circular(5),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Positioned(
            right: 18,
            top: 26,
            child: Container(
              width: 43,
              height: 43,
              decoration: BoxDecoration(
                color: AppColors.mint,
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 4),
              ),
              child: const Icon(
                Icons.check_rounded,
                color: Colors.white,
                size: 22,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStartHint() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: AppColors.lightMint,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: AppColors.borderMint),
      ),
      child: Row(
        children: [
          const Icon(Icons.place_rounded, color: AppColors.mint, size: 21),
          const SizedBox(width: 10),
          const Expanded(
            child: Text(
              'Put the phone face-down or somewhere you cannot casually reach it.',
              style: TextStyle(
                color: AppColors.navy,
                fontSize: 12.5,
                height: 1.45,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTimerRing() {
    final total = _selectedMinutes * 60;
    final progress = (1 - (_secondsRemaining / total)).clamp(0.0, 1.0);

    return SizedBox(
      width: 220,
      height: 220,
      child: Stack(
        alignment: Alignment.center,
        children: [
          SizedBox(
            width: 220,
            height: 220,
            child: CircularProgressIndicator(
              value: progress,
              strokeWidth: 10,
              strokeCap: StrokeCap.round,
              backgroundColor: AppColors.lightMint,
              valueColor: const AlwaysStoppedAnimation<Color>(AppColors.mint),
            ),
          ),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                _formatTime(_secondsRemaining),
                style: const TextStyle(
                  color: AppColors.navy,
                  fontSize: 46,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Your phone is off duty',
                style: TextStyle(
                  color: AppColors.navy.withValues(alpha: 0.55),
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildActiveMessage() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.navy,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          const Icon(Icons.visibility_off_rounded,
              color: AppColors.mint, size: 22),
          const SizedBox(width: 12),
          Expanded(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 300),
              child: Text(
                _detoxMessage(),
                key: ValueKey(_detoxMessage()),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 13,
                  height: 1.45,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCurrentStep(bool roomy) {
    final Widget step;

    if (_currentStep == 0) {
      step = _buildCheckInStep(roomy);
    } else if (_currentStep == 1) {
      step = _buildSetupStep(roomy);
    } else {
      step = _buildChallengeStep();
    }

    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 220),
      child: step,
    );
  }

  // ==========================================================
  // BUILD
  // ==========================================================

  @override
  Widget build(BuildContext context) {
    if (_challengeComplete) {
      return _buildResultScreen();
    }

    return PopScope(
      canPop: !_challengeStarted,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _showLeaveDialog();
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

  /// Desktop: fixed left panel + independently scrolling step area.
  Widget _buildWideBody(double hPad) {
    final noBars = ScrollConfiguration.of(context).copyWith(scrollbars: false);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 360 + hPad,
          child: ScrollConfiguration(
            behavior: noBars,
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(hPad, 6, 22, 32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildIntro(wide: true),
                  const SizedBox(height: 26),
                  _buildProgressPanel(),
                  const SizedBox(height: 18),
                  _buildDetoxTip(),
                ],
              ),
            ),
          ),
        ),
        Expanded(
          child: ScrollConfiguration(
            behavior: noBars,
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: EdgeInsets.fromLTRB(6, 6, hPad, 40),
              child: Align(
                alignment: Alignment.topCenter,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 720),
                  child: Column(
                    children: [
                      _buildCurrentStep(true),
                      const SizedBox(height: 18),
                      _buildSafetyNote(),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  /// Mobile / tablet: single scrolling column.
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
                _buildProgressCompact(),
                const SizedBox(height: 22),
                _buildCurrentStep(medium),
                const SizedBox(height: 18),
                _buildDetoxTip(),
                const SizedBox(height: 14),
                _buildSafetyNote(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ==========================================================
  // RESULT SCREEN
  // ==========================================================

  Widget _buildResultScreen() {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final w = constraints.maxWidth;
            final hPad = w >= _kDesktop
                ? 40.0
                : w >= _kTablet
                ? 28.0
                : 20.0;

            return Align(
              alignment: Alignment.topCenter,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 680),
                child: Column(
                  children: [
                    Padding(
                      padding: EdgeInsets.fromLTRB(hPad, 16, hPad, 12),
                      child: Row(
                        children: [
                          MouseRegion(
                            cursor: SystemMouseCursors.click,
                            child: Material(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(14),
                              child: InkWell(
                                borderRadius: BorderRadius.circular(14),
                                onTap: () => Navigator.of(context).pop(),
                                child: Container(
                                  width: 44,
                                  height: 44,
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(14),
                                    border: Border.all(
                                      color: AppColors.borderMint,
                                    ),
                                  ),
                                  child: const Icon(
                                    Icons.close_rounded,
                                    size: 20,
                                    color: AppColors.navy,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 14),
                          const Expanded(
                            child: Text(
                              'Detox complete',
                              style: TextStyle(
                                color: AppColors.navy,
                                fontSize: 18,
                                fontWeight: FontWeight.w800,
                                letterSpacing: -0.2,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      height: 1.5,
                      margin: EdgeInsets.symmetric(horizontal: hPad),
                      decoration: BoxDecoration(
                        color: AppColors.mint.withValues(alpha: 0.55),
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                    Expanded(
                      child: ScrollConfiguration(
                        behavior: ScrollConfiguration.of(context)
                            .copyWith(scrollbars: false),
                        child: SingleChildScrollView(
                          physics: const BouncingScrollPhysics(),
                          padding: EdgeInsets.fromLTRB(hPad, 24, hPad, 36),
                          child: Column(
                            children: [
                              _buildCompletionIcon(),
                              const SizedBox(height: 20),
                              const Text(
                                'You chose your attention.',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: AppColors.navy,
                                  fontSize: 27,
                                  fontWeight: FontWeight.w800,
                                  height: 1.2,
                                  letterSpacing: -0.6,
                                ),
                              ),
                              const SizedBox(height: 10),
                              Text(
                                'For a few minutes, your phone waited while you stayed with the moment.',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: AppColors.navy.withValues(alpha: 0.6),
                                  fontSize: 14,
                                  height: 1.5,
                                ),
                              ),
                              const SizedBox(height: 26),
                              _buildResultSummary(),
                              const SizedBox(height: 18),
                              _buildTakeawayCard(),
                              const SizedBox(height: 24),
                              _primaryButton(
                                text: 'Take another detox',
                                icon: Icons.refresh_rounded,
                                onPressed: _restartExercise,
                              ),
                              const SizedBox(height: 12),
                              _secondaryButton(
                                text: 'Back to home',
                                onPressed: () => Navigator.of(context).pop(),
                              ),
                              const SizedBox(height: 22),
                              _buildSafetyNote(),
                            ],
                          ),
                        ),
                      ),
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

  Widget _buildCompletionIcon() {
    return Container(
      width: 96,
      height: 96,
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
        child: const Icon(
          Icons.phonelink_erase_rounded,
          color: Colors.white,
          size: 42,
        ),
      ),
    );
  }

  Widget _buildResultSummary() {
    final feeling = _screenTimeFeeling == null
        ? null
        : _feelings.firstWhere((f) => f.value == _screenTimeFeeling).title;

    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _cardHeader(
            Icons.insights_rounded,
            'Your detox session',
            'A quick summary of what you just did.',
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _buildMetric(
                  icon: Icons.timer_outlined,
                  title: 'Time',
                  value: '$_selectedMinutes min',
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildMetric(
                  icon: Icons.check_circle_outline_rounded,
                  title: 'Completed',
                  value: '100%',
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _summaryRow(
            Icons.block_rounded,
            'Main distraction',
            _mainDistraction ?? 'Not selected',
          ),
          if (feeling != null) ...[
            const SizedBox(height: 12),
            _summaryRow(
              Icons.phone_iphone_rounded,
              'Before you started',
              feeling,
            ),
          ],
        ],
      ),
    );
  }

  Widget _summaryRow(IconData icon, String label, String value) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.lightMint,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Icon(icon, color: AppColors.mint, size: 21),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              '$label: $value',
              style: const TextStyle(
                color: AppColors.navy,
                fontSize: 13,
                fontWeight: FontWeight.w700,
              ),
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
              color: AppColors.navy.withValues(alpha: 0.55),
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            value,
            style: const TextStyle(
              color: AppColors.navy,
              fontSize: 17,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTakeawayCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.navy, Color(0xFF29495A)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: AppColors.navy.withValues(alpha: 0.14),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.self_improvement_rounded,
                  color: AppColors.mint, size: 22),
              SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Take the idea with you',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 12),
          Text(
            'The goal is not to avoid your phone forever. It is to notice '
                'that you can pause before automatically reaching for it.',
            style: TextStyle(
              color: Colors.white,
              fontSize: 13.5,
              height: 1.55,
            ),
          ),
        ],
      ),
    );
  }
}

// ============================================================
// SMALL DATA CLASSES
// ============================================================

class _Distraction {
  final String label;
  final IconData icon;

  const _Distraction(this.label, this.icon);
}

class _Feeling {
  final int value;
  final IconData icon;
  final String title;
  final String subtitle;

  const _Feeling(this.value, this.icon, this.title, this.subtitle);
}
