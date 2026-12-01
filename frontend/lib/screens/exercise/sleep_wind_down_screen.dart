import 'dart:async';

import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';

// Same breakpoints as the home, check-in and exam pressure screens.
const double _kTablet = 600;
const double _kDesktop = 900;

// Length of the calm visualization, in seconds.
const int _kVisualizationSeconds = 60;

// ==========================================================
// DATA
// ==========================================================

class _Option {
  final String title;
  final String emoji;
  final String description;
  final Color tint;

  const _Option(
      this.title,
      this.emoji, [
        this.description = '',
        this.tint = Colors.white,
      ]);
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

// 0 = Welcome, 1 = Feeling, 2 = Visualization, 3 = Release, 4 = Intention
const List<_StepInfo> _stepInfos = [
  _StepInfo(
    label: 'Welcome',
    emoji: '🌙',
    title: 'Ready to slow down?',
    subtitle: 'A gentle space to clear your mind and prepare for rest.',
  ),
  _StepInfo(
    label: 'How you feel',
    emoji: '😌',
    title: 'How are you feeling?',
    subtitle:
    'There is no right answer. Just choose what feels closest right now.',
  ),
  _StepInfo(
    label: 'Calm visualization',
    emoji: '🌌',
    title: 'Calm Visualization',
    subtitle:
    'Choose a peaceful place and spend a quiet minute imagining yourself there.',
  ),
  _StepInfo(
    label: 'Release the day',
    emoji: '📝',
    title: 'Release the Day',
    subtitle: 'You do not need to carry everything from today into tomorrow.',
  ),
  _StepInfo(
    label: 'Bedtime intention',
    emoji: '🌙',
    title: 'Bedtime Intention',
    subtitle: 'Choose one gentle thought you would like to take into the night.',
  ),
];

const List<_Option> _feelings = [
  _Option('Calm', '😌'),
  _Option('Tired', '😴'),
  _Option('Restless', '😵‍💫'),
  _Option('Stressed', '😣'),
  _Option('Overthinking', '🧠'),
  _Option('Not sure', '🤷'),
];

const List<_Option> _scenes = [
  _Option(
    'Quiet Beach',
    '🌊',
    'Imagine gentle waves moving slowly along the shore.',
    Color(0xFFE8F4F6),
  ),
  _Option(
    'Peaceful Forest',
    '🌲',
    'Imagine yourself surrounded by quiet trees and fresh air.',
    Color(0xFFEAF5EE),
  ),
  _Option(
    'Gentle Rain',
    '🌧️',
    'Imagine listening to soft rain from somewhere warm and comfortable.',
    Color(0xFFEAF0F7),
  ),
  _Option(
    'Night Sky',
    '🌌',
    'Imagine looking up at a quiet sky filled with stars.',
    Color(0xFFEDEAF6),
  ),
];

const List<_Option> _intentions = [
  _Option(
    'Let go of today',
    '🌙',
    'I can leave today behind and rest now.',
  ),
  _Option(
    'Be gentle with myself',
    '💚',
    'I do not need to be perfect tonight.',
  ),
  _Option(
    'Tomorrow can wait',
    '🌌',
    'I can give myself permission to pause.',
  ),
  _Option(
    'Focus on rest',
    '😴',
    'My only job right now is to recharge.',
  ),
];

const List<String> _releaseHints = [
  'Worrying about tomorrow',
  'Something I could not finish',
  'A mistake I keep replaying',
  'Something someone said',
  'Pressure to be perfect',
];

// ==========================================================
// SCREEN
// ==========================================================

class SleepWindDownScreen extends StatefulWidget {
  const SleepWindDownScreen({super.key});

