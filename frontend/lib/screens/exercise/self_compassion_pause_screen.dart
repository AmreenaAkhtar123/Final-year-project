import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';

// Same breakpoints as the check-in and home screens.
const double _kTablet = 600;
const double _kDesktop = 900;

class _StepInfo {
  final String label;
  final String title;
  final String subtitle;
  final IconData icon;

  const _StepInfo({
    required this.label,
    required this.title,
    required this.subtitle,
    required this.icon,
  });
}

class SelfCompassionPauseScreen extends StatefulWidget {
  const SelfCompassionPauseScreen({super.key});

  @override
  State<SelfCompassionPauseScreen> createState() =>
      _SelfCompassionPauseScreenState();
}

class _SelfCompassionPauseScreenState extends State<SelfCompassionPauseScreen> {
  // ------------------------------------------------------------
  // STATE
  // ------------------------------------------------------------

  int _step = 0;
  bool _isCompleted = false;

  final ScrollController _scrollController = ScrollController();

  // Step 1 — situation
  final TextEditingController _situationController = TextEditingController();
  String? _situationError;

  // Step 2 — friend perspective
  String? _selectedFriendResponse;
  String? _friendResponseError;

  // Step 3 — inner critic
  final TextEditingController _criticController = TextEditingController();
  String? _criticError;

  // Step 4 — kinder response
  final TextEditingController _kindResponseController = TextEditingController();
  String? _kindResponseError;

  // Step 5 — permission
  String? _selectedPermission;
  String? _permissionError;

  // ------------------------------------------------------------
  // CONTENT
  // ------------------------------------------------------------

  static const List<_StepInfo> _stepInfo = [
    _StepInfo(
      label: 'Notice',
      title: 'What are you being hard on yourself about?',
      subtitle:
      'Think of one moment, mistake, worry, or situation that is weighing on you.',
      icon: Icons.visibility_outlined,
    ),
    _StepInfo(
      label: 'Friend view',
      title: 'Imagine a friend told you the same thing.',
      subtitle: 'What would your natural response be?',
      icon: Icons.people_outline_rounded,
    ),
    _StepInfo(
      label: 'Inner critic',
      title: 'What does your inner critic say?',
      subtitle:
      'Write the thought exactly as it usually sounds in your head. You don’t have to agree with it.',
      icon: Icons.psychology_outlined,
    ),
    _StepInfo(
      label: 'Kinder voice',
      title: 'Now answer yourself differently.',
      subtitle: 'Use the same kindness you would offer someone you care about.',
      icon: Icons.favorite_border_rounded,
    ),
    _StepInfo(
      label: 'Permission',
      title: 'What can you give yourself permission to do?',
      subtitle:
      'Choose one small permission you want to carry with you after this exercise.',
      icon: Icons.self_improvement_outlined,
    ),
  ];

  final List<String> _situationExamples = const [
    'I didn’t study as much as I planned.',
    'I made a mistake in front of people.',
    'I feel like I’m falling behind.',
  ];

  final List<String> _criticExamples = const [
    'I should have done better.',
    'Everyone else is ahead of me.',
    'I always mess things up.',
  ];

  final List<String> _kindStarters = const [
    'It’s okay that ',
    'I’m doing my best to ',
    'I’m allowed to ',
  ];

  final List<Map<String, dynamic>> _friendResponses = const [
    {
      'title': 'I would listen without judging',
      'icon': Icons.hearing_outlined,
    },
    {
      'title': 'I would remind them they are trying',
      'icon': Icons.favorite_outline_rounded,
    },
    {
      'title': 'I would tell them mistakes happen',
      'icon': Icons.refresh_rounded,
    },
    {
      'title': 'I would help them take one step',
      'icon': Icons.directions_walk_outlined,
    },
  ];

