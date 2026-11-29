import 'package:flutter/material.dart';

import '../core/constants/app_colors.dart';

// Same responsive breakpoints as CheckInScreen and EmotionScreen.
const double _kTablet = 600;
const double _kDesktop = 900;

class EmotionResultScreen extends StatelessWidget {
  final String emotion;
  final double confidence;

  const EmotionResultScreen({
    super.key,
    this.emotion = 'Neutral',
    this.confidence = 0.0,
  });

  // ------------------------------------------------------------
  // EMOTION EMOJI (unchanged)
  // ------------------------------------------------------------

  String get _emoji {
    switch (emotion) {
      case 'Happy':
        return '😊';
      case 'Sad':
        return '😔';
      case 'Angry':
        return '😠';
      case 'Fear':
        return '😨';
      case 'Disgust':
        return '🤢';
      case 'Surprise':
        return '😮';
      case 'Neutral':
        return '😐';
      default:
        return '😐';
    }
  }

  // ------------------------------------------------------------
  // EMOTION ACCENT COLOUR (same palette as EmotionScreen history)
  // ------------------------------------------------------------

  Color get _accent {
    switch (emotion) {
      case 'Happy':
        return const Color(0xFFE5A93B);
      case 'Sad':
        return const Color(0xFF5B8DEF);
      case 'Angry':
        return const Color(0xFFD65A5A);
      case 'Fear':
        return const Color(0xFF9B7EDE);
      case 'Disgust':
        return const Color(0xFF6FA84F);
      case 'Surprise':
        return const Color(0xFFEA8B4A);
      case 'Neutral':
      default:
        return const Color(0xFF7A8CA5);
    }
  }

  // ------------------------------------------------------------
  // EMOTION INSIGHT (unchanged)
  // ------------------------------------------------------------

  String get _insight {
    switch (emotion) {
      case 'Happy':
        return 'The model identified facial features associated '
            'with a happy expression. Take a moment to reflect '
            'on how you are feeling.';

      case 'Sad':
        return 'The model identified facial features associated '
            'with a sad expression. If you are feeling low, '
            'consider taking a gentle moment for yourself.';

      case 'Angry':
        return 'The model identified facial features associated '
            'with an angry expression. If you feel tense, '
            'a short pause may help you reflect.';

      case 'Fear':
        return 'The model identified facial features associated '
            'with a fearful expression. If you feel worried, '
            'try grounding yourself in the present moment.';

      case 'Disgust':
        return 'The model identified facial features associated '
            'with a disgust expression. Consider what you are '
            'experiencing and how you feel about it.';

      case 'Surprise':
        return 'The model identified facial features associated '
            'with a surprised expression. Take a moment to '
            'notice what has your attention.';

      case 'Neutral':
        return 'The model identified facial features associated '
            'with a neutral expression. You can still check in '
            'with yourself, whatever you may be feeling.';

      default:
        return 'This result is an AI estimate of a facial '
            'expression. Only you can describe how you feel.';
    }
  }

  // ------------------------------------------------------------
  // MINDFUL SUGGESTION (unchanged)
  // ------------------------------------------------------------

  String get _suggestion {
    switch (emotion) {
      case 'Happy':
        return 'Pause and appreciate a moment in your day '
            'that feels meaningful to you.';

      case 'Sad':
        return 'Be kind to yourself. Try a comforting activity '
            'or talk to someone you trust if you need support.';

      case 'Angry':
        return 'If it feels helpful, pause and take a few '
            'comfortable, slow breaths before responding.';

      case 'Fear':
        return 'Notice your surroundings and gently focus on '
            'five things you can see around you.';

      case 'Disgust':
        return 'Take a moment to identify what is bothering '
            'you and consider what would help you feel comfortable.';

      case 'Surprise':
        return 'Give yourself a moment to process what happened '
            'before deciding what to do next.';

      case 'Neutral':
        return 'Take a short mindful pause and ask yourself '
            'what you need right now.';

      default:
        return 'Take a moment to check in with yourself '
            'and choose an activity that feels supportive.';
    }
  }

  // ------------------------------------------------------------
  // NORMALIZED CONFIDENCE (unchanged)
  // ------------------------------------------------------------

  double get _safeConfidence {
    if (!confidence.isFinite) return 0.0;
    return confidence.clamp(0.0, 1.0).toDouble();
  }

  int get _percentage => (_safeConfidence * 100).round();

  /// Plain-language label for the model score (display only).
  String get _confidenceLabel {
    if (_safeConfidence >= 0.8) return 'High';
    if (_safeConfidence >= 0.6) return 'Moderate';
    return 'Low';
  }