  @override
  State<SleepWindDownScreen> createState() => _SleepWindDownScreenState();
}

class _SleepWindDownScreenState extends State<SleepWindDownScreen>
    with SingleTickerProviderStateMixin {
  static const int _maxReleaseLength = 300;

  int _step = 0;
  bool _forward = true;
  bool _isCompleted = false;

  // Feeling
  String? _selectedFeeling;
  String? _feelingError;

  // Visualization
  String? _selectedScene;
  bool _visualizationRunning = false;
  bool _visualizationPaused = false;
  int _visualizationRemainingSeconds = _kVisualizationSeconds;
  Timer? _visualizationTimer;
  String? _visualizationError;

  // Release
  final TextEditingController _releaseController = TextEditingController();
  String? _releaseError;

  // Intention
  String? _selectedIntention;
  String? _intentionError;

  final ScrollController _scrollController = ScrollController();

  // Gentle breathing animation used during the visualization.
  late final AnimationController _breathController = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 4),
  );

  @override
  void dispose() {
    _visualizationTimer?.cancel();
    _breathController.dispose();
    _releaseController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  // ==========================================================
  // NAVIGATION (same flow and validation as before)
  // ==========================================================

  String _valueOf(int index) {
    switch (index) {
      case 1:
        return _selectedFeeling ?? '';
      case 2:
        return _selectedScene ?? '';
      case 3:
        return _releaseController.text.trim();
      case 4:
        return _selectedIntention ?? '';
      default:
        return '';
    }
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

    // Bedtime Intention is the final interactive step.
    if (_step == 4) {
      _finishExercise();
      return;
    }

    setState(() {
      _forward = true;
      _step++;
    });
    _scrollToTop();
  }

  void _previousStep() {
    FocusScope.of(context).unfocus();

    if (_step <= 0) {
      Navigator.pop(context);
      return;
    }

    if (_step == 2) {
      _stopVisualization();
    }

    setState(() {
      _forward = false;
      _step--;
    });
    _scrollToTop();
  }

  bool _validateCurrentStep() {
    switch (_step) {
      case 1:
        if (_selectedFeeling == null) {
          setState(() => _feelingError = 'Please choose how you are feeling.');
          return false;
        }
        setState(() => _feelingError = null);
        break;

      case 2:
        if (_selectedScene == null) {
          setState(
                  () => _visualizationError = 'Choose a calming place to begin.');
          return false;
        }
        if (_visualizationRemainingSeconds > 0) {
          setState(() => _visualizationError =
          'Spend a little time in the visualization before continuing.');
          return false;
        }
        setState(() => _visualizationError = null);
        break;

      case 3:
        if (_releaseController.text.trim().isEmpty) {
          setState(() => _releaseError =
          'Write something you would like to leave behind tonight.');
          return false;
        }
        setState(() => _releaseError = null);
        break;

      case 4:
        if (_selectedIntention == null) {
          setState(() => _intentionError = 'Choose an intention for tonight.');
          return false;
        }
        setState(() => _intentionError = null);
        break;
    }

    return true;
  }

  void _finishExercise() {
    _stopVisualization();
    FocusScope.of(context).unfocus();
    setState(() => _isCompleted = true);
  }

  // ==========================================================
  // VISUALIZATION
  // ==========================================================

  void _syncBreathing() {
    final shouldBreathe = _visualizationRunning && !_visualizationPaused;

    if (shouldBreathe) {
      if (!_breathController.isAnimating) {
        _breathController.repeat(reverse: true);
      }
    } else {
      _breathController.stop();
    }
  }

  void _startVisualization() {
    if (_selectedScene == null) {
      setState(() => _visualizationError = 'Choose a calming place first.');
      return;
    }

    _visualizationTimer?.cancel();

    setState(() {
      _visualizationRunning = true;
      _visualizationPaused = false;
      _visualizationError = null;
    });
    _syncBreathing();

    _visualizationTimer = Timer.periodic(
      const Duration(seconds: 1),
          (timer) {
        if (!mounted) {
          timer.cancel();
          return;
        }

        if (_visualizationPaused) return;

        if (_visualizationRemainingSeconds > 0) {
          setState(() => _visualizationRemainingSeconds--);
        }

        if (_visualizationRemainingSeconds <= 0) {
          timer.cancel();

          setState(() {
            _visualizationRunning = false;
            _visualizationPaused = false;
          });
          _syncBreathing();
        }
      },
    );
  }

  void _pauseVisualization() {
    setState(() => _visualizationPaused = true);
    _syncBreathing();
  }

  void _resumeVisualization() {
    setState(() => _visualizationPaused = false);
    _syncBreathing();
  }

  void _stopVisualization() {
    _visualizationTimer?.cancel();
    _visualizationTimer = null;
    _breathController.stop();

    if (mounted) {
      setState(() {
        _visualizationRunning = false;
        _visualizationPaused = false;
      });
    }
  }

  void _chooseScene(String scene) {
    _visualizationTimer?.cancel();
    _breathController.stop();

    setState(() {
      _selectedScene = scene;
      _visualizationRunning = false;
      _visualizationPaused = false;
      _visualizationRemainingSeconds = _kVisualizationSeconds;
      _visualizationError = null;
    });
  }

  String _formatTime(int seconds) {
    final minutes = seconds ~/ 60;
    final remaining = seconds % 60;

    return '$minutes:${remaining.toString().padLeft(2, '0')}';
  }

  String _getVisualizationPrompt() {
    if (!_visualizationRunning &&
        _visualizationRemainingSeconds == _kVisualizationSeconds) {
      return 'When you are ready, press begin and settle into the scene.';
    }

    if (_visualizationRemainingSeconds > 45) {
      return 'Take a slow moment and settle into the scene.';
    }

    if (_visualizationRemainingSeconds > 30) {
      return 'Notice the details around you. There is nowhere else you need to be.';
    }

    if (_visualizationRemainingSeconds > 15) {
      return 'Let your thoughts pass without needing to solve them.';
    }

    if (_visualizationRemainingSeconds > 0) {
      return 'Stay here for a few more moments and allow yourself to rest.';
    }

    return 'Beautiful. Take this calm feeling with you.';
  }

  _Option? get _currentScene {
    for (final scene in _scenes) {
      if (scene.title == _selectedScene) return scene;
    }
    return null;
  }

  // ==========================================================
  // START AGAIN
  // ==========================================================

  void _startAgain() {
    _visualizationTimer?.cancel();
    _breathController.stop();
    _releaseController.clear();

    setState(() {
      _step = 0;
      _forward = true;
      _isCompleted = false;

      _selectedFeeling = null;
      _feelingError = null;

      _selectedScene = null;
      _visualizationRunning = false;
      _visualizationPaused = false;
      _visualizationRemainingSeconds = _kVisualizationSeconds;
      _visualizationError = null;

      _releaseError = null;

      _selectedIntention = null;
      _intentionError = null;
    });
  }

  void _addReleaseHint(String hint) {
    final current = _releaseController.text.trim();
    final next = current.isEmpty ? hint : '$current. $hint';

    if (next.length > _maxReleaseLength) return;

    setState(() {
      _releaseController.text = next;
      _releaseController.selection =
          TextSelection.collapsed(offset: next.length);
      _releaseError = null;
    });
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
            'Sleep Wind-Down',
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
                  Icons.nightlight_round,
                  color: AppColors.mint,
                  size: 15,
                ),
                const SizedBox(width: 7),
                Text(
                  '${_step + 1}/${_stepInfos.length}',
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

  Widget _card({required Widget child, String? error}) {
    final hasError = error != null;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      width: double.infinity,
      padding: const EdgeInsets.all(22),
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

  /// Selectable option. Compact (emoji + title) or with a description.
  Widget _optionCard({
    required _Option option,
    required bool selected,
    required VoidCallback onTap,
    bool useTint = false,
  }) {
    final hasDescription = option.description.isNotEmpty;
    final selectedColor = useTint ? option.tint : AppColors.lightMint;

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          width: double.infinity,
          padding: EdgeInsets.symmetric(
            horizontal: 14,
            vertical: hasDescription ? 15 : 13,
          ),
          decoration: BoxDecoration(
            color: selected ? selectedColor : AppColors.background,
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
            crossAxisAlignment: hasDescription
                ? CrossAxisAlignment.start
                : CrossAxisAlignment.center,
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                width: hasDescription ? 50 : 44,
                height: hasDescription ? 50 : 44,
                decoration: BoxDecoration(
                  color: selected ? Colors.white : AppColors.lightMint,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Center(
                  child: AnimatedScale(
                    scale: selected ? 1.15 : 1,
                    duration: const Duration(milliseconds: 180),
                    child: Text(
                      option.emoji,
                      style: TextStyle(fontSize: hasDescription ? 25 : 22),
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
                      option.title,
                      style: TextStyle(
                        color: selected
                            ? AppColors.navy
                            : AppColors.navy.withValues(alpha: 0.78),
                        fontSize: 14.5,
                        height: 1.3,
                        fontWeight:
                        selected ? FontWeight.w800 : FontWeight.w700,
                      ),
                    ),
                    if (hasDescription) ...[
                      const SizedBox(height: 4),
                      Text(
                        option.description,
                        style: TextStyle(
                          color: AppColors.navy.withValues(alpha: 0.6),
                          fontSize: 12.5,
                          height: 1.45,
                        ),
                      ),
                    ],
                  ],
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

  Widget _optionGrid({
    required List<_Option> options,
    required String? selected,
    required ValueChanged<String> onSelect,
    required int columns,
    bool useTint = false,
  }) {
    return LayoutBuilder(
      builder: (context, constraints) {
        const gap = 12.0;
        final itemWidth =
            (constraints.maxWidth - gap * (columns - 1)) / columns;

        return Wrap(
          spacing: gap,
          runSpacing: gap,
          children: options.map((option) {
            return SizedBox(
              width: itemWidth,
              child: _optionCard(
                option: option,
                selected: selected == option.title,
                useTint: useTint,
                onTap: () => onSelect(option.title),
              ),
            );
          }).toList(),
        );
      },
    );
  }

  Widget _infoNote({required IconData icon, required String text}) {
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

  Widget _buildWelcomeStep() {
    const items = [
      ('😌', 'Check in with how you feel'),
      ('🌌', 'A one-minute calm visualization'),
      ('📝', 'Release one thing from today'),
      ('🌙', 'Set a gentle bedtime intention'),
    ];

    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _cardHeader(_stepInfos[0]),
          const SizedBox(height: 20),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: AppColors.lightMint,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppColors.borderMint),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.schedule_rounded,
                      color: AppColors.mint,
                      size: 18,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'About 3 minutes',
                      style: TextStyle(
                        color: AppColors.navy.withValues(alpha: 0.7),
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                for (final item in items)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Row(
                      children: [
                        Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(11),
                          ),
                          child: Center(
                            child: Text(
                              item.$1,
                              style: const TextStyle(fontSize: 18),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            item.$2,
                            style: const TextStyle(
                              color: AppColors.navy,
                              fontSize: 13.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          _infoNote(
            icon: Icons.self_improvement_rounded,
            text:
            'There is nothing you need to achieve here. Go at your own pace and let the day gradually come to an end.',
          ),
        ],
      ),
    );
  }

  Widget _buildFeelingStep(bool twoCol) {
    return _card(
      error: _feelingError,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _cardHeader(_stepInfos[1]),
          const SizedBox(height: 20),
          _optionGrid(
            options: _feelings,
            selected: _selectedFeeling,
            columns: twoCol ? 3 : 2,
            onSelect: (value) {
              setState(() {
                _selectedFeeling = value;
                _feelingError = null;
              });
            },
          ),
        ],
      ),
    );
  }

  Widget _buildVisualizationStep(bool twoCol) {
    final scene = _currentScene;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _card(
          error: scene == null ? _visualizationError : null,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _cardHeader(_stepInfos[2]),
              const SizedBox(height: 20),
              _optionGrid(
                options: _scenes,
                selected: _selectedScene,
                columns: twoCol ? 2 : 1,
                useTint: true,
                onSelect: _chooseScene,
              ),
            ],
          ),
        ),
        AnimatedSize(
          duration: const Duration(milliseconds: 260),
          curve: Curves.easeOut,
          alignment: Alignment.topCenter,
          child: scene == null
              ? const SizedBox(width: double.infinity)
              : Padding(
            padding: const EdgeInsets.only(top: 16),
            child: _buildSessionCard(scene),
          ),
        ),
      ],
    );
  }

  Widget _buildSessionCard(_Option scene) {
    final progress = (_kVisualizationSeconds - _visualizationRemainingSeconds) /
        _kVisualizationSeconds;
    final finished = !_visualizationRunning &&
        _visualizationRemainingSeconds == 0;
    final canBegin = !_visualizationRunning && !finished;
    final started = _visualizationRemainingSeconds < _kVisualizationSeconds;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [scene.tint, AppColors.lightMint],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: _visualizationError != null
              ? Colors.red.withValues(alpha: 0.55)
              : AppColors.borderMint,
          width: _visualizationError != null ? 1.4 : 1,
        ),
      ),
      child: Column(
        children: [
          Text(
            scene.title,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppColors.navy,
              fontSize: 18,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.2,
            ),
          ),
          const SizedBox(height: 8),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 300),
            child: Text(
              _getVisualizationPrompt(),
              key: ValueKey(_getVisualizationPrompt()),
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppColors.navy.withValues(alpha: 0.7),
                fontSize: 13.5,
                height: 1.5,
              ),
            ),
          ),
          const SizedBox(height: 22),
          SizedBox(
            width: 200,
            height: 200,
            child: Stack(
              alignment: Alignment.center,
              children: [
                SizedBox(
                  width: 200,
                  height: 200,
                  child: TweenAnimationBuilder<double>(
                    tween: Tween<double>(begin: 0, end: progress),
                    duration: const Duration(milliseconds: 900),
                    curve: Curves.linear,
                    builder: (context, value, _) {
                      return CircularProgressIndicator(
                        value: value,
                        strokeWidth: 6,
                        strokeCap: StrokeCap.round,
                        backgroundColor: Colors.white.withValues(alpha: 0.7),
                        valueColor: const AlwaysStoppedAnimation<Color>(
                          AppColors.mint,
                        ),
                      );
                    },
                  ),
                ),
                AnimatedBuilder(
                  animation: _breathController,
                  builder: (context, _) {
                    final t = Curves.easeInOut.transform(
                      _breathController.value,
                    );
                    final size = 128 + 36 * t;

                    return Container(
                      width: size,
                      height: size,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                        border: Border.all(color: AppColors.borderMint),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.mint
                                .withValues(alpha: 0.10 + 0.14 * t),
                            blurRadius: 18 + 20 * t,
                            spreadRadius: 2 + 6 * t,
                          ),
                        ],
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            scene.emoji,
                            style: const TextStyle(fontSize: 26),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            _formatTime(_visualizationRemainingSeconds),
                            style: const TextStyle(
                              color: AppColors.navy,
                              fontSize: 22,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 20,
            child: AnimatedBuilder(
              animation: _breathController,
              builder: (context, _) {
                final active =
                    _visualizationRunning && !_visualizationPaused;
                final text = !active
                    ? (_visualizationPaused ? 'Paused' : '')
                    : (_breathController.status == AnimationStatus.reverse
                    ? 'Breathe out…'
                    : 'Breathe in…');

                return Text(
                  text,
                  style: TextStyle(
                    color: AppColors.navy.withValues(alpha: 0.55),
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.3,
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 14),
          if (canBegin)
            _wideButton(
              text: started ? 'Resume Visualization' : 'Begin Visualization',
              icon: Icons.play_arrow_rounded,
              onPressed: _startVisualization,
            ),
          if (_visualizationRunning)
            SizedBox(
              width: double.infinity,
              height: 52,
              child: MouseRegion(
                cursor: SystemMouseCursors.click,
                child: OutlinedButton.icon(
                  onPressed: _visualizationPaused
                      ? _resumeVisualization
                      : _pauseVisualization,
                  icon: Icon(
                    _visualizationPaused
                        ? Icons.play_arrow_rounded
                        : Icons.pause_rounded,
                  ),
                  label: Text(
                    _visualizationPaused ? 'Resume' : 'Pause',
                    style: const TextStyle(fontWeight: FontWeight.w800),
                  ),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.navy,
                    backgroundColor: Colors.white,
                    side: const BorderSide(color: AppColors.borderMint),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                ),
              ),
            ),
          if (finished)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(15),
              ),
              child: const Row(
                children: [
                  Icon(
                    Icons.check_circle_rounded,
                    color: AppColors.mint,
                    size: 21,
                  ),
                  SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Visualization complete. Take this calm feeling with you.',
                      style: TextStyle(
                        color: AppColors.navy,
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          if (_visualizationError != null) _buildInlineError(_visualizationError),
        ],
      ),
    );
  }

  Widget _wideButton({
    required String text,
    required IconData icon,
    required VoidCallback onPressed,
  }) {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        child: ElevatedButton.icon(
          onPressed: onPressed,
          icon: Icon(icon, size: 22),
          label: Text(
            text,
            style: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w800),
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
    );
  }

  Widget _buildReleaseStep() {
    final hasError = _releaseError != null;

    return _card(
      error: _releaseError,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _cardHeader(_stepInfos[3]),
          const SizedBox(height: 20),
          _infoNote(
            icon: Icons.lightbulb_outline_rounded,
            text:
            'Write down one thing you would like to leave behind for tonight.',
          ),
          const SizedBox(height: 16),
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
              controller: _releaseController,
              minLines: 5,
              maxLines: 7,
              maxLength: _maxReleaseLength,
              textInputAction: TextInputAction.newline,
              onChanged: (_) {
                if (_releaseError != null) {
                  setState(() => _releaseError = null);
                }
              },
              style: const TextStyle(
                color: AppColors.navy,
                fontSize: 14,
                height: 1.5,
              ),
              decoration: InputDecoration(
                hintText:
                'For example: I am letting go of worrying about tomorrow...',
                hintStyle: TextStyle(
                  color: AppColors.navy.withValues(alpha: 0.35),
                  fontSize: 13.5,
                  height: 1.45,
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
            children: _releaseHints.map((hint) {
              return MouseRegion(
                cursor: SystemMouseCursors.click,
                child: GestureDetector(
                  onTap: () => _addReleaseHint(hint),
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
            'What you write here is only used for this exercise and stays private.',
          ),
        ],
      ),
    );
  }

  Widget _buildIntentionStep(bool twoCol) {
    return _card(
      error: _intentionError,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _cardHeader(_stepInfos[4]),
          const SizedBox(height: 20),
          Text(
            'TONIGHT, I WANT TO...',
            style: TextStyle(
              color: AppColors.navy.withValues(alpha: 0.5),
              fontSize: 10,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.8,
            ),
          ),
          const SizedBox(height: 12),
          _optionGrid(
            options: _intentions,
            selected: _selectedIntention,
            columns: twoCol ? 2 : 1,
            onSelect: (value) {
              setState(() {
                _selectedIntention = value;
                _intentionError = null;
              });
            },
          ),
        ],
      ),
    );
  }

  Widget _buildCurrentStep(bool twoCol) {
    switch (_step) {
      case 0:
        return _buildWelcomeStep();
      case 1:
        return _buildFeelingStep(twoCol);
      case 2:
        return _buildVisualizationStep(twoCol);
      case 3:
        return _buildReleaseStep();
      case 4:
        return _buildIntentionStep(twoCol);
      default:
        return _buildWelcomeStep();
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
          wide ? 'Slow down.\nRest easy.' : 'Slow down. Rest easy.',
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
          'A few quiet minutes to let go of the day and get ready for sleep.',
          style: TextStyle(
            color: AppColors.navy.withValues(alpha: 0.6),
            fontSize: 14,
            height: 1.5,
          ),
        ),
      ],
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
              const Text('🌙', style: TextStyle(fontSize: 26)),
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
                  'Your wind-down',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              const Text('🌙', style: TextStyle(fontSize: 26)),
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
    final isFirst = _step == 0;
    final isLast = _step == _stepInfos.length - 1;

    final label = isFirst
        ? 'Begin Wind-Down'
        : isLast
        ? 'Finish Wind-Down'
        : 'Continue';

    return Row(
      children: [
        if (!isFirst) ...[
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
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(17),
                  ),
                ),
                child: const Icon(Icons.arrow_back_rounded, size: 22),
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
                      label,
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
          'Your wind-down is private and personal.',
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

            final release = _releaseController.text.trim();

            final summary = [
              _buildSummaryItem(
                emoji: '😌',
                title: 'How you felt',
                value: _selectedFeeling ?? 'Not selected',
              ),
              _buildSummaryItem(
                emoji: '🌌',
                title: 'Calm visualization',
                value: _selectedScene ?? 'Not selected',
              ),
              _buildSummaryItem(
                emoji: '📝',
                title: 'Released for tonight',
                value: release.isEmpty ? 'Not written' : release,
              ),
              _buildSummaryItem(
                emoji: '🌙',
                title: 'Bedtime intention',
                value: _selectedIntention ?? 'Not selected',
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
                                    'Your Wind-Down Summary',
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
                                  const SizedBox(height: 22),
                                  _buildClosingCard(),
                                  const SizedBox(height: 28),
                                  _buildCompletionButtons(),
                                  const SizedBox(height: 20),
                                  Center(
                                    child: Text(
                                      'This exercise is for relaxation and reflection, not medical treatment.',
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        color: AppColors.navy
                                            .withValues(alpha: 0.4),
                                        fontSize: 11.5,
                                        height: 1.4,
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
            child: const Center(
              child: Text('🌙', style: TextStyle(fontSize: 46)),
            ),
          ),
        ),
        const SizedBox(height: 22),
        const Text(
          'Wind-Down Complete',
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
          'You have given yourself some quiet space to slow down and prepare for rest.',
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

  Widget _buildClosingCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: _navyGradient(24, 0.14),
      child: const Column(
        children: [
          Text('💤', style: TextStyle(fontSize: 30)),
          SizedBox(height: 12),
          Text(
            'You do not have to solve everything tonight.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.white,
              fontSize: 17,
              fontWeight: FontWeight.w800,
              height: 1.35,
            ),
          ),
          SizedBox(height: 8),
          Text(
            'Let today be enough. Tomorrow can wait.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.white70,
              fontSize: 14,
              height: 1.45,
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