  final List<Map<String, dynamic>> _permissions = const [
    {
      'title': 'I can take my time',
      'subtitle': 'I do not have to rush everything.',
      'icon': Icons.schedule_outlined,
    },
    {
      'title': 'I can make mistakes',
      'subtitle': 'A mistake does not define me.',
      'icon': Icons.auto_fix_high_outlined,
    },
    {
      'title': 'I can ask for help',
      'subtitle': 'I do not have to handle everything alone.',
      'icon': Icons.people_outline,
    },
    {
      'title': 'I can rest',
      'subtitle': 'Rest is allowed, even when things are unfinished.',
      'icon': Icons.bed_outlined,
    },
    {
      'title': 'I can start again',
      'subtitle': 'One difficult moment does not decide the whole day.',
      'icon': Icons.restart_alt_rounded,
    },
  ];

  @override
  void dispose() {
    _scrollController.dispose();
    _situationController.dispose();
    _criticController.dispose();
    _kindResponseController.dispose();
    super.dispose();
  }

  // ------------------------------------------------------------
  // NAVIGATION
  // ------------------------------------------------------------

  void _scrollToTop() {
    if (_scrollController.hasClients) {
      _scrollController.animateTo(
        0,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    }
  }

  void _exit() {
    FocusScope.of(context).unfocus();
    Navigator.pop(context);
  }

  void _goBack() {
    FocusScope.of(context).unfocus();

    if (_step == 0) {
      Navigator.pop(context);
      return;
    }

    setState(() => _step--);
    _scrollToTop();
  }

  void _goNext() {
    FocusScope.of(context).unfocus();

    if (!_validateCurrentStep()) return;

    setState(() => _step++);
    _scrollToTop();
  }

  void _jumpToStep(int index) {
    if (index >= _step) return;
    FocusScope.of(context).unfocus();
    setState(() => _step = index);
    _scrollToTop();
  }

  void _finishExercise() {
    FocusScope.of(context).unfocus();

    if (!_validateCurrentStep()) return;

    setState(() => _isCompleted = true);
  }

  void _startAgain() {
    FocusScope.of(context).unfocus();

    setState(() {
      _step = 0;
      _isCompleted = false;

      _situationController.clear();
      _situationError = null;

      _selectedFriendResponse = null;
      _friendResponseError = null;

      _criticController.clear();
      _criticError = null;

      _kindResponseController.clear();
      _kindResponseError = null;

      _selectedPermission = null;
      _permissionError = null;
    });
  }

  // ------------------------------------------------------------
  // VALIDATION (same rules as before)
  // ------------------------------------------------------------

  bool _validateCurrentStep() {
    setState(() {
      _situationError = null;
      _friendResponseError = null;
      _criticError = null;
      _kindResponseError = null;
      _permissionError = null;
    });

    switch (_step) {
      case 0:
        final text = _situationController.text.trim();

        if (text.isEmpty) {
          setState(() {
            _situationError =
            'Please write what you are being hard on yourself about.';
          });
          return false;
        }

        if (text.length < 5) {
          setState(() {
            _situationError =
            'Please write a little more so you can reflect on it.';
          });
          return false;
        }

        return true;

      case 1:
        if (_selectedFriendResponse == null) {
          setState(() {
            _friendResponseError =
            'Please choose the response that feels most like you.';
          });
          return false;
        }

        return true;

      case 2:
        final text = _criticController.text.trim();

        if (text.isEmpty) {
          setState(() {
            _criticError = 'Please write what your inner critic is saying.';
          });
          return false;
        }

        if (text.length < 3) {
          setState(() {
            _criticError = 'Please write a little more about that thought.';
          });
          return false;
        }

        return true;

      case 3:
        final text = _kindResponseController.text.trim();

        if (text.isEmpty) {
          setState(() {
            _kindResponseError = 'Please write a kinder response to yourself.';
          });
          return false;
        }

        if (text.length < 5) {
          setState(() {
            _kindResponseError =
            'Please write a little more so your response feels meaningful.';
          });
          return false;
        }

        return true;

      case 4:
        if (_selectedPermission == null) {
          setState(() {
            _permissionError =
            'Please choose one permission you want to give yourself.';
          });
          return false;
        }

        return true;

      default:
        return true;
    }
  }

  String? get _currentError {
    switch (_step) {
      case 0:
        return _situationError;
      case 1:
        return _friendResponseError;
      case 2:
        return _criticError;
      case 3:
        return _kindResponseError;
      case 4:
        return _permissionError;
      default:
        return null;
    }
  }

  // ------------------------------------------------------------
  // BUILD
  // ------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    if (_isCompleted) return _buildCompletionPage();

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
    );
  }

  /// Desktop: fixed left panel + independently scrolling step card.
  Widget _buildWideBody(double hPad) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 360 + hPad,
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
                  _buildProgressPanel(),
                  const SizedBox(height: 18),
                  _buildPrivacyNote(),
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
              controller: _scrollController,
              physics: const BouncingScrollPhysics(),
              padding: EdgeInsets.fromLTRB(6, 6, hPad, 40),
              child: Align(
                alignment: Alignment.topCenter,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 780),
                  child: _buildStepCard(roomy: true),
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
        controller: _scrollController,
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
                const SizedBox(height: 18),
                _buildProgressCompact(),
                const SizedBox(height: 20),
                _buildStepCard(roomy: medium),
                const SizedBox(height: 18),
                _buildPrivacyNote(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ------------------------------------------------------------
  // TOP BAR / INTRO / PROGRESS
  // ------------------------------------------------------------

  Widget _buildTopBar() {
    return Row(
      children: [
        MouseRegion(
          cursor: SystemMouseCursors.click,
          child: Tooltip(
            message: 'Close exercise',
            child: Material(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              child: InkWell(
                onTap: _exit,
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
                    size: 20,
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
                'Self-Compassion Pause',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: AppColors.navy,
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.2,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                'Step ${_step + 1} of ${_stepInfo.length} · ${_stepInfo[_step].label}',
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
              const Icon(
                Icons.timer_outlined,
                color: AppColors.mint,
                size: 15,
              ),
              const SizedBox(width: 7),
              Text(
                '~3 min',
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
          wide
              ? 'Be as kind to yourself\nas you would to a friend.'
              : 'Be as kind to yourself as you would to a friend.',
          style: TextStyle(
            color: AppColors.navy,
            fontSize: wide ? 32 : 25,
            height: 1.15,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.8,
          ),
        ),
        const SizedBox(height: 10),
        Text(
          'A short guided pause to soften self-criticism, one step at a time.',
          style: TextStyle(
            color: AppColors.navy.withValues(alpha: 0.6),
            fontSize: 14,
            height: 1.5,
          ),
        ),
      ],
    );
  }

  Widget _progressRing(double size, double stroke, double fontSize) {
    final progress = _step / _stepInfo.length;

    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          SizedBox(
            width: size,
            height: size,
            child: TweenAnimationBuilder<double>(
              tween: Tween<double>(begin: 0, end: progress),
              duration: const Duration(milliseconds: 400),
              curve: Curves.easeOut,
              builder: (context, value, _) {
                return CircularProgressIndicator(
                  value: value,
                  strokeWidth: stroke,
                  strokeCap: StrokeCap.round,
                  backgroundColor: Colors.white.withValues(alpha: 0.12),
                  valueColor: const AlwaysStoppedAnimation<Color>(
                    AppColors.mint,
                  ),
                );
              },
            ),
          ),
          Text(
            '${(progress * 100).round()}%',
            style: TextStyle(
              color: Colors.white,
              fontSize: fontSize,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }

  /// Compact progress card for mobile / tablet.
  Widget _buildProgressCompact() {
    final info = _stepInfo[_step];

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
          _progressRing(54, 5, 12),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Next: ${info.label}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Go at your own pace. There are no wrong answers.',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.68),
                    fontSize: 12,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: List.generate(_stepInfo.length, (i) {
              final active = i <= _step;
              return AnimatedContainer(
                duration: const Duration(milliseconds: 220),
                margin: const EdgeInsets.only(left: 4),
                width: i == _step ? 16 : 6,
                height: 6,
                decoration: BoxDecoration(
                  color: active
                      ? AppColors.mint
                      : Colors.white.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(6),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }

  /// Desktop side panel with a clickable step checklist.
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
              _progressRing(64, 6, 14),
              const SizedBox(width: 16),
              const Expanded(
                child: Text(
                  'Your pause',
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
          for (int i = 0; i < _stepInfo.length; i++) _buildPanelStep(i),
        ],
      ),
    );
  }

  Widget _buildPanelStep(int i) {
    final done = i < _step;
    final current = i == _step;

    return MouseRegion(
      cursor: done ? SystemMouseCursors.click : SystemMouseCursors.basic,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: done ? () => _jumpToStep(i) : null,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Row(
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  color: done
                      ? AppColors.mint
                      : current
                      ? Colors.white.withValues(alpha: 0.16)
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
                    : current
                    ? Center(
                  child: Container(
                    width: 8,
                    height: 8,
                    decoration: const BoxDecoration(
                      color: AppColors.mint,
                      shape: BoxShape.circle,
                    ),
                  ),
                )
                    : null,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  _stepInfo[i].label,
                  style: TextStyle(
                    color: Colors.white.withValues(
                      alpha: done || current ? 1 : 0.6,
                    ),
                    fontSize: 13.5,
                    fontWeight:
                    done || current ? FontWeight.w700 : FontWeight.w500,
                  ),
                ),
              ),
              if (done)
                Icon(
                  Icons.edit_outlined,
                  size: 14,
                  color: Colors.white.withValues(alpha: 0.45),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPrivacyNote() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(
          Icons.lock_outline_rounded,
          color: AppColors.navy.withValues(alpha: 0.38),
          size: 14,
        ),
        const SizedBox(width: 6),
        Flexible(
          child: Text(
            'Your reflections stay on this screen.',
            style: TextStyle(
              color: AppColors.navy.withValues(alpha: 0.45),
              fontSize: 11.5,
            ),
          ),
        ),
      ],
    );
  }

  // ------------------------------------------------------------
  // STEP CARD
  // ------------------------------------------------------------

  Widget _buildStepCard({required bool roomy}) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 320),
      switchInCurve: Curves.easeOut,
      switchOutCurve: Curves.easeIn,
      layoutBuilder: (current, previous) {
        return Stack(
          alignment: Alignment.topCenter,
          children: [...previous, if (current != null) current],
        );
      },
      transitionBuilder: (child, animation) {
        final offset = Tween<Offset>(
          begin: const Offset(0.04, 0),
          end: Offset.zero,
        ).animate(animation);

        return FadeTransition(
          opacity: animation,
          child: SlideTransition(position: offset, child: child),
        );
      },
      child: _stepCardContent(roomy, key: ValueKey<int>(_step)),
    );
  }

  Widget _stepCardContent(bool roomy, {Key? key}) {
    final info = _stepInfo[_step];
    final error = _currentError;
    final hasError = error != null;

    return Container(
      key: key,
      width: double.infinity,
      padding: EdgeInsets.all(roomy ? 30 : 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(roomy ? 28 : 24),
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
          _buildStepBadge(_step + 1, info.icon),
          const SizedBox(height: 16),
          Text(
            info.title,
            style: TextStyle(
              color: AppColors.navy,
              fontSize: roomy ? 28 : 23,
              height: 1.18,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.5,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            info.subtitle,
            style: TextStyle(
              color: AppColors.navy.withValues(alpha: 0.62),
              fontSize: 14.5,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 22),
          _buildStepBody(roomy),
          if (hasError) _buildInlineError(error),
          const SizedBox(height: 24),
          _buildNavRow(),
        ],
      ),
    );
  }

  Widget _buildStepBadge(int number, IconData icon) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
          decoration: BoxDecoration(
            color: AppColors.lightMint,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppColors.borderMint),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, color: AppColors.mint, size: 14),
              const SizedBox(width: 6),
              Text(
                'STEP ${number.toString().padLeft(2, '0')}',
                style: const TextStyle(
                  color: AppColors.mint,
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.6,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildStepBody(bool roomy) {
    switch (_step) {
      case 0:
        return _buildSituationBody();
      case 1:
        return _buildFriendBody(roomy);
      case 2:
        return _buildCriticBody();
      case 3:
        return _buildKindBody();
      case 4:
        return _buildPermissionBody();
      default:
        return const SizedBox.shrink();
    }
  }

  // ------------------------------------------------------------
  // STEP BODIES
  // ------------------------------------------------------------

  Widget _buildSituationBody() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _textArea(
          controller: _situationController,
          hint: 'Write a sentence or two about what is on your mind...',
          hasError: _situationError != null,
          onChanged: () {
            if (_situationError != null) {
              setState(() => _situationError = null);
            }
          },
        ),
        const SizedBox(height: 16),
        _exampleChips(
          label: 'Need a starting point? Tap an example.',
          examples: _situationExamples,
          controller: _situationController,
          onPicked: () => _situationError = null,
        ),
        const SizedBox(height: 18),
        _buildGentleNote(
          icon: Icons.visibility_outlined,
          text: 'There is no need to judge the situation here. Just notice it.',
        ),
      ],
    );
  }

  Widget _buildFriendBody(bool roomy) {
    final tiles = _friendResponses.map((item) {
      final selected = _selectedFriendResponse == item['title'];

      return _optionTile(
        title: item['title'] as String,
        icon: item['icon'] as IconData,
        selected: selected,
        onTap: () {
          setState(() {
            _selectedFriendResponse = item['title'] as String;
            _friendResponseError = null;
          });
        },
      );
    }).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _quoteCard(
          label: 'WHAT YOU SHARED',
          text: _situationController.text.trim(),
          icon: Icons.visibility_outlined,
        ),
        const SizedBox(height: 18),
        _grid(tiles, roomy),
      ],
    );
  }

  Widget _buildCriticBody() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _textArea(
          controller: _criticController,
          hint: 'Write the thought exactly as it sounds...',
          hasError: _criticError != null,
          minLines: 4,
          maxLines: 8,
          onChanged: () {
            if (_criticError != null) {
              setState(() => _criticError = null);
            }
          },
        ),
        const SizedBox(height: 16),
        _exampleChips(
          label: 'Common inner critic thoughts:',
          examples: _criticExamples,
          controller: _criticController,
          onPicked: () => _criticError = null,
        ),
        const SizedBox(height: 18),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0xFFF8F6F2),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: const Color(0xFFE9E2D8)),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('💭', style: TextStyle(fontSize: 22)),
              const SizedBox(width: 11),
              Expanded(
                child: Text(
                  'A thought is something your mind produces. It does not automatically become a fact.',
                  style: TextStyle(
                    color: AppColors.navy.withValues(alpha: 0.68),
                    fontSize: 13,
                    height: 1.5,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildKindBody() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _quoteCard(
          label: 'YOUR INNER CRITIC SAID',
          text: _criticController.text.trim(),
          icon: Icons.psychology_outlined,
          muted: true,
        ),
        const SizedBox(height: 16),
        _exampleChips(
          label: 'Try starting with:',
          examples: _kindStarters,
          controller: _kindResponseController,
          onPicked: () => _kindResponseError = null,
          icon: Icons.edit_outlined,
        ),
        const SizedBox(height: 14),
        _textArea(
          controller: _kindResponseController,
          hint: 'Write something you would genuinely want to hear right now...',
          hasError: _kindResponseError != null,
          minLines: 5,
          maxLines: 9,
          onChanged: () {
            if (_kindResponseError != null) {
              setState(() => _kindResponseError = null);
            }
          },
        ),
      ],
    );
  }

  Widget _buildPermissionBody() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _quoteCard(
          label: 'YOUR KINDER RESPONSE',
          text: _kindResponseController.text.trim(),
          icon: Icons.favorite_border_rounded,
        ),
        const SizedBox(height: 18),
        ..._permissions.map((item) {
          final selected = _selectedPermission == item['title'];

          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: _optionTile(
              title: item['title'] as String,
              subtitle: item['subtitle'] as String,
              icon: item['icon'] as IconData,
              selected: selected,
              onTap: () {
                setState(() {
                  _selectedPermission = item['title'] as String;
                  _permissionError = null;
                });
              },
            ),
          );
        }),
      ],
    );
  }

  // ------------------------------------------------------------
  // NAV ROW
  // ------------------------------------------------------------

  Widget _buildNavRow() {
    final isLast = _step == _stepInfo.length - 1;

    return Row(
      children: [
        if (_step > 0) ...[
          MouseRegion(
            cursor: SystemMouseCursors.click,
            child: Tooltip(
              message: 'Previous step',
              child: Material(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                child: InkWell(
                  onTap: _goBack,
                  borderRadius: BorderRadius.circular(16),
                  child: Container(
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppColors.borderMint),
                    ),
                    child: const Icon(
                      Icons.arrow_back_rounded,
                      color: AppColors.navy,
                      size: 22,
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
        ],
        Expanded(
          child: SizedBox(
            height: 56,
            child: ElevatedButton(
              onPressed: isLast ? _finishExercise : _goNext,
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
                  Text(
                    isLast ? 'Finish' : 'Continue',
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Icon(
                    isLast
                        ? Icons.check_circle_outline_rounded
                        : Icons.arrow_forward_rounded,
                    size: 20,
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  // ------------------------------------------------------------
  // SHARED BUILDING BLOCKS
  // ------------------------------------------------------------

  /// Two columns when [twoCol] is true, otherwise a single column.
  Widget _grid(List<Widget> items, bool twoCol) {
    if (!twoCol) {
      return Column(
        children: [
          for (int i = 0; i < items.length; i++) ...[
            items[i],
            if (i != items.length - 1) const SizedBox(height: 12),
          ],
        ],
      );
    }

    final rows = <Widget>[];

    for (int i = 0; i < items.length; i += 2) {
      final hasSecond = i + 1 < items.length;

      rows.add(
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(child: items[i]),
              const SizedBox(width: 12),
              Expanded(child: hasSecond ? items[i + 1] : const SizedBox()),
            ],
          ),
        ),
      );

      if (i + 2 < items.length) rows.add(const SizedBox(height: 12));
    }

    return Column(children: rows);
  }

  Widget _textArea({
    required TextEditingController controller,
    required String hint,
    required bool hasError,
    required VoidCallback onChanged,
    int minLines = 5,
    int maxLines = 9,
  }) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: hasError
              ? Colors.red.withValues(alpha: 0.55)
              : AppColors.borderMint,
          width: hasError ? 1.4 : 1,
        ),
      ),
      child: TextField(
        controller: controller,
        minLines: minLines,
        maxLines: maxLines,
        maxLength: 500,
        textCapitalization: TextCapitalization.sentences,
        onChanged: (_) => onChanged(),
        style: const TextStyle(
          color: AppColors.navy,
          fontSize: 14.5,
          height: 1.55,
        ),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: TextStyle(
            color: AppColors.navy.withValues(alpha: 0.35),
            fontSize: 13.5,
            height: 1.5,
          ),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.all(16),
          counterStyle: TextStyle(
            color: AppColors.navy.withValues(alpha: 0.35),
            fontSize: 11,
          ),
        ),
      ),
    );
  }

  /// Tappable suggestions that fill the text field.
  Widget _exampleChips({
    required String label,
    required List<String> examples,
    required TextEditingController controller,
    required VoidCallback onPicked,
    IconData icon = Icons.auto_awesome_outlined,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            color: AppColors.navy.withValues(alpha: 0.5),
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 9,
          runSpacing: 9,
          children: examples.map((example) {
            return MouseRegion(
              cursor: SystemMouseCursors.click,
              child: GestureDetector(
                onTap: () {
                  setState(() {
                    controller.value = TextEditingValue(
                      text: example,
                      selection:
                      TextSelection.collapsed(offset: example.length),
                    );
                    onPicked();
                  });
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 13,
                    vertical: 9,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.lightMint,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: AppColors.borderMint),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(icon, size: 13, color: AppColors.mint),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          example.trim(),
                          style: const TextStyle(
                            color: AppColors.navy,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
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
    );
  }

  /// Echoes something the user wrote earlier.
  Widget _quoteCard({
    required String label,
    required String text,
    required IconData icon,
    bool muted = false,
  }) {
    final accent = muted ? const Color(0xFF9A8F80) : AppColors.mint;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: muted ? const Color(0xFFF8F6F2) : AppColors.lightMint,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: muted ? const Color(0xFFE9E2D8) : AppColors.borderMint,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(11),
            ),
            child: Icon(icon, color: accent, size: 19),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    color: AppColors.navy.withValues(alpha: 0.5),
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.8,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '“$text”',
                  maxLines: 4,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppColors.navy,
                    fontSize: 14,
                    height: 1.5,
                    fontWeight: FontWeight.w600,
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _optionTile({
    required String title,
    String? subtitle,
    required IconData icon,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: selected ? AppColors.lightMint : Colors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: selected ? AppColors.mint : AppColors.borderMint,
              width: selected ? 1.6 : 1,
            ),
            boxShadow: selected
                ? [
              BoxShadow(
                color: AppColors.mint.withValues(alpha: 0.16),
                blurRadius: 14,
                offset: const Offset(0, 5),
              ),
            ]
                : null,
          ),
          child: Row(
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: selected
                      ? AppColors.mint.withValues(alpha: 0.15)
                      : AppColors.lightMint,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(icon, color: AppColors.mint, size: 22),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        color: AppColors.navy,
                        fontSize: 14,
                        height: 1.4,
                        fontWeight:
                        selected ? FontWeight.w800 : FontWeight.w700,
                      ),
                    ),
                    if (subtitle != null) ...[
                      const SizedBox(height: 3),
                      Text(
                        subtitle,
                        style: TextStyle(
                          color: AppColors.navy.withValues(alpha: 0.55),
                          fontSize: 12,
                          height: 1.4,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 10),
              AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: selected ? AppColors.mint : Colors.transparent,
                  border: Border.all(
                    color: selected ? AppColors.mint : AppColors.borderMint,
                    width: 1.5,
                  ),
                ),
                child: selected
                    ? const Icon(Icons.check_rounded,
                    color: Colors.white, size: 16)
                    : null,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildGentleNote({required IconData icon, required String text}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: AppColors.lightMint,
        borderRadius: BorderRadius.circular(16),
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
                color: AppColors.navy.withValues(alpha: 0.65),
                fontSize: 12.5,
                height: 1.45,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInlineError(String? error) {
    if (error == null) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.only(top: 14, left: 2),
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

  // ------------------------------------------------------------
  // COMPLETION PAGE
  // ------------------------------------------------------------

  Widget _buildCompletionPage() {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final w = constraints.maxWidth;
            final wide = w >= _kDesktop;
            final medium = !wide && w >= _kTablet;
            final twoCol = wide || medium;

            final hPad = wide
                ? 40.0
                : medium
                ? 28.0
                : 20.0;

            return ScrollConfiguration(
              behavior:
              ScrollConfiguration.of(context).copyWith(scrollbars: false),
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: EdgeInsets.fromLTRB(hPad, wide ? 36 : 24, hPad, 40),
                child: Align(
                  alignment: Alignment.topCenter,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 860),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildCompletionHero(wide),
                        const SizedBox(height: 28),
                        _buildKindWordsBanner(wide),
                        const SizedBox(height: 18),
                        _grid([
                          _buildResultCard(
                            icon: Icons.visibility_outlined,
                            title: 'What you were being hard on yourself about',
                            value: _situationController.text.trim(),
                            multiline: true,
                          ),
                          _buildResultCard(
                            icon: Icons.people_outline_rounded,
                            title: 'How you would treat a friend',
                            value: _selectedFriendResponse ?? 'Not selected',
                          ),
                          _buildResultCard(
                            icon: Icons.psychology_outlined,
                            title: 'What your inner critic said',
                            value: _criticController.text.trim(),
                            multiline: true,
                          ),
                          _buildResultCard(
                            icon: Icons.self_improvement_outlined,
                            title: 'Your permission',
                            value: _selectedPermission ?? 'Not selected',
                          ),
                        ], twoCol),
                        const SizedBox(height: 18),
                        _buildGentleNote(
                          icon: Icons.lightbulb_outline_rounded,
                          text:
                          'Being kind to yourself does not mean ignoring your responsibilities. It means facing them without unnecessary self-judgment.',
                        ),
                        const SizedBox(height: 26),
                        _buildCompletionButtons(twoCol),
                        const SizedBox(height: 22),
                        Center(
                          child: Text(
                            'MindMate exercises are for reflection and general wellbeing, not diagnosis or treatment.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: AppColors.navy.withValues(alpha: 0.45),
                              fontSize: 11,
                              height: 1.45,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildCompletionHero(bool wide) {
    return Center(
      child: TweenAnimationBuilder<double>(
        tween: Tween<double>(begin: 0, end: 1),
        duration: const Duration(milliseconds: 800),
        curve: Curves.elasticOut,
        builder: (context, value, child) {
          return Opacity(
            opacity: value.clamp(0.0, 1.0),
            child: Transform.scale(scale: value, child: child),
          );
        },
        child: Column(
          children: [
            Container(
              width: wide ? 96 : 84,
              height: wide ? 96 : 84,
              decoration: BoxDecoration(
                color: AppColors.lightMint,
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.borderMint, width: 1.5),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.mint.withValues(alpha: 0.2),
                    blurRadius: 24,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Icon(
                Icons.favorite_rounded,
                color: AppColors.mint,
                size: wide ? 46 : 40,
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'Compassion Pause Complete',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppColors.navy,
                fontSize: wide ? 32 : 26,
                height: 1.2,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.6,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              'You paused the self-criticism and gave yourself a little more understanding.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppColors.navy.withValues(alpha: 0.62),
                fontSize: 14.5,
                height: 1.55,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildKindWordsBanner(bool wide) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(wide ? 30 : 22),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.navy, Color(0xFF29495A)],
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
              const Text('💚', style: TextStyle(fontSize: 22)),
              const SizedBox(width: 10),
              Text(
                'YOUR KINDER WORDS TO YOURSELF',
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.65),
                  fontSize: 10.5,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.9,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            '“${_kindResponseController.text.trim()}”',
            style: TextStyle(
              color: Colors.white,
              fontSize: wide ? 20 : 17,
              height: 1.45,
              fontWeight: FontWeight.w700,
              fontStyle: FontStyle.italic,
            ),
          ),
          const SizedBox(height: 18),
          Container(height: 1, color: Colors.white.withValues(alpha: 0.12)),
          const SizedBox(height: 14),
          Text(
            'You deserve the same patience you give to others.',
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.78),
              fontSize: 13,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildResultCard({
    required IconData icon,
    required String title,
    required String value,
    bool multiline = false,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.borderMint),
        boxShadow: [
          BoxShadow(
            color: AppColors.navy.withValues(alpha: 0.03),
            blurRadius: 12,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: AppColors.lightMint,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: AppColors.mint, size: 21),
          ),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    color: AppColors.navy.withValues(alpha: 0.55),
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  value,
                  maxLines: multiline ? 8 : 3,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppColors.navy,
                    fontSize: 14,
                    height: 1.45,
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

  Widget _buildCompletionButtons(bool twoCol) {
    final done = SizedBox(
      width: double.infinity,
      height: 56,
      child: ElevatedButton(
        onPressed: () => Navigator.pop(context),
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.mint,
          foregroundColor: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(17),
          ),
        ),
        child: const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.check_circle_outline_rounded, size: 20),
            SizedBox(width: 9),
            Text(
              'Done',
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
            ),
          ],
        ),
      ),
    );

    final again = SizedBox(
      width: double.infinity,
      height: 56,
      child: OutlinedButton(
        onPressed: _startAgain,
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.navy,
          backgroundColor: Colors.white,
          side: const BorderSide(color: AppColors.borderMint),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(17),
          ),
        ),
        child: const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.refresh_rounded, size: 20),
            SizedBox(width: 9),
            Text(
              'Start Again',
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
            ),
          ],
        ),
      ),
    );

    if (twoCol) {
      return Row(
        children: [
          Expanded(child: again),
          const SizedBox(width: 14),
          Expanded(child: done),
        ],
      );
    }

    return Column(
      children: [done, const SizedBox(height: 12), again],
    );
  }
}
