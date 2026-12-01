import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';

// Same breakpoints as the home, check-in and other exercise screens.
const double _kTablet = 600;
const double _kDesktop = 900;

// ==========================================================
// DATA
// ==========================================================

class _Option {
  final String title;
  final String emoji;
  final String subtitle;

  const _Option(this.title, this.emoji, [this.subtitle = '']);
}

class _StepInfo {
  final String tag;
  final String label;
  final String emoji;
  final String title;
  final String subtitle;

  const _StepInfo({
    required this.tag,
    required this.label,
    required this.emoji,
    required this.title,
    required this.subtitle,
  });
}

const List<_StepInfo> _stepInfos = [
  _StepInfo(
    tag: 'START HERE',
    label: 'The moment',
    emoji: '✨',
    title: 'What is worth noticing?',
    subtitle:
    'You do not need to reflect on your whole day. Just pick one moment that stands out.',
  ),
  _StepInfo(
    tag: 'NOTICE',
    label: 'The feeling',
    emoji: '🌊',
    title: 'What feeling is sitting underneath it?',
    subtitle:
    'There can be more than one feeling. Choose the one that feels closest right now.',
  ),
  _StepInfo(
    tag: 'CHECK IN',
    label: 'What you need',
    emoji: '🤝',
    title: 'What might you need right now?',
    subtitle:
    'Instead of trying to fix everything, pause and identify what would actually help.',
  ),
  _StepInfo(
    tag: 'EXPLORE',
    label: 'Your reflection',
    emoji: '✍️',
    title: 'What is this moment trying to tell you?',
    subtitle:
    'There is no perfect answer. Follow the first thought that feels meaningful.',
  ),
  _StepInfo(
    tag: 'LOOK AGAIN',
    label: 'Perspective',
    emoji: '🔭',
    title: 'Which perspective would help you most?',
    subtitle:
    'You are not changing what happened. You are simply choosing another way to look at it.',
  ),
  _StepInfo(
    tag: 'TAKEAWAY',
    label: 'Your takeaway',
    emoji: '🌱',
    title: 'What do you want to carry forward?',
    subtitle:
    'Finish with one small thought, intention, or reminder you can take into the rest of your day.',
  ),
];

const List<_Option> _moments = [
  _Option('A small win', '✨', 'Something went better than expected'),
  _Option('A difficult moment', '🌧️', 'Something that took more from you'),
  _Option('Something on my mind', '💭', 'A thought I keep coming back to'),
  _Option('Something I noticed', '👀', 'Something about myself or today'),
];

const List<_Option> _feelings = [
  _Option('Relieved', '😮‍💨'),
  _Option('Proud', '🌟'),
  _Option('Worried', '😟'),
  _Option('Frustrated', '😤'),
  _Option('Confused', '🤔'),
  _Option('Hopeful', '🌱'),
];

const List<_Option> _needs = [
  _Option('A break', '🌿', 'I need some space'),
  _Option('Clarity', '💡', 'I need to understand this'),
  _Option('Support', '🤝', 'I do not want to handle it alone'),
  _Option('A next step', '🪜', 'I need to know what to do next'),
  _Option('Nothing right now', '☁️', 'I just want to notice it'),
];

const List<_Option> _perspectives = [
  _Option(
    'What can I learn from this?',
    '🔎',
    'Look for something useful.',
  ),
  _Option(
    'What is actually in my control?',
    '🎯',
    'Separate action from uncertainty.',
  ),
  _Option(
    'What would I tell someone I care about?',
    '💚',
    'Step outside your own pressure.',
  ),
  _Option(
    'What matters most right now?',
    '🧭',
    'Bring attention back to what counts.',
  ),
];

const List<String> _reflectionStarters = [
  'I realise that...',
  'What stands out is...',
  'I think this matters because...',
];

const List<String> _takeawayStarters = [
  'One thing at a time.',
  'I can be kind to myself today.',
  'I handled more than I thought.',
  'It is okay to pause.',
];

// ==========================================================
// SCREEN
// ==========================================================

class QuickReflectionScreen extends StatefulWidget {
  const QuickReflectionScreen({super.key});

  @override
  State<QuickReflectionScreen> createState() => _QuickReflectionScreenState();
}

class _QuickReflectionScreenState extends State<QuickReflectionScreen> {
  static const int _maxTextLength = 500;
  static const int _lastStep = 5;

  int _step = 0;
  bool _forward = true;
  bool _isCompleted = false;

  String? _selectedMoment;
  String? _selectedFeeling;
  String? _selectedNeed;
  String? _selectedPerspective;

