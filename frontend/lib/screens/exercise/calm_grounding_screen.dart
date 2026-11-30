import 'dart:async';

import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';

// Same responsive breakpoints as the other MindMate screens.
const double _kTablet = 600;
const double _kDesktop = 900;

class CalmGroundingScreen extends StatefulWidget {
  const CalmGroundingScreen({super.key});

  @override
  State<CalmGroundingScreen> createState() => _CalmGroundingScreenState();
}

class _CalmGroundingScreenState extends State<CalmGroundingScreen> {
  // ---------------------------------------------------------------------------
  // BREATHING STATE
  // ---------------------------------------------------------------------------

  static const int _breathingTotal = 60;
  static const double _scaleSmall = 0.82;
  static const double _scaleLarge = 1.12;

  Timer? _breathingTimer;

  int _breathingSeconds = _breathingTotal;
  bool _isBreathing = false;

  String _breathingPhase = 'Ready';
  double _breathingScale = _scaleSmall;

  /// Breathe in / out animate slowly (4s), everything else is quick.
  Duration get _breathingAnimDuration {
    switch (_breathingPhase) {
      case 'Breathe in':
      case 'Breathe out':
        return const Duration(seconds: 4);
      case 'Hold':
        return const Duration(milliseconds: 300);
      default:
        return const Duration(milliseconds: 600);
    }
  }

  // ---------------------------------------------------------------------------
  // GROUNDING STATE
  // ---------------------------------------------------------------------------

  final List<Map<String, dynamic>> _groundingSteps = [
    {
      'number': '5',
      'title': 'Notice 5 things you can see',
      'description':
      'Look around slowly and identify five things you can see around you.',
      'icon': Icons.visibility_outlined,
    },
    {
      'number': '4',
      'title': 'Notice 4 things you can touch',
      'description':
      'Notice four things you can physically feel, such as your chair, clothes, or phone.',
      'icon': Icons.touch_app_outlined,
    },
    {
      'number': '3',
      'title': 'Notice 3 things you can hear',
      'description': 'Pause and identify three sounds around you.',
      'icon': Icons.hearing_outlined,
    },
    {
      'number': '2',
      'title': 'Notice 2 things you can smell',
      'description':
      'Notice two scents around you, even if they are very subtle.',
      'icon': Icons.air_outlined,
    },
    {
      'number': '1',
      'title': 'Notice 1 thing you can taste',
      'description': 'Bring your attention to one taste in your mouth.',
      'icon': Icons.restaurant_outlined,
    },
  ];

  int _currentGroundingStep = 0;
  bool _completed = false;

  // ---------------------------------------------------------------------------
  // REFLECTION STATE
  // ---------------------------------------------------------------------------

  final TextEditingController _reflectionController = TextEditingController();

  @override
  void dispose() {
    _breathingTimer?.cancel();
    _reflectionController.dispose();
    super.dispose();
  }

  // ---------------------------------------------------------------------------
  // BREATHING LOGIC
  // ---------------------------------------------------------------------------

  void _startBreathing() {
    if (_isBreathing) return;

    _breathingTimer?.cancel();

    setState(() {
      _isBreathing = true;
      _breathingSeconds = _breathingTotal;
      _breathingPhase = 'Breathe in';
      _breathingScale = _scaleLarge;
    });

    int phaseSeconds = 0;

    _breathingTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }

      var finished = false;

      setState(() {
        _breathingSeconds--;
        phaseSeconds++;

        if (_breathingSeconds <= 0) {
          finished = true;
          _breathingSeconds = 0;
          _isBreathing = false;
          _breathingPhase = 'Complete';
          _breathingScale = 0.95;
          return;
        }

        if (phaseSeconds >= 4) {
          phaseSeconds = 0;

          if (_breathingPhase == 'Breathe in') {
            _breathingPhase = 'Hold';
            _breathingScale = _scaleLarge;
          } else if (_breathingPhase == 'Hold') {
            _breathingPhase = 'Breathe out';
            _breathingScale = _scaleSmall;
          } else {
            _breathingPhase = 'Breathe in';
            _breathingScale = _scaleLarge;
          }
        }
      });