  String get _confidenceExplanation {
    if (_safeConfidence >= 0.8) {
      return 'The model was quite sure about this expression. '
          'It is still only an estimate.';
    }
    if (_safeConfidence >= 0.6) {
      return 'The model was fairly sure. Lighting and angle can '
          'change the result, so a retake may differ.';
    }
    return 'The model was not very sure. Try again with better '
        'lighting and a straight-on view of your face.';
  }

  // ------------------------------------------------------------
  // MAIN SCREEN
  // ------------------------------------------------------------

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
                          ? _buildWideBody(context, hPad)
                          : _buildNarrowBody(context, hPad, medium),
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

  // ------------------------------------------------------------
  // HEADER (same structure as CheckIn / Emotion screens)
  // ------------------------------------------------------------

  Widget _buildTopBar(BuildContext context, {required bool wide}) {
    return Row(
      children: [
        MouseRegion(
          cursor: SystemMouseCursors.click,
          child: Material(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            child: InkWell(
              onTap: () {
                if (Navigator.of(context).canPop()) {
                  Navigator.of(context).pop();
                }
              },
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
                'Emotion Result',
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
                  'Facial expression analysis',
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
          child: const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.auto_awesome_rounded, color: AppColors.mint, size: 15),
              SizedBox(width: 7),
              Text(
                'AI Estimate',
                style: TextStyle(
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

  // ------------------------------------------------------------
  // LAYOUTS
  // ------------------------------------------------------------

  /// Desktop: fixed left panel (result + actions) and scrolling right panel.
  Widget _buildWideBody(BuildContext context, double hPad) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 420 + hPad,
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
                  _buildResultCard(),
                  const SizedBox(height: 18),
                  _buildActions(context),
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
              physics: const BouncingScrollPhysics(),
              padding: EdgeInsets.fromLTRB(6, 6, hPad, 40),
              child: Column(
                children: [
                  _buildInsightCard(),
                  const SizedBox(height: 18),
                  _buildSuggestionCard(),
                  const SizedBox(height: 18),
                  _buildScoreCard(),
                  const SizedBox(height: 18),
                  _buildSupportCard(),
                  const SizedBox(height: 18),
                  _buildDisclaimer(),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  /// Mobile / tablet: single scrolling column.
  Widget _buildNarrowBody(BuildContext context, double hPad, bool medium) {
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
                _buildResultCard(),
                const SizedBox(height: 18),
                if (medium)
                  IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(child: _buildInsightCard()),
                        const SizedBox(width: 18),
                        Expanded(child: _buildSuggestionCard()),
                      ],
                    ),
                  )
                else ...[
                  _buildInsightCard(),
                  const SizedBox(height: 18),
                  _buildSuggestionCard(),
                ],
                const SizedBox(height: 18),
                _buildScoreCard(),
                const SizedBox(height: 18),
                _buildSupportCard(),
                const SizedBox(height: 18),
                _buildDisclaimer(),
                const SizedBox(height: 24),
                _buildActions(context),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ------------------------------------------------------------
  // INTRO
  // ------------------------------------------------------------

  Widget _buildIntro({required bool wide}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          wide ? 'Here is what\nwe noticed.' : 'Here is what we noticed.',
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
          'An AI estimate of your facial expression. '
              'Only you know how you really feel.',
          style: TextStyle(
            color: AppColors.navy.withValues(alpha: 0.6),
            fontSize: 14,
            height: 1.5,
          ),
        ),
      ],
    );
  }

  // ------------------------------------------------------------
  // RESULT CARD (hero)
  // ------------------------------------------------------------

  Widget _buildResultCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(22, 26, 22, 22),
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
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.face_rounded, color: AppColors.mint, size: 14),
                SizedBox(width: 6),
                Text(
                  'Facial emotion analysis',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          Container(
            width: 120,
            height: 120,
            decoration: BoxDecoration(
              color: _accent.withValues(alpha: 0.18),
              shape: BoxShape.circle,
              border: Border.all(
                color: _accent.withValues(alpha: 0.75),
                width: 2.2,
              ),
              boxShadow: [
                BoxShadow(
                  color: _accent.withValues(alpha: 0.25),
                  blurRadius: 26,
                  spreadRadius: 2,
                ),
              ],
            ),
            child: Center(
              child: Text(
                _emoji,
                style: const TextStyle(fontSize: 58, height: 1),
              ),
            ),
          ),
          const SizedBox(height: 20),
          Text(
            'Predicted expression',
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.65),
              fontSize: 12.5,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            emotion,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 32,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.6,
            ),
          ),
          const SizedBox(height: 24),
          Container(height: 1, color: Colors.white.withValues(alpha: 0.1)),
          const SizedBox(height: 18),
          Row(
            children: [
              Text(
                'Model confidence',
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.7),
                  fontSize: 12.5,
                ),
              ),
              const Spacer(),
              Container(
                padding:
                const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.mint.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  _confidenceLabel,
                  style: const TextStyle(
                    color: AppColors.mint,
                    fontSize: 10.5,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Text(
                '$_percentage%',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: LinearProgressIndicator(
              value: _safeConfidence,
              minHeight: 9,
              backgroundColor: Colors.white.withValues(alpha: 0.12),
              valueColor: const AlwaysStoppedAnimation<Color>(AppColors.mint),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'This score reflects the model prediction, '
                'not the certainty of your actual emotional state.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.6),
              fontSize: 11,
              height: 1.45,
            ),
          ),
        ],
      ),
    );
  }

