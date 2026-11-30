import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import 'anxiety_stress_screen.dart';
import 'depression_mood_screen.dart';
import 'student_wellbeing_screen.dart';
import 'general_wellbeing_screen.dart';
import 'phq9_screen.dart';
import 'gad7_screen.dart';
import 'who5_screen.dart';

// Same responsive breakpoints as the other MindMate screens.
const double _kTablet = 600;
const double _kDesktop = 900;

/// Simple data holder so the cards are defined once and laid out by the grid.
class _Assessment {
  final IconData icon;
  final String title;
  final String description;
  final String questions;
  final String duration;
  final Color iconColor;
  final Color backgroundColor;
  final WidgetBuilder builder;

  const _Assessment({
    required this.icon,
    required this.title,
    required this.description,
    required this.questions,
    required this.duration,
    required this.iconColor,
    required this.backgroundColor,
    required this.builder,
  });
}

class AssessmentsScreen extends StatelessWidget {
  const AssessmentsScreen({super.key});

  // ---------------------------------------------------------------------------
  // DATA
  // ---------------------------------------------------------------------------

  static final List<_Assessment> _validated = [
    _Assessment(
      icon: Icons.psychology_outlined,
      title: 'PHQ-9',
      description:
      'Patient Health Questionnaire for screening depressive symptoms.',
      questions: '9 questions',
      duration: '3 min',
      iconColor: const Color(0xFF6B7FD7),
      backgroundColor: const Color(0xFFF1F3FC),
      builder: (_) => const Phq9Screen(),
    ),
    _Assessment(
      icon: Icons.self_improvement_rounded,
      title: 'GAD-7',
      description:
      'Generalized Anxiety Disorder questionnaire for anxiety symptoms.',
      questions: '7 questions',
      duration: '3 min',
      iconColor: const Color(0xFFE29A45),
      backgroundColor: const Color(0xFFFFF5E9),
      builder: (_) => const Gad7Screen(),
    ),
    _Assessment(
      icon: Icons.favorite_outline_rounded,
      title: 'WHO-5',
      description:
      'World Health Organization questionnaire measuring general '
          'mental wellbeing.',
      questions: '5 questions',
      duration: '2 min',
      iconColor: AppColors.mint,
      backgroundColor: AppColors.lightMint,
      builder: (_) => const Who5Screen(),
    ),
  ];

  static final List<_Assessment> _wellbeing = [
    _Assessment(
      icon: Icons.psychology_outlined,
      title: 'Anxiety & Stress',
      description:
      'Explore your current levels of anxiety, stress and emotional '
          'pressure.',
      questions: '20 questions',
      duration: '5 min',
      iconColor: const Color(0xFF6B7FD7),
      backgroundColor: const Color(0xFFF1F3FC),
      builder: (_) => const AnxietyStressScreen(),
    ),
    _Assessment(
      icon: Icons.mood_outlined,
      title: 'Depression & Mood',
      description:
      'Reflect on your mood, motivation and emotional wellbeing.',
      questions: '20 questions',
      duration: '5 min',
      iconColor: const Color(0xFFE29A45),
      backgroundColor: const Color(0xFFFFF5E9),
      builder: (_) => const DepressionMoodScreen(),
    ),
    _Assessment(
      icon: Icons.school_outlined,
      title: 'Student Wellbeing',
      description: 'Explore study pressure, academic stress and burnout.',
      questions: '20 questions',
      duration: '5 min',
      iconColor: AppColors.mint,
      backgroundColor: AppColors.lightMint,
      builder: (_) => const StudentWellbeingScreen(),
    ),
    _Assessment(
      icon: Icons.favorite_outline_rounded,
      title: 'General Wellbeing',
      description:
      'Get a broader picture of your current emotional wellbeing.',
      questions: '20 questions',
      duration: '5 min',
      iconColor: const Color(0xFF5C8FA8),
      backgroundColor: const Color(0xFFEDF5F8),
      builder: (_) => const GeneralWellbeingScreen(),
    ),
  ];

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
                'Assessments',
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
                  'Check in with your wellbeing 🌿',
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

