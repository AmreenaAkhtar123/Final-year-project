import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/constants/app_colors.dart';

// Same breakpoints as the home, check-in and other exercise screens.
const double _kTablet = 600;
const double _kDesktop = 900;

// How long the user holds the circle to release, in milliseconds.
const int _kReleaseMillis = 2200;

// ==========================================================
// DATA
// ==========================================================

class _AreaOption {
  final String title;
  final String emoji;

  const _AreaOption(this.title, this.emoji);
}

class _IconOption {
  final String title;
  final IconData icon;
  final String subtitle;

  const _IconOption(this.title, this.icon, [this.subtitle = '']);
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
    label: 'What is taking space',
    emoji: '💭',
    title: 'What’s taking up space right now?',
    subtitle:
    'You don’t have to explain everything. Just start with what feels closest.',
  ),
  _StepInfo(
    label: 'Stress dump',
    emoji: '✍️',
    title: 'Stress Dump',
    subtitle:
    'Write everything that’s bothering you. Don’t organize it. Don’t make it perfect.',
  ),
  _StepInfo(
    label: 'What you control',
    emoji: '🧭',
    title: 'What can you actually control?',
    subtitle:
    'You don’t have to solve everything. Just separate what needs your attention from what doesn’t.',
  ),
  _StepInfo(
    label: 'Next step',
    emoji: '🌱',
    title: 'Choose one thing.',
    subtitle: 'What is the smallest helpful thing you could do next?',
  ),
  _StepInfo(
    label: 'Release',
    emoji: '🎈',
    title: 'Release',
    subtitle:
    'You’ve put the stress into words. Now give yourself permission to put some of it down.',
  ),
];

const List<_AreaOption> _stressAreas = [
  _AreaOption('Exams', '📚'),
  _AreaOption('Work', '💼'),
  _AreaOption('Relationships', '💬'),
  _AreaOption('Money', '💰'),
  _AreaOption('Family', '🏠'),
  _AreaOption('Myself', '🧠'),
  _AreaOption('Something else', '✨'),
];

const List<_IconOption> _controlOptions = [
  _IconOption(
    'I can do something about it',
    Icons.touch_app_outlined,
    'There is something I can take action on.',
  ),
  _IconOption(
    'I can do something later',
    Icons.schedule_outlined,
    'It matters, but it does not need attention right now.',
  ),
  _IconOption(
    'I can’t control this',
    Icons.cloud_off_outlined,
    'I can choose how I respond to it.',
  ),
];

const List<_IconOption> _nextSteps = [
  _IconOption('Take a 5-minute break', Icons.coffee_outlined),
  _IconOption('Do one small task', Icons.task_alt_outlined),
  _IconOption('Ask someone for help', Icons.people_outline),
  _IconOption('Write it down for tomorrow', Icons.edit_note_outlined),
  _IconOption('Nothing right now — rest', Icons.self_improvement_outlined),
];

const List<String> _dumpStarters = [
  'I am worried about...',
  'I feel pressure to...',
  'I cannot stop thinking about...',
  'I wish I could...',
];

// ==========================================================
// SCREEN
// ==========================================================

class StressReleaseScreen extends StatefulWidget {
  const StressReleaseScreen({super.key});

  @override
  State<StressReleaseScreen> createState() => _StressReleaseScreenState();
}

