import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import '../safety_support_screen.dart';

// Same breakpoints as the home and check-in screens.
const double _kTablet = 600;
const double _kDesktop = 900;

// ==========================================================
// DATA
// ==========================================================

class _Choice {
  final String title;
  final String emoji;
  final String tip;

  const _Choice(this.title, this.emoji, [this.tip = '']);
}

class _StepInfo {
  final String label;
  final String emoji;
  final String title;
  final String subtitle;

  const _StepInfo({
    required this.label,
    required this.emoji,
    required this.title,
    required this.subtitle,
  });
}

const List<_StepInfo> _stepInfos = [
  _StepInfo(
    label: 'Pressure',
    emoji: '📚',
    title: 'What is putting pressure on you?',
    subtitle: 'Choose what feels closest right now. There is no wrong answer.',
  ),
  _StepInfo(
    label: 'What you need',
    emoji: '🧭',
    title: 'What would help you most?',
    subtitle:
    'You do not need to fix everything. Just identify what you need first.',
  ),
  _StepInfo(
    label: 'What is in the way',
    emoji: '💭',
    title: 'What is making studying difficult?',
    subtitle: 'Write a few words about what is getting in the way right now.',
  ),
  _StepInfo(
    label: 'Next step',
    emoji: '🌱',
    title: 'What is one small thing you can do next?',
    subtitle: 'Pick something small enough that you can actually start.',
  ),
];

const String _overwhelmedTitle = 'Everything feels like too much';

const List<_Choice> _pressureOptions = [
  _Choice('I feel anxious', '😰'),
  _Choice('There is too much to study', '📚'),
  _Choice('I am running out of time', '⏰'),
  _Choice('I am afraid of failing', '😟'),
  _Choice('There is pressure from others', '👥'),
  _Choice(_overwhelmedTitle, '😵'),
];

const List<_Choice> _problemOptions = [
  _Choice('I need to start studying', '🚀'),
  _Choice('I need to organize my work', '🗂️'),
  _Choice('I need to remember things better', '🧠'),
  _Choice('I need to manage my time', '⏱️'),
  _Choice('I need to calm down first', '🌿'),
];

const List<_Choice> _actionOptions = [
  _Choice(
    'Study for 10 minutes',
    '📖',
    'Set a timer for 10 minutes and put your phone away. When it rings, you are allowed to stop — or keep going if you feel like it.',
  ),
  _Choice(
    'Choose one topic',
    '🎯',
    'Pick the topic that feels most urgent or easiest to begin. Write it on a sticky note and start there.',
  ),
  _Choice(
    'Take a short reset',
    '🌿',
    'Breathe in for 4 seconds and out for 6, five times. Then come back to your desk slowly.',
  ),
  _Choice(
    'Take a short break',
    '☕',
    'Step away for 5–10 minutes: drink water, stretch, get some fresh air. Then return to one small task.',
  ),
  _Choice(
    'Ask someone for help',
    '💬',
    'Message a classmate, teacher or friend with one specific question or request. Small and clear is enough.',
  ),
];

const List<String> _difficultyHints = [
  'I cannot focus',
  'I do not know where to start',
  'Too many topics',
  'I feel tired',
  'I keep worrying about failing',
  'I keep comparing myself to others',
];

// ==========================================================
// SCREEN
// ==========================================================

class ExamPressureResetScreen extends StatefulWidget {
  const ExamPressureResetScreen({super.key});

  @override
  State<ExamPressureResetScreen> createState() =>
      _ExamPressureResetScreenState();
}

class _ExamPressureResetScreenState extends State<ExamPressureResetScreen> {
  static const int _maxDifficultyLength = 300;

  int _step = 0;
  bool _forward = true;
  bool _isCompleted = false;

  String? _selectedPressure;
  String? _selectedProblem;
  String? _selectedAction;

  final TextEditingController _studyDifficultyController =
  TextEditingController();
  final ScrollController _scrollController = ScrollController();

  String? _pressureError;
  String? _problemError;
  String? _studyDifficultyError;
  String? _actionError;