  // ------------------------------------------------------------
  // CARD BLOCKS
  // ------------------------------------------------------------

  BoxDecoration get _cardDecoration => BoxDecoration(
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
  );

  Widget _cardHeader(IconData icon, String title, String subtitle) {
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
      ],
    );
  }

  Widget _infoCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required String text,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: _cardDecoration,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _cardHeader(icon, title, subtitle),
          const SizedBox(height: 14),
          Text(
            text,
            style: TextStyle(
              color: AppColors.navy.withValues(alpha: 0.72),
              fontSize: 13.5,
              height: 1.6,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInsightCard() {
    return _infoCard(
      icon: Icons.insights_rounded,
      title: 'What this may mean',
      subtitle: 'How the model read your expression.',
      text: _insight,
    );
  }

  Widget _buildSuggestionCard() {
    return _infoCard(
      icon: Icons.spa_rounded,
      title: 'Mindful suggestion',
      subtitle: 'One small thing you can try now.',
      text: _suggestion,
    );
  }

  Widget _buildScoreCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: _cardDecoration,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _cardHeader(
            Icons.analytics_outlined,
            'Reading your score',
            'What the confidence level tells you.',
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _scoreTile(
                  label: 'Expression',
                  value: '$_emoji $emotion',
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _scoreTile(
                  label: 'Confidence',
                  value: '$_percentage% · $_confidenceLabel',
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            _confidenceExplanation,
            style: TextStyle(
              color: AppColors.navy.withValues(alpha: 0.68),
              fontSize: 13,
              height: 1.55,
            ),
          ),
        ],
      ),
    );
  }

  Widget _scoreTile({required String label, required String value}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
      decoration: BoxDecoration(
        color: AppColors.lightMint.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.borderMint),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              value,
              style: const TextStyle(
                color: AppColors.navy,
                fontSize: 16,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.2,
              ),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              color: AppColors.navy.withValues(alpha: 0.55),
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSupportCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.lightMint.withValues(alpha: 0.58),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.borderMint),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: const BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.favorite_border_rounded,
              color: AppColors.mint,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'You are not alone',
                  style: TextStyle(
                    color: AppColors.navy,
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  'If you have been feeling low or overwhelmed for a while, '
                      'consider talking to a counselor, a friend or a family '
                      'member you trust.',
                  style: TextStyle(
                    color: AppColors.navy.withValues(alpha: 0.65),
                    fontSize: 12,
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

  // ------------------------------------------------------------
  // DISCLAIMER
  // ------------------------------------------------------------

  Widget _buildDisclaimer() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.borderMint),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.info_outline_rounded,
            color: AppColors.mint,
            size: 18,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'Emotion detection is an AI-based estimate, '
                  'not a medical diagnosis. Facial expressions '
                  'do not always reflect how someone feels.',
              style: TextStyle(
                color: AppColors.navy.withValues(alpha: 0.68),
                fontSize: 11.5,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ------------------------------------------------------------
  // ACTION BUTTONS (navigation unchanged)
  // ------------------------------------------------------------

  Widget _buildActions(BuildContext context) {
    return Column(
      children: [
        SizedBox(
          width: double.infinity,
          height: 56,
          child: ElevatedButton.icon(
            onPressed: () {
              // Return to EmotionScreen to capture another photo.
              Navigator.pop(context);
            },
            icon: const Icon(Icons.camera_alt_rounded, size: 20),
            label: const Text(
              'Analyze Again',
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.mint,
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(17),
              ),
            ),
          ),
        ),
        const SizedBox(height: 10),
        SizedBox(
          width: double.infinity,
          height: 52,
          child: OutlinedButton.icon(
            onPressed: () {
              // Return to EmotionScreen, then leave the feature.
              Navigator.pop(context);
              if (Navigator.of(context).canPop()) {
                Navigator.pop(context);
              }
            },
            icon: const Icon(Icons.check_rounded, size: 19),
            label: const Text(
              'Done',
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
            ),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.navy,
              backgroundColor: Colors.white,
              side: const BorderSide(color: AppColors.borderMint),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(17),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
