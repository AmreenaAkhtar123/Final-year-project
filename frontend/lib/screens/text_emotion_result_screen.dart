import 'package:flutter/material.dart';

import '../core/constants/app_colors.dart';

// Same responsive breakpoints as the other MindMate screens.
const double _kTablet = 600;
const double _kDesktop = 900;

class TextEmotionResultScreen extends StatelessWidget {
  /// Predicted emotion label from the backend.
  final String emotion;

  /// Confidence as a percentage (0-100). The input screen already
  /// normalizes 0-1 values to 0-100 before navigating here.
  final double? confidence;

  const TextEmotionResultScreen({
    super.key,
    required this.emotion,
    this.confidence,
  });

  // ---------------------------------------------------------------------------
  // EMOTION HELPERS
  // ---------------------------------------------------------------------------

  static bool _has(String value, List<String> keys) =>
      keys.any((k) => value.contains(k));

  Color _emotionColor() {
    final v = emotion.toLowerCase();

    if (_has(v, ['happy', 'joy', 'love', 'excit'])) {
      return const Color(0xFF438B68);
    }
    if (_has(v, ['sad', 'fear', 'anxious', 'worry'])) {
      return const Color(0xFF687DD0);
    }
    if (_has(v, ['anger', 'angry', 'disgust'])) {
      return const Color(0xFFD16E59);
    }
    if (_has(v, ['stress', 'overwhelm'])) {
      return const Color(0xFF9675B7);
    }
    if (_has(v, ['neutral', 'calm'])) {
      return const Color(0xFF578A9A);
    }
    return AppColors.navy;
  }

  IconData _emotionIcon() {
    final v = emotion.toLowerCase().trim();

    if (_has(v, ['happy', 'joy', 'excit'])) {
      return Icons.sentiment_very_satisfied_rounded;
    }
    if (_has(v, ['love', 'affection'])) return Icons.favorite_rounded;
    if (_has(v, ['grateful', 'gratitude', 'thankful'])) {
      return Icons.volunteer_activism_rounded;
    }
    if (_has(v, ['sad', 'sorrow', 'disappoint', 'grief'])) {
      return Icons.sentiment_very_dissatisfied_rounded;
    }
    if (_has(v, ['anger', 'angry', 'furious', 'irritat', 'frustrat'])) {
      return Icons.mood_bad_rounded;
    }
    if (_has(v, ['fear', 'afraid', 'scared', 'terrified'])) {
      return Icons.warning_amber_rounded;
    }
    if (_has(v, ['anxious', 'anxiety', 'worry', 'nervous', 'uneasy'])) {
      return Icons.psychology_alt_rounded;
    }
    if (_has(v, ['stress', 'overwhelm', 'pressure', 'burnout'])) {
      return Icons.cloud_rounded;
    }
    if (_has(v, ['calm', 'relax', 'peaceful', 'serene'])) {
      return Icons.spa_rounded;
    }
    if (_has(v, ['neutral', 'indifferent'])) {
      return Icons.sentiment_neutral_rounded;
    }
    if (_has(v, ['confus', 'uncertain', 'puzzled'])) {
      return Icons.help_outline_rounded;
    }
    if (_has(v, ['surpris', 'astonished', 'amazed'])) {
      return Icons.sentiment_satisfied_alt_rounded;
    }
    if (_has(v, ['disgust', 'repulsed'])) return Icons.sick_rounded;
    if (_has(v, ['hope', 'optimis'])) return Icons.wb_sunny_rounded;
    if (_has(v, ['lonely', 'loneliness', 'isolated'])) {
      return Icons.person_outline_rounded;
    }
    return Icons.psychology_rounded;
  }

  String _emotionSubtitle() {
    final v = emotion.toLowerCase();

    if (_has(v, ['happy', 'joy', 'love', 'excit'])) {
      return 'A little light in your words.';
    }
    if (v.contains('sad')) return 'Give yourself room to feel.';
    if (_has(v, ['anger', 'angry'])) {
      return 'Your feelings deserve to be heard.';
    }
    if (_has(v, ['fear', 'anxious', 'worry'])) {
      return 'Take it one moment at a time.';
    }
    if (_has(v, ['stress', 'overwhelm'])) {
      return 'You do not have to do everything at once.';
    }
    if (_has(v, ['neutral', 'calm'])) {
      return 'A moment to reconnect with yourself.';
    }
    return 'A starting point for self-reflection.';
  }

