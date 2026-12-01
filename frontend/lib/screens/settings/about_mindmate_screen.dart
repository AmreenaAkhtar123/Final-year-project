import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';

// Same breakpoints as the home and check-in screens.
const double _kTablet = 600;
const double _kDesktop = 900;

class AboutMindMateScreen extends StatelessWidget {
  const AboutMindMateScreen({super.key});

  static const Color _muted = Color(0xFF71808A);
  static const Color _navyLight = Color(0xFF29495A);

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

            // Number of columns for card grids.
            final cols = wide ? 4 : (medium ? 2 : 1);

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
                      child: _buildTopBar(context),
                    ),
                    Container(
                      height: 1.5,
                      margin: EdgeInsets.symmetric(horizontal: hPad),
                      decoration: BoxDecoration(
                        color: AppColors.mint.withValues(alpha: 0.55),
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                    Expanded(
                      child: ScrollConfiguration(
                        behavior: ScrollConfiguration.of(context).copyWith(
                          scrollbars: false,
                        ),
                        child: SingleChildScrollView(
                          physics: const BouncingScrollPhysics(),
                          padding: EdgeInsets.fromLTRB(hPad, 22, hPad, 40),
                          child: _buildBody(wide: wide, medium: medium, cols: cols),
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

  Widget _buildBody({
    required bool wide,
    required bool medium,
    required int cols,
  }) {
    const gap = SizedBox(height: 36);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildHero(wide: wide),
        gap,
        _buildPurposeAndProblem(twoCol: wide || medium),
        gap,
        _sectionHeading(
          'Everything in one place',
          'Tools designed to help you understand, reflect and take small '
              'steps towards better wellbeing.',
        ),
        const SizedBox(height: 18),
        _buildFeatures(cols),
        gap,
        _sectionHeading(
          'How it works',
          'Three simple steps, whenever you need them.',
        ),
        const SizedBox(height: 18),
        _buildJourney(horizontal: wide || medium),
        gap,
        _buildStudentSection(twoCol: wide || medium),
        gap,
        _sectionHeading(
          'Your safety and privacy',
          'Built so you can be honest without worrying.',
        ),
        const SizedBox(height: 18),
        _buildTrustCards(twoCol: wide || medium),
        gap,
        _sectionHeading(
          'Why we built it',
          'MindMate supports global goals for health, education and innovation.',
        ),
        const SizedBox(height: 18),
        _buildSdgs(cols: wide ? 3 : 1),
        gap,
        _buildDisclaimer(),
        const SizedBox(height: 32),
        _buildFooter(),
      ],
    );
  }

  // ==========================================================
  // SHARED BUILDING BLOCKS
  // ==========================================================

  Widget _buildTopBar(BuildContext context) {
    return Row(
      children: [
        MouseRegion(
          cursor: SystemMouseCursors.click,
          child: Material(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            child: InkWell(
              borderRadius: BorderRadius.circular(14),
              onTap: () => Navigator.pop(context),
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
        const Expanded(
          child: Text(
            'About MindMate',
            style: TextStyle(
              color: AppColors.navy,
              fontSize: 18,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.2,
            ),
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 9),
          decoration: BoxDecoration(
            color: AppColors.lightMint,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.borderMint),
          ),
          child: const Text(
            'v1.0.0',
            style: TextStyle(
              color: AppColors.navy,
              fontSize: 12,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
      ],
    );
  }

  /// White rounded card, same look as the check-in cards.
  Widget _card({
    required Widget child,
    EdgeInsets padding = const EdgeInsets.all(20),
    Color color = Colors.white,
  }) {
    return Container(
      width: double.infinity,
      padding: padding,
      decoration: BoxDecoration(
        color: color,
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

  Widget _iconBadge(IconData icon, {double size = 38, Color? bg}) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: bg ?? AppColors.lightMint,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Icon(icon, color: AppColors.mint, size: size * 0.52),
    );
  }

  Widget _sectionHeading(String title, [String? subtitle]) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            color: AppColors.navy,
            fontSize: 22,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.5,
            height: 1.2,
          ),
        ),
        if (subtitle != null) ...[
          const SizedBox(height: 6),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 620),
            child: Text(
              subtitle,
              style: TextStyle(
                color: AppColors.navy.withValues(alpha: 0.6),
                fontSize: 13.5,
                height: 1.55,
              ),
            ),
          ),
        ],
      ],
    );
  }

  /// Lays out [items] in rows of [cols] with equal heights.
  Widget _grid(List<Widget> items, int cols, {double gap = 16}) {
    if (cols <= 1) {
      return Column(
        children: [
          for (int i = 0; i < items.length; i++) ...[
            items[i],
            if (i != items.length - 1) SizedBox(height: gap),
          ],
        ],
      );
    }

    final rows = <Widget>[];
    for (int i = 0; i < items.length; i += cols) {
      final chunk = items.skip(i).take(cols).toList();
      rows.add(
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (int j = 0; j < cols; j++) ...[
                Expanded(child: j < chunk.length ? chunk[j] : const SizedBox()),
                if (j != cols - 1) SizedBox(width: gap),
              ],
            ],
          ),
        ),
      );
      if (i + cols < items.length) rows.add(SizedBox(height: gap));
    }
    return Column(children: rows);
  }

  // ==========================================================
  // HERO
  // ==========================================================

  Widget _buildHero({required bool wide}) {
    final logo = Container(
      width: wide ? 84 : 66,
      height: wide ? 84 : 66,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Image.asset('assets/images/logo1.png', fit: BoxFit.contain),
    );

    final text = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Understand yourself.\nTake care of your wellbeing.',
          style: TextStyle(
            color: Colors.white,
            fontSize: wide ? 34 : 24,
            height: 1.18,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.8,
          ),
        ),
        const SizedBox(height: 12),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: Text(
            'MindMate is a supportive space for self-reflection, emotional '
                'awareness and healthier everyday habits, made for students.',
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.72),
              fontSize: wide ? 14.5 : 13,
              height: 1.6,
            ),
          ),
        ),
        const SizedBox(height: 18),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: const [
            _HeroChip(Icons.devices_rounded, 'Web and mobile'),
            _HeroChip(Icons.lock_outline_rounded, 'Private'),
            _HeroChip(Icons.school_outlined, 'Student-focused'),
          ],
        ),
      ],
    );

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(wide ? 34 : 22),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.navy, _navyLight],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(wide ? 30 : 26),
        boxShadow: [
          BoxShadow(
            color: AppColors.navy.withValues(alpha: 0.16),
            blurRadius: 26,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: ClipRRect(
        child: Stack(
          children: [
            Positioned(
              right: -40,
              top: -60,
              child: Container(
                width: 190,
                height: 190,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.06),
                    width: 28,
                  ),
                ),
              ),
            ),
            Positioned(
              right: 50,
              bottom: -70,
              child: Container(
                width: 130,
                height: 130,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.mint.withValues(alpha: 0.10),
                ),
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    logo,
                    const SizedBox(width: 16),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'MindMate',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 26,
                              fontWeight: FontWeight.w900,
                              letterSpacing: -0.8,
                            ),
                          ),
                          SizedBox(height: 4),
                          Text(
                            'Your wellbeing companion',
                            style: TextStyle(
                              color: Color(0xFFD1DED9),
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                SizedBox(height: wide ? 30 : 24),
                text,
              ],
            ),
          ],
        ),
      ),
    );
  }

  // ==========================================================
  // PURPOSE + PROBLEM
  // ==========================================================

  Widget _buildPurposeAndProblem({required bool twoCol}) {
    final purpose = _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _cardTitle(Icons.flag_outlined, 'Our purpose'),
          const SizedBox(height: 14),
          _bodyText(
            'MindMate helps students notice how they feel, understand what '
                'affects their mood and take early, gentle action. It brings '
                'daily check-ins, supportive conversations and guided '
                'activities into one accessible app.',
          ),
        ],
      ),
    );

    final problem = _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _cardTitle(Icons.lightbulb_outline_rounded, 'Why students need it'),
          const SizedBox(height: 14),
          _bodyText(
            'Exam pressure, heavy workloads and personal challenges are '
                'common in student life, yet many students never reach out '
                'because of stigma, privacy worries or limited access to '
                'counselling. Early signs of stress are easy to miss.',
          ),
        ],
      ),
    );

    return _grid([purpose, problem], twoCol ? 2 : 1, gap: 18);
  }

  Widget _cardTitle(IconData icon, String title) {
    return Row(
      children: [
        _iconBadge(icon),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            title,
            style: const TextStyle(
              color: AppColors.navy,
              fontSize: 16.5,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.2,
            ),
          ),
        ),
      ],
    );
  }

  Widget _bodyText(String text) {
    return Text(
      text,
      style: TextStyle(
        color: AppColors.navy.withValues(alpha: 0.65),
        fontSize: 13.5,
        height: 1.65,
      ),
    );
  }

  // ==========================================================
  // FEATURES
  // ==========================================================

  Widget _buildFeatures(int cols) {
    const features = <(IconData, String, String)>[
      (
      Icons.favorite_outline_rounded,
      'Mood check-ins',
      'Reflect on your feelings and record how you are doing each day.',
      ),
      (
      Icons.psychology_outlined,
      'Emotion recognition',
      'Explore emotions through text, voice and facial input.',
      ),
      (
      Icons.chat_bubble_outline_rounded,
      'AI chat',
      'Talk through your thoughts in a supportive conversation.',
      ),
      (
      Icons.assignment_outlined,
      'Assessments',
      'Complete structured wellbeing assessments.',
      ),
      (
      Icons.spa_outlined,
      'Guided exercises',
      'Try breathing, grounding and relaxation activities.',
      ),
      (
      Icons.insights_outlined,
      'Insights and progress',
      'Review your mood patterns and wellbeing activity over time.',
      ),
      (
      Icons.notifications_none_rounded,
      'Reminders',
      'Get gentle nudges for check-ins and wellbeing activities.',
      ),
      (
      Icons.health_and_safety_outlined,
      'Safety support',
      'Find support quickly if your check-in suggests you may be struggling.',
      ),
    ];

    return _grid(
      [
        for (final f in features)
          _card(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _iconBadge(f.$1, size: 42),
                const SizedBox(height: 14),
                Text(
                  f.$2,
                  style: const TextStyle(
                    color: AppColors.navy,
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  f.$3,
                  style: const TextStyle(
                    color: _muted,
                    fontSize: 12.5,
                    height: 1.55,
                  ),
                ),
              ],
            ),
          ),
      ],
      cols,
    );
  }

  // ==========================================================
  // JOURNEY
  // ==========================================================

  Widget _buildJourney({required bool horizontal}) {
    const steps = <(IconData, String, String)>[
      (
      Icons.favorite_outline_rounded,
      'Check in',
      'Take a moment to reflect on your mood and feelings.',
      ),
      (
      Icons.explore_outlined,
      'Explore',
      'Discover exercises, assessments and tools that suit your needs.',
      ),
      (
      Icons.insights_outlined,
      'Reflect',
      'Use your activity and insights to understand your experiences.',
      ),
    ];

    Widget step(int i) {
      return _card(
        padding: const EdgeInsets.all(18),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: AppColors.mint,
                borderRadius: BorderRadius.circular(14),
              ),
              alignment: Alignment.center,
              child: Text(
                '${i + 1}',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(steps[i].$1, color: AppColors.mint, size: 18),
                      const SizedBox(width: 7),
                      Text(
                        steps[i].$2,
                        style: const TextStyle(
                          color: AppColors.navy,
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    steps[i].$3,
                    style: const TextStyle(
                      color: _muted,
                      fontSize: 12.5,
                      height: 1.55,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }

    return _grid(
      [for (int i = 0; i < steps.length; i++) step(i)],
      horizontal ? 3 : 1,
    );
  }

  // ==========================================================
  // STUDENT WELLBEING
  // ==========================================================

  Widget _buildStudentSection({required bool twoCol}) {
    const topics = [
      'Academic pressure',
      'Exam stress',
      'Burnout',
      'Difficulty focusing',
      'Emotional overload',
    ];

    final info = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Made with student life in mind',
          style: TextStyle(
            color: AppColors.navy,
            fontSize: 20,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.4,
          ),
        ),
        const SizedBox(height: 10),
        Text(
          'MindMate includes student-focused support for the experiences '
              'that come with studying. Turn on Student Mode in Wellbeing '
              'Preferences to see these tools.',
          style: TextStyle(
            color: AppColors.navy.withValues(alpha: 0.65),
            fontSize: 13.5,
            height: 1.6,
          ),
        ),
      ],
    );

    final chips = Wrap(
      spacing: 9,
      runSpacing: 10,
      children: [
        for (final t in topics)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: AppColors.borderMint),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.check_rounded,
                    color: AppColors.mint, size: 15),
                const SizedBox(width: 5),
                Text(
                  t,
                  style: const TextStyle(
                    color: AppColors.navy,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
      ],
    );

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.lightMint,
        borderRadius: BorderRadius.circular(26),
        border: Border.all(color: AppColors.borderMint),
      ),
      child: twoCol
          ? Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          _iconBadge(Icons.school_outlined, size: 56, bg: Colors.white),
          const SizedBox(width: 20),
          Expanded(flex: 5, child: info),
          const SizedBox(width: 24),
          Expanded(flex: 5, child: chips),
        ],
      )
          : Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _iconBadge(Icons.school_outlined, size: 48, bg: Colors.white),
          const SizedBox(height: 14),
          info,
          const SizedBox(height: 16),
          chips,
        ],
      ),
    );
  }

  // ==========================================================
  // SAFETY AND PRIVACY
  // ==========================================================

  Widget _buildTrustCards({required bool twoCol}) {
    final privacy = _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _cardTitle(Icons.lock_outline_rounded, 'Private by design'),
          const SizedBox(height: 14),
          _bodyText(
            'Your check-ins, reflections and activity are personal. '
                'MindMate handles your emotional data securely and keeps it '
                'private to your account.',
          ),
        ],
      ),
    );

    final safety = _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _cardTitle(
              Icons.health_and_safety_outlined, 'Support when it matters'),
          const SizedBox(height: 14),
          _bodyText(
            'If your check-in suggests you may be going through something '
                'serious, MindMate points you to safety support straight away '
                'and encourages you to reach out to someone you trust or a '
                'professional.',
          ),
        ],
      ),
    );

    return _grid([privacy, safety], twoCol ? 2 : 1, gap: 18);
  }

  // ==========================================================
  // SDGs
  // ==========================================================

  Widget _buildSdgs({required int cols}) {
    const goals = <(String, String, String)>[
      (
      'SDG 3',
      'Good health and well-being',
      'Early awareness of stress and anxiety, and easier access to '
          'emotional support.',
      ),
      (
      'SDG 4',
      'Quality education',
      'Emotional wellbeing helps students concentrate, learn and '
          'cope with academic pressure.',
      ),
      (
      'SDG 9',
      'Industry, innovation and infrastructure',
      'AI-based tools that institutions can adopt to support students '
          'at scale.',
      ),
    ];

    return _grid(
      [
        for (final g in goals)
          _card(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding:
                  const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
                  decoration: BoxDecoration(
                    color: AppColors.lightMint,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    g.$1,
                    style: const TextStyle(
                      color: AppColors.navy,
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  g.$2,
                  style: const TextStyle(
                    color: AppColors.navy,
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    height: 1.3,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  g.$3,
                  style: const TextStyle(
                    color: _muted,
                    fontSize: 12.5,
                    height: 1.55,
                  ),
                ),
              ],
            ),
          ),
      ],
      cols,
    );
  }

  // ==========================================================
  // DISCLAIMER + FOOTER
  // ==========================================================

  Widget _buildDisclaimer() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.borderMint),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.info_outline_rounded,
              color: AppColors.mint, size: 22),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'A helpful reminder',
                  style: TextStyle(
                    color: AppColors.navy,
                    fontSize: 13.5,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'MindMate supports self-reflection and everyday wellbeing. '
                      'Emotion recognition and assessment results are not '
                      'medical diagnoses and do not replace professional medical '
                      'or psychological care. Contact a qualified health '
                      'professional when you need additional support.',
                  style: TextStyle(color: _muted, fontSize: 12, height: 1.65),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFooter() {
    return Center(
      child: Column(
        children: [
          Image.asset(
            'assets/images/logo1.png',
            width: 40,
            height: 34,
            fit: BoxFit.contain,
          ),
          const SizedBox(height: 9),
          const Text(
            'MindMate',
            style: TextStyle(
              color: AppColors.navy,
              fontSize: 15,
              fontWeight: FontWeight.w900,
              letterSpacing: 0.2,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Your wellbeing companion',
            style: TextStyle(color: _muted, fontSize: 11.5),
          ),
          const SizedBox(height: 12),
          Container(
            width: 28,
            height: 2,
            decoration: BoxDecoration(
              color: AppColors.mint,
              borderRadius: BorderRadius.circular(5),
            ),
          ),
          const SizedBox(height: 10),
          const Text(
            'Version 1.0.0',
            style: TextStyle(
              color: _muted,
              fontSize: 10.5,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _HeroChip extends StatelessWidget {
  final IconData icon;
  final String label;

  const _HeroChip(this.icon, this.label);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withValues(alpha: 0.16)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: AppColors.mint, size: 15),
          const SizedBox(width: 6),
          Text(
            label,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