  @override
  void dispose() {
    _studyDifficultyController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  // ==========================================================
  // LOGIC (same flow and validation as before)
  // ==========================================================

  String _valueOf(int index) {
    switch (index) {
      case 0:
        return _selectedPressure ?? '';
      case 1:
        return _selectedProblem ?? '';
      case 2:
        return _studyDifficultyController.text.trim();
      case 3:
        return _selectedAction ?? '';
      default:
        return '';
    }
  }

  bool _validateCurrentStep() {
    String? message;

    switch (_step) {
      case 0:
        if (_selectedPressure == null) {
          message = 'Please choose what is putting pressure on you.';
        }
        setState(() => _pressureError = message);
        break;
      case 1:
        if (_selectedProblem == null) {
          message = 'Please choose what would help you most.';
        }
        setState(() => _problemError = message);
        break;
      case 2:
        if (_studyDifficultyController.text.trim().isEmpty) {
          message = 'Please write what is making studying difficult.';
        }
        setState(() => _studyDifficultyError = message);
        break;
      case 3:
        if (_selectedAction == null) {
          message = 'Please choose one small next step.';
        }
        setState(() => _actionError = message);
        break;
    }

    return message == null;
  }

  void _scrollToTop() {
    if (_scrollController.hasClients) {
      _scrollController.animateTo(
        0,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOutCubic,
      );
    }
  }

  void _nextStep() {
    FocusScope.of(context).unfocus();

    if (!_validateCurrentStep()) return;

    if (_step < _stepInfos.length - 1) {
      setState(() {
        _forward = true;
        _step++;
      });
      _scrollToTop();
    } else {
      _finishExercise();
    }
  }

  void _previousStep() {
    FocusScope.of(context).unfocus();

    if (_step > 0) {
      setState(() {
        _forward = false;
        _step--;
      });
      _scrollToTop();
    } else {
      Navigator.pop(context);
    }
  }

  void _finishExercise() {
    FocusScope.of(context).unfocus();
    setState(() => _isCompleted = true);
  }

  void _startAgain() {
    setState(() {
      _isCompleted = false;
      _forward = true;
      _step = 0;

      _selectedPressure = null;
      _selectedProblem = null;
      _selectedAction = null;

      _studyDifficultyController.clear();

      _pressureError = null;
      _problemError = null;
      _studyDifficultyError = null;
      _actionError = null;
    });
  }

  void _addDifficultyHint(String hint) {
    final current = _studyDifficultyController.text.trim();
    final next = current.isEmpty ? hint : '$current. $hint';

    if (next.length > _maxDifficultyLength) return;

    setState(() {
      _studyDifficultyController.text = next;
      _studyDifficultyController.selection =
          TextSelection.collapsed(offset: next.length);
      _studyDifficultyError = null;
    });
  }

  void _openSupport() {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const SafetySupportScreen()),
    );
  }

  // ==========================================================
  // SHARED BUILDING BLOCKS
  // ==========================================================

  Widget _backButton(VoidCallback onTap) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          onTap: onTap,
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

  Widget _buildTopBar({required bool showBadge, VoidCallback? onBack}) {
    return Row(
      children: [
        _backButton(onBack ?? _previousStep),
        const SizedBox(width: 14),
        const Expanded(
          child: Text(
            'Exam Pressure Reset',
            style: TextStyle(
              color: AppColors.navy,
              fontSize: 18,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.2,
            ),
          ),
        ),
        if (showBadge)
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
                  'Step ${_step + 1}/${_stepInfos.length}',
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

  Widget _divider(double hPad) {
    return Container(
      height: 1.5,
      margin: EdgeInsets.symmetric(horizontal: hPad),
      decoration: BoxDecoration(
        color: AppColors.mint.withValues(alpha: 0.55),
        borderRadius: BorderRadius.circular(2),
      ),
    );
  }

  /// White rounded card. Border turns red when [error] is set.
  Widget _card({required Widget child, String? error, EdgeInsets? padding}) {
    final hasError = error != null;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      width: double.infinity,
      padding: padding ?? const EdgeInsets.all(22),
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

  Widget _emojiBox(String emoji, {double size = 46, double fontSize = 23}) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: AppColors.lightMint,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.borderMint),
      ),
      child: Center(
        child: Text(emoji, style: TextStyle(fontSize: fontSize)),
      ),
    );
  }

  Widget _cardHeader(_StepInfo info) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _emojiBox(info.emoji),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                info.title,
                style: const TextStyle(
                  color: AppColors.navy,
                  fontSize: 19,
                  height: 1.25,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.3,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                info.subtitle,
                style: TextStyle(
                  color: AppColors.navy.withValues(alpha: 0.58),
                  fontSize: 13,
                  height: 1.45,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildChoiceCard({
    required _Choice choice,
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
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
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
                  color: selected ? Colors.white : AppColors.lightMint,
                  borderRadius: BorderRadius.circular(13),
                ),
                child: Center(
                  child: AnimatedScale(
                    scale: selected ? 1.15 : 1,
                    duration: const Duration(milliseconds: 180),
                    child: Text(
                      choice.emoji,
                      style: const TextStyle(fontSize: 22),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 13),
              Expanded(
                child: Text(
                  choice.title,
                  style: TextStyle(
                    color: selected
                        ? AppColors.navy
                        : AppColors.navy.withValues(alpha: 0.75),
                    fontSize: 14,
                    height: 1.35,
                    fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                width: 22,
                height: 22,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: selected ? AppColors.mint : Colors.transparent,
                  border: Border.all(
                    color: selected ? AppColors.mint : AppColors.borderMint,
                    width: 1.5,
                  ),
                ),
                child: selected
                    ? const Icon(
                  Icons.check_rounded,
                  color: Colors.white,
                  size: 14,
                )
                    : null,
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// One column on phones, two columns when there is room.
  Widget _choiceGrid({
    required List<_Choice> options,
    required String? selected,
    required ValueChanged<String> onSelect,
    required bool twoCol,
  }) {
    return LayoutBuilder(
      builder: (context, constraints) {
        const gap = 12.0;
        final itemWidth = twoCol
            ? (constraints.maxWidth - gap) / 2
            : constraints.maxWidth;

        return Wrap(
          spacing: gap,
          runSpacing: gap,
          children: options.map((option) {
            return SizedBox(
              width: itemWidth,
              child: _buildChoiceCard(
                choice: option,
                selected: selected == option.title,
                onTap: () => onSelect(option.title),
              ),
            );
          }).toList(),
        );
      },
    );
  }

  Widget _infoNote({
    required IconData icon,
    required String text,
    Color? background,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: background ?? AppColors.lightMint,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.borderMint),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: AppColors.mint, size: 19),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                color: AppColors.navy.withValues(alpha: 0.75),
                fontSize: 12.5,
                height: 1.45,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================================
  // STEP CONTENT
  // ==========================================================

  Widget _buildPressureStep(bool twoCol) {
    final overwhelmed = _selectedPressure == _overwhelmedTitle;

    return _card(
      error: _pressureError,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _cardHeader(_stepInfos[0]),
          const SizedBox(height: 20),
          _choiceGrid(
            options: _pressureOptions,
            selected: _selectedPressure,
            twoCol: twoCol,
            onSelect: (value) {
              setState(() {
                _selectedPressure = value;
                _pressureError = null;
              });
            },
          ),
          AnimatedSize(
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOut,
            alignment: Alignment.topCenter,
            child: overwhelmed
                ? Padding(
              padding: const EdgeInsets.only(top: 16),
              child: _buildSupportNote(),
            )
                : const SizedBox(width: double.infinity),
          ),
        ],
      ),
    );
  }

  /// Gentle, optional pointer to Safety Support.
  Widget _buildSupportNote() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.lightMint,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.borderMint),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('💚', style: TextStyle(fontSize: 20)),
              SizedBox(width: 10),
              Expanded(
                child: Text(
                  'That sounds really heavy, and you are not alone. You can continue this reset, or talk to someone who can support you right now.',
                  style: TextStyle(
                    color: AppColors.navy,
                    fontSize: 12.5,
                    height: 1.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          MouseRegion(
            cursor: SystemMouseCursors.click,
            child: OutlinedButton.icon(
              onPressed: _openSupport,
              icon: const Icon(Icons.support_agent_rounded, size: 18),
              label: const Text(
                'Open Support',
                style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13),
              ),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.navy,
                backgroundColor: Colors.white,
                side: const BorderSide(color: AppColors.mint),
                padding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(13),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProblemStep(bool twoCol) {
    return _card(
      error: _problemError,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _cardHeader(_stepInfos[1]),
          const SizedBox(height: 20),
          _choiceGrid(
            options: _problemOptions,
            selected: _selectedProblem,
            twoCol: twoCol,
            onSelect: (value) {
              setState(() {
                _selectedProblem = value;
                _problemError = null;
              });
            },
          ),
        ],
      ),
    );
  }

  Widget _buildDifficultyStep() {
    final hasError = _studyDifficultyError != null;

    return _card(
      error: _studyDifficultyError,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _cardHeader(_stepInfos[2]),
          const SizedBox(height: 20),
          Container(
            decoration: BoxDecoration(
              color: AppColors.background,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: hasError ? Colors.red : AppColors.borderMint,
                width: hasError ? 1.4 : 1,
              ),
            ),
            child: TextField(
              controller: _studyDifficultyController,
              maxLines: 5,
              maxLength: _maxDifficultyLength,
              textInputAction: TextInputAction.newline,
              onChanged: (_) {
                if (_studyDifficultyError != null) {
                  setState(() => _studyDifficultyError = null);
                }
              },
              style: const TextStyle(
                color: AppColors.navy,
                fontSize: 14,
                height: 1.5,
              ),
              decoration: InputDecoration(
                hintText: 'For example: I keep worrying about failing...',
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
          const SizedBox(height: 16),
          Text(
            'Need a starting point? Tap one:',
            style: TextStyle(
              color: AppColors.navy.withValues(alpha: 0.55),
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 9,
            runSpacing: 10,
            children: _difficultyHints.map((hint) {
              return MouseRegion(
                cursor: SystemMouseCursors.click,
                child: GestureDetector(
                  onTap: () => _addDifficultyHint(hint),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 9,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(22),
                      border: Border.all(color: AppColors.borderMint),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.add_rounded,
                          color: AppColors.mint,
                          size: 15,
                        ),
                        const SizedBox(width: 5),
                        Text(
                          hint,
                          style: TextStyle(
                            color: AppColors.navy.withValues(alpha: 0.7),
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 18),
          _infoNote(
            icon: Icons.lock_outline_rounded,
            text:
            'This reflection stays on your device for now and is only used to guide this exercise.',
          ),
        ],
      ),
    );
  }

  Widget _buildActionStep(bool twoCol) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _card(
          error: _actionError,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _cardHeader(_stepInfos[3]),
              const SizedBox(height: 20),
              _choiceGrid(
                options: _actionOptions,
                selected: _selectedAction,
                twoCol: twoCol,
                onSelect: (value) {
                  setState(() {
                    _selectedAction = value;
                    _actionError = null;
                  });
                },
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: AppColors.navy,
            borderRadius: BorderRadius.circular(20),
          ),
          child: const Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('💚', style: TextStyle(fontSize: 24)),
              SizedBox(width: 12),
              Expanded(
                child: Text(
                  'You do not have to finish everything today. One small step is still progress.',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 13,
                    height: 1.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildCurrentStep(bool twoCol) {
    switch (_step) {
      case 0:
        return _buildPressureStep(twoCol);
      case 1:
        return _buildProblemStep(twoCol);
      case 2:
        return _buildDifficultyStep();
      case 3:
        return _buildActionStep(twoCol);
      default:
        return const SizedBox.shrink();
    }
  }

  Widget _buildAnimatedStep(bool twoCol) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 280),
      switchInCurve: Curves.easeOutCubic,
      switchOutCurve: Curves.easeIn,
      layoutBuilder: (current, previous) {
        return Stack(
          alignment: Alignment.topCenter,
          children: [...previous, if (current != null) current],
        );
      },
      transitionBuilder: (child, animation) {
        final offset = Tween<Offset>(
          begin: Offset(_forward ? 0.05 : -0.05, 0),
          end: Offset.zero,
        ).animate(animation);

        return FadeTransition(
          opacity: animation,
          child: SlideTransition(position: offset, child: child),
        );
      },
      child: KeyedSubtree(
        key: ValueKey(_step),
        child: _buildCurrentStep(twoCol),
      ),
    );
  }

  // ==========================================================
  // INTRO / PROGRESS / NAVIGATION
  // ==========================================================

  Widget _buildIntro({required bool wide}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          wide ? 'Let us reset\nthe pressure.' : 'Let us reset the pressure.',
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
          'Four short steps to turn exam stress into one small, doable action.',
          style: TextStyle(
            color: AppColors.navy.withValues(alpha: 0.6),
            fontSize: 14,
            height: 1.5,
          ),
        ),
      ],
    );
  }

  Widget _progressRing({required double size, required double stroke}) {
    final progress = _step / _stepInfos.length;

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
              duration: const Duration(milliseconds: 350),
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
              fontSize: size > 58 ? 14 : 12,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }

  BoxDecoration _navyGradient(double radius, double shadowAlpha) {
    return BoxDecoration(
      gradient: const LinearGradient(
        colors: [AppColors.navy, Color(0xFF29495A)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      borderRadius: BorderRadius.circular(radius),
      boxShadow: [
        BoxShadow(
          color: AppColors.navy.withValues(alpha: shadowAlpha),
          blurRadius: 22,
          offset: const Offset(0, 10),
        ),
      ],
    );
  }

  /// Compact progress card for mobile / tablet.
  Widget _buildProgressCompact() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: _navyGradient(22, 0.14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _progressRing(size: 54, stroke: 5),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Step ${_step + 1} of ${_stepInfos.length}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _stepInfos[_step].label,
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.68),
                        fontSize: 12.5,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: List.generate(_stepInfos.length, (index) {
              final reached = index <= _step;

              return Expanded(
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  height: 5,
                  margin: EdgeInsets.only(
                    right: index == _stepInfos.length - 1 ? 0 : 6,
                  ),
                  decoration: BoxDecoration(
                    color: reached
                        ? AppColors.mint
                        : Colors.white.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              );
            }),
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
      decoration: _navyGradient(26, 0.16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _progressRing(size: 64, stroke: 6),
              const SizedBox(width: 16),
              const Expanded(
                child: Text(
                  'Your reset',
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
          for (int i = 0; i < _stepInfos.length; i++) _buildPanelStep(i),
        ],
      ),
    );
  }

  Widget _buildPanelStep(int index) {
    final done = index < _step;
    final active = index == _step;
    final value = done ? _valueOf(index) : '';

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            width: 22,
            height: 22,
            decoration: BoxDecoration(
              color: done
                  ? AppColors.mint
                  : Colors.white.withValues(alpha: active ? 0.16 : 0.08),
              shape: BoxShape.circle,
              border: Border.all(
                color: done || active
                    ? AppColors.mint
                    : Colors.white.withValues(alpha: 0.2),
                width: active ? 1.6 : 1,
              ),
            ),
            child: done
                ? const Icon(Icons.check_rounded, color: Colors.white, size: 14)
                : null,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _stepInfos[index].label,
                  style: TextStyle(
                    color: Colors.white
                        .withValues(alpha: done || active ? 1 : 0.6),
                    fontSize: 13.5,
                    fontWeight:
                    done || active ? FontWeight.w700 : FontWeight.w500,
                  ),
                ),
                if (value.isNotEmpty) ...[
                  const SizedBox(height: 3),
                  Text(
                    value,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.6),
                      fontSize: 11.5,
                      height: 1.35,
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

  Widget _buildNavButtons() {
    final isLast = _step == _stepInfos.length - 1;

    return Row(
      children: [
        if (_step > 0) ...[
          SizedBox(
            height: 56,
            child: MouseRegion(
              cursor: SystemMouseCursors.click,
              child: OutlinedButton(
                onPressed: _previousStep,
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.navy,
                  backgroundColor: Colors.white,
                  side: const BorderSide(color: AppColors.borderMint),
                  padding: const EdgeInsets.symmetric(horizontal: 22),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(17),
                  ),
                ),
                child: const Text(
                  'Back',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
        ],
        Expanded(
          child: SizedBox(
            height: 56,
            child: MouseRegion(
              cursor: SystemMouseCursors.click,
              child: ElevatedButton(
                onPressed: _nextStep,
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
                      isLast ? 'Complete Reset' : 'Continue',
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(width: 9),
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
        ),
      ],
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
        Text(
          'Your reset is private and personal.',
          style: TextStyle(
            color: AppColors.navy.withValues(alpha: 0.45),
            fontSize: 11.5,
          ),
        ),
      ],
    );
  }

  // ==========================================================
  // BUILD
  // ==========================================================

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
                      child: _buildTopBar(showBadge: true),
                    ),
                    _divider(hPad),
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

  /// Desktop: fixed left panel + independently scrolling step area.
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
                  constraints: const BoxConstraints(maxWidth: 760),
                  child: Column(
                    children: [
                      _buildAnimatedStep(true),
                      const SizedBox(height: 22),
                      _buildNavButtons(),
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
                const SizedBox(height: 20),
                _buildProgressCompact(),
                const SizedBox(height: 22),
                _buildAnimatedStep(medium),
                const SizedBox(height: 24),
                _buildNavButtons(),
                const SizedBox(height: 16),
                _buildPrivacyNote(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ==========================================================
  // COMPLETION
  // ==========================================================

  String get _actionTip {
    for (final option in _actionOptions) {
      if (option.title == _selectedAction) return option.tip;
    }
    return '';
  }

  String get _actionEmoji {
    for (final option in _actionOptions) {
      if (option.title == _selectedAction) return option.emoji;
    }
    return '🌱';
  }

  Widget _buildSummaryItem({
    required String emoji,
    required String title,
    required String value,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.borderMint),
        boxShadow: [
          BoxShadow(
            color: AppColors.navy.withValues(alpha: 0.03),
            blurRadius: 14,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _emojiBox(emoji, size: 42, fontSize: 21),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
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
                const SizedBox(height: 5),
                Text(
                  value,
                  style: const TextStyle(
                    color: AppColors.navy,
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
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

  Widget _buildCompletionPage() {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final w = constraints.maxWidth;
            final wide = w >= _kDesktop;
            final medium = !wide && w >= _kTablet;
            final twoCol = w >= _kTablet;

            final hPad = wide
                ? 40.0
                : medium
                ? 28.0
                : 20.0;

            final summary = [
              _buildSummaryItem(
                emoji: '📚',
                title: 'What feels hardest',
                value: _selectedPressure ?? '',
              ),
              _buildSummaryItem(
                emoji: '🧭',
                title: 'What you need',
                value: _selectedProblem ?? '',
              ),
              _buildSummaryItem(
                emoji: '💭',
                title: 'What is in the way',
                value: _studyDifficultyController.text.trim(),
              ),
            ];

            return Align(
              alignment: Alignment.topCenter,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1000),
                child: Column(
                  children: [
                    Padding(
                      padding: EdgeInsets.fromLTRB(
                        hPad,
                        wide ? 28 : 16,
                        hPad,
                        wide ? 16 : 12,
                      ),
                      child: _buildTopBar(
                        showBadge: false,
                        onBack: () => Navigator.pop(context),
                      ),
                    ),
                    _divider(hPad),
                    Expanded(
                      child: ScrollConfiguration(
                        behavior: ScrollConfiguration.of(context).copyWith(
                          scrollbars: false,
                        ),
                        child: SingleChildScrollView(
                          physics: const BouncingScrollPhysics(),
                          padding: EdgeInsets.fromLTRB(hPad, 28, hPad, 40),
                          child: Align(
                            alignment: Alignment.topCenter,
                            child: ConstrainedBox(
                              constraints:
                              const BoxConstraints(maxWidth: 760),
                              child: Column(
                                crossAxisAlignment:
                                CrossAxisAlignment.start,
                                children: [
                                  _buildCompletionHero(),
                                  const SizedBox(height: 30),
                                  const Text(
                                    'Your Reset Summary',
                                    style: TextStyle(
                                      color: AppColors.navy,
                                      fontSize: 19,
                                      fontWeight: FontWeight.w800,
                                      letterSpacing: -0.2,
                                    ),
                                  ),
                                  const SizedBox(height: 14),
                                  LayoutBuilder(
                                    builder: (context, c) {
                                      const gap = 12.0;
                                      final itemWidth = twoCol
                                          ? (c.maxWidth - gap) / 2
                                          : c.maxWidth;

                                      return Wrap(
                                        spacing: gap,
                                        runSpacing: gap,
                                        children: summary
                                            .map((item) => SizedBox(
                                          width: itemWidth,
                                          child: item,
                                        ))
                                            .toList(),
                                      );
                                    },
                                  ),
                                  const SizedBox(height: 16),
                                  _buildNextStepCard(),
                                  const SizedBox(height: 24),
                                  _buildEncouragement(),
                                  const SizedBox(height: 28),
                                  _buildCompletionButtons(),
                                ],
                              ),
                            ),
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

  Widget _buildCompletionHero() {
    return Column(
      children: [
        TweenAnimationBuilder<double>(
          tween: Tween<double>(begin: 0, end: 1),
          duration: const Duration(milliseconds: 700),
          curve: Curves.elasticOut,
          builder: (context, value, child) {
            return Transform.scale(scale: value.clamp(0.0, 1.2), child: child);
          },
          child: Container(
            width: 96,
            height: 96,
            decoration: BoxDecoration(
              color: AppColors.lightMint,
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.borderMint, width: 2),
              boxShadow: [
                BoxShadow(
                  color: AppColors.mint.withValues(alpha: 0.22),
                  blurRadius: 24,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: const Icon(
              Icons.check_rounded,
              color: AppColors.mint,
              size: 54,
            ),
          ),
        ),
        const SizedBox(height: 22),
        const Text(
          'Reset Complete',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: AppColors.navy,
            fontSize: 30,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.6,
          ),
        ),
        const SizedBox(height: 10),
        Text(
          'You took a moment to understand the pressure and choose your next step.',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: AppColors.navy.withValues(alpha: 0.6),
            fontSize: 14,
            height: 1.5,
          ),
        ),
      ],
    );
  }

  Widget _buildNextStepCard() {
    final tip = _actionTip;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.lightMint,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.mint, width: 1.4),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Center(
                  child: Text(
                    _actionEmoji,
                    style: const TextStyle(fontSize: 23),
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'YOUR NEXT STEP',
                      style: TextStyle(
                        color: AppColors.navy.withValues(alpha: 0.5),
                        fontSize: 9.5,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.8,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _selectedAction ?? '',
                      style: const TextStyle(
                        color: AppColors.navy,
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.2,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (tip.isNotEmpty) ...[
            const SizedBox(height: 14),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Padding(
                  padding: EdgeInsets.only(top: 2),
                  child: Icon(
                    Icons.lightbulb_outline_rounded,
                    color: AppColors.mint,
                    size: 18,
                  ),
                ),
                const SizedBox(width: 9),
                Expanded(
                  child: Text(
                    tip,
                    style: TextStyle(
                      color: AppColors.navy.withValues(alpha: 0.75),
                      fontSize: 13,
                      height: 1.5,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildEncouragement() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: _navyGradient(24, 0.14),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text('💚', style: TextStyle(fontSize: 25)),
              SizedBox(width: 10),
              Expanded(
                child: Text(
                  'One step is enough for now.',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 12),
          Text(
            'You do not have to solve everything at once. Focus on the small action you chose and take it one step at a time.',
            style: TextStyle(
              color: Colors.white70,
              fontSize: 13,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCompletionButtons() {
    return Column(
      children: [
        SizedBox(
          width: double.infinity,
          height: 56,
          child: MouseRegion(
            cursor: SystemMouseCursors.click,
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
              child: const Text(
                'Done',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        MouseRegion(
          cursor: SystemMouseCursors.click,
          child: TextButton.icon(
            onPressed: _startAgain,
            icon: const Icon(
              Icons.refresh_rounded,
              color: AppColors.navy,
              size: 18,
            ),
            label: const Text(
              'Start Again',
              style: TextStyle(
                color: AppColors.navy,
                fontSize: 14,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