  String _supportiveMessage() {
    final v = emotion.toLowerCase();

    if (_has(v, ['happy', 'joy', 'love', 'excit'])) {
      return 'Take a moment to appreciate what is going well. '
          'Notice what contributed to this feeling and how you '
          'might make room for more positive moments.';
    }
    if (v.contains('sad')) {
      return 'It is okay to have difficult days. Be gentle with '
          'yourself, allow space for your feelings, and consider '
          'connecting with someone you trust.';
    }
    if (_has(v, ['anger', 'angry'])) {
      return 'When emotions feel intense, give yourself a pause. '
          'A few slow breaths and some space may help you decide '
          'what you need next.';
    }
    if (_has(v, ['fear', 'anxious', 'worry'])) {
      return 'Try focusing on one manageable step at a time. '
          'You do not need to solve everything at once. A short '
          'break or grounding exercise may help.';
    }
    if (_has(v, ['stress', 'overwhelm'])) {
      return 'Consider what feels most demanding right now. '
          'Breaking a task into smaller steps and taking a brief '
          'rest may make things feel more manageable.';
    }
    if (_has(v, ['neutral', 'calm'])) {
      return 'Use this moment to check in with yourself. Notice '
          'what you need today, whether that is rest, connection, '
          'movement, or simply some quiet time.';
    }
    return 'Use this prediction as a starting point for reflection. '
        'Your words provide only part of the picture, and you are '
        'the best person to interpret what you are experiencing.';
  }

  // ---------------------------------------------------------------------------
  // BUILD
  // ---------------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final color = _emotionColor();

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
                      child: _buildTopBar(context, wide: wide),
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
                          ? _buildWideBody(context, hPad, color)
                          : _buildNarrowBody(context, hPad, medium, color),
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

