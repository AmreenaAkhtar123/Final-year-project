import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';

// Same breakpoints as the home, check-in and focus screens.
const double _kTablet = 600;
const double _kDesktop = 900;

class MoodLiftScreen extends StatefulWidget {
  const MoodLiftScreen({super.key});

  @override
  State<MoodLiftScreen> createState() => _MoodLiftScreenState();
}

class _MoodLiftScreenState extends State<MoodLiftScreen> {
  final ScrollController _scrollController = ScrollController();

  int _currentStep = 0;

  int _moodLevel = 3;
  int _energyLevel = 3;

  String? _selectedMood;
  String? _selectedLift;
  String? _selectedMemory;

  bool _completed = false;

  String? _moodError;
  String? _liftError;
  String? _memoryError;

  static const int _stepCount = 5;

  final List<String> _stepTitles = const [
    'Name the weather',
    'Check your energy',
    'Pick your lift',
    'Add a small spark',
    'Build your plan',
  ];

  final List<IconData> _stepIcons = const [
    Icons.cloud_outlined,
    Icons.bolt_rounded,
    Icons.self_improvement_rounded,
    Icons.auto_awesome_rounded,
    Icons.flag_rounded,
  ];

  final List<String> _moodOptions = const [
    'Low',
    'Drained',
    'Restless',
    'Heavy',
    'Flat',
    'Okay',
  ];

  final List<String> _liftOptions = const [
    'Move my body',
    'Change my surroundings',
    'Connect with someone',
    'Do something creative',
    'Give myself a quiet moment',
    'Finish one tiny task',
  ];

  final List<IconData> _liftIcons = const [
    Icons.directions_walk_rounded,
    Icons.change_circle_outlined,
    Icons.people_alt_outlined,
    Icons.brush_outlined,
    Icons.self_improvement_rounded,
    Icons.task_alt_rounded,
  ];

  final List<String> _liftDescriptions = const [
    'Stretch, walk, dance, or move for a few minutes.',
    'Open a window, change rooms, or step somewhere different.',
    'Send a message, make a call, or sit with someone.',
    'Draw, write, make something, or play with an idea.',
    'Take a quiet pause without demanding productivity.',
    'Complete one tiny task that has been sitting in your mind.',
  ];

  final List<String> _memoryOptions = const [
    'A place where I felt peaceful',
    'Something that made me laugh',
    'A person who makes me feel safe',
    'A small moment I am grateful for',
    'Something I was proud of',
  ];

  final List<String> _energyLabels = const [
    'Almost none',
    'A little',
    'Some energy',
    'Quite a bit',
    'Ready to move',
  ];

  final List<IconData> _energyIcons = const [
    Icons.battery_0_bar_rounded,
    Icons.battery_2_bar_rounded,
    Icons.battery_4_bar_rounded,
    Icons.battery_5_bar_rounded,
    Icons.battery_full_rounded,
  ];

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  // ==========================================================
  // LOGIC
  // ==========================================================

  void _scrollToTop() {
    if (_scrollController.hasClients) {
      _scrollController.animateTo(
        0,
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
      );
    }
  }

  void _handleNext() {
    bool valid = true;

    setState(() {
      if (_currentStep == 0) {
        if (_selectedMood == null) {
          _moodError =
          'Please choose the mood description that feels closest to you.';
          valid = false;
        } else {
          _moodError = null;
        }
      }

      if (_currentStep == 2) {
        if (_selectedLift == null) {
          _liftError = 'Please choose one mood-lifting activity to continue.';
          valid = false;
        } else {
          _liftError = null;
        }
      }

      if (_currentStep == 3) {
        if (_selectedMemory == null) {
          _memoryError = 'Please choose one memory spark before continuing.';
          valid = false;
        } else {
          _memoryError = null;
        }
      }
    });

    if (!valid) return;

    if (_currentStep == _stepCount - 1) {
      setState(() => _completed = true);
      _scrollToTop();
      return;
    }

    setState(() => _currentStep++);
    _scrollToTop();
  }