      if (finished) {
        timer.cancel();
        _showMessage('Nicely done. Notice how you feel.', isError: false);
      }
    });
  }

  void _resetBreathing() {
    _breathingTimer?.cancel();

    setState(() {
      _isBreathing = false;
      _breathingSeconds = _breathingTotal;
      _breathingPhase = 'Ready';
      _breathingScale = _scaleSmall;
    });
  }

  // ---------------------------------------------------------------------------
  // GROUNDING LOGIC
  // ---------------------------------------------------------------------------

  void _nextGroundingStep() {
    if (_currentGroundingStep < _groundingSteps.length - 1) {
      setState(() {
        _currentGroundingStep++;
      });
    } else {
      setState(() {
        _completed = true;
      });

      _showCompletionDialog();
    }
  }

  void _previousGroundingStep() {
    if (_currentGroundingStep > 0) {
      setState(() {
        _currentGroundingStep--;
      });
    }
  }

  void _jumpToGroundingStep(int index) {
    setState(() {
      _currentGroundingStep = index;
    });
  }

  void _resetGrounding() {
    setState(() {
      _currentGroundingStep = 0;
      _completed = false;
    });
  }

  // ---------------------------------------------------------------------------
  // COMPLETION DIALOG (same style as the assessment result dialog)
  // ---------------------------------------------------------------------------

  void _showCompletionDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return Dialog(
          backgroundColor: Colors.white,
          insetPadding: const EdgeInsets.symmetric(
            horizontal: 20,
            vertical: 24,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(26),
          ),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(24, 26, 24, 20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    'Grounding Complete',
                    style: TextStyle(
                      color: AppColors.navy,
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.3,
                    ),
                  ),
                  const SizedBox(height: 20),
                  TweenAnimationBuilder<double>(
                    tween: Tween<double>(begin: 0.6, end: 1),
                    duration: const Duration(milliseconds: 500),
                    curve: Curves.elasticOut,
                    builder: (context, value, child) =>
                        Transform.scale(scale: value, child: child),
                    child: Container(
                      width: 80,
                      height: 80,
                      decoration: const BoxDecoration(
                        color: AppColors.lightMint,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.check_circle_rounded,
                        color: AppColors.mint,
                        size: 42,
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  const Text(
                    'Well done',
                    style: TextStyle(
                      color: AppColors.mint,
                      fontSize: 30,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.5,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'You just gave yourself a moment to slow down and '
                        'reconnect with the present.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: AppColors.navy.withValues(alpha: 0.6),
                      fontSize: 13,
                      height: 1.5,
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
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      child: const Text(
                        'Continue',
                        style: TextStyle(
                          fontSize: 14.5,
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
  }

  // ---------------------------------------------------------------------------
  // ALERTS (same as Anxiety & Stress screen)
  // ---------------------------------------------------------------------------

  static const Color _kErrorColor = Color(0xFFC96F5C);

  void _showMessage(String message, {bool isError = true}) {
    if (!mounted) return;

    final double screenWidth = MediaQuery.of(context).size.width;

    // Comfortable width on web / tablet.
    final double sideMargin =
    screenWidth > 520 ? (screenWidth - 480) / 2 : 16;

    // No pinned bottom bar on this screen.
    const double bottomMargin = 24;

    final Color bg = isError ? _kErrorColor : AppColors.mint;

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          backgroundColor: bg,
          elevation: 0,
          margin: EdgeInsets.fromLTRB(sideMargin, 16, sideMargin, bottomMargin),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          duration: const Duration(seconds: 3),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: BorderSide(color: bg, width: 1),
          ),
          content: Row(
            children: [
              Icon(
                isError
                    ? Icons.error_outline_rounded
                    : Icons.check_circle_rounded,
                color: Colors.white,
                size: 22,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  message,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 13.5,
                    fontWeight: FontWeight.w600,
                    height: 1.35,
                  ),
                ),
              ),
            ],
          ),
        ),
      );
  }

  // ---------------------------------------------------------------------------
  // BUILD
  // ---------------------------------------------------------------------------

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
                          : _buildNarrowBody(hPad),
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

  // ---------------------------------------------------------------------------
  // HEADER
  // ---------------------------------------------------------------------------

  Widget _buildTopBar({required bool wide}) {
    return Row(
      children: [
        MouseRegion(
          cursor: SystemMouseCursors.click,
          child: Material(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            child: InkWell(
              onTap: () => Navigator.of(context).maybePop(),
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
                'Calm & Ground',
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
                  'A small pause for a busy moment 🌿',
                  style: TextStyle(
                    color: AppColors.navy.withValues(alpha: 0.5),
                    fontSize: 12,
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  // ---------------------------------------------------------------------------
  // LAYOUTS
  // ---------------------------------------------------------------------------

  /// Desktop: fixed left info panel + independently scrolling exercise area.
  Widget _buildWideBody(double hPad) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 420 + hPad,
          child: ScrollConfiguration(
            behavior:
            ScrollConfiguration.of(context).copyWith(scrollbars: false),
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(hPad, 6, 22, 32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildIntro(wide: true),
                  const SizedBox(height: 26),
                  _buildHeroCard(),
                  const SizedBox(height: 18),
                  _buildMotivationCard(),
                ],
              ),
            ),
          ),
        ),
        Expanded(
          child: ScrollConfiguration(
            behavior:
            ScrollConfiguration.of(context).copyWith(scrollbars: false),
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: EdgeInsets.fromLTRB(6, 6, hPad, 40),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildSectionHeader(
                    'Breathe',
                    'Give yourself one quiet minute.',
                  ),
                  const SizedBox(height: 12),
                  _buildBreathingCard(),
                  const SizedBox(height: 26),
                  _buildSectionHeader(
                    'Ground yourself',
                    'Bring your attention back to the present moment.',
                  ),
                  const SizedBox(height: 12),
                  _buildGroundingCard(),
                  const SizedBox(height: 26),
                  _buildSectionHeader(
                    'Reflect',
                    'Write down what is on your mind.',
                  ),
                  const SizedBox(height: 12),
                  _buildReflectionCard(),
                  const SizedBox(height: 18),
                  _buildSafetyNote(),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  /// Mobile / tablet: single scrolling column.
  Widget _buildNarrowBody(double hPad) {
    return ScrollConfiguration(
      behavior: ScrollConfiguration.of(context).copyWith(scrollbars: false),
      child: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: EdgeInsets.fromLTRB(hPad, 4, hPad, 32),
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 820),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildHeroCard(compact: true),
                const SizedBox(height: 24),
                _buildSectionHeader(
                  'Start with your breathing',
                  'Give yourself one quiet minute.',
                ),
                const SizedBox(height: 12),
                _buildBreathingCard(),
                const SizedBox(height: 26),
                _buildSectionHeader(
                  'Ground yourself',
                  'Bring your attention back to the present moment.',
                ),
                const SizedBox(height: 12),
                _buildGroundingCard(),
                const SizedBox(height: 26),
                _buildSectionHeader(
                  'Reflect',
                  'Write down what is on your mind.',
                ),
                const SizedBox(height: 12),
                _buildReflectionCard(),
                const SizedBox(height: 18),
                _buildMotivationCard(),
                const SizedBox(height: 18),
                _buildSafetyNote(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // SHARED BUILDING BLOCKS
  // ---------------------------------------------------------------------------

  Widget _card({
    required Widget child,
    EdgeInsets padding = const EdgeInsets.all(20),
  }) {
    return Container(
      width: double.infinity,
      padding: padding,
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

  Widget _buildSectionHeader(String title, String subtitle) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            color: AppColors.navy,
            fontSize: 17,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.2,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          subtitle,
          style: TextStyle(
            color: AppColors.navy.withValues(alpha: 0.55),
            fontSize: 12.5,
          ),
        ),
      ],
    );
  }

  // ---------------------------------------------------------------------------
  // INTRO + HERO
  // ---------------------------------------------------------------------------

  Widget _buildIntro({required bool wide}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          wide ? 'Let’s slow\nthings down.' : 'Let’s slow things down.',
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
          'You do not need to solve everything right now. '
              'Start with one small step.',
          style: TextStyle(
            color: AppColors.navy.withValues(alpha: 0.6),
            fontSize: 14,
            height: 1.5,
          ),
        ),
      ],
    );
  }

  /// Dark gradient card. [compact] drops the step list for small screens.
  Widget _buildHeroCard({bool compact = false}) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(compact ? 18 : 22),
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
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.12),
                  ),
                ),
                child: const Icon(
                  Icons.self_improvement_rounded,
                  color: AppColors.mint,
                  size: 26,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'CALM & GROUND',
                      style: TextStyle(
                        color: AppColors.mint,
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.4,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      'A Quiet Reset',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: compact ? 18 : 21,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.3,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            compact
                ? 'You do not need to solve everything right now. '
                'Start with one small step.'
                : 'Three short exercises to bring you back to the present.',
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.65),
              fontSize: 12.5,
              height: 1.5,
            ),
          ),
          if (!compact) ...[
            const SizedBox(height: 18),
            _heroStep(
              Icons.air_rounded,
              'Breathe',
              'One minute of slow 4-4-4 breathing.',
            ),
            const SizedBox(height: 10),
            _heroStep(
              Icons.spa_outlined,
              'Ground',
              'The 5-4-3-2-1 senses exercise.',
            ),
            const SizedBox(height: 10),
            _heroStep(
              Icons.edit_note_rounded,
              'Reflect',
              'Write down what feels overwhelming.',
            ),
          ],
        ],
      ),
    );
  }

  Widget _heroStep(IconData icon, String title, String description) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
      ),
      child: Row(
        children: [
          Icon(icon, color: AppColors.mint, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  description,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.6),
                    fontSize: 11.5,
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // BREATHING CARD
  // ---------------------------------------------------------------------------


  Widget _buildBreathingCard() {
    final bool complete = _breathingPhase == 'Complete';
    final double ringProgress =
        (_breathingTotal - _breathingSeconds) / _breathingTotal;

    return _card(
      padding: const EdgeInsets.fromLTRB(22, 26, 22, 24),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: AppColors.lightMint,
                  borderRadius: BorderRadius.circular(13),
                ),
                child: const Icon(
                  Icons.air_rounded,
                  color: AppColors.mint,
                  size: 22,
                ),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '60-second breathing',
                      style: TextStyle(
                        color: AppColors.navy,
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    SizedBox(height: 3),
                    Text(
                      'A gentle rhythm to help you slow down.',
                      style: TextStyle(
                        color: AppColors.navy,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 11,
                  vertical: 7,
                ),
                decoration: BoxDecoration(
                  color: AppColors.lightMint,
                  borderRadius: BorderRadius.circular(11),
                ),
                child: Text(
                  complete ? 'DONE' : '1 MIN',
                  style: const TextStyle(
                    color: AppColors.mint,
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.7,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 26),

          // Animated breathing illustration.
          SizedBox(
            width: 250,
            height: 250,
            child: Stack(
              alignment: Alignment.center,
              children: [
                // Outer progress ring.
                SizedBox(
                  width: 238,
                  height: 238,
                  child: TweenAnimationBuilder<double>(
                    key: ValueKey<int>(_breathingSeconds),
                    tween: Tween<double>(
                      begin: (ringProgress - 1 / _breathingTotal)
                          .clamp(0.0, 1.0),
                      end: ringProgress,
                    ),
                    duration: const Duration(milliseconds: 900),
                    curve: Curves.easeOut,
                    builder: (context, value, _) {
                      return CircularProgressIndicator(
                        value: value,
                        strokeWidth: 5,
                        strokeCap: StrokeCap.round,
                        backgroundColor: AppColors.lightMint,
                        valueColor: const AlwaysStoppedAnimation<Color>(
                          AppColors.mint,
                        ),
                      );
                    },
                  ),
                ),

                // Soft outer breathing glow.
                AnimatedContainer(
                  duration: _breathingAnimDuration,
                  curve: Curves.easeInOutCubic,
                  width: 178 * _breathingScale + 28,
                  height: 178 * _breathingScale + 28,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.mint.withValues(
                      alpha: _isBreathing ? 0.10 : 0.045,
                    ),
                  ),
                ),

                // Secondary soft ring.
                AnimatedContainer(
                  duration: _breathingAnimDuration,
                  curve: Curves.easeInOutCubic,
                  width: 178 * _breathingScale + 10,
                  height: 178 * _breathingScale + 10,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: AppColors.mint.withValues(
                        alpha: _isBreathing ? 0.22 : 0.10,
                      ),
                      width: 1.5,
                    ),
                  ),
                ),

                // Main breathing circle.
                AnimatedContainer(
                  duration: _breathingAnimDuration,
                  curve: Curves.easeInOutCubic,
                  width: 178 * _breathingScale,
                  height: 178 * _breathingScale,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        AppColors.mint.withValues(alpha: 0.24),
                        AppColors.lightMint.withValues(alpha: 0.95),
                      ],
                    ),
                    border: Border.all(
                      color: AppColors.mint.withValues(alpha: 0.35),
                      width: 1.5,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.mint.withValues(
                          alpha: _isBreathing ? 0.16 : 0.06,
                        ),
                        blurRadius: _isBreathing ? 28 : 12,
                        spreadRadius: _isBreathing ? 5 : 1,
                      ),
                    ],
                  ),
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        AnimatedSwitcher(
                          duration: const Duration(milliseconds: 350),
                          transitionBuilder: (child, animation) {
                            return FadeTransition(
                              opacity: animation,
                              child: ScaleTransition(
                                scale: animation,
                                child: child,
                              ),
                            );
                          },
                          child: Text(
                            _breathingPhase,
                            key: ValueKey<String>(_breathingPhase),
                            style: const TextStyle(
                              color: AppColors.navy,
                              fontSize: 17,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          _isBreathing
                              ? '${_breathingSeconds}s remaining'
                              : complete
                              ? 'Session finished'
                              : '${_breathingTotal}s session',
                          style: TextStyle(
                            color: AppColors.navy.withValues(alpha: 0.55),
                            fontSize: 11.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          // Phase guide.
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _buildBreathingPhase('Inhale', _breathingPhase == 'Breathe in'),
              const SizedBox(width: 8),
              _buildBreathingPhase('Hold', _breathingPhase == 'Hold'),
              const SizedBox(width: 8),
              _buildBreathingPhase('Exhale', _breathingPhase == 'Breathe out'),
            ],
          ),

          const SizedBox(height: 17),

          AnimatedSwitcher(
            duration: const Duration(milliseconds: 300),
            child: Text(
              _isBreathing
                  ? _breathingPhase == 'Hold'
                  ? 'Pause gently. Keep your shoulders relaxed.'
                  : _breathingPhase == 'Breathe in'
                  ? 'Breathe in slowly and comfortably.'
                  : 'Let your breath out slowly. Relax your body.'
                  : complete
                  ? 'Take a moment to notice how you feel.'
                  : 'Follow the circle. Breathe naturally and never force your breath.',
              key: ValueKey<String>(
                '$_breathingPhase-$_isBreathing',
              ),
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppColors.navy.withValues(alpha: 0.62),
                fontSize: 13,
                height: 1.55,
              ),
            ),
          ),

          const SizedBox(height: 20),
          _buildBreathingButton(complete),
        ],
      ),
    );
  }

  Widget _buildBreathingPhase(String label, bool active) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      padding: const EdgeInsets.symmetric(
        horizontal: 13,
        vertical: 8,
      ),
      decoration: BoxDecoration(
        color: active ? AppColors.mint : AppColors.lightMint,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: active ? AppColors.mint : AppColors.borderMint,
        ),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: active ? Colors.white : AppColors.navy.withValues(alpha: 0.6),
          fontSize: 11.5,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }


  Widget _buildBreathingButton(bool complete) {
    if (!_isBreathing && !complete) {
      return MouseRegion(
        cursor: SystemMouseCursors.click,
        child: SizedBox(
          width: double.infinity,
          height: 54,
          child: ElevatedButton.icon(
            onPressed: _startBreathing,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.mint,
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
            icon: const Icon(Icons.play_arrow_rounded, size: 22),
            label: const Text(
              'Start 60-Second Breathing',
              style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w800),
            ),
          ),
        ),
      );
    }

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: SizedBox(
        width: double.infinity,
        height: 54,
        child: OutlinedButton.icon(
          onPressed: _resetBreathing,
          style: OutlinedButton.styleFrom(
            foregroundColor: complete ? AppColors.mint : AppColors.navy,
            backgroundColor: Colors.white,
            side: const BorderSide(color: AppColors.borderMint),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
          ),
          icon: Icon(
            complete ? Icons.refresh_rounded : Icons.stop_rounded,
            size: 20,
          ),
          label: Text(
            complete ? 'Try Again' : 'Restart',
            style: const TextStyle(
              fontSize: 14.5,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // GROUNDING CARD
  // ---------------------------------------------------------------------------


  Widget _buildGroundingCard() {
    final step = _groundingSteps[_currentGroundingStep];
    final isFirst = _currentGroundingStep == 0;
    final isLast = _currentGroundingStep == _groundingSteps.length - 1;

    final double progress =
        (_currentGroundingStep + 1) / _groundingSteps.length;

    return _card(
      padding: const EdgeInsets.fromLTRB(22, 22, 22, 22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: AppColors.lightMint,
                  borderRadius: BorderRadius.circular(13),
                ),
                child: const Icon(
                  Icons.spa_outlined,
                  color: AppColors.mint,
                  size: 22,
                ),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '5-4-3-2-1 Grounding',
                      style: TextStyle(
                        color: AppColors.navy,
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    SizedBox(height: 3),
                    Text(
                      'Reconnect with your five senses.',
                      style: TextStyle(
                        color: AppColors.navy,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 7,
                ),
                decoration: BoxDecoration(
                  color: AppColors.lightMint,
                  borderRadius: BorderRadius.circular(11),
                ),
                child: Text(
                  '${_currentGroundingStep + 1} / ${_groundingSteps.length}',
                  style: const TextStyle(
                    color: AppColors.navy,
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 20),

          // Animated progress bar.
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: TweenAnimationBuilder<double>(
              key: ValueKey<int>(_currentGroundingStep),
              tween: Tween<double>(
                begin: _currentGroundingStep / _groundingSteps.length,
                end: progress,
              ),
              duration: const Duration(milliseconds: 450),
              curve: Curves.easeInOut,
              builder: (context, value, _) {
                return LinearProgressIndicator(
                  value: value,
                  minHeight: 8,
                  backgroundColor: AppColors.lightMint,
                  valueColor: const AlwaysStoppedAnimation<Color>(
                    AppColors.mint,
                  ),
                );
              },
            ),
          ),

          const SizedBox(height: 20),

          // Numbered step indicators.
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(_groundingSteps.length, (i) {
              final bool current = i == _currentGroundingStep;
              final bool done = i < _currentGroundingStep;

              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 5),
                child: MouseRegion(
                  cursor: SystemMouseCursors.click,
                  child: GestureDetector(
                    onTap: () => _jumpToGroundingStep(i),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 250),
                      curve: Curves.easeOut,
                      width: current ? 43 : 36,
                      height: 38,
                      decoration: BoxDecoration(
                        color: current
                            ? AppColors.mint
                            : done
                            ? AppColors.lightMint
                            : Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: current || done
                              ? AppColors.mint
                              : AppColors.borderMint,
                        ),
                        boxShadow: current
                            ? [
                          BoxShadow(
                            color: AppColors.mint.withValues(alpha: 0.2),
                            blurRadius: 9,
                            offset: const Offset(0, 3),
                          ),
                        ]
                            : [],
                      ),
                      child: Center(
                        child: done
                            ? const Icon(
                          Icons.check_rounded,
                          color: AppColors.mint,
                          size: 18,
                        )
                            : Text(
                          _groundingSteps[i]['number'] as String,
                          style: TextStyle(
                            color: current
                                ? Colors.white
                                : AppColors.navy,
                            fontSize: 13,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              );
            }),
          ),

          const SizedBox(height: 20),

          // Animated current step.
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 400),
            switchInCurve: Curves.easeOutCubic,
            switchOutCurve: Curves.easeIn,
            transitionBuilder: (child, animation) {
              return FadeTransition(
                opacity: animation,
                child: SlideTransition(
                  position: Tween<Offset>(
                    begin: const Offset(0.04, 0.02),
                    end: Offset.zero,
                  ).animate(animation),
                  child: child,
                ),
              );
            },
            child: Container(
              key: ValueKey<int>(_currentGroundingStep),
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    AppColors.lightMint.withValues(alpha: 0.8),
                    AppColors.lightMint.withValues(alpha: 0.35),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(22),
                border: Border.all(
                  color: AppColors.borderMint,
                ),
              ),
              child: Column(
                children: [
                  Stack(
                    alignment: Alignment.center,
                    clipBehavior: Clip.none,
                    children: [
                      TweenAnimationBuilder<double>(
                        tween: Tween<double>(begin: 0.75, end: 1),
                        duration: const Duration(milliseconds: 550),
                        curve: Curves.elasticOut,
                        builder: (context, value, child) {
                          return Transform.scale(
                            scale: value,
                            child: child,
                          );
                        },
                        child: Container(
                          width: 78,
                          height: 78,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: AppColors.borderMint,
                              width: 1.5,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.mint.withValues(alpha: 0.12),
                                blurRadius: 16,
                                offset: const Offset(0, 5),
                              ),
                            ],
                          ),
                          child: Center(
                            child: Text(
                              step['number'] as String,
                              style: const TextStyle(
                                color: AppColors.mint,
                                fontSize: 34,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ),
                      ),
                      Positioned(
                        right: -5,
                        bottom: 0,
                        child: Container(
                          width: 34,
                          height: 34,
                          decoration: BoxDecoration(
                            color: AppColors.mint,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: Colors.white,
                              width: 3,
                            ),
                          ),
                          child: Icon(
                            step['icon'] as IconData,
                            color: Colors.white,
                            size: 17,
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 19),

                  Text(
                    step['title'] as String,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: AppColors.navy,
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.3,
                    ),
                  ),

                  const SizedBox(height: 9),

                  Text(
                    step['description'] as String,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: AppColors.navy.withValues(alpha: 0.62),
                      fontSize: 13.5,
                      height: 1.55,
                    ),
                  ),

                  const SizedBox(height: 16),

                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 13,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.75),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.hourglass_bottom_rounded,
                          color: AppColors.mint,
                          size: 15,
                        ),
                        SizedBox(width: 7),
                        Text(
                          'Take your time. There is no rush.',
                          style: TextStyle(
                            color: AppColors.navy,
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 20),

          // Navigation buttons.
          Row(
            children: [
              if (!isFirst) ...[
                MouseRegion(
                  cursor: SystemMouseCursors.click,
                  child: SizedBox(
                    width: 54,
                    height: 54,
                    child: OutlinedButton(
                      onPressed: _previousGroundingStep,
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.navy,
                        backgroundColor: Colors.white,
                        side: const BorderSide(
                          color: AppColors.borderMint,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        padding: EdgeInsets.zero,
                      ),
                      child: const Icon(
                        Icons.arrow_back_rounded,
                        size: 20,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
              ],
              Expanded(
                child: MouseRegion(
                  cursor: SystemMouseCursors.click,
                  child: SizedBox(
                    height: 54,
                    child: ElevatedButton(
                      onPressed: _nextGroundingStep,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.mint,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            isLast ? 'Finish exercise' : 'Continue',
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Icon(
                            isLast
                                ? Icons.check_rounded
                                : Icons.arrow_forward_rounded,
                            size: 18,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),

          if (_completed) ...[
            const SizedBox(height: 12),
            Center(
              child: TextButton.icon(
                onPressed: _resetGrounding,
                icon: const Icon(
                  Icons.refresh_rounded,
                  color: AppColors.mint,
                  size: 18,
                ),
                label: const Text(
                  'Start grounding again',
                  style: TextStyle(
                    color: AppColors.mint,
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }


  // ---------------------------------------------------------------------------
  // REFLECTION CARD
  // ---------------------------------------------------------------------------

  Widget _buildReflectionCard() {
    return _card(
      padding: const EdgeInsets.fromLTRB(22, 22, 22, 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: AppColors.lightMint,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.edit_note_rounded,
                  color: AppColors.mint,
                  size: 22,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'What feels overwhelming?',
                      style: TextStyle(
                        color: AppColors.navy,
                        fontSize: 16.5,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.2,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      'You can write it down without judging yourself.',
                      style: TextStyle(
                        color: AppColors.navy.withValues(alpha: 0.55),
                        fontSize: 12.5,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _reflectionController,
            minLines: 4,
            maxLines: 6,
            textCapitalization: TextCapitalization.sentences,
            style: const TextStyle(
              color: AppColors.navy,
              fontSize: 14,
              height: 1.5,
            ),
            decoration: InputDecoration(
              hintText:
              'For example: exams, workload, relationships, uncertainty...',
              hintStyle: TextStyle(
                color: AppColors.navy.withValues(alpha: 0.35),
                fontSize: 13,
              ),
              filled: true,
              fillColor: AppColors.lightMint.withValues(alpha: 0.35),
              contentPadding: const EdgeInsets.all(16),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(17),
                borderSide: const BorderSide(color: AppColors.borderMint),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(17),
                borderSide: const BorderSide(color: AppColors.borderMint),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(17),
                borderSide: const BorderSide(
                  color: AppColors.mint,
                  width: 1.4,
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: Text(
                  'This reflection stays on this screen for now.',
                  style: TextStyle(
                    color: AppColors.navy.withValues(alpha: 0.45),
                    fontSize: 11.5,
                  ),
                ),
              ),
              ValueListenableBuilder<TextEditingValue>(
                valueListenable: _reflectionController,
                builder: (context, value, _) {
                  return AnimatedOpacity(
                    duration: const Duration(milliseconds: 200),
                    opacity: value.text.isEmpty ? 0 : 1,
                    child: IgnorePointer(
                      ignoring: value.text.isEmpty,
                      child: MouseRegion(
                        cursor: SystemMouseCursors.click,
                        child: TextButton(
                          onPressed: () {
                            _reflectionController.clear();
                            _showMessage(
                              'Your note has been cleared.',
                              isError: false,
                            );
                          },
                          child: const Text(
                            'Clear',
                            style: TextStyle(
                              color: AppColors.mint,
                              fontSize: 13,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // MOTIVATION + SAFETY NOTE
  // ---------------------------------------------------------------------------

  Widget _buildMotivationCard() {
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
            color: AppColors.navy.withValues(alpha: 0.12),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: AppColors.mint.withValues(alpha: 0.18),
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(
              Icons.auto_awesome_rounded,
              color: AppColors.mint,
              size: 22,
            ),
          ),
          const SizedBox(width: 14),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'A gentle reminder',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 14.5,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                SizedBox(height: 6),
                Text(
                  'You do not have to figure everything out today. '
                      'One small step is still progress.',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 12.5,
                    height: 1.5,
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
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.lightMint.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppColors.borderMint.withValues(alpha: 0.7),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.info_outline_rounded,
            color: AppColors.mint,
            size: 19,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'These exercises are general wellbeing tools and are not a '
                  'substitute for professional mental-health care. If you feel '
                  'unsafe or are in immediate danger, seek appropriate '
                  'emergency support.',
              style: TextStyle(
                color: AppColors.navy.withValues(alpha: 0.72),
                fontSize: 11.5,
                height: 1.6,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