  Widget _buildTopBar(BuildContext context, {required bool wide}) {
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
                'Emotion Insights',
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
                  'YOUR WELLNESS JOURNEY',
                  style: TextStyle(
                    color: AppColors.navy.withValues(alpha: 0.5),
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.2,
                  ),
                ),
              ],
            ],
          ),
        ),
        const Icon(
          Icons.psychology_rounded,
          color: AppColors.mint,
          size: 27,
        ),
      ],
    );
  }

  // ---------------------------------------------------------------------------
  // LAYOUTS
  // ---------------------------------------------------------------------------

  /// Desktop: heading + emotion card on the left, details + actions on the
  /// right. Each side scrolls independently.
  Widget _buildWideBody(BuildContext context, double hPad, Color color) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 460 + hPad,
          child: ScrollConfiguration(
            behavior:
            ScrollConfiguration.of(context).copyWith(scrollbars: false),
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(hPad, 6, 22, 32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildHeading(wide: true),
                  const SizedBox(height: 26),
                  _buildEmotionCard(color, wide: true),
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
                  if (confidence != null) ...[
                    _buildConfidenceCard(color),
                    const SizedBox(height: 18),
                  ],
                  _buildReflectionCard(),
                  const SizedBox(height: 22),
                  _buildActions(context),
                  const SizedBox(height: 22),
                  _buildDisclaimer(),
                  const SizedBox(height: 20),
                  _buildFooter(),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  /// Mobile / tablet: single scrolling column.
  Widget _buildNarrowBody(
      BuildContext context,
      double hPad,
      bool medium,
      Color color,
      ) {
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
                _buildHeading(wide: false),
                const SizedBox(height: 20),
                _buildEmotionCard(color, wide: false),
                if (confidence != null) ...[
                  const SizedBox(height: 18),
                  _buildConfidenceCard(color),
                ],
                const SizedBox(height: 18),
                _buildReflectionCard(),
                const SizedBox(height: 22),
                _buildActions(context),
                const SizedBox(height: 22),
                _buildDisclaimer(),
                const SizedBox(height: 20),
                _buildFooter(),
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

  // ---------------------------------------------------------------------------
  // HEADING
  // ---------------------------------------------------------------------------

  Widget _buildHeading({required bool wide}) {
    final size = wide ? 34.0 : 27.0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Your feelings,',
          style: TextStyle(
            color: AppColors.navy,
            fontSize: size,
            height: 1.12,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.8,
          ),
        ),
        Text(
          'in focus.',
          style: TextStyle(
            color: AppColors.mint,
            fontSize: size,
            height: 1.12,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.8,
          ),
        ),
        const SizedBox(height: 10),
        Text(
          'Your text has been analyzed. Here is what the model detected.',
          style: TextStyle(
            color: AppColors.navy.withValues(alpha: 0.6),
            fontSize: 14,
            height: 1.5,
          ),
        ),
      ],
    );
  }

  // ---------------------------------------------------------------------------
  // EMOTION CARD
  // ---------------------------------------------------------------------------

  Widget _buildEmotionCard(Color color, {required bool wide}) {
    final outer = wide ? 140.0 : 122.0;
    final inner = wide ? 102.0 : 88.0;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(wide ? 26 : 22),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFEAF5EF), Color(0xFFF8FBF9), Colors.white],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(26),
        border: Border.all(color: AppColors.borderMint),
        boxShadow: [
          BoxShadow(
            color: AppColors.navy.withValues(alpha: 0.045),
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
              Container(
                padding:
                const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.9),
                  borderRadius: BorderRadius.circular(30),
                  border: Border.all(color: AppColors.borderMint),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.check_circle_rounded,
                      color: AppColors.mint,
                      size: 15,
                    ),
                    SizedBox(width: 6),
                    Text(
                      'Analysis complete',
                      style: TextStyle(
                        color: AppColors.navy,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
              const Spacer(),
              const Icon(
                Icons.auto_awesome_rounded,
                color: AppColors.mint,
                size: 22,
              ),
            ],
          ),
          SizedBox(height: wide ? 30 : 24),
          Center(
            child: Container(
              width: outer,
              height: outer,
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                border: Border.all(
                  color: color.withValues(alpha: 0.18),
                  width: 1.5,
                ),
                boxShadow: [
                  BoxShadow(
                    color: color.withValues(alpha: 0.09),
                    blurRadius: 24,
                    spreadRadius: 3,
                  ),
                ],
              ),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Positioned(
                    top: 19,
                    right: 19,
                    child: Icon(
                      Icons.auto_awesome_rounded,
                      color: color.withValues(alpha: 0.55),
                      size: 15,
                    ),
                  ),
                  Container(
                    width: inner,
                    height: inner,
                    decoration: BoxDecoration(
                      color: color.withValues(alpha: 0.09),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      _emotionIcon(),
                      color: color,
                      size: inner * 0.51,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 22),
          const Center(
            child: Text(
              'YOUR DETECTED EMOTION',
              style: TextStyle(
                color: Color(0xFF74857B),
                fontSize: 10.5,
                fontWeight: FontWeight.w800,
                letterSpacing: 1.4,
              ),
            ),
          ),
          const SizedBox(height: 8),
          Center(
            child: Text(
              emotion,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: color,
                fontSize: wide ? 32 : 28,
                height: 1.2,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.5,
              ),
            ),
          ),
          const SizedBox(height: 8),
          Center(
            child: Text(
              _emotionSubtitle(),
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppColors.navy.withValues(alpha: 0.65),
                fontSize: 13.5,
                height: 1.5,
              ),
            ),
          ),
          const SizedBox(height: 22),
          Container(height: 1, color: AppColors.borderMint),
          const SizedBox(height: 18),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.borderMint),
                ),
                child: const Icon(
                  Icons.favorite_border_rounded,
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
                      'Make space for your feelings',
                      style: TextStyle(
                        color: AppColors.navy,
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      'Your words can help you reflect on what matters '
                          'to you.',
                      style: TextStyle(
                        color: Color(0xFF65766D),
                        fontSize: 12.5,
                        height: 1.5,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // CONFIDENCE CARD
  // ---------------------------------------------------------------------------

  Widget _buildConfidenceCard(Color color) {
    final percentage = confidence!.clamp(0.0, 100.0).toDouble();
    final progress = percentage / 100;

    return _card(
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Model confidence',
                  style: TextStyle(
                    color: AppColors.navy,
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.2,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'How strongly the model supports this prediction.',
                  style: TextStyle(
                    color: AppColors.navy.withValues(alpha: 0.55),
                    fontSize: 12.5,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 14),
                Container(
                  padding:
                  const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '${percentage.toStringAsFixed(1)}% confidence',
                    style: TextStyle(
                      color: color,
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 14),
          SizedBox(
            width: 96,
            height: 96,
            child: Stack(
              alignment: Alignment.center,
              children: [
                SizedBox(
                  width: 88,
                  height: 88,
                  child: CircularProgressIndicator(
                    value: progress,
                    strokeWidth: 7,
                    strokeCap: StrokeCap.round,
                    backgroundColor: AppColors.lightMint,
                    valueColor: AlwaysStoppedAnimation<Color>(color),
                  ),
                ),
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '${percentage.round()}%',
                      style: const TextStyle(
                        color: AppColors.navy,
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const Text(
                      'SCORE',
                      style: TextStyle(
                        color: Color(0xFF89958E),
                        fontSize: 9,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // REFLECTION CARD
  // ---------------------------------------------------------------------------

  Widget _buildReflectionCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFF3F0FB), Color(0xFFFAF8FD)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFE6DFF4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 43,
                height: 43,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(
                  Icons.local_florist_rounded,
                  color: Color(0xFF8977B8),
                  size: 24,
                ),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'A moment for yourself',
                      style: TextStyle(
                        color: Color(0xFF3F355C),
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.2,
                      ),
                    ),
                    SizedBox(height: 3),
                    Text(
                      'YOUR DAILY REFLECTION',
                      style: TextStyle(
                        color: Color(0xFF897BA3),
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            _supportiveMessage(),
            style: const TextStyle(
              color: Color(0xFF51476B),
              fontSize: 13.5,
              height: 1.75,
            ),
          ),
          const SizedBox(height: 14),
          const Row(
            children: [
              Icon(Icons.spa_outlined, color: Color(0xFF8977B8), size: 18),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Be gentle with yourself today.',
                  style: TextStyle(
                    color: Color(0xFF6F6289),
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // ACTIONS
  // ---------------------------------------------------------------------------

  Widget _buildActions(BuildContext context) {
    return Column(
      children: [
        MouseRegion(
          cursor: SystemMouseCursors.click,
          child: SizedBox(
            width: double.infinity,
            height: 54,
            child: ElevatedButton(
              // `true` tells the input screen to clear the text field.
              onPressed: () => Navigator.of(context).pop(true),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.mint,
                foregroundColor: Colors.white,
                elevation: 0,
                padding: const EdgeInsets.symmetric(horizontal: 20),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.edit_note_rounded, size: 20),
                  SizedBox(width: 9),
                  Text(
                    'Analyze Another Text',
                    style: TextStyle(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  SizedBox(width: 8),
                  Icon(Icons.arrow_forward_rounded, size: 18),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        MouseRegion(
          cursor: SystemMouseCursors.click,
          child: SizedBox(
            width: double.infinity,
            height: 52,
            child: OutlinedButton(
              // Returns null, so the input text is kept.
              onPressed: () => Navigator.of(context).pop(),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.navy,
                backgroundColor: Colors.white,
                side: const BorderSide(color: AppColors.borderMint),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.arrow_back_rounded, size: 18),
                  SizedBox(width: 8),
                  Text(
                    'Back to My Text',
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  // ---------------------------------------------------------------------------
  // DISCLAIMER + FOOTER
  // ---------------------------------------------------------------------------

  Widget _buildDisclaimer() {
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
              'This insight is an AI-generated estimate, not a diagnosis. '
                  'Text alone cannot fully describe how you feel. Your own '
                  'understanding of your emotions matters most.',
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

  Widget _buildFooter() {
    return const Center(
      child: Text(
        'MindMate · One moment at a time',
        style: TextStyle(
          color: Color(0xFF929D96),
          fontSize: 11,
          fontWeight: FontWeight.w500,
          letterSpacing: 0.2,
        ),
      ),
    );
  }
}