  void _handleBackStep() {
    setState(() => _currentStep--);
    _scrollToTop();
  }

  void _resetAll() {
    setState(() {
      _currentStep = 0;
      _moodLevel = 3;
      _energyLevel = 3;
      _selectedMood = null;
      _selectedLift = null;
      _selectedMemory = null;
      _completed = false;
      _moodError = null;
      _liftError = null;
      _memoryError = null;
    });
    _scrollToTop();
  }

  String _buildMissionText() {
    switch (_selectedLift) {
      case 'Move my body':
        return 'Move for 3–5 minutes. Stretch your shoulders, '
            'walk around, or put on one song and move with it.';
      case 'Change my surroundings':
        return 'Change one thing around you: open a window, '
            'step outside, move to another room, or tidy one '
            'small surface.';
      case 'Connect with someone':
        return 'Reach out to one person with a simple message '
            'such as “Hey, just checking in.” No long conversation '
            'required.';
      case 'Do something creative':
        return 'Spend 5 minutes making something with no pressure '
            'for it to be good — sketch, write, doodle, or create.';
      case 'Give myself a quiet moment':
        return 'Put your phone aside for a few minutes, get '
            'comfortable, and allow yourself to simply pause.';
      case 'Finish one tiny task':
        return 'Choose one task that takes less than 5 minutes '
            'and finish only that. Let “done” be enough for now.';
      default:
        return 'Choose one gentle action that could make the next '
            'few minutes feel slightly easier.';
    }
  }

  // ==========================================================
  // SHARED BUILDING BLOCKS
  // ==========================================================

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

  Widget _questionLabel(String text) {
    return Text(
      text,
      style: const TextStyle(
        color: AppColors.navy,
        fontSize: 14,
        fontWeight: FontWeight.w800,
      ),
    );
  }

