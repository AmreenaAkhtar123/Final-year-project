
import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import '../safety_support_screen.dart';

const double _kTablet = 600;
const double _kDesktop = 900;

const Color _kMuted = Color(0xFF71808A);
const Color _kNavyLight = Color(0xFF29495A);
const int _kTotalSteps = 5;

class _Option {
  final String emoji;
  final String title;
  final String subtitle;
  final Color? color;

  const _Option({
    required this.emoji,
    required this.title,
    this.subtitle = '',
    this.color,
  });
}

class ThoughtResetScreen extends StatefulWidget {
  const ThoughtResetScreen({super.key});

  @override
  State<ThoughtResetScreen> createState() => _ThoughtResetScreenState();
}

class _ThoughtResetScreenState extends State<ThoughtResetScreen> {
  int _step = 0;

  String? _selectedFeeling;
  String? _selectedPerspective;
  String? _selectedNextStep;

  final TextEditingController _botheringController =
  TextEditingController();
  final TextEditingController _thoughtController =
  TextEditingController();
  final ScrollController _formScroll = ScrollController();

  String? _feelingError;
  String? _botheringError;
  String? _thoughtError;
  String? _perspectiveError;
  String? _nextStepError;

  bool _isCompleted = false;
  bool _allowExit = false;

  static const List<String> _stepNames = [
    'How you feel',
    'What is bothering you',
    'Your thought',
    'A new perspective',
    'Your next step',
  ];

  static const List<_Option> _feelings = [
    _Option(emoji: '😰', title: 'Worried', color: Color(0xFFFFF4E5)),
    _Option(emoji: '😔', title: 'Feeling low', color: Color(0xFFF0EEFF)),
    _Option(emoji: '😤', title: 'Frustrated', color: Color(0xFFFFEEEE)),
    _Option(emoji: '😵', title: 'Overwhelmed', color: Color(0xFFEFF7F3)),
    _Option(
      emoji: '🧠',
      title: 'Can’t stop thinking',
      color: Color(0xFFEAF3FF),
    ),
    _Option(emoji: '🤷', title: 'Not sure', color: Color(0xFFF5F5F5)),
  ];

  static const List<_Option> _perspectives = [
    _Option(
      emoji: '🌱',
      title: 'Maybe this is temporary',
      subtitle: 'This moment does not define everything.',
    ),
    _Option(
      emoji: '🧩',
      title: 'Maybe I don’t have the full picture',
      subtitle: 'There may be things I cannot see yet.',
    ),
    _Option(
      emoji: '🪜',
      title: 'Maybe I only need the next step',
      subtitle: 'I do not have to solve everything now.',
    ),
    _Option(
      emoji: '💚',
      title: 'Maybe I need to be kinder to myself',
      subtitle: 'I can respond to myself with patience.',
    ),
    _Option(
      emoji: '🤷',
      title: 'Help me choose',
      subtitle: 'I am not sure what perspective I need.',
    ),
  ];

  static const List<_Option> _nextSteps = [
    _Option(
      emoji: '🫁',
      title: 'Calm down',
      subtitle: 'Take a short breathing or grounding pause.',
    ),
    _Option(
      emoji: '📚',
      title: 'Do one small task',
      subtitle: 'Focus only on one manageable thing.',
    ),
    _Option(
      emoji: '🚶',
      title: 'Take a break',
      subtitle: 'Step away and give your mind some space.',
    ),
    _Option(
      emoji: '💬',
      title: 'Talk to someone',
      subtitle: 'Reach out to someone you trust.',
    ),
    _Option(
      emoji: '📝',
      title: 'Keep reflecting',
      subtitle: 'Spend a little more time understanding this feeling.',
    ),
  ];

  static const List<String> _starters = [
    'I’m worried that...',
    'I keep thinking...',
    'What if...',
    'I feel like...',
  ];

  @override
  void dispose() {
    _botheringController.dispose();
    _thoughtController.dispose();
    _formScroll.dispose();
    super.dispose();
  }

  // ==========================================================
  // LOGIC
  // ==========================================================

