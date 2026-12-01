import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import '../safety_support_screen.dart';

// Same breakpoints as the check-in and home screens.
const double _kTablet = 600;
const double _kDesktop = 900;

// ==========================================================
// DATA MODELS
// ==========================================================

class _Faq {
  final IconData icon;
  final String question;
  final String answer;

  const _Faq(this.icon, this.question, this.answer);
}

class _FaqCategory {
  final String title;
  final String subtitle;
  final IconData icon;
  final List<_Faq> items;

  const _FaqCategory({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.items,
  });
}

const List<_FaqCategory> _categories = [
  _FaqCategory(
    title: 'Getting started',
    subtitle: 'A few things to help you get comfortable with MindMate.',
    icon: Icons.rocket_launch_outlined,
    items: [
      _Faq(
        Icons.auto_awesome_outlined,
        'How does MindMate work?',
        'MindMate brings together check-ins, guided exercises, reflections '
            'and wellbeing insights to help you understand how you are feeling '
            'and build healthier everyday habits. It is designed with '
            'students in mind, including everyday pressures like studies, '
            'exams and burnout.',
      ),
      _Faq(
        Icons.dashboard_outlined,
        'What can I do on the Home screen?',
        'The Home screen gives you quick access to your daily check-in, '
            'mental wellbeing tools, guided exercises and weekly progress. '
            'Student Wellbeing is also available when Student Mode is enabled.',
      ),
      _Faq(
        Icons.person_outline_rounded,
        'Do I need to complete everything?',
        'No. You can explore MindMate at your own pace. You can use '
            'check-ins, exercises, reflections and other tools independently, '
            'depending on what feels useful to you.',
      ),
      _Faq(
        Icons.account_circle_outlined,
        'Can I update my profile information?',
        'Yes. Open your Profile and go to Personal Information. You can '
            'update the information available there, including your profile '
            'photo and other personal details.',
      ),
    ],
  ),
  _FaqCategory(
    title: 'Wellbeing tools',
    subtitle: 'Learn more about check-ins, exercises and insights.',
    icon: Icons.spa_outlined,
    items: [
      _Faq(
        Icons.favorite_border_rounded,
        'What is a daily check-in?',
        'A check-in gives you a simple way to pause and reflect on how you '
            'are feeling. You choose your overall mood, intensity, emotions, '
            'energy, sleep quality and what influenced your mood. Your '
            'responses can help you notice patterns over time.',
      ),
      _Faq(
        Icons.psychology_outlined,
        'What is the MindMate Insight after a check-in?',
        'After you complete a check-in, MindMate can show a short AI-generated '
            'insight with the main emotion it noticed, a brief summary and a '
            'few things you can try. If the insight is unavailable, your '
            'check-in is still saved.',
      ),
      _Faq(
        Icons.spa_outlined,
        'What are the MindMate exercises?',
        'MindMate exercises are short guided activities designed for '
            'different moments, such as stress, exam pressure, difficult '
            'thoughts, sleep, self-compassion and emotional reset.',
      ),
      _Faq(
        Icons.timer_outlined,
        'How long do the exercises take?',
        'Exercise lengths vary. Some are designed as quick one-minute '
            'resets, while others give you more time for breathing, '
            'reflection or guided relaxation.',
      ),
      _Faq(
        Icons.insights_outlined,
        'What are wellbeing insights?',
        'Insights help you look back at your check-ins and wellbeing '
            'activity so you can notice changes and patterns. They are '
            'intended for personal reflection rather than clinical assessment.',
      ),
      _Faq(
        Icons.assessment_outlined,
        'Are the wellbeing scores medical diagnoses?',
        'No. MindMate scores are designed for personal reflection and are '
            'not medical or clinical diagnoses. If you have concerns about '
            'your wellbeing, consider speaking with a qualified health '
            'professional.',
      ),
      _Faq(
        Icons.trending_up_rounded,
        'How does my progress work?',
        'Your progress brings together activity such as check-ins and '
            'wellbeing exercises. It is meant to help you understand your own '
            'consistency and habits rather than measure your mental health in '
            'a clinical way.',
      ),
    ],
  ),
  _FaqCategory(
    title: 'Account & settings',
    subtitle: 'Manage your account and customize your experience.',
    icon: Icons.settings_outlined,
    items: [
      _Faq(
        Icons.lock_outline_rounded,
        'Can I change my password?',
        'Yes. Open Profile, go to Password & Security, and use the password '
            'settings available there to update your account password.',
      ),
      _Faq(
        Icons.tune_rounded,
        'Can I change my wellbeing preferences?',
        'Yes. Wellbeing Preferences lets you adjust available reminder and '
            'personalization options. You can also enable or disable Student '
            'Mode to control whether Student Wellbeing appears in your app '
            'navigation.',
      ),
    ],
  ),
  _FaqCategory(
    title: 'Privacy',
    subtitle: 'How MindMate treats your personal information.',
    icon: Icons.shield_outlined,
    items: [
      _Faq(
        Icons.lock_person_outlined,
        'Is my check-in private?',
        'MindMate is built to keep your emotional data secure and private. '
            'Your check-ins are tied to your account and are only used to '
            'provide your own history, progress and insights.',
      ),
      _Faq(
        Icons.visibility_off_outlined,
        'Will other students see what I write?',
        'No. Your reflections and check-ins are personal to you and are not '
            'shown to other students.',
      ),
    ],
  ),
  _FaqCategory(
    title: 'Safety & support',
    subtitle: 'Important information if you need additional support.',
    icon: Icons.health_and_safety_outlined,
    items: [
      _Faq(
        Icons.warning_amber_rounded,
        'Where can I get urgent help?',
        'If you feel that you may be in immediate danger or need urgent '
            'support, open the Safety & Support section for guidance and '
            'contact your local emergency services or a trusted person right '
            'away.',
      ),
      _Faq(
        Icons.notifications_active_outlined,
        'What happens if my check-in shows I may need support?',
        'If MindMate detects signs that you may be going through something '
            'serious, it opens the Safety & Support screen straight after '
            'your check-in so you can see guidance and support options '
            'first.',
      ),
      _Faq(
        Icons.people_outline_rounded,
        'Can MindMate replace a mental health professional?',
        'No. MindMate is a wellbeing support tool and is not a replacement '
            'for a qualified mental health professional, doctor or emergency '
            'service.',
      ),
      _Faq(
        Icons.phone_in_talk_outlined,
        'What should I do if I need someone to talk to?',
        'Consider reaching out to someone you trust, such as a friend, '
            'family member, teacher or qualified professional. You can also '
            'open Safety & Support in MindMate for additional guidance.',
      ),
      _Faq(
        Icons.self_improvement_outlined,
        'What if an exercise does not feel helpful?',
        'You do not need to continue an exercise that does not feel right '
            'for you. You can stop, try another exercise, or take a break and '
            'consider talking with someone you trust.',
      ),
    ],
  ),
];