  final TextEditingController _reflectionController = TextEditingController();
  final TextEditingController _takeawayController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  String? _momentError;
  String? _feelingError;
  String? _needError;
  String? _reflectionError;
  String? _perspectiveError;
  String? _takeawayError;

  @override
  void dispose() {
    _reflectionController.dispose();
    _takeawayController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  // ==========================================================
  // LOGIC (same flow and validation as before)
  // ==========================================================

  String _valueOf(int index) {
    switch (index) {
      case 0:
        return _selectedMoment ?? '';
      case 1:
        return _selectedFeeling ?? '';
      case 2:
        return _selectedNeed ?? '';
      case 3:
        return _reflectionController.text.trim();
      case 4:
        return _selectedPerspective ?? '';
      case 5:
        return _takeawayController.text.trim();
      default:
        return '';
    }
  }

  bool _validateCurrentStep() {
    switch (_step) {
      case 0:
        if (_selectedMoment == null) {
          setState(() => _momentError = 'Choose one moment to explore.');
          return false;
        }
        setState(() => _momentError = null);
        return true;

      case 1:
        if (_selectedFeeling == null) {
          setState(
                  () => _feelingError = 'Choose the feeling that fits best.');
          return false;
        }
        setState(() => _feelingError = null);
        return true;

      case 2:
        if (_selectedNeed == null) {
          setState(() => _needError = 'Choose what would help you most.');
          return false;
        }
        setState(() => _needError = null);
        return true;

      case 3:
        final text = _reflectionController.text.trim();

        if (text.isEmpty) {
          setState(() =>
          _reflectionError = 'Add a short reflection before continuing.');
          return false;
        }

        if (text.length < 8) {
          setState(() => _reflectionError =
          'Try adding a little more detail to your reflection.');
          return false;
        }

        setState(() => _reflectionError = null);
        return true;

      case 4:
        if (_selectedPerspective == null) {
          setState(() => _perspectiveError =
          'Choose the perspective that feels useful.');
          return false;
        }
        setState(() => _perspectiveError = null);
        return true;

      case 5:
        final text = _takeawayController.text.trim();

        if (text.isEmpty) {
          setState(() =>
          _takeawayError = 'Write one thing you want to remember.');
          return false;
        }

        if (text.length < 8) {
          setState(() => _takeawayError =
          'Try turning your takeaway into one complete thought.');
          return false;
        }

        setState(() => _takeawayError = null);
        return true;

      default:
        return true;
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

    if (_step < _lastStep) {
      setState(() {
        _forward = true;
        _step++;
      });
      _scrollToTop();
    } else {
      _completeReflection();
    }
  }

  void _previousStep() {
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

  void _completeReflection() {
    FocusScope.of(context).unfocus();
    setState(() => _isCompleted = true);
  }

  void _restart() {
    setState(() {
      _step = 0;
      _forward = true;
      _isCompleted = false;

      _selectedMoment = null;
      _selectedFeeling = null;
      _selectedNeed = null;
      _selectedPerspective = null;

      _reflectionController.clear();
      _takeawayController.clear();

      _momentError = null;
      _feelingError = null;
      _needError = null;
      _reflectionError = null;
      _perspectiveError = null;
      _takeawayError = null;
    });
  }

  void _addStarter(TextEditingController controller, String starter,
      {required bool isReflection}) {
    final current = controller.text.trimRight();
    final next = current.isEmpty ? starter : '$current $starter';

    if (next.length > _maxTextLength) return;

    setState(() {
      controller.text = next;
      controller.selection = TextSelection.collapsed(offset: next.length);

      if (isReflection) {
        _reflectionError = null;
      } else {
        _takeawayError = null;
      }
    });
  }

  String _reflectionPrompt() {
    if (_selectedMoment == 'A small win') {
      return 'What did this moment show you about your effort, progress, or ability?';
    }

    if (_selectedMoment == 'A difficult moment') {
      return 'What do you think made this moment difficult for you?';
    }

    if (_selectedMoment == 'Something on my mind') {
      return 'Why do you think your mind keeps returning to this?';
    }

    return 'What did you notice about yourself that you might normally overlook?';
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
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Quick Reflection',
                style: TextStyle(
                  color: AppColors.navy,
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.2,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                'A few minutes for yourself',
                style: TextStyle(
                  color: AppColors.navy.withValues(alpha: 0.5),
                  fontSize: 11.5,
                ),
              ),
            ],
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
                  Icons.auto_awesome_rounded,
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
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
          decoration: BoxDecoration(
            color: AppColors.lightMint,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            info.tag,
            style: const TextStyle(
              color: AppColors.mint,
              fontSize: 10,
              fontWeight: FontWeight.w800,
              letterSpacing: 1,
            ),
          ),
        ),
        const SizedBox(height: 16),
        Row(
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

  /// Option with emoji, title and subtitle.
  Widget _optionCard({
    required _Option option,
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
          padding: const EdgeInsets.all(15),
          decoration: _choiceDecoration(selected),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                width: 50,
                height: 50,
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
                      style: const TextStyle(fontSize: 25),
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
                    if (option.subtitle.isNotEmpty) ...[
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
              Padding(
                padding: const EdgeInsets.only(top: 2),
                child: _checkCircle(selected),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Compact vertical card used for feelings.
  Widget _feelingCard({
    required _Option option,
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
          padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 10),
          decoration: _choiceDecoration(selected),
          child: Column(
            children: [
              AnimatedScale(
                scale: selected ? 1.18 : 1,
                duration: const Duration(milliseconds: 180),
                child: Text(
                  option.emoji,
                  style: const TextStyle(fontSize: 30),
                ),
              ),
              const SizedBox(height: 9),
              Text(
                option.title,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: selected
                      ? AppColors.navy
                      : AppColors.navy.withValues(alpha: 0.7),
                  fontSize: 13.5,
                  fontWeight: selected ? FontWeight.w800 : FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _grid({required int columns, required List<Widget> children}) {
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

  Widget _starterChips({
    required List<String> starters,
    required ValueChanged<String> onTap,
  }) {
    return Wrap(
      spacing: 9,
      runSpacing: 10,
      children: starters.map((starter) {
        return MouseRegion(
          cursor: SystemMouseCursors.click,
          child: GestureDetector(
            onTap: () => onTap(starter),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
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
    );
  }

  Widget _textArea({
    required TextEditingController controller,
    required String hint,
    required int minLines,
    required int maxLines,
    required bool hasError,
    required VoidCallback onChanged,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: hasError ? Colors.red : AppColors.borderMint,
          width: hasError ? 1.4 : 1,
        ),
      ),
      child: TextField(
        controller: controller,
        minLines: minLines,
        maxLines: maxLines,
        maxLength: _maxTextLength,
        textCapitalization: TextCapitalization.sentences,
        textInputAction: TextInputAction.newline,
        onChanged: (_) => onChanged(),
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
    );
  }

  // ==========================================================
  // STEP CONTENT
  // ==========================================================

  Widget _buildOptionStep({
    required int stepIndex,
    required List<_Option> options,
    required String? selected,
    required ValueChanged<String> onSelect,
    required String? error,
    required int columns,
  }) {
    return _card(
      error: error,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _cardHeader(_stepInfos[stepIndex]),
          const SizedBox(height: 20),
          _grid(
            columns: columns,
            children: options.map((option) {
              return _optionCard(
                option: option,
                selected: selected == option.title,
                onTap: () => onSelect(option.title),
              );
            }).toList(),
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
          _grid(
            columns: twoCol ? 3 : 2,
            children: _feelings.map((feeling) {
              return _feelingCard(
                option: feeling,
                selected: _selectedFeeling == feeling.title,
                onTap: () {
                  setState(() {
                    _selectedFeeling = feeling.title;
                    _feelingError = null;
                  });
                },
              );
            }).toList(),
          ),
          const SizedBox(height: 18),
          _infoNote(
            icon: Icons.info_outline_rounded,
            text:
            'Naming a feeling can make an unclear experience feel a little easier to understand.',
          ),
        ],
      ),
    );
  }

  Widget _buildReflectionStep() {
    return _card(
      error: _reflectionError,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _cardHeader(_stepInfos[3]),
          const SizedBox(height: 20),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(18),
            decoration: _navyGradient(20, 0.10),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('💭', style: TextStyle(fontSize: 26)),
                const SizedBox(width: 14),
                Expanded(
                  child: Text(
                    _reflectionPrompt(),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 14.5,
                      height: 1.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          _textArea(
            controller: _reflectionController,
            hint: 'What comes to mind?',
            minLines: 6,
            maxLines: 9,
            hasError: _reflectionError != null,
            onChanged: () {
              if (_reflectionError != null) {
                setState(() => _reflectionError = null);
              }
            },
          ),
          const SizedBox(height: 16),
          Text(
            'Need a way in? Tap one:',
            style: TextStyle(
              color: AppColors.navy.withValues(alpha: 0.55),
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 10),
          _starterChips(
            starters: _reflectionStarters,
            onTap: (starter) => _addStarter(
              _reflectionController,
              starter,
              isReflection: true,
            ),
          ),
          const SizedBox(height: 18),
          _infoNote(
            icon: Icons.lock_outline_rounded,
            text: 'Take your time. There is no right or wrong response.',
          ),
        ],
      ),
    );
  }

  Widget _buildTakeawayStep() {
    return _card(
      error: _takeawayError,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _cardHeader(_stepInfos[5]),
          const SizedBox(height: 20),
          _textArea(
            controller: _takeawayController,
            hint: 'For the rest of today, I want to remember...',
            minLines: 5,
            maxLines: 8,
            hasError: _takeawayError != null,
            onChanged: () {
              if (_takeawayError != null) {
                setState(() => _takeawayError = null);
              }
            },
          ),
          const SizedBox(height: 16),
          Text(
            'One useful thought is enough. Tap one to start:',
            style: TextStyle(
              color: AppColors.navy.withValues(alpha: 0.55),
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 10),
          _starterChips(
            starters: _takeawayStarters,
            onTap: (starter) => _addStarter(
              _takeawayController,
              starter,
              isReflection: false,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCurrentStep(bool twoCol) {
    switch (_step) {
      case 0:
        return _buildOptionStep(
          stepIndex: 0,
          options: _moments,
          selected: _selectedMoment,
          error: _momentError,
          columns: twoCol ? 2 : 1,
          onSelect: (value) {
            setState(() {
              _selectedMoment = value;
              _momentError = null;
            });
          },
        );
      case 1:
        return _buildFeelingStep(twoCol);
      case 2:
        return _buildOptionStep(
          stepIndex: 2,
          options: _needs,
          selected: _selectedNeed,
          error: _needError,
          columns: twoCol ? 2 : 1,
          onSelect: (value) {
            setState(() {
              _selectedNeed = value;
              _needError = null;
            });
          },
        );
      case 3:
        return _buildReflectionStep();
      case 4:
        return _buildOptionStep(
          stepIndex: 4,
          options: _perspectives,
          selected: _selectedPerspective,
          error: _perspectiveError,
          columns: twoCol ? 2 : 1,
          onSelect: (value) {
            setState(() {
              _selectedPerspective = value;
              _perspectiveError = null;
            });
          },
        );
      case 5:
        return _buildTakeawayStep();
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
          wide ? 'Pause.\nLook a little\ndeeper.' : 'Pause. Look a little deeper.',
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
          'Six short steps to notice one moment, understand what it means, and carry something useful forward.',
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
                    right: index == _stepInfos.length - 1 ? 0 : 5,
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
                  'Your reflection',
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
    final isLast = _step == _lastStep;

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
                      isLast ? 'Finish Reflection' : 'Continue',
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
          'Your reflection is private and personal.',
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
                                    'Your Reflection Summary',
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
                                        icon: Icons.auto_awesome_rounded,
                                        title: 'The moment',
                                        value: _selectedMoment ?? '',
                                      ),
                                      _buildSummaryItem(
                                        icon: Icons.favorite_border_rounded,
                                        title: 'What you noticed',
                                        value: _selectedFeeling ?? '',
                                      ),
                                      _buildSummaryItem(
                                        icon: Icons
                                            .volunteer_activism_outlined,
                                        title: 'What you might need',
                                        value: _selectedNeed ?? '',
                                      ),
                                      _buildSummaryItem(
                                        icon: Icons.visibility_outlined,
                                        title: 'Your perspective',
                                        value: _selectedPerspective ?? '',
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 12),
                                  _buildSummaryItem(
                                    icon: Icons.edit_note_outlined,
                                    title: 'Your reflection',
                                    value: _reflectionController.text.trim(),
                                  ),
                                  const SizedBox(height: 12),
                                  _buildSummaryItem(
                                    icon: Icons.spa_outlined,
                                    title: 'Your takeaway',
                                    value: _takeawayController.text.trim(),
                                    highlighted: true,
                                  ),
                                  const SizedBox(height: 24),
                                  _buildClosingCard(),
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
            child: const Center(
              child: Text('🌱', style: TextStyle(fontSize: 46)),
            ),
          ),
        ),
        const SizedBox(height: 22),
        const Text(
          'Reflection Complete',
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
          'You paused, looked a little deeper, and found something worth carrying forward.',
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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.auto_awesome_rounded,
            color: AppColors.mint,
            size: 27,
          ),
          SizedBox(height: 13),
          Text(
            'A moment of awareness matters.',
            style: TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.w800,
            ),
          ),
          SizedBox(height: 8),
          Text(
            'You do not always need to solve a problem. Sometimes understanding what is happening is already a meaningful step.',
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
            onPressed: _restart,
            icon: const Icon(
              Icons.refresh_rounded,
              color: AppColors.navy,
              size: 18,
            ),
            label: const Text(
              'Reflect Again',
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