  bool get _hasProgress =>
      _selectedFeeling != null ||
          _selectedPerspective != null ||
          _selectedNextStep != null ||
          _botheringController.text.trim().isNotEmpty ||
          _thoughtController.text.trim().isNotEmpty;

  bool _validateCurrentStep() {
    String? error;

    switch (_step) {
      case 0:
        if (_selectedFeeling == null) {
          error = 'Please choose how you are feeling right now.';
        }
        break;
      case 1:
        if (_botheringController.text.trim().isEmpty) {
          error = 'Please tell us what is bothering you most.';
        }
        break;
      case 2:
        if (_thoughtController.text.trim().isEmpty) {
          error = 'Please write what your mind keeps saying.';
        }
        break;
      case 3:
        if (_selectedPerspective == null) {
          error = 'Please choose one option to continue.';
        }
        break;
      case 4:
        if (_selectedNextStep == null) {
          error = 'Please choose what would help you right now.';
        }
        break;
    }

    setState(() {
      _feelingError = _step == 0 ? error : _feelingError;
      _botheringError = _step == 1 ? error : _botheringError;
      _thoughtError = _step == 2 ? error : _thoughtError;
      _perspectiveError = _step == 3 ? error : _perspectiveError;
      _nextStepError = _step == 4 ? error : _nextStepError;
    });

    return error == null;
  }