// ==========================================================
// SCREEN
// ==========================================================

class HelpSupportScreen extends StatefulWidget {
  const HelpSupportScreen({super.key});

  @override
  State<HelpSupportScreen> createState() => _HelpSupportScreenState();
}

class _HelpSupportScreenState extends State<HelpSupportScreen> {
  final TextEditingController _searchController = TextEditingController();

  String _query = '';
  int _selectedCategory = -1; // -1 = all topics

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  // ==========================================================
  // FILTERING
  // ==========================================================

  int get _totalFaqs =>
      _categories.fold(0, (sum, c) => sum + c.items.length);

  /// Categories after applying the topic filter and the search text.
  List<_FaqCategory> get _visibleCategories {
    final q = _query.trim().toLowerCase();
    final result = <_FaqCategory>[];

    for (var i = 0; i < _categories.length; i++) {
      if (_selectedCategory != -1 && _selectedCategory != i) continue;

      final category = _categories[i];
      final items = q.isEmpty
          ? category.items
          : category.items
          .where((f) =>
      f.question.toLowerCase().contains(q) ||
          f.answer.toLowerCase().contains(q))
          .toList();

      if (items.isEmpty) continue;

      result.add(_FaqCategory(
        title: category.title,
        subtitle: category.subtitle,
        icon: category.icon,
        items: items,
      ));
    }

    return result;
  }