  /// 1-5 selector whose buttons stretch to the available width.
  Widget _levelSelector({
    required int value,
    required ValueChanged<int> onChanged,
    required String leftLabel,
    required String rightLabel,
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
                  cursor: SystemMouseCursors.click,
                  child: GestureDetector(
                    onTap: () => onChanged(level),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 180),
                      height: 52,
                      decoration: BoxDecoration(
                        color: selected
                            ? AppColors.lightMint
                            : AppColors.background,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color:
                          selected ? AppColors.mint : AppColors.borderMint,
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
                leftLabel,
                style: TextStyle(
                  color: AppColors.navy.withValues(alpha: 0.4),
                  fontSize: 11,
                ),
              ),
              Text(
                rightLabel,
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

  /// Selectable row used for energy, lift and memory options.
  Widget _optionTile({
    required String title,
    String? description,
    IconData? icon,
    required bool selected,
    required VoidCallback onTap,
    bool radio = false,
  }) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          width: double.infinity,
          padding: const EdgeInsets.all(15),
          decoration: BoxDecoration(
            color: selected ? AppColors.lightMint : Colors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: selected ? AppColors.mint : AppColors.borderMint,
              width: selected ? 1.5 : 1,
            ),
            boxShadow: selected
                ? [
              BoxShadow(
                color: AppColors.mint.withValues(alpha: 0.14),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ]
                : null,
          ),
          child: Row(
            crossAxisAlignment: description == null
                ? CrossAxisAlignment.center
                : CrossAxisAlignment.start,
            children: [
              if (icon != null) ...[
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: selected ? AppColors.mint : AppColors.lightMint,
                    borderRadius: BorderRadius.circular(13),
                  ),
                  child: Icon(
                    icon,
                    color: selected ? Colors.white : AppColors.mint,
                    size: 21,
                  ),
                ),
                const SizedBox(width: 13),
              ],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: EdgeInsets.only(
                        top: description == null && icon == null ? 2 : 0,
                        bottom: description == null && icon == null ? 2 : 0,
                      ),
                      child: Text(
                        title,
                        style: TextStyle(
                          color: AppColors.navy,
                          fontSize: 14,
                          fontWeight:
                          selected ? FontWeight.w800 : FontWeight.w700,
                        ),
                      ),
                    ),
                    if (description != null) ...[
                      const SizedBox(height: 4),
                      Text(
                        description,
                        style: TextStyle(
                          color: AppColors.navy.withValues(alpha: 0.5),
                          fontSize: 12,
                          height: 1.4,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Icon(
                radio
                    ? (selected
                    ? Icons.radio_button_checked_rounded
                    : Icons.radio_button_off_rounded)
                    : (selected
                    ? Icons.check_circle_rounded
                    : Icons.circle_outlined),
                color: selected
                    ? AppColors.mint
                    : AppColors.navy.withValues(alpha: 0.2),
                size: 21,
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Lays tiles out in two columns when there is room.
  Widget _tileGrid(List<Widget> tiles, bool twoCol) {
    if (!twoCol) {
      return Column(
        children: [
          for (int i = 0; i < tiles.length; i++) ...[
            tiles[i],
            if (i != tiles.length - 1) const SizedBox(height: 11),
          ],
        ],
      );
    }

    final rows = <Widget>[];
    for (int i = 0; i < tiles.length; i += 2) {
      final hasSecond = i + 1 < tiles.length;
      rows.add(
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(child: tiles[i]),
              const SizedBox(width: 12),
              Expanded(child: hasSecond ? tiles[i + 1] : const SizedBox()),
            ],
          ),
        ),
      );
      if (i + 2 < tiles.length) rows.add(const SizedBox(height: 11));
    }
    return Column(children: rows);
  }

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
  // TOP BAR / INTRO / PROGRESS
  // ==========================================================

  Widget _buildTopBar({
    required String title,
    required String subtitle,
    String? badge,
  }) {
    return Row(
      children: [
        MouseRegion(
          cursor: SystemMouseCursors.click,
          child: Material(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            child: InkWell(
              onTap: () => Navigator.pop(context),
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
                style: TextStyle(
                  color: AppColors.navy.withValues(alpha: 0.5),
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),
        if (badge != null)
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
                  Icons.check_circle_outline_rounded,
                  color: AppColors.mint,
                  size: 15,
                ),
                const SizedBox(width: 7),
                Text(
                  badge,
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
              ? 'You do not need to\nfeel amazing.'
              : 'You do not need to feel amazing.',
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
          'Sometimes a mood lift is simply moving from “really hard” to '
              '“a little easier.” Let’s find a small shift that matches what '
              'you need today.',
          style: TextStyle(
            color: AppColors.navy.withValues(alpha: 0.6),
            fontSize: 14,
            height: 1.5,
          ),
        ),
      ],
    );
  }

  /// Compact segmented progress for mobile / tablet.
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  _stepTitles[_currentStep],
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              Text(
                'Step ${_currentStep + 1} of $_stepCount',
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.68),
                  fontSize: 12,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: List.generate(_stepCount, (index) {
              final active = index <= _currentStep;

              return Expanded(
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  height: 6,
                  margin: EdgeInsets.only(right: index == _stepCount - 1 ? 0 : 6),
                  decoration: BoxDecoration(
                    color: active
                        ? AppColors.mint
                        : Colors.white.withValues(alpha: 0.15),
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

  /// Progress ring + clickable step list for the desktop side panel.
  Widget _buildProgressPanel() {
    final progress = _currentStep / _stepCount;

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
                  'Your lift plan',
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
          const SizedBox(height: 10),
          for (int i = 0; i < _stepCount; i++)
            MouseRegion(
              cursor: i < _currentStep
                  ? SystemMouseCursors.click
                  : SystemMouseCursors.basic,
              child: GestureDetector(
                onTap: i < _currentStep
                    ? () {
                  setState(() => _currentStep = i);
                  _scrollToTop();
                }
                    : null,
                behavior: HitTestBehavior.opaque,
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 7),
                  child: Row(
                    children: [
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 180),
                        width: 24,
                        height: 24,
                        decoration: BoxDecoration(
                          color: i < _currentStep
                              ? AppColors.mint
                              : Colors.white.withValues(
                              alpha: i == _currentStep ? 0.18 : 0.08),
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: i <= _currentStep
                                ? AppColors.mint
                                : Colors.white.withValues(alpha: 0.2),
                          ),
                        ),
                        child: i < _currentStep
                            ? const Icon(Icons.check_rounded,
                            color: Colors.white, size: 15)
                            : Center(
                          child: Text(
                            '${i + 1}',
                            style: TextStyle(
                              color: Colors.white.withValues(
                                  alpha: i == _currentStep ? 1 : 0.6),
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          _stepTitles[i],
                          style: TextStyle(
                            color: Colors.white.withValues(
                                alpha: i <= _currentStep ? 1 : 0.6),
                            fontSize: 13.5,
                            fontWeight: i == _currentStep
                                ? FontWeight.w800
                                : FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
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

  Widget _buildStepContent(bool roomy) {
    switch (_currentStep) {
      case 0:
        return _buildMoodStep();
      case 1:
        return _buildEnergyStep(roomy);
      case 2:
        return _buildLiftStep(roomy);
      case 3:
        return _buildMemoryStep();
      default:
        return _buildPlanStep(roomy);
    }
  }

  Widget _buildMoodStep() {
    return _card(
      hasError: _moodError != null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _cardHeader(
            _stepIcons[0],
            '1. ${_stepTitles[0]}',
            'You do not have to explain your mood. Just choose the closest '
                'description.',
            trailing: _valueChip('$_moodLevel / 5', active: true),
          ),
          const SizedBox(height: 22),
          _questionLabel('How does your mood feel right now?'),
          const SizedBox(height: 14),
          _levelSelector(
            value: _moodLevel,
            leftLabel: 'Very low',
            rightLabel: 'Feeling good',
            onChanged: (level) => setState(() => _moodLevel = level),
          ),
          const SizedBox(height: 26),
          _questionLabel('What does your mood feel like?'),
          const SizedBox(height: 14),
          Wrap(
            spacing: 9,
            runSpacing: 10,
            children: _moodOptions.map((mood) {
              final selected = _selectedMood == mood;

              return MouseRegion(
                cursor: SystemMouseCursors.click,
                child: GestureDetector(
                  onTap: () {
                    setState(() {
                      _selectedMood = mood;
                      _moodError = null;
                    });
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 160),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 11,
                    ),
                    decoration: BoxDecoration(
                      color: selected ? AppColors.lightMint : Colors.white,
                      borderRadius: BorderRadius.circular(22),
                      border: Border.all(
                        color: selected ? AppColors.mint : AppColors.borderMint,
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
                          mood,
                          style: TextStyle(
                            color: selected
                                ? AppColors.navy
                                : AppColors.navy.withValues(alpha: 0.65),
                            fontSize: 13,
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
          _inlineError(_moodError),
        ],
      ),
    );
  }

  Widget _buildEnergyStep(bool roomy) {
    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _cardHeader(
            _stepIcons[1],
            '2. ${_stepTitles[1]}',
            'The best mood-lifting action depends on the energy you actually '
                'have — not the energy you wish you had.',
            trailing: _valueChip('$_energyLevel / 5', active: true),
          ),
          const SizedBox(height: 22),
          _questionLabel('How much energy do you have available?'),
          const SizedBox(height: 14),
          _tileGrid(
            List.generate(5, (index) {
              final level = index + 1;
              return _optionTile(
                title: _energyLabels[index],
                icon: _energyIcons[index],
                selected: _energyLevel == level,
                onTap: () => setState(() => _energyLevel = level),
              );
            }),
            roomy,
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.background,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.borderMint),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(
                  Icons.tips_and_updates_outlined,
                  color: AppColors.mint,
                  size: 20,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Low energy is still valid information. Your plan should '
                        'meet you where you are.',
                    style: TextStyle(
                      color: AppColors.navy.withValues(alpha: 0.6),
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

  Widget _buildLiftStep(bool roomy) {
    return _card(
      hasError: _liftError != null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _cardHeader(
            _stepIcons[2],
            '3. ${_stepTitles[2]}',
            'Choose one option. There is no need to do everything.',
          ),
          const SizedBox(height: 20),
          _tileGrid(
            List.generate(_liftOptions.length, (index) {
              final option = _liftOptions[index];
              return _optionTile(
                title: option,
                description: _liftDescriptions[index],
                icon: _liftIcons[index],
                selected: _selectedLift == option,
                onTap: () {
                  setState(() {
                    _selectedLift = option;
                    _liftError = null;
                  });
                },
              );
            }),
            roomy,
          ),
          _inlineError(_liftError),
        ],
      ),
    );
  }

  Widget _buildMemoryStep() {
    return _card(
      hasError: _memoryError != null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _cardHeader(
            _stepIcons[3],
            '4. ${_stepTitles[3]}',
            'Bring one gentle memory into the present. You are not trying to '
                'recreate it — just notice it.',
          ),
          const SizedBox(height: 20),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(17),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [AppColors.navy, Color(0xFF29495A)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(19),
            ),
            child: const Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.auto_awesome_rounded,
                    color: AppColors.mint, size: 23),
                SizedBox(width: 11),
                Expanded(
                  child: Text(
                    'A tiny positive memory can act like an emotional '
                        'bookmark.',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 13.5,
                      fontWeight: FontWeight.w600,
                      height: 1.45,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),
          _questionLabel('Which memory would you like to bring to mind?'),
          const SizedBox(height: 14),
          _tileGrid(
            _memoryOptions.map((memory) {
              return _optionTile(
                title: memory,
                radio: true,
                selected: _selectedMemory == memory,
                onTap: () {
                  setState(() {
                    _selectedMemory = memory;
                    _memoryError = null;
                  });
                },
              );
            }).toList(),
            false,
          ),
          _inlineError(_memoryError),
        ],
      ),
    );
  }

  Widget _buildPlanRow({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.borderMint),
      ),
      child: Row(
        children: [
          Icon(icon, color: AppColors.mint, size: 21),
          const SizedBox(width: 11),
          Text(
            label,
            style: TextStyle(
              color: AppColors.navy.withValues(alpha: 0.5),
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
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

  Widget _buildPlanStep(bool roomy) {
    final rows = [
      _buildPlanRow(
        icon: Icons.mood_rounded,
        label: 'Current mood',
        value: '$_moodLevel / 5',
      ),
      _buildPlanRow(
        icon: Icons.battery_charging_full_rounded,
        label: 'Available energy',
        value: '$_energyLevel / 5',
      ),
      _buildPlanRow(
        icon: Icons.rocket_launch_rounded,
        label: 'Your chosen lift',
        value: _selectedLift ?? 'Not selected',
      ),
      _buildPlanRow(
        icon: Icons.auto_awesome_rounded,
        label: 'Memory spark',
        value: _selectedMemory ?? 'Not selected',
      ),
    ];

    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _cardHeader(
            _stepIcons[4],
            '5. ${_stepTitles[4]}',
            'Here is your small experiment for the next few minutes.',
          ),
          const SizedBox(height: 20),
          _tileGrid(rows, roomy),
          const SizedBox(height: 18),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: AppColors.lightMint,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppColors.borderMint),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    Icon(Icons.flag_rounded, color: AppColors.mint, size: 21),
                    SizedBox(width: 9),
                    Text(
                      'Your tiny mission',
                      style: TextStyle(
                        color: AppColors.navy,
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  _buildMissionText(),
                  style: TextStyle(
                    color: AppColors.navy.withValues(alpha: 0.7),
                    fontSize: 13.5,
                    height: 1.55,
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




  Widget _buildNavigationButtons() {
    final isFirstStep = _currentStep == 0;
    final isLastStep = _currentStep == _stepCount - 1;

    return Row(
      children: [
        if (!isFirstStep) ...[
          MouseRegion(
            cursor: SystemMouseCursors.click,
            child: Tooltip(
              message: 'Previous step',
              child: Material(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                child: InkWell(
                  onTap: _handleBackStep,
                  borderRadius: BorderRadius.circular(16),
                  child: Container(
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: AppColors.borderMint,
                      ),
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
              onPressed: _handleNext,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.mint,
                foregroundColor: Colors.white,
                elevation: 3,
                shadowColor: AppColors.navy.withValues(alpha: 0.18),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(17),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    isLastStep ? 'Complete Mood Lift' : 'Continue',
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Icon(
                    isLastStep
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



  // ==========================================================
  // RESULT SCREEN PIECES
  // ==========================================================

  Widget _buildResultHero({required bool wide}) {
    return Column(
      crossAxisAlignment:
      wide ? CrossAxisAlignment.start : CrossAxisAlignment.center,
      children: [
        Container(
          width: 84,
          height: 84,
          decoration: BoxDecoration(
            color: AppColors.lightMint,
            shape: BoxShape.circle,
            border: Border.all(color: AppColors.borderMint),
          ),
          child: const Icon(
            Icons.wb_sunny_rounded,
            color: AppColors.mint,
            size: 44,
          ),
        ),
        const SizedBox(height: 20),
        Text(
          wide ? 'You found one\nsmall shift.' : 'You found one small shift.',
          textAlign: wide ? TextAlign.left : TextAlign.center,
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
          'You checked in with yourself, noticed what you needed, and '
              'created a manageable next step.',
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

  Widget _buildResultMetric({
    required IconData icon,
    required String title,
    required String value,
  }) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: AppColors.lightMint,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.borderMint),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: AppColors.mint, size: 22),
          const SizedBox(height: 10),
          Text(
            title.toUpperCase(),
            style: TextStyle(
              color: AppColors.navy.withValues(alpha: 0.5),
              fontSize: 9.5,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.8,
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

  Widget _buildResultDetail({
    required IconData icon,
    required String title,
    required String value,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.borderMint),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: AppColors.mint, size: 20),
          const SizedBox(width: 11),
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
                const SizedBox(height: 3),
                Text(
                  value,
                  style: const TextStyle(
                    color: AppColors.navy,
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildResultSummary() {
    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _cardHeader(
            Icons.fact_check_outlined,
            'Your check-in',
            'A snapshot of how you felt just now.',
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              Expanded(
                child: _buildResultMetric(
                  icon: Icons.mood_rounded,
                  title: 'Mood',
                  value: '$_moodLevel / 5',
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildResultMetric(
                  icon: Icons.battery_charging_full_rounded,
                  title: 'Energy',
                  value: '$_energyLevel / 5',
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _buildResultDetail(
            icon: Icons.psychology_alt_rounded,
            title: 'Mood state',
            value: _selectedMood ?? '',
          ),
          const SizedBox(height: 12),
          _buildResultDetail(
            icon: Icons.auto_awesome_rounded,
            title: 'Memory spark',
            value: _selectedMemory ?? '',
          ),
        ],
      ),
    );
  }

  Widget _buildFinalMissionCard() {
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
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.flag_rounded,
                    color: AppColors.mint, size: 20),
              ),
              const SizedBox(width: 12),
              const Text(
                'Your tiny mission',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            _buildMissionText(),
            style: const TextStyle(
              color: Colors.white,
              fontSize: 14.5,
              height: 1.6,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 18),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.lightbulb_outline_rounded,
                    color: AppColors.mint, size: 19),
                SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'The goal is not to force a happy mood. The goal is to '
                        'create one small positive shift.',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 12,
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

  Widget _buildResultReminder() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.lightMint,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.borderMint),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.favorite_border_rounded,
            color: AppColors.mint,
            size: 22,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              'Whatever your mood is today, you do not have to fix everything '
                  'at once. One manageable step is enough for this moment.',
              style: TextStyle(
                color: AppColors.navy.withValues(alpha: 0.7),
                fontSize: 13,
                height: 1.5,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildResultActions() {
    return Column(
      children: [
        SizedBox(
          width: double.infinity,
          height: 56,
          child: ElevatedButton.icon(
            onPressed: _resetAll,
            icon: const Icon(Icons.refresh_rounded, size: 20),
            label: const Text('Try Again'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.mint,
              foregroundColor: Colors.white,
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
        ),
        const SizedBox(height: 12),
        SizedBox(
          width: double.infinity,
          height: 52,
          child: OutlinedButton(
            onPressed: () => Navigator.pop(context),
            style: OutlinedButton.styleFrom(
              backgroundColor: Colors.white,
              side: const BorderSide(color: AppColors.borderMint),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(17),
              ),
            ),
            child: const Text(
              'Back to Home',
              style: TextStyle(
                color: AppColors.navy,
                fontWeight: FontWeight.w800,
              ),
            ),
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
                      child: _completed
                          ? _buildTopBar(
                        title: 'Mood Lift Complete',
                        subtitle: 'One small shift, done.',
                      )
                          : _buildTopBar(
                        title: 'Mood Lift',
                        subtitle:
                        'Find one small shift that feels possible.',
                        badge: '${_currentStep + 1}/$_stepCount',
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
                    const SizedBox(height: 8),
                    Expanded(
                      child: _completed
                          ? (wide
                          ? _buildResultWide(hPad)
                          : _buildResultNarrow(hPad, medium))
                          : (wide
                          ? _buildWideBody(hPad)
                          : _buildNarrowBody(hPad, medium)),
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

  ScrollConfiguration _scrollWrap(Widget child) {
    return ScrollConfiguration(
      behavior: ScrollConfiguration.of(context).copyWith(scrollbars: false),
      child: child,
    );
  }

  /// Desktop: fixed left panel + scrolling step content.
  Widget _buildWideBody(double hPad) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 380 + hPad,
          child: _scrollWrap(
            SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(hPad, 6, 22, 32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildIntro(wide: true),
                  const SizedBox(height: 26),
                  _buildProgressPanel(),
                ],
              ),
            ),
          ),
        ),
        Expanded(
          child: _scrollWrap(
            SingleChildScrollView(
              controller: _scrollController,
              physics: const BouncingScrollPhysics(),
              padding: EdgeInsets.fromLTRB(6, 6, hPad, 40),
              child: Column(
                children: [
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 220),
                    child: KeyedSubtree(
                      key: ValueKey(_currentStep),
                      child: _buildStepContent(true),
                    ),
                  ),
                  const SizedBox(height: 22),
                  _buildNavigationButtons(),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  /// Mobile / tablet: single scrolling column.
  Widget _buildNarrowBody(double hPad, bool medium) {
    return _scrollWrap(
      SingleChildScrollView(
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
                if (_currentStep == 0) ...[
                  _buildIntro(wide: false),
                  const SizedBox(height: 20),
                ],
                _buildProgressCompact(),
                const SizedBox(height: 22),
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 220),
                  child: KeyedSubtree(
                    key: ValueKey(_currentStep),
                    child: _buildStepContent(medium),
                  ),
                ),
                const SizedBox(height: 24),
                _buildNavigationButtons(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildResultWide(double hPad) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 400 + hPad,
          child: _scrollWrap(
            SingleChildScrollView(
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
        ),
        Expanded(
          child: _scrollWrap(
            SingleChildScrollView(
              controller: _scrollController,
              physics: const BouncingScrollPhysics(),
              padding: EdgeInsets.fromLTRB(6, 6, hPad, 40),
              child: Column(
                children: [
                  _buildFinalMissionCard(),
                  const SizedBox(height: 18),
                  _buildResultSummary(),
                  const SizedBox(height: 18),
                  _buildResultReminder(),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildResultNarrow(double hPad, bool medium) {
    return _scrollWrap(
      SingleChildScrollView(
        controller: _scrollController,
        physics: const BouncingScrollPhysics(),
        padding: EdgeInsets.fromLTRB(hPad, 20, hPad, 36),
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 820),
            child: Column(
              children: [
                _buildResultHero(wide: false),
                const SizedBox(height: 26),
                _buildFinalMissionCard(),
                const SizedBox(height: 18),
                _buildResultSummary(),
                const SizedBox(height: 18),
                _buildResultReminder(),
                const SizedBox(height: 24),
                _buildResultActions(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