  void _scrollToTop() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_formScroll.hasClients) {
        _formScroll.jumpTo(0);
      }
    });
  }

  void _nextStep() {
    FocusScope.of(context).unfocus();

    if (!_validateCurrentStep()) return;

    if (_step < _kTotalSteps - 1) {
      setState(() => _step++);
    } else {
      setState(() => _isCompleted = true);
    }

    _scrollToTop();
  }

  void _previousStep() {
    FocusScope.of(context).unfocus();

    if (_step > 0) {
      setState(() => _step--);
      _scrollToTop();
    } else {
      Navigator.maybePop(context);
    }
  }

  void _startAgain() {
    setState(() {
      _isCompleted = false;
      _step = 0;

      _selectedFeeling = null;
      _selectedPerspective = null;
      _selectedNextStep = null;

      _botheringController.clear();
      _thoughtController.clear();

      _feelingError = null;
      _botheringError = null;
      _thoughtError = null;
      _perspectiveError = null;
      _nextStepError = null;
    });

    _scrollToTop();
  }

  void _openSupport() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => const SafetySupportScreen(),
      ),
    );
  }

  Future<void> _confirmLeave() async {
    final leave = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: Colors.white,
        insetPadding: const EdgeInsets.all(20),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
        ),
        title: const Text(
          'Leave thought reset?',
          style: TextStyle(
            color: AppColors.navy,
            fontWeight: FontWeight.w800,
            fontSize: 19,
          ),
        ),
        content: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 380),
          child: const Text(
            'What you have written and chosen will not be saved.',
            style: TextStyle(
              color: _kMuted,
              fontSize: 14,
              height: 1.5,
            ),
          ),
        ),
        actionsPadding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text(
              'Keep going',
              style: TextStyle(
                color: AppColors.mint,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text(
              'Leave',
              style: TextStyle(
                color: Colors.redAccent,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
    );

    if (leave == true && mounted) {
      setState(() => _allowExit = true);

      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) Navigator.of(context).pop();
      });
    }
  }

  _Option _find(
      List<_Option> list,
      String? title,
      String fallbackEmoji,
      ) {
    return list.firstWhere(
          (o) => o.title == title,
      orElse: () => _Option(
        emoji: fallbackEmoji,
        title: title ?? 'Not selected',
      ),
    );
  }

  // ==========================================================
  // SHARED BUILDING BLOCKS
  // ==========================================================

  Widget _card({
    required Widget child,
    EdgeInsets padding = const EdgeInsets.all(20),
    Color color = Colors.white,
    Color? borderColor,
    double borderWidth = 1,
  }) {
    return Container(
      width: double.infinity,
      padding: padding,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: borderColor ?? AppColors.borderMint,
          width: borderWidth,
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

  Widget _inlineError(String? error) {
    if (error == null) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.only(top: 12, left: 2),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.error_outline_rounded,
            color: Colors.red,
            size: 16,
          ),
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

  Widget _grid(List<Widget> items, int cols, {double gap = 12}) {
    if (cols <= 1) {
      return Column(
        children: [
          for (int i = 0; i < items.length; i++) ...[
            items[i],
            if (i != items.length - 1) SizedBox(height: gap),
          ],
        ],
      );
    }

    final rows = <Widget>[];

    for (int i = 0; i < items.length; i += cols) {
      final chunk = items.skip(i).take(cols).toList();

      rows.add(
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (int j = 0; j < cols; j++) ...[
                Expanded(
                  child: j < chunk.length
                      ? chunk[j]
                      : const SizedBox(),
                ),
                if (j != cols - 1) SizedBox(width: gap),
              ],
            ],
          ),
        ),
      );

      if (i + cols < items.length) {
        rows.add(SizedBox(height: gap));
      }
    }

    return Column(children: rows);
  }

  Widget _primaryButton({
    required String label,
    required VoidCallback onPressed,
    IconData? trailingIcon,
    IconData? leadingIcon,
    Color color = AppColors.mint,
    double height = 56,
  }) {
    return SizedBox(
      width: double.infinity,
      height: height,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          foregroundColor: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(17),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (leadingIcon != null) ...[
              Icon(leadingIcon, size: 20),
              const SizedBox(width: 9),
            ],
            Text(
              label,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w800,
              ),
            ),
            if (trailingIcon != null) ...[
              const SizedBox(width: 9),
              Icon(trailingIcon, size: 20),
            ],
          ],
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
      child: OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.navy,
          backgroundColor: Colors.white,
          side: const BorderSide(color: AppColors.borderMint),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(17),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (icon != null) ...[
              Icon(icon, size: 18),
              const SizedBox(width: 8),
            ],
            Text(
              label,
              style: const TextStyle(
                fontSize: 14.5,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _privacyNote() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(
          Icons.lock_outline_rounded,
          color: AppColors.navy.withValues(alpha: 0.38),
          size: 14,
        ),
        const SizedBox(width: 6),
        Text(
          'What you write stays on this screen.',
          style: TextStyle(
            color: AppColors.navy.withValues(alpha: 0.45),
            fontSize: 11.5,
          ),
        ),
      ],
    );
  }

  Widget _supportLink() {
    return Center(
      child: TextButton.icon(
        onPressed: _openSupport,
        icon: const Icon(
          Icons.favorite_border_rounded,
          size: 16,
          color: AppColors.mint,
        ),
        label: const Text(
          'Need urgent support?',
          style: TextStyle(
            color: AppColors.navy,
            fontSize: 12.5,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }

  Widget _scroll({
    required EdgeInsets padding,
    required Widget child,
    ScrollController? controller,
  }) {
    return ScrollConfiguration(
      behavior: ScrollConfiguration.of(context).copyWith(
        scrollbars: false,
      ),
      child: SingleChildScrollView(
        controller: controller,
        physics: const BouncingScrollPhysics(),
        keyboardDismissBehavior:
        ScrollViewKeyboardDismissBehavior.onDrag,
        padding: padding,
        child: child,
      ),
    );
  }

  // ==========================================================
  // BUILD
  // ==========================================================

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: _allowExit || _isCompleted || !_hasProgress,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _confirmLeave();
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
                        child: _buildTopBar(),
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
                        child: _isCompleted
                            ? _buildComplete(wide, medium, hPad)
                            : wide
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

  Widget _buildTopBar() {
    return Row(
      children: [
        Semantics(
          button: true,
          label: 'Back',
          child: MouseRegion(
            cursor: SystemMouseCursors.click,
            child: Material(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              child: InkWell(
                onTap: _isCompleted
                    ? () => Navigator.pop(context)
                    : _previousStep,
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
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Thought Reset',
                style: TextStyle(
                  color: AppColors.navy,
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.2,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                _isCompleted
                    ? 'Completed'
                    : 'Step ${_step + 1} of $_kTotalSteps',
                style: TextStyle(
                  color: AppColors.navy.withValues(alpha: 0.5),
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(
            horizontal: 13,
            vertical: 9,
          ),
          decoration: BoxDecoration(
            color: AppColors.lightMint,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.borderMint),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.check_circle_outline_rounded,
                color: AppColors.mint,
                size: 15,
              ),
              const SizedBox(width: 7),
              Text(
                '${_isCompleted ? _kTotalSteps : _step}/$_kTotalSteps',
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
  // PROGRESS
  // ==========================================================

  BoxDecoration _navyDecoration(double radius, double blur) {
    return BoxDecoration(
      gradient: const LinearGradient(
        colors: [AppColors.navy, _kNavyLight],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      borderRadius: BorderRadius.circular(radius),
      boxShadow: [
        BoxShadow(
          color: AppColors.navy.withValues(alpha: 0.15),
          blurRadius: blur,
          offset: const Offset(0, 10),
        ),
      ],
    );
  }

  Widget _buildProgressCompact() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: _navyDecoration(22, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            _stepNames[_step],
            style: const TextStyle(
              color: Colors.white,
              fontSize: 15,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: List.generate(_kTotalSteps, (i) {
              final active = i <= _step;

              return Expanded(
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  height: 6,
                  margin: EdgeInsets.only(
                    right: i == _kTotalSteps - 1 ? 0 : 6,
                  ),
                  decoration: BoxDecoration(
                    color: active
                        ? AppColors.mint
                        : Colors.white.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(20),
                  ),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }

  Widget _buildProgressPanel() {
    final progress = _step / _kTotalSteps;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: _navyDecoration(26, 26),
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
                        backgroundColor:
                        Colors.white.withValues(alpha: 0.12),
                        valueColor:
                        const AlwaysStoppedAnimation<Color>(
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
          Container(
            height: 1,
            color: Colors.white.withValues(alpha: 0.1),
          ),
          const SizedBox(height: 14),
          for (int i = 0; i < _kTotalSteps; i++)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Row(
                children: [
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    width: 22,
                    height: 22,
                    decoration: BoxDecoration(
                      color: i < _step
                          ? AppColors.mint
                          : i == _step
                          ? AppColors.mint.withValues(alpha: 0.22)
                          : Colors.white.withValues(alpha: 0.08),
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: i <= _step
                            ? AppColors.mint
                            : Colors.white.withValues(alpha: 0.2),
                      ),
                    ),
                    child: i < _step
                        ? const Icon(
                      Icons.check_rounded,
                      color: Colors.white,
                      size: 14,
                    )
                        : null,
                  ),
                  const SizedBox(width: 12),
                  Text(
                    _stepNames[i],
                    style: TextStyle(
                      color: Colors.white.withValues(
                        alpha: i <= _step ? 1 : 0.6,
                      ),
                      fontSize: 13.5,
                      fontWeight: i == _step
                          ? FontWeight.w800
                          : FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  // ==========================================================
  // BUTTONS BELOW STEP CONTENT
  // ==========================================================

  Widget _stepActions() {
    return Column(
      children: [
        _primaryButton(
          label: _step == _kTotalSteps - 1
              ? 'Complete reset'
              : 'Continue',
          trailingIcon: _step == _kTotalSteps - 1
              ? Icons.check_rounded
              : Icons.arrow_forward_rounded,
          onPressed: _nextStep,
        ),
        if (_step > 0) ...[
          const SizedBox(height: 11),
          _secondaryButton(
            label: 'Back',
            icon: Icons.arrow_back_rounded,
            onPressed: _previousStep,
          ),
        ],
      ],
    );
  }

  // ==========================================================
  // BODIES
  // ==========================================================

  Widget _buildWideBody(double hPad) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 360 + hPad,
          child: _scroll(
            padding: EdgeInsets.fromLTRB(hPad, 6, 22, 32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Pause, notice\nand choose',
                  style: TextStyle(
                    color: AppColors.navy,
                    fontSize: 34,
                    height: 1.12,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.8,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  'A short exercise to slow racing thoughts and pick one '
                      'helpful next step.',
                  style: TextStyle(
                    color: AppColors.navy.withValues(alpha: 0.6),
                    fontSize: 14,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 26),
                _buildProgressPanel(),
                const SizedBox(height: 18),
                _privacyNote(),
                const SizedBox(height: 4),
                _supportLink(),
              ],
            ),
          ),
        ),
        Expanded(
          child: _scroll(
            controller: _formScroll,
            padding: EdgeInsets.fromLTRB(6, 6, hPad, 40),
            child: Align(
              alignment: Alignment.topCenter,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 820),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _animatedStep(roomy: true, cols: 2),
                    const SizedBox(height: 24),
                    _stepActions(),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildNarrowBody(double hPad, bool medium) {
    return _scroll(
      controller: _formScroll,
      padding: EdgeInsets.fromLTRB(hPad, 16, hPad, 32),
      child: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildProgressCompact(),
              const SizedBox(height: 22),
              _animatedStep(
                roomy: medium,
                cols: medium ? 2 : 1,
              ),
              const SizedBox(height: 24),
              _stepActions(),
              const SizedBox(height: 14),
              _supportLink(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _animatedStep({
    required bool roomy,
    required int cols,
  }) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 280),
      transitionBuilder: (child, animation) {
        return FadeTransition(
          opacity: animation,
          child: SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0.04, 0),
              end: Offset.zero,
            ).animate(animation),
            child: child,
          ),
        );
      },
      child: KeyedSubtree(
        key: ValueKey(_step),
        child: _buildStepContent(
          roomy: roomy,
          cols: cols,
        ),
      ),
    );
  }

  // ==========================================================
  // STEPS
  // ==========================================================

  Widget _stepHeader({
    required String emoji,
    required String title,
    required String subtitle,
    required bool roomy,
  }) {
    final badge = Container(
      width: 56,
      height: 56,
      decoration: BoxDecoration(
        color: AppColors.lightMint,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Center(
        child: Text(
          emoji,
          style: const TextStyle(fontSize: 28),
        ),
      ),
    );

    final text = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(
            color: AppColors.navy,
            fontSize: roomy ? 28 : 24,
            height: 1.15,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.6,
          ),
        ),
        const SizedBox(height: 8),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: Text(
            subtitle,
            style: TextStyle(
              color: AppColors.navy.withValues(alpha: 0.6),
              fontSize: 14,
              height: 1.55,
            ),
          ),
        ),
      ],
    );

    if (roomy) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          badge,
          const SizedBox(width: 16),
          Expanded(child: text),
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        badge,
        const SizedBox(height: 16),
        text,
      ],
    );
  }

  Widget _buildStepContent({
    required bool roomy,
    required int cols,
  }) {
    switch (_step) {
      case 0:
        return _feelingStep(roomy, cols);
      case 1:
        return _botheringStep(roomy);
      case 2:
        return _thoughtStep(roomy);
      case 3:
        return _perspectiveStep(roomy, cols);
      default:
        return _nextStepStep(roomy, cols);
    }
  }

  Widget _feelingStep(bool roomy, int cols) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _stepHeader(
          emoji: '💭',
          title: 'What’s going on right now?',
          subtitle:
          'There is no right or wrong answer. Just choose what feels closest.',
          roomy: roomy,
        ),
        const SizedBox(height: 22),
        _card(
          borderColor: _feelingError != null
              ? Colors.red.withValues(alpha: 0.55)
              : null,
          borderWidth: _feelingError != null ? 1.4 : 1,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _grid(
                [for (final f in _feelings) _feelingTile(f)],
                cols == 1 ? 2 : 3,
              ),
              _inlineError(_feelingError),
            ],
          ),
        ),
      ],
    );
  }

  Widget _feelingTile(_Option item) {
    final selected = _selectedFeeling == item.title;

    return Semantics(
      button: true,
      selected: selected,
      label: item.title,
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        child: GestureDetector(
          onTap: () {
            setState(() {
              _selectedFeeling = item.title;
              _feelingError = null;
            });
          },
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            padding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 16,
            ),
            decoration: BoxDecoration(
              color: item.color,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: selected ? AppColors.mint : Colors.transparent,
                width: 2,
              ),
            ),
            child: Row(
              children: [
                ExcludeSemantics(
                  child: Text(
                    item.emoji,
                    style: const TextStyle(fontSize: 26),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    item.title,
                    style: const TextStyle(
                      color: AppColors.navy,
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                if (selected)
                  const Icon(
                    Icons.check_circle_rounded,
                    color: AppColors.mint,
                    size: 20,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _textCard({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    required String title,
    required String subtitle,
    required String? error,
    required VoidCallback onChanged,
    Widget? footer,
  }) {
    return _card(
      borderColor: error != null
          ? Colors.red.withValues(alpha: 0.55)
          : null,
      borderWidth: error != null ? 1.4 : 1,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: AppColors.lightMint,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  icon,
                  color: AppColors.mint,
                  size: 20,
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
            ],
          ),
          const SizedBox(height: 16),
          Container(
            decoration: BoxDecoration(
              color: AppColors.background,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppColors.borderMint),
            ),
            child: TextField(
              controller: controller,
              maxLines: 5,
              maxLength: 500,
              textInputAction: TextInputAction.newline,
              onChanged: (_) {
                if (error != null) onChanged();
              },
              style: const TextStyle(
                color: AppColors.navy,
                fontSize: 14,
                height: 1.5,
              ),
              decoration: InputDecoration(
                hintText: hint,
                hintStyle: TextStyle(
                  color: AppColors.navy.withValues(alpha: 0.35),
                  fontSize: 13.5,
                ),
                border: InputBorder.none,
                contentPadding: const EdgeInsets.all(16),
                counterStyle: TextStyle(
                  color: AppColors.navy.withValues(alpha: 0.35),
                  fontSize: 11,
                ),
              ),
            ),
          ),
          _inlineError(error),
          if (footer != null) ...[
            const SizedBox(height: 16),
            footer,
          ],
        ],
      ),
    );
  }

  Widget _botheringStep(bool roomy) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _stepHeader(
          emoji: '🧩',
          title: 'What’s bothering you most?',
          subtitle: 'You can keep it simple. A few words are enough.',
          roomy: roomy,
        ),
        const SizedBox(height: 22),
        _textCard(
          controller: _botheringController,
          hint: 'For example: exams, friends, family...',
          icon: Icons.edit_note_rounded,
          title: 'In your own words',
          subtitle: 'Start with what feels important.',
          error: _botheringError,
          onChanged: () => setState(() => _botheringError = null),
        ),
        const SizedBox(height: 16),
        _tipCard(
          'You do not need to explain everything. Just start with what feels important.',
        ),
      ],
    );
  }

  Widget _thoughtStep(bool roomy) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _stepHeader(
          emoji: '🧠',
          title: 'What does your mind keep saying?',
          subtitle:
          'Write the thought that keeps coming back. It does not have to be perfect.',
          roomy: roomy,
        ),
        const SizedBox(height: 22),
        _textCard(
          controller: _thoughtController,
          hint: 'Write the thought here...',
          icon: Icons.psychology_outlined,
          title: 'The thought on repeat',
          subtitle: 'Write it as it comes.',
          error: _thoughtError,
          onChanged: () => setState(() => _thoughtError = null),
          footer: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Or start with one of these',
                style: TextStyle(
                  color: AppColors.navy.withValues(alpha: 0.6),
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 9,
                runSpacing: 10,
                children: [
                  for (final text in _starters)
                    MouseRegion(
                      cursor: SystemMouseCursors.click,
                      child: GestureDetector(
                        onTap: () {
                          final current =
                          _thoughtController.text.trim();

                          setState(() {
                            _thoughtController.text = current.isEmpty
                                ? text
                                : '$current $text';

                            _thoughtController.selection =
                                TextSelection.collapsed(
                                  offset: _thoughtController.text.length,
                                );

                            _thoughtError = null;
                          });
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 15,
                            vertical: 10,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(22),
                            border: Border.all(
                              color: AppColors.borderMint,
                            ),
                          ),
                          child: Text(
                            text,
                            style: TextStyle(
                              color: AppColors.navy.withValues(alpha: 0.65),
                              fontSize: 12.5,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _choiceList({
    required List<_Option> options,
    required String? selectedTitle,
    required ValueChanged<String> onSelect,
    required String? error,
    required int cols,
  }) {
    return _card(
      borderColor: error != null
          ? Colors.red.withValues(alpha: 0.55)
          : null,
      borderWidth: error != null ? 1.4 : 1,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _grid(
            [
              for (final o in options)
                _choiceTile(
                  o,
                  o.title == selectedTitle,
                  onSelect,
                ),
            ],
            cols,
          ),
          _inlineError(error),
        ],
      ),
    );
  }

  Widget _choiceTile(
      _Option item,
      bool selected,
      ValueChanged<String> onSelect,
      ) {
    return Semantics(
      button: true,
      selected: selected,
      label: '${item.title}. ${item.subtitle}',
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        child: GestureDetector(
          onTap: () => onSelect(item.title),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            padding: const EdgeInsets.all(15),
            decoration: BoxDecoration(
              color: selected
                  ? AppColors.lightMint
                  : AppColors.background,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: selected
                    ? AppColors.mint
                    : AppColors.borderMint,
                width: selected ? 1.6 : 1,
              ),
            ),
            child: Row(
              children: [
                Container(
                  width: 46,
                  height: 46,
                  decoration: BoxDecoration(
                    color: selected
                        ? Colors.white
                        : AppColors.lightMint,
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: ExcludeSemantics(
                      child: Text(
                        item.emoji,
                        style: const TextStyle(fontSize: 22),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 13),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.title,
                        style: const TextStyle(
                          color: AppColors.navy,
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                          height: 1.3,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        item.subtitle,
                        style: const TextStyle(
                          color: _kMuted,
                          fontSize: 12.5,
                          height: 1.4,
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
                  color: selected
                      ? AppColors.mint
                      : Colors.grey.shade400,
                  size: 22,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _perspectiveStep(bool roomy, int cols) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _stepHeader(
          emoji: '🌱',
          title: 'Let’s look at it differently.',
          subtitle:
          'You do not have to believe a new thought completely. Just see if one feels possible.',
          roomy: roomy,
        ),
        const SizedBox(height: 22),
        _choiceList(
          options: _perspectives,
          selectedTitle: _selectedPerspective,
          error: _perspectiveError,
          cols: cols,
          onSelect: (t) => setState(() {
            _selectedPerspective = t;
            _perspectiveError = null;
          }),
        ),
      ],
    );
  }

  Widget _nextStepStep(bool roomy, int cols) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _stepHeader(
          emoji: '🪜',
          title: 'What would help right now?',
          subtitle:
          'Choose one small action. You do not need to fix everything today.',
          roomy: roomy,
        ),
        const SizedBox(height: 22),
        _choiceList(
          options: _nextSteps,
          selectedTitle: _selectedNextStep,
          error: _nextStepError,
          cols: cols,
          onSelect: (t) => setState(() {
            _selectedNextStep = t;
            _nextStepError = null;
          }),
        ),
        const SizedBox(height: 18),
        _closingCard(
          'You do not have to solve everything right now.',
        ),
      ],
    );
  }

  Widget _tipCard(String text) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.lightMint,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.borderMint),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.lightbulb_outline_rounded,
            color: AppColors.mint,
            size: 20,
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                color: AppColors.navy.withValues(alpha: 0.65),
                fontSize: 13,
                height: 1.45,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _closingCard(String text, {String? body}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: _navyDecoration(22, 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text('💚', style: TextStyle(fontSize: 26)),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  text,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 15.5,
                    height: 1.35,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          if (body != null) ...[
            const SizedBox(height: 12),
            Text(
              body,
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.72),
                fontSize: 13,
                height: 1.55,
              ),
            ),
          ],
        ],
      ),
    );
  }

  // ==========================================================
  // COMPLETION
  // ==========================================================

  Widget _completeHero({required bool wide}) {
    return Column(
      crossAxisAlignment:
      wide ? CrossAxisAlignment.start : CrossAxisAlignment.center,
      children: [
        Container(
          width: 88,
          height: 88,
          decoration: BoxDecoration(
            color: AppColors.lightMint,
            shape: BoxShape.circle,
            border: Border.all(
              color: AppColors.borderMint,
              width: 2,
            ),
          ),
          child: const Icon(
            Icons.check_rounded,
            color: AppColors.mint,
            size: 46,
          ),
        ),
        const SizedBox(height: 20),
        Text(
          'Thought reset complete',
          textAlign: wide ? TextAlign.start : TextAlign.center,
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
          'You gave yourself a moment to pause, understand what is '
              'happening, and choose a helpful next step.',
          textAlign: wide ? TextAlign.start : TextAlign.center,
          style: TextStyle(
            color: AppColors.navy.withValues(alpha: 0.6),
            fontSize: 14,
            height: 1.55,
          ),
        ),
      ],
    );
  }

  Widget _resultCard({
    required String emoji,
    required String label,
    required String value,
    String? subtitle,
    bool highlighted = false,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: highlighted ? AppColors.lightMint : Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: highlighted
              ? AppColors.mint
              : AppColors.borderMint,
          width: highlighted ? 1.4 : 1,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.navy.withValues(alpha: 0.03),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: highlighted
                  ? Colors.white
                  : AppColors.lightMint,
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(
                emoji,
                style: const TextStyle(fontSize: 22),
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    color: AppColors.navy.withValues(alpha: 0.55),
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  value,
                  style: const TextStyle(
                    color: AppColors.navy,
                    fontSize: 14.5,
                    fontWeight: FontWeight.w800,
                    height: 1.4,
                  ),
                ),
                if (subtitle != null && subtitle.isNotEmpty) ...[
                  const SizedBox(height: 5),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      color: _kMuted,
                      fontSize: 12.5,
                      height: 1.4,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _reflectionCards({required bool twoCol}) {
    final feeling = _find(_feelings, _selectedFeeling, '💭');
    final perspective =
    _find(_perspectives, _selectedPerspective, '🌱');
    final next = _find(_nextSteps, _selectedNextStep, '🪜');

    final cards = <Widget>[
      _resultCard(
        emoji: feeling.emoji,
        label: 'How you were feeling',
        value: feeling.title,
        highlighted: true,
      ),
      _resultCard(
        emoji: '🧩',
        label: 'What was bothering you',
        value: _botheringController.text.trim(),
      ),
      _resultCard(
        emoji: '🧠',
        label: 'What your mind kept saying',
        value: _thoughtController.text.trim(),
      ),
      _resultCard(
        emoji: perspective.emoji,
        label: 'The perspective you chose',
        value: perspective.title,
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Your reflection',
          style: TextStyle(
            color: AppColors.navy,
            fontSize: 22,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.5,
          ),
        ),
        const SizedBox(height: 16),
        _grid(cards, twoCol ? 2 : 1, gap: 14),
        const SizedBox(height: 14),
        _resultCard(
          emoji: next.emoji,
          label: 'Your next step',
          value: next.title,
          subtitle: next.subtitle,
          highlighted: true,
        ),
        const SizedBox(height: 18),
        _closingCard(
          'You do not have to solve everything right now.',
          body:
          'Take your chosen next step at your own pace. Small progress still counts.',
        ),
      ],
    );
  }

  Widget _completeActions() {
    return Column(
      children: [
        _primaryButton(
          label: 'Done',
          onPressed: () => Navigator.pop(context),
        ),
        const SizedBox(height: 11),
        _secondaryButton(
          label: 'Start again',
          onPressed: _startAgain,
        ),
        if (_selectedNextStep == 'Talk to someone') ...[
          const SizedBox(height: 11),
          _secondaryButton(
            label: 'See support options',
            icon: Icons.favorite_border_rounded,
            onPressed: _openSupport,
          ),
        ],
      ],
    );
  }

  Widget _buildComplete(bool wide, bool medium, double hPad) {
    return _scroll(
      controller: _formScroll,
      padding: EdgeInsets.fromLTRB(
        hPad,
        22,
        hPad,
        36,
      ),
      child: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 820),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: _completeHero(wide: false),
              ),
              const SizedBox(height: 28),
              _reflectionCards(twoCol: wide || medium),
              const SizedBox(height: 26),
              _completeActions(),
              const SizedBox(height: 8),
              _supportLink(),
            ],
          ),
        ),
      ),
    );
  }
}