  void _openSafetySupport() {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const SafetySupportScreen()),
    );
  }

  // ==========================================================
  // TOP BAR
  // ==========================================================

  Widget _buildTopBar() {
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
        const Expanded(
          child: Text(
            'Help & Support',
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
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.help_outline_rounded,
                color: AppColors.mint,
                size: 15,
              ),
              const SizedBox(width: 7),
              Text(
                '$_totalFaqs answers',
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

  // ==========================================================
  // HERO
  // ==========================================================

  Widget _buildHero({required bool wide}) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(wide ? 24 : 20),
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
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          Positioned(
            right: -60,
            top: -70,
            child: Container(
              width: 160,
              height: 160,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.mint.withValues(alpha: 0.10),
              ),
            ),
          ),
          Positioned(
            left: -80,
            bottom: -90,
            child: Container(
              width: 160,
              height: 160,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: AppColors.mint.withValues(alpha: 0.08),
                  width: 18,
                ),
              ),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: AppColors.mint,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Icon(
                  Icons.chat_bubble_outline_rounded,
                  color: Colors.white,
                  size: 26,
                ),
              ),
              SizedBox(height: wide ? 22 : 18),
              Text(
                'Need a little help?',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: wide ? 28 : 24,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.6,
                  height: 1.15,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Find simple answers about MindMate and the tools '
                    'available to you.',
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.70),
                  fontSize: 13.5,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 16),
              Container(
                padding:
                const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.09),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.lightbulb_outline_rounded,
                      color: AppColors.mint,
                      size: 16,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Search or browse the topics',
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.9),
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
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

  // ==========================================================
  // SEARCH + TOPIC FILTERS
  // ==========================================================

  Widget _buildSearchField() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.borderMint),
        boxShadow: [
          BoxShadow(
            color: AppColors.navy.withValues(alpha: 0.03),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: TextField(
        controller: _searchController,
        onChanged: (value) => setState(() => _query = value),
        textInputAction: TextInputAction.search,
        style: const TextStyle(
          color: AppColors.navy,
          fontSize: 14.5,
        ),
        decoration: InputDecoration(
          hintText: 'Search help topics...',
          hintStyle: TextStyle(
            color: AppColors.navy.withValues(alpha: 0.38),
            fontSize: 14,
          ),
          prefixIcon: const Icon(
            Icons.search_rounded,
            color: AppColors.mint,
            size: 22,
          ),
          suffixIcon: _query.isEmpty
              ? null
              : IconButton(
            tooltip: 'Clear',
            icon: Icon(
              Icons.close_rounded,
              color: AppColors.navy.withValues(alpha: 0.5),
              size: 20,
            ),
            onPressed: () {
              _searchController.clear();
              setState(() => _query = '');
            },
          ),
          border: InputBorder.none,
          contentPadding:
          const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        ),
      ),
    );
  }

  Widget _topicChip(String label, IconData icon, bool selected,
      VoidCallback onTap) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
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
              Icon(
                icon,
                size: 16,
                color: selected
                    ? AppColors.mint
                    : AppColors.navy.withValues(alpha: 0.5),
              ),
              const SizedBox(width: 7),
              Text(
                label,
                style: TextStyle(
                  color: selected
                      ? AppColors.navy
                      : AppColors.navy.withValues(alpha: 0.65),
                  fontSize: 12.5,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _topicChips() {
    return [
      _topicChip(
        'All topics',
        Icons.apps_rounded,
        _selectedCategory == -1,
            () => setState(() => _selectedCategory = -1),
      ),
      for (var i = 0; i < _categories.length; i++)
        _topicChip(
          _categories[i].title,
          _categories[i].icon,
          _selectedCategory == i,
              () => setState(() => _selectedCategory = i),
        ),
    ];
  }

  /// Wrapped chips for the desktop side panel.
  Widget _buildTopicsWrap() {
    return Wrap(
      spacing: 9,
      runSpacing: 10,
      children: _topicChips(),
    );
  }

  /// Horizontally scrolling chips for mobile / tablet.
  Widget _buildTopicsScroller(double hPad) {
    final chips = _topicChips();

    return SizedBox(
      height: 44,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        padding: EdgeInsets.symmetric(horizontal: hPad),
        itemCount: chips.length,
        separatorBuilder: (_, __) => const SizedBox(width: 9),
        itemBuilder: (_, i) => Center(child: chips[i]),
      ),
    );
  }

  // ==========================================================
  // FAQ
  // ==========================================================

  Widget _buildSectionHeader(_FaqCategory category) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12, top: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: AppColors.lightMint,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(category.icon, color: AppColors.mint, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  category.title,
                  style: const TextStyle(
                    color: AppColors.navy,
                    fontSize: 16.5,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.2,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  category.subtitle,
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
      ),
    );
  }

  Widget _buildFaq(_Faq faq) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.borderMint),
        boxShadow: [
          BoxShadow(
            color: AppColors.navy.withValues(alpha: 0.03),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Theme(
        data: Theme.of(context).copyWith(
          dividerColor: Colors.transparent,
          splashColor: AppColors.lightMint,
          highlightColor: AppColors.lightMint.withValues(alpha: 0.45),
        ),
        child: ExpansionTile(
          key: PageStorageKey<String>(faq.question),
          tilePadding: const EdgeInsets.fromLTRB(16, 6, 14, 6),
          childrenPadding: const EdgeInsets.fromLTRB(70, 0, 18, 18),
          iconColor: AppColors.mint,
          collapsedIconColor: AppColors.navy.withValues(alpha: 0.45),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          collapsedShape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          leading: Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: AppColors.lightMint,
              borderRadius: BorderRadius.circular(13),
              border: Border.all(color: AppColors.borderMint),
            ),
            child: Icon(faq.icon, color: AppColors.mint, size: 20),
          ),
          title: Text(
            faq.question,
            style: const TextStyle(
              color: AppColors.navy,
              fontSize: 14,
              height: 1.3,
              fontWeight: FontWeight.w800,
            ),
          ),
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                faq.answer,
                style: TextStyle(
                  color: AppColors.navy.withValues(alpha: 0.65),
                  fontSize: 13.5,
                  height: 1.55,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 38),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.borderMint),
      ),
      child: Column(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: const BoxDecoration(
              color: AppColors.lightMint,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.search_off_rounded,
              color: AppColors.mint,
              size: 28,
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'No matching topics',
            style: TextStyle(
              color: AppColors.navy,
              fontSize: 16,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Try a different word, or clear the search to browse everything.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: AppColors.navy.withValues(alpha: 0.55),
              fontSize: 13,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 16),
          TextButton(
            onPressed: () {
              _searchController.clear();
              setState(() {
                _query = '';
                _selectedCategory = -1;
              });
            },
            child: const Text(
              'Clear search',
              style: TextStyle(
                color: AppColors.mint,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildFaqSections() {
    final visible = _visibleCategories;

    if (visible.isEmpty) {
      return [_buildEmptyState()];
    }

    final widgets = <Widget>[];

    for (var i = 0; i < visible.length; i++) {
      final category = visible[i];

      widgets.add(_buildSectionHeader(category));
      widgets.addAll(category.items.map(_buildFaq));

      if (i != visible.length - 1) {
        widgets.add(const SizedBox(height: 14));
      }
    }

    return widgets;
  }

  // ==========================================================
  // URGENT HELP + SUPPORT CARDS
  // ==========================================================

  Widget _buildUrgentCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.red.withValues(alpha: 0.25)),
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
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: Colors.red.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.favorite_rounded,
                  color: Colors.red,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Need urgent support?',
                      style: TextStyle(
                        color: AppColors.navy,
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.2,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      'If you may be in immediate danger, contact your local '
                          'emergency services or someone you trust right away.',
                      style: TextStyle(
                        color: AppColors.navy.withValues(alpha: 0.6),
                        fontSize: 12.5,
                        height: 1.5,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            height: 50,
            child: ElevatedButton.icon(
              onPressed: _openSafetySupport,
              icon: const Icon(Icons.health_and_safety_outlined, size: 20),
              label: const Text(
                'Open Safety & Support',
                style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w800),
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
        ],
      ),
    );
  }

  Widget _buildSupportCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.lightMint.withValues(alpha: 0.65),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.borderMint),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.borderMint),
            ),
            child: const Icon(
              Icons.support_agent_outlined,
              color: AppColors.mint,
              size: 21,
            ),
          ),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Need more help?',
                  style: TextStyle(
                    color: AppColors.navy,
                    fontSize: 14.5,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'For additional guidance, explore the Safety & Support '
                      'section in MindMate or consider reaching out to someone '
                      'you trust.',
                  style: TextStyle(
                    color: AppColors.navy.withValues(alpha: 0.6),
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

  Widget _buildDisclaimer() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 1),
          child: Icon(
            Icons.info_outline_rounded,
            color: AppColors.navy.withValues(alpha: 0.38),
            size: 14,
          ),
        ),
        const SizedBox(width: 6),
        Flexible(
          child: Text(
            'MindMate supports wellbeing and is not a medical service.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: AppColors.navy.withValues(alpha: 0.45),
              fontSize: 11.5,
              height: 1.4,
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
                      child: _buildTopBar(),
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

  /// Desktop: fixed left panel (hero, search, topics, urgent help) and an
  /// independently scrolling FAQ list.
  Widget _buildWideBody(double hPad) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 400 + hPad,
          child: ScrollConfiguration(
            behavior:
            ScrollConfiguration.of(context).copyWith(scrollbars: false),
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(hPad, 6, 22, 32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildHero(wide: true),
                  const SizedBox(height: 20),
                  _buildSearchField(),
                  const SizedBox(height: 18),
                  _buildTopicsWrap(),
                  const SizedBox(height: 22),
                  _buildUrgentCard(),
                  const SizedBox(height: 18),
                  _buildDisclaimer(),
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
                  ..._buildFaqSections(),
                  const SizedBox(height: 22),
                  _buildSupportCard(),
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
        padding: const EdgeInsets.only(top: 4, bottom: 36),
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 820),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: hPad),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildHero(wide: false),
                      const SizedBox(height: 18),
                      _buildSearchField(),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                _buildTopicsScroller(hPad),
                const SizedBox(height: 20),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: hPad),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ..._buildFaqSections(),
                      const SizedBox(height: 22),
                      _buildUrgentCard(),
                      const SizedBox(height: 14),
                      _buildSupportCard(),
                      const SizedBox(height: 18),
                      _buildDisclaimer(),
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
}