class _StressReleaseScreenState extends State<StressReleaseScreen>
    with SingleTickerProviderStateMixin {
  static const int _maxDumpLength = 600;

  int _step = 0;
  bool _forward = true;
  bool _isCompleted = false;

  // Step 1
  String? _selectedStressArea;
  String? _stressAreaError;

  // Step 2
  final TextEditingController _stressDumpController = TextEditingController();
  String? _stressDumpError;

  // Step 3
  String? _selectedControl;
  String? _controlError;

  // Step 4
  String? _selectedNextStep;
  String? _nextStepError;

  // Step 5 — hold to release
  bool _isHolding = false;
  bool _releaseCompleted = false;

  final ScrollController _scrollController = ScrollController();

  late final AnimationController _release = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: _kReleaseMillis),
  );

  @override
  void initState() {
    super.initState();

    _release.addStatusListener((status) {
      if (status == AnimationStatus.completed && !_releaseCompleted) {
        HapticFeedback.mediumImpact();

        if (!mounted) return;

        setState(() {
          _isHolding = false;
          _releaseCompleted = true;
        });
      }
    });
  }

  @override
  void dispose() {
    _stressDumpController.dispose();
    _scrollController.dispose();
    _release.dispose();
    super.dispose();
  }

  // ==========================================================
  // NAVIGATION (same flow and validation as before)
  // ==========================================================

  String _valueOf(int index) {
    switch (index) {
      case 0:
        return _selectedStressArea ?? '';
      case 1:
        return _stressDumpController.text.trim();
      case 2:
        return _selectedControl ?? '';
      case 3:
        return _selectedNextStep ?? '';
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

  void _goBack() {
    FocusScope.of(context).unfocus();

    if (_step == 0) {
      Navigator.pop(context);
      return;
    }

    setState(() {
      _forward = false;
      _step--;
    });
    _scrollToTop();
  }

  void _goNext() {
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

  bool _validateCurrentStep() {
    switch (_step) {
      case 0:
        if (_selectedStressArea == null) {
          setState(() => _stressAreaError =
          'Please choose what is taking up space right now.');
          return false;
        }
        setState(() => _stressAreaError = null);
        return true;

      case 1:
        final text = _stressDumpController.text.trim();

        if (text.isEmpty) {
          setState(() => _stressDumpError =
          'Please write something that has been bothering you.');
          return false;
        }

        if (text.length < 5) {
          setState(() => _stressDumpError =
          'Please write a little more so you can get it out of your head.');
          return false;
        }

        setState(() => _stressDumpError = null);
        return true;

      case 2:
        if (_selectedControl == null) {
          setState(() => _controlError =
          'Please choose the option that feels closest to you.');
          return false;
        }
        setState(() => _controlError = null);
        return true;

      case 3:
        if (_selectedNextStep == null) {
          setState(
                  () => _nextStepError = 'Please choose one small next step.');
          return false;
        }
        setState(() => _nextStepError = null);
        return true;

      default:
        return true;
    }
  }

  // ==========================================================
  // RELEASE INTERACTION
  // ==========================================================

  void _startRelease() {
    if (_releaseCompleted) return;

    setState(() => _isHolding = true);
    _release.forward(from: 0);
  }

  void _stopRelease() {
    if (_releaseCompleted) return;

    setState(() => _isHolding = false);
    _release.animateBack(
      0,
      duration: const Duration(milliseconds: 280),
      curve: Curves.easeOut,
    );
  }

  /// Alternative to press-and-hold (easier on keyboards and for accessibility).
  void _tapToRelease() {
    if (_releaseCompleted) return;

    setState(() => _isHolding = true);
    _release.animateTo(
      1,
      duration: const Duration(milliseconds: 1400),
      curve: Curves.easeInOut,
    );
  }

  void _finishExercise() {
    if (!_releaseCompleted) return;

    FocusScope.of(context).unfocus();
    setState(() => _isCompleted = true);
  }

  void _startAgain() {
    _release.stop();
    _release.value = 0;

    setState(() {
      _step = 0;
      _forward = true;
      _isCompleted = false;

      _selectedStressArea = null;
      _stressAreaError = null;

      _stressDumpController.clear();
      _stressDumpError = null;

      _selectedControl = null;
      _controlError = null;

      _selectedNextStep = null;
      _nextStepError = null;

      _isHolding = false;
      _releaseCompleted = false;
    });
  }

  void _addStarter(String starter) {
    final current = _stressDumpController.text.trimRight();
    final next = current.isEmpty ? starter : '$current\n$starter';

    if (next.length > _maxDumpLength) return;

    setState(() {
      _stressDumpController.text = next;
      _stressDumpController.selection =
          TextSelection.collapsed(offset: next.length);
      _stressDumpError = null;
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
        _backButton(onBack ?? _goBack),
        const SizedBox(width: 14),
        const Expanded(
          child: Text(
            'Stress Release',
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
                  Icons.spa_outlined,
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

  Widget _iconBox(IconData icon, {double size = 42, bool white = false}) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: white ? Colors.white : AppColors.lightMint,
        borderRadius: BorderRadius.circular(13),
      ),
      child: Icon(icon, color: AppColors.mint, size: size * 0.5),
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

  Widget _checkCircle(bool selected) {
    return AnimatedContainer(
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
          ? const Icon(Icons.check_rounded, color: Colors.white, size: 14)
          : null,
    );
  }

  BoxDecoration _choiceDecoration(bool selected) {
    return BoxDecoration(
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
    );
  }

  Widget _areaCard({
    required _AreaOption option,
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
          decoration: _choiceDecoration(selected),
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
                      option.emoji,
                      style: const TextStyle(fontSize: 22),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  option.title,
                  style: TextStyle(
                    color: selected
                        ? AppColors.navy
                        : AppColors.navy.withValues(alpha: 0.78),
                    fontSize: 14,
                    height: 1.3,
                    fontWeight: selected ? FontWeight.w800 : FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(width: 6),
              _checkCircle(selected),
            ],
          ),
        ),
      ),
    );
  }

  Widget _largeCard({
    required _IconOption option,
    required bool selected,
    required VoidCallback onTap,
  }) {
    final hasSubtitle = option.subtitle.isNotEmpty;

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          width: double.infinity,
          padding: const EdgeInsets.all(15),
          decoration: _choiceDecoration(selected),
          child: Row(
            crossAxisAlignment: hasSubtitle
                ? CrossAxisAlignment.start
                : CrossAxisAlignment.center,
            children: [
              _iconBox(option.icon, size: 46, white: selected),
              const SizedBox(width: 14),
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
                    if (hasSubtitle) ...[
                      const SizedBox(height: 4),
                      Text(
                        option.subtitle,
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
              _checkCircle(selected),
            ],
          ),
        ),
      ),
    );
  }

  Widget _grid({
    required int columns,
    required List<Widget> children,
  }) {
    return LayoutBuilder(
      builder: (context, constraints) {
        const gap = 12.0;
        final itemWidth =
            (constraints.maxWidth - gap * (columns - 1)) / columns;

        return Wrap(
          spacing: gap,
          runSpacing: gap,
          children: children
              .map((child) => SizedBox(width: itemWidth, child: child))
              .toList(),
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


  Widget _buildStressAreaStep(bool twoCol) {
    return _card(
      error: _stressAreaError,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _cardHeader(_stepInfos[0]),
          const SizedBox(height: 20),
          LayoutBuilder(
            builder: (context, constraints) {
              final columns = constraints.maxWidth >= 700
                  ? 3
                  : constraints.maxWidth >= 460
                  ? 2
                  : 1;

              return _grid(
                columns: columns,
                children: _stressAreas.map((area) {
                  return _areaCard(
                    option: area,
                    selected: _selectedStressArea == area.title,
                    onTap: () {
                      setState(() {
                        _selectedStressArea = area.title;
                        _stressAreaError = null;
                      });
                    },
                  );
                }).toList(),
              );
            },
          ),
        ],
      ),
    );
  }


  Widget _buildStressDumpStep() {
    final hasError = _stressDumpError != null;

    return _card(
      error: _stressDumpError,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _cardHeader(_stepInfos[1]),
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
              controller: _stressDumpController,
              minLines: 8,
              maxLines: 12,
              maxLength: _maxDumpLength,
              textCapitalization: TextCapitalization.sentences,
              textInputAction: TextInputAction.newline,
              onChanged: (_) {
                if (_stressDumpError != null) {
                  setState(() => _stressDumpError = null);
                }
              },
              style: const TextStyle(
                color: AppColors.navy,
                fontSize: 14,
                height: 1.5,
              ),
              decoration: InputDecoration(
                hintText:
                'Put it all here...\n\nYou can write about your thoughts, worries, pressure, frustration, or anything else on your mind.',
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
          ),
          const SizedBox(height: 16),
          Text(
            'Not sure where to start? Tap one:',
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
            children: _dumpStarters.map((starter) {
              return MouseRegion(
                cursor: SystemMouseCursors.click,
                child: GestureDetector(
                  onTap: () => _addStarter(starter),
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
                          starter,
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
            'This exercise is for reflection. Your entry is not sent anywhere in this version.',
          ),
        ],
      ),
    );
  }

  Widget _buildControlStep() {
    return _card(
      error: _controlError,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _cardHeader(_stepInfos[2]),
          const SizedBox(height: 20),
          _grid(
            columns: 1,
            children: _controlOptions.map((option) {
              return _largeCard(
                option: option,
                selected: _selectedControl == option.title,
                onTap: () {
                  setState(() {
                    _selectedControl = option.title;
                    _controlError = null;
                  });
                },
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildNextStepSelection(bool twoCol) {
    return _card(
      error: _nextStepError,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _cardHeader(_stepInfos[3]),
          const SizedBox(height: 20),
          _grid(
            columns: twoCol ? 2 : 1,
            children: _nextSteps.map((option) {
              return _largeCard(
                option: option,
                selected: _selectedNextStep == option.title,
                onTap: () {
                  setState(() {
                    _selectedNextStep = option.title;
                    _nextStepError = null;
                  });
                },
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  // ==========================================================
  // RELEASE STEP
  // ==========================================================

  Widget _buildReleaseStep() {
    final text = _stressDumpController.text.trim();
    final snippet = text.length > 140 ? '${text.substring(0, 140)}…' : text;

    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _cardHeader(_stepInfos[4]),
          const SizedBox(height: 22),
          Center(
            child: Column(
              children: [
                // What you wrote gently fades away as you hold.
                AnimatedSize(
                  duration: const Duration(milliseconds: 350),
                  curve: Curves.easeOut,
                  alignment: Alignment.topCenter,
                  child: _releaseCompleted || snippet.isEmpty
                      ? const SizedBox(width: double.infinity)
                      : Padding(
                    padding: const EdgeInsets.only(bottom: 24),
                    child: AnimatedBuilder(
                      animation: _release,
                      builder: (context, child) {
                        final p = _release.value;

                        return Opacity(
                          opacity: (1 - p).clamp(0.0, 1.0),
                          child: Transform.translate(
                            offset: Offset(0, -22 * p),
                            child: Transform.scale(
                              scale: 1 - 0.08 * p,
                              child: child,
                            ),
                          ),
                        );
                      },
                      child: Container(
                        width: double.infinity,
                        constraints:
                        const BoxConstraints(maxWidth: 460),
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: AppColors.background,
                          borderRadius: BorderRadius.circular(18),
                          border:
                          Border.all(color: AppColors.borderMint),
                        ),
                        child: Column(
                          crossAxisAlignment:
                          CrossAxisAlignment.start,
                          children: [
                            Text(
                              'WHAT YOU WROTE',
                              style: TextStyle(
                                color: AppColors.navy
                                    .withValues(alpha: 0.45),
                                fontSize: 9.5,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 0.8,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              snippet,
                              style: TextStyle(
                                color: AppColors.navy
                                    .withValues(alpha: 0.75),
                                fontSize: 13,
                                height: 1.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                _buildReleaseCircle(),
                const SizedBox(height: 20),
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 200),
                  child: Text(
                    _releaseCompleted
                        ? 'You can let the rest wait.'
                        : _isHolding
                        ? 'Keep holding...'
                        : 'Press and hold the circle',
                    key: ValueKey('${_releaseCompleted}_$_isHolding'),
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: AppColors.navy.withValues(alpha: 0.65),
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                if (!_releaseCompleted && !_isHolding)
                  MouseRegion(
                    cursor: SystemMouseCursors.click,
                    child: TextButton(
                      onPressed: _tapToRelease,
                      child: Text(
                        'Prefer not to hold? Tap to release',
                        style: TextStyle(
                          color: AppColors.navy.withValues(alpha: 0.55),
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          AnimatedSize(
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeOut,
            alignment: Alignment.topCenter,
            child: _releaseCompleted
                ? Padding(
              padding: const EdgeInsets.only(top: 22),
              child: _infoNote(
                icon: Icons.favorite_outline_rounded,
                text:
                'You don’t have to carry everything at once. One small step is enough for now.',
              ),
            )
                : const SizedBox(width: double.infinity),
          ),
        ],
      ),
    );
  }

  Widget _buildReleaseCircle() {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTapDown: (_) => _startRelease(),
        onTapUp: (_) => _stopRelease(),
        onTapCancel: _stopRelease,
        child: AnimatedBuilder(
          animation: _release,
          builder: (context, _) {
            final p = _release.value;
            final done = _releaseCompleted;

            return Transform.scale(
              scale: done ? 1.0 : 1 + 0.06 * p,
              child: Container(
                width: 200,
                height: 200,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: done
                        ? const [AppColors.mint, Color(0xFF4D9D7A)]
                        : const [AppColors.lightMint, Colors.white],
                  ),
                  border: Border.all(
                    color: done ? AppColors.mint : AppColors.borderMint,
                    width: 2,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.mint
                          .withValues(alpha: done ? 0.3 : 0.10 + 0.22 * p),
                      blurRadius: 18 + 20 * p,
                      spreadRadius: 1 + 5 * p,
                    ),
                  ],
                ),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    SizedBox(
                      width: 184,
                      height: 184,
                      child: CircularProgressIndicator(
                        value: done ? 1 : p,
                        strokeWidth: 6,
                        strokeCap: StrokeCap.round,
                        backgroundColor:
                        AppColors.borderMint.withValues(alpha: 0.55),
                        valueColor: AlwaysStoppedAnimation<Color>(
                          done ? Colors.white : AppColors.mint,
                        ),
                      ),
                    ),
                    Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          done
                              ? Icons.check_rounded
                              : Icons.air_rounded,
                          size: 38,
                          color: done ? Colors.white : AppColors.navy,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          done ? 'Released' : 'Hold to Release',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: done ? Colors.white : AppColors.navy,
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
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

  Widget _buildCurrentStep(bool twoCol) {
    switch (_step) {
      case 0:
        return _buildStressAreaStep(twoCol);
      case 1:
        return _buildStressDumpStep();
      case 2:
        return _buildControlStep();
      case 3:
        return _buildNextStepSelection(twoCol);
      case 4:
        return _buildReleaseStep();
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
          wide ? 'Let it out.\nLet it go.' : 'Let it out. Let it go.',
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
          'Five short steps to move stress out of your head and decide what deserves your attention.',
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
                  'Your release',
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
    final isFirst = _step == 0;
    final isLast = _step == _stepInfos.length - 1;
    final enabled = !isLast || _releaseCompleted;

    return Row(
      children: [
        if (!isFirst) ...[
          SizedBox(
            height: 56,
            child: MouseRegion(
              cursor: SystemMouseCursors.click,
              child: OutlinedButton(
                onPressed: _goBack,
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
              cursor: enabled
                  ? SystemMouseCursors.click
                  : SystemMouseCursors.basic,
              child: ElevatedButton(
                onPressed: enabled ? _goNext : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.mint,
                  disabledBackgroundColor:
                  AppColors.mint.withValues(alpha: 0.45),
                  foregroundColor: Colors.white,
                  disabledForegroundColor: Colors.white.withValues(alpha: 0.9),
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(17),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      isLast ? 'Complete Exercise' : 'Continue',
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
          'Your release is private and personal.',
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

  IconData get _nextStepIcon {
    for (final option in _nextSteps) {
      if (option.title == _selectedNextStep) return option.icon;
    }
    return Icons.directions_outlined;
  }

  Widget _buildSummaryItem({
    required IconData icon,
    required String title,
    required String value,
    bool highlighted = false,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: highlighted ? AppColors.lightMint : Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: highlighted ? AppColors.mint : AppColors.borderMint,
          width: highlighted ? 1.4 : 1,
        ),
        boxShadow: highlighted
            ? null
            : [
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
          _iconBox(icon, white: highlighted),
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
                    height: 1.45,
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

            final written = _stressDumpController.text.trim();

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
                                    'Your Release Summary',
                                    style: TextStyle(
                                      color: AppColors.navy,
                                      fontSize: 19,
                                      fontWeight: FontWeight.w800,
                                      letterSpacing: -0.2,
                                    ),
                                  ),
                                  const SizedBox(height: 14),
                                  _grid(
                                    columns: twoCol ? 2 : 1,
                                    children: [
                                      _buildSummaryItem(
                                        icon: Icons.psychology_outlined,
                                        title: 'What was taking up space',
                                        value: _selectedStressArea ??
                                            'Not selected',
                                      ),
                                      _buildSummaryItem(
                                        icon: Icons.filter_alt_outlined,
                                        title: 'What you can control',
                                        value: _selectedControl ??
                                            'Not selected',
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 12),
                                  _buildSummaryItem(
                                    icon: Icons.edit_note_outlined,
                                    title: 'What you wrote',
                                    value: written.isEmpty
                                        ? 'Nothing written'
                                        : written,
                                  ),
                                  const SizedBox(height: 12),
                                  _buildSummaryItem(
                                    icon: _nextStepIcon,
                                    title: 'Your next step',
                                    value: _selectedNextStep ??
                                        'Not selected',
                                    highlighted: true,
                                  ),
                                  const SizedBox(height: 24),
                                  _buildClosingCard(),
                                  const SizedBox(height: 28),
                                  _buildCompletionButtons(),
                                  const SizedBox(height: 20),
                                  Center(
                                    child: Text(
                                      'MindMate exercises are for reflection and general wellbeing, not diagnosis or treatment.',
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        color: AppColors.navy
                                            .withValues(alpha: 0.4),
                                        fontSize: 11.5,
                                        height: 1.45,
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
            child: const Icon(
              Icons.check_rounded,
              color: AppColors.mint,
              size: 54,
            ),
          ),
        ),
        const SizedBox(height: 22),
        const Text(
          'Stress Release Complete',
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
          'You took a moment to slow down, put your stress into words, and choose what deserves your attention.',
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
          Text('💚', style: TextStyle(fontSize: 28)),
          SizedBox(height: 12),
          Text(
            'You don’t have to solve everything right now.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.white,
              fontSize: 18,
              height: 1.35,
              fontWeight: FontWeight.w800,
            ),
          ),
          SizedBox(height: 8),
          Text(
            'You identified one thing you can focus on. That is enough for this moment.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.white70,
              fontSize: 13.5,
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
