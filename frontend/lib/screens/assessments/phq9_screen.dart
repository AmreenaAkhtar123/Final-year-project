
import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import '../../core/services/assessment_service.dart';
import '../safety_support_screen.dart';

const double _kTablet = 600;
const double _kDesktop = 900;

class Phq9Screen extends StatefulWidget {
  const Phq9Screen({super.key});

  @override
  State<Phq9Screen> createState() => _Phq9ScreenState();
}

class _Phq9ScreenState extends State<Phq9Screen> {
  int _currentQuestion = 0;
  bool _isSaving = false;

  final List<int?> _answers = List<int?>.filled(9, null);

  final List<String> _questions = [
    'Little interest or pleasure in doing things?',
    'Feeling down, depressed, or hopeless?',
    'Trouble falling or staying asleep, or sleeping too much?',
    'Feeling tired or having little energy?',
    'Poor appetite or overeating?',
    'Feeling bad about yourself — or that you are a failure or have let yourself or your family down?',
    'Trouble concentrating on things, such as reading or watching television?',
    'Moving or speaking so slowly that other people could have noticed? Or the opposite — being so fidgety or restless that you have been moving around more than usual?',
    'Thoughts that you would be better off dead or of hurting yourself in some way?',
  ];

  final List<String> _options = [
    'Not at all',
    'Several days',
    'More than half the days',
    'Nearly every day',
  ];

  // ---------------------------------------------------------------------------
  // ASSESSMENT LOGIC
  // ---------------------------------------------------------------------------

  void _selectAnswer(int index) {
    if (_isSaving) return;

    setState(() {
      _answers[_currentQuestion] = index;
    });
  }

  void _nextQuestion() {
    if (_isSaving) return;

    if (_answers[_currentQuestion] == null) {
      _showMessage('Please select an answer first.');
      return;
    }

    if (_currentQuestion < _questions.length - 1) {
      setState(() {
        _currentQuestion++;
      });
    } else {
      _showResult();
    }
  }

  void _previousQuestion() {
    if (_isSaving || _currentQuestion == 0) return;

    setState(() {
      _currentQuestion--;
    });
  }

  bool _canJumpTo(int index) {
    for (var i = 0; i < index; i++) {
      if (_answers[i] == null) return false;
    }

    return true;
  }

  void _jumpTo(int index) {
    if (_isSaving || !_canJumpTo(index)) return;

    setState(() {
      _currentQuestion = index;
    });
  }

  String _getResultLevel(int score) {
    if (score <= 4) return 'Minimal';
    if (score <= 9) return 'Mild';
    if (score <= 14) return 'Moderate';
    if (score <= 19) return 'Moderately Severe';
    return 'Severe';
  }

  Future<void> _showResult() async {
    if (_isSaving) return;

    final answers = _answers.map((answer) => answer!).toList();
    final score = answers.reduce((a, b) => a + b);
    final level = _getResultLevel(score);

    setState(() {
      _isSaving = true;
    });

    try {
      final crisisSupportRequired =
      await AssessmentService.saveAssessment(
        assessmentType: 'phq9',
        answers: answers,
      );

      if (!mounted) return;

      setState(() {
        _isSaving = false;
      });

      // Preserve the existing Safety Support flow for Question 9.
      if (crisisSupportRequired) {
        await Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => const SafetySupportScreen(),
          ),
        );

        if (!mounted) return;
      }