  /// Desktop: fixed left info panel + independently scrolling assessment grid.
  Widget _buildWideBody(BuildContext context, double hPad) {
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
                  _buildPrivacyNote(),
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
              child: _buildSections(context, columns: 2),
            ),
          ),
        ),
      ],
    );
  }

  /// Mobile: one column of cards. Tablet: two columns.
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
                _buildHeroCard(),
                const SizedBox(height: 24),
                _buildSections(context, columns: medium ? 2 : 1),
                const SizedBox(height: 18),
                _buildPrivacyNote(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Both assessment sections — shared by every layout.
  Widget _buildSections(BuildContext context, {required int columns}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeading(
          title: 'Validated Assessments',
          subtitle: 'Standardized mental wellbeing questionnaires',
          icon: Icons.verified_outlined,
        ),
        const SizedBox(height: 14),
        _buildGrid(context, _validated, columns),
        const SizedBox(height: 28),
        _buildSectionHeading(
          title: 'MindMate Wellbeing Assessments',
          subtitle: 'Additional topic-specific questionnaires',
          icon: Icons.spa_outlined,
        ),
        const SizedBox(height: 14),
        _buildGrid(context, _wellbeing, columns),
      ],
    );
  }

  /// Equal-height card grid built from rows, so it works inside scroll views.
  Widget _buildGrid(
      BuildContext context,
      List<_Assessment> items,
      int columns,
      ) {
    const gap = 14.0;
    final rows = <Widget>[];

    for (var i = 0; i < items.length; i += columns) {
      final cells = <Widget>[];

      for (var c = 0; c < columns; c++) {
        if (c > 0) cells.add(const SizedBox(width: gap));

        final index = i + c;
        cells.add(
          Expanded(
            child: index < items.length
                ? _buildAssessmentCard(context, items[index])
                : const SizedBox.shrink(),
          ),
        );
      }

      if (rows.isNotEmpty) rows.add(const SizedBox(height: gap));

      rows.add(
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: cells,
          ),
        ),
      );
    }

    return Column(children: rows);
  }

  // ---------------------------------------------------------------------------
  // INTRO
  // ---------------------------------------------------------------------------

  Widget _buildIntro({required bool wide}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          wide ? 'Choose an\nassessment.' : 'Choose an assessment.',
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
          'Select a topic to explore your current wellbeing.',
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
  // HERO CARD (dark gradient, same style as the other screens)
  // ---------------------------------------------------------------------------

  Widget _buildHeroCard() {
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
                  Icons.psychology_rounded,
                  color: AppColors.mint,
                  size: 26,
                ),
              ),
              const SizedBox(width: 14),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'YOUR WELLBEING',
                      style: TextStyle(
                        color: AppColors.mint,
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.4,
                      ),
                    ),
                    SizedBox(height: 5),
                    Text(
                      'MindMate Assessments',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 21,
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
            'Take a few minutes to understand how you have been feeling.',
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.65),
              fontSize: 12.5,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 18),
          _heroStep(
            Icons.touch_app_rounded,
            'Choose',
            'Pick a questionnaire that fits how you feel.',
          ),
          const SizedBox(height: 10),
          _heroStep(
            Icons.edit_note_rounded,
            'Answer',
            'Respond honestly. It only takes a few minutes.',
          ),
          const SizedBox(height: 10),
          _heroStep(
            Icons.insights_rounded,
            'Reflect',
            'Review your results and track your progress.',
          ),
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
  // SECTION HEADING
  // ---------------------------------------------------------------------------

  Widget _buildSectionHeading({
    required String title,
    required String subtitle,
    required IconData icon,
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
      ],
    );
  }

  // ---------------------------------------------------------------------------
  // ASSESSMENT CARD
  // ---------------------------------------------------------------------------

  Widget _buildAssessmentCard(BuildContext context, _Assessment item) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: item.builder),
            );
          },
          borderRadius: BorderRadius.circular(22),
          child: Ink(
            width: double.infinity,
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: AppColors.borderMint),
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
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    color: item.backgroundColor,
                    borderRadius: BorderRadius.circular(17),
                  ),
                  child: Icon(item.icon, color: item.iconColor, size: 27),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              item.title,
                              style: const TextStyle(
                                color: AppColors.navy,
                                fontSize: 15.5,
                                fontWeight: FontWeight.w800,
                                letterSpacing: -0.2,
                              ),
                            ),
                          ),
                          Icon(
                            Icons.arrow_forward_ios_rounded,
                            color: AppColors.navy.withValues(alpha: 0.35),
                            size: 13,
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        item.description,
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: AppColors.navy.withValues(alpha: 0.58),
                          fontSize: 12,
                          height: 1.45,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 7,
                        runSpacing: 7,
                        children: [
                          _buildInfoChip(
                            icon: Icons.quiz_outlined,
                            text: item.questions,
                          ),
                          _buildInfoChip(
                            icon: Icons.access_time_rounded,
                            text: item.duration,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInfoChip({required IconData icon, required String text}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.lightMint,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: AppColors.mint, size: 13),
          const SizedBox(width: 5),
          Text(
            text,
            style: const TextStyle(
              color: AppColors.navy,
              fontSize: 11,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // PRIVACY NOTE
  // ---------------------------------------------------------------------------

  Widget _buildPrivacyNote() {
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
            Icons.lock_outline_rounded,
            color: AppColors.mint,
            size: 19,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'Your assessment responses and results are securely saved '
                  'to your account.',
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