      _showResultDialog(
        score: score,
        level: level,
        crisisSupportRequired: crisisSupportRequired,
      );
    } catch (error) {
      if (!mounted) return;

      setState(() {
        _isSaving = false;
      });

      _showMessage(
        error.toString().replaceFirst('Exception: ', ''),
      );
    }
  }

  // ---------------------------------------------------------------------------
  // RESULT DIALOG
  // ---------------------------------------------------------------------------

  void _showResultDialog({
    required int score,
    required String level,
    required bool crisisSupportRequired,
  }) {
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
            constraints: const BoxConstraints(maxWidth: 440),
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(24, 26, 24, 20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    'PHQ-9 Complete',
                    style: TextStyle(
                      color: AppColors.navy,
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.3,
                    ),
                  ),
                  const SizedBox(height: 20),
                  Container(
                    width: 80,
                    height: 80,
                    decoration: const BoxDecoration(
                      color: AppColors.lightMint,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.favorite_outline_rounded,
                      color: AppColors.mint,
                      size: 40,
                    ),
                  ),
                  const SizedBox(height: 18),
                  Text(
                    'YOUR PHQ-9 RESULT',
                    style: TextStyle(
                      color: AppColors.navy.withValues(alpha: 0.55),
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1.3,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    level,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: AppColors.mint,
                      fontSize: 27,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.5,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.lightMint,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      'Score: $score / 27',
                      style: const TextStyle(
                        color: AppColors.navy,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  Text(
                    'This screening result is for wellbeing awareness. '
                        'It is not a medical diagnosis. Consider speaking '
                        'with a qualified mental-health professional about '
                        'your result.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: AppColors.navy.withValues(alpha: 0.6),
                      fontSize: 12,
                      height: 1.5,
                    ),
                  ),
                  if (crisisSupportRequired) ...[
                    const SizedBox(height: 14),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(13),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFF5F2),
                        borderRadius: BorderRadius.circular(15),
                        border: Border.all(
                          color: const Color(0xFFF2D8D2),
                        ),
                      ),
                      child: const Text(
                        'Your response to Question 9 opened the Safety '
                            'Support section. Please reach out to someone '
                            'you trust or seek urgent help if you may be '
                            'in immediate danger.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Color(0xFFD96B5F),
                          fontSize: 11.5,
                          fontWeight: FontWeight.w600,
                          height: 1.5,
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: 12),
                  const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.check_circle_rounded,
                        color: AppColors.mint,
                        size: 15,
                      ),
                      SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          'Your assessment has been saved successfully.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: AppColors.mint,
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 22),
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.pop(dialogContext);
                        Navigator.pop(context);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.mint,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      child: const Text(
                        'Done',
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
  // ALERTS
  // ---------------------------------------------------------------------------

  static const Color _kErrorColor = Color(0xFFC96F5C);

  void _showMessage(String message, {bool isError = true}) {
    if (!mounted) return;

    final screenWidth = MediaQuery.of(context).size.width;

    final sideMargin =
    screenWidth > 520 ? (screenWidth - 480) / 2 : 16.0;

    final bottomMargin = screenWidth >= _kDesktop ? 24.0 : 92.0;
    final bg = isError ? _kErrorColor : AppColors.mint;

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          backgroundColor: bg,
          elevation: 0,
          margin: EdgeInsets.fromLTRB(
            sideMargin,
            16,
            sideMargin,
            bottomMargin,
          ),
          padding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 14,
          ),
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
  // MAIN BUILD
  // ---------------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth;
            final wide = width >= _kDesktop;
            final medium = !wide && width >= _kTablet;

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
                    if (!wide) _buildBottomBar(hPad),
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
                'PHQ-9 Assessment',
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
                  'Answer based on the last two weeks',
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
  // RESPONSIVE LAYOUTS
  // ---------------------------------------------------------------------------

  Widget _buildWideBody(double hPad) {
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
                  _buildHeroCard(),
                  const SizedBox(height: 18),
                  _buildOverviewCard(),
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
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildQuestionCard(),
                  const SizedBox(height: 18),
                  _buildNavButtons(),
                  const SizedBox(height: 18),
                  _buildInfoNote(),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildNarrowBody(double hPad) {
    return ScrollConfiguration(
      behavior: ScrollConfiguration.of(context).copyWith(
        scrollbars: false,
      ),
      child: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: EdgeInsets.fromLTRB(hPad, 4, hPad, 24),
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 820),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildHeroCard(compact: true),
                const SizedBox(height: 18),
                _buildQuestionCard(),
                const SizedBox(height: 18),
                _buildInfoNote(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // SHARED CARD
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
  // INTRODUCTION AND HERO CARD
  // ---------------------------------------------------------------------------

  Widget _buildIntro({required bool wide}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          wide
              ? 'How have you\nbeen feeling?'
              : 'How have you been feeling?',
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
          'Think about how you have been feeling over the last two weeks. '
              'There are no right or wrong answers.',
          style: TextStyle(
            color: AppColors.navy.withValues(alpha: 0.6),
            fontSize: 14,
            height: 1.5,
          ),
        ),
      ],
    );
  }

  Widget _buildHeroCard({bool compact = false}) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(compact ? 18 : 22),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            AppColors.navy,
            Color(0xFF29495A),
          ],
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
                  Icons.favorite_outline_rounded,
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
                      'PHQ-9 SCREENING',
                      style: TextStyle(
                        color: AppColors.mint,
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.4,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      'Patient Health Questionnaire-9',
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
            'Think about how you have been feeling over the last two weeks.',
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.65),
              fontSize: 12.5,
              height: 1.5,
            ),
          ),
          if (!compact) ...[
            const SizedBox(height: 18),
            _heroStep(
              Icons.touch_app_rounded,
              'Choose',
              'Pick the option that fits you best.',
            ),
            const SizedBox(height: 10),
            _heroStep(
              Icons.timer_outlined,
              'Take your time',
              '9 questions, about 2 minutes.',
            ),
            const SizedBox(height: 10),
            _heroStep(
              Icons.insights_rounded,
              'Reflect',
              'Review your screening result and save it to your account.',
            ),
          ],
        ],
      ),
    );
  }

  Widget _heroStep(
      IconData icon,
      String title,
      String description,
      ) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 14,
        vertical: 12,
      ),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.1),
        ),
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
  // QUESTION OVERVIEW - DESKTOP LEFT PANEL
  // ---------------------------------------------------------------------------

  Widget _buildOverviewCard() {
    final answered = _answers.where((answer) => answer != null).length;

    return _card(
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
                  Icons.grid_view_rounded,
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
                      'Your progress',
                      style: TextStyle(
                        color: AppColors.navy,
                        fontSize: 16.5,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.2,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '$answered of ${_questions.length} answered',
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
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: List.generate(
              _questions.length,
              _buildOverviewDot,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOverviewDot(int index) {
    final current = index == _currentQuestion;
    final done = _answers[index] != null;
    final enabled = !_isSaving && _canJumpTo(index);

    final Color background = current
        ? AppColors.mint
        : done
        ? AppColors.lightMint
        : Colors.white;

    final Color foreground = current ? Colors.white : AppColors.navy;

    return MouseRegion(
      cursor: enabled
          ? SystemMouseCursors.click
          : SystemMouseCursors.basic,
      child: Material(
        color: background,
        borderRadius: BorderRadius.circular(11),
        child: InkWell(
          onTap: enabled ? () => _jumpTo(index) : null,
          borderRadius: BorderRadius.circular(11),
          child: Container(
            width: 34,
            height: 34,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(11),
              border: Border.all(
                color: current || done
                    ? AppColors.mint
                    : AppColors.borderMint,
              ),
            ),
            child: Text(
              '${index + 1}',
              style: TextStyle(
                color: enabled || current
                    ? foreground
                    : AppColors.navy.withValues(alpha: 0.35),
                fontSize: 12,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // QUESTION CARD
  // ---------------------------------------------------------------------------

  Widget _buildQuestionCard() {
    final progress = (_currentQuestion + 1) / _questions.length;

    return _card(
      padding: const EdgeInsets.fromLTRB(22, 22, 22, 22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                'Question ${_currentQuestion + 1} of ${_questions.length}',
                style: const TextStyle(
                  color: AppColors.navy,
                  fontSize: 13.5,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: AppColors.lightMint,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '${(progress * 100).round()}%',
                  style: const TextStyle(
                    color: AppColors.navy,
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: TweenAnimationBuilder<double>(
              tween: Tween<double>(
                begin: 0,
                end: progress,
              ),
              duration: const Duration(milliseconds: 250),
              builder: (context, value, _) {
                return LinearProgressIndicator(
                  value: value,
                  minHeight: 7,
                  backgroundColor: AppColors.lightMint,
                  valueColor: const AlwaysStoppedAnimation<Color>(
                    AppColors.mint,
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 26),
          Text(
            _questions[_currentQuestion],
            style: const TextStyle(
              color: AppColors.navy,
              fontSize: 22,
              fontWeight: FontWeight.w800,
              height: 1.3,
              letterSpacing: -0.3,
            ),
          ),
          const SizedBox(height: 22),
          if (_currentQuestion == 8) ...[
            _buildQuestionNineNote(),
            const SizedBox(height: 18),
          ],
          ...List.generate(
            _options.length,
                (index) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: _buildAnswerOption(
                index: index,
                text: _options[index],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // ANSWER OPTION
  // ---------------------------------------------------------------------------

  Widget _buildAnswerOption({
    required int index,
    required String text,
  }) {
    final selected = _answers[_currentQuestion] == index;

    return MouseRegion(
      cursor: _isSaving
          ? SystemMouseCursors.basic
          : SystemMouseCursors.click,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: _isSaving ? null : () => _selectAnswer(index),
          borderRadius: BorderRadius.circular(17),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            width: double.infinity,
            padding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 16,
            ),
            decoration: BoxDecoration(
              color: selected ? AppColors.lightMint : Colors.white,
              borderRadius: BorderRadius.circular(17),
              border: Border.all(
                color: selected
                    ? AppColors.mint
                    : AppColors.borderMint,
                width: selected ? 1.4 : 1,
              ),
            ),
            child: Row(
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  width: 22,
                  height: 22,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: selected
                        ? AppColors.mint
                        : Colors.transparent,
                    border: Border.all(
                      color: selected
                          ? AppColors.mint
                          : AppColors.navy.withValues(alpha: 0.20),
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
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    text,
                    style: TextStyle(
                      color: AppColors.navy,
                      fontSize: 14,
                      fontWeight: selected
                          ? FontWeight.w700
                          : FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // QUESTION 9 SAFETY NOTE
  // ---------------------------------------------------------------------------

  Widget _buildQuestionNineNote() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF5F2),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: const Color(0xFFF2D8D2),
        ),
      ),
      child: const Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.favorite_outline_rounded,
            color: Color(0xFFD96B5F),
            size: 19,
          ),
          SizedBox(width: 10),
          Expanded(
            child: Text(
              'Your response matters. If you select anything other than '
                  'Not at all, MindMate will open its Safety Support section '
                  'after you submit the assessment.',
              style: TextStyle(
                color: AppColors.navy,
                fontSize: 11.5,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // INFORMATION NOTE
  // ---------------------------------------------------------------------------

  Widget _buildInfoNote() {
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
              'Choose one response for each question based on your '
                  'experience over the last two weeks. There are no right '
                  'or wrong answers.',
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

  // ---------------------------------------------------------------------------
  // NAVIGATION BUTTONS
  // ---------------------------------------------------------------------------

  Widget _buildNavButtons() {
    final isFirst = _currentQuestion == 0;
    final isLast = _currentQuestion == _questions.length - 1;

    return Row(
      children: [
        if (!isFirst) ...[
          MouseRegion(
            cursor: _isSaving
                ? SystemMouseCursors.basic
                : SystemMouseCursors.click,
            child: SizedBox(
              width: 54,
              height: 54,
              child: OutlinedButton(
                onPressed: _isSaving ? null : _previousQuestion,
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
            cursor: _isSaving
                ? SystemMouseCursors.basic
                : SystemMouseCursors.click,
            child: SizedBox(
              height: 54,
              child: ElevatedButton(
                onPressed: _isSaving ? null : _nextQuestion,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.mint,
                  disabledBackgroundColor:
                  AppColors.mint.withValues(alpha: 0.6),
                  foregroundColor: Colors.white,
                  disabledForegroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (_isSaving)
                      const SizedBox(
                        width: 19,
                        height: 19,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.2,
                          color: Colors.white,
                        ),
                      ),
                    if (_isSaving) const SizedBox(width: 12),
                    Text(
                      _isSaving
                          ? 'Saving Assessment…'
                          : isLast
                          ? 'Submit Assessment'
                          : 'Next Question',
                      style: const TextStyle(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    if (!_isSaving) ...[
                      const SizedBox(width: 8),
                      Icon(
                        isLast
                            ? Icons.check_rounded
                            : Icons.arrow_forward_rounded,
                        size: 18,
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  // ---------------------------------------------------------------------------
  // PINNED BOTTOM BAR - MOBILE / TABLET
  // ---------------------------------------------------------------------------

  Widget _buildBottomBar(double hPad) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(
          top: BorderSide(
            color: AppColors.borderMint.withValues(alpha: 0.7),
          ),
        ),
      ),
      child: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 820),
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              hPad,
              12,
              hPad,
              14,
            ),
            child: _buildNavButtons(),
          ),
        ),
      ),
    );
  }
}
