import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;

import '../core/config/api_config.dart';
import '../core/constants/app_colors.dart';
import 'text_emotion_result_screen.dart';

// Same responsive breakpoints as the other MindMate screens.
const double _kTablet = 600;
const double _kDesktop = 900;

class TextEmotionScreen extends StatefulWidget {
  const TextEmotionScreen({super.key});

  @override
  State<TextEmotionScreen> createState() => _TextEmotionScreenState();
}

class _TextEmotionScreenState extends State<TextEmotionScreen> {
  // ---------------------------------------------------------------------------
  // STATE + LOGIC (unchanged)
  // ---------------------------------------------------------------------------

  final TextEditingController _textController = TextEditingController();

  static const int _maxCharacters = 2000;

  bool _isAnalyzing = false;

  // Alert colors.
  static const Color _errorColor = Color(0xFFC96F5C);

  final List<String> _suggestions = [
    'I feel happy and grateful today.',
    'I am worried about my upcoming exams.',
    'I feel tired and overwhelmed with work.',
    'I have been feeling disconnected lately.',
  ];

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  // ---------------------------------------------------------------------------
  // ALERT (same floating SnackBar style as the Sign Up screen)
  // Success: mint background + white check-circle icon.
  // Error: 0xFFC96F5C background + white error icon + matching 1px border.
  // ---------------------------------------------------------------------------

  void _showAlert(String message, {required bool isError}) {
    if (!mounted) return;

    final Color color = isError ? _errorColor : AppColors.mint;

    // Keeps the alert a comfortable width on web / tablet.
    final double screenWidth = MediaQuery.of(context).size.width;
    final double sideMargin =
    screenWidth > 520 ? (screenWidth - 480) / 2 : 16;

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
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
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                  ),
                ),
              ),
            ],
          ),
          backgroundColor: color,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: BorderSide(color: color, width: 1),
          ),
          margin: EdgeInsets.fromLTRB(sideMargin, 16, sideMargin, 16),
          elevation: 4,
          duration: Duration(seconds: isError ? 5 : 3),
        ),
      );
  }

  Future<void> _analyzeEmotion() async {
    final text = _textController.text.trim();

    if (text.isEmpty) {
      _showAlert('Please write something before analyzing.', isError: true);
      return;
    }

    FocusScope.of(context).unfocus();

    ScaffoldMessenger.of(context).hideCurrentSnackBar();

    setState(() {
      _isAnalyzing = true;
    });

    try {
      final response = await http
          .post(
        Uri.parse(ApiConfig.textEmotionUrl),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode({
          'text': text,
          'language': 'english',
        }),
      )
          .timeout(const Duration(seconds: 60));

      if (!mounted) return;

      if (response.statusCode >= 200 && response.statusCode < 300) {
        final dynamic decoded = jsonDecode(response.body);

        if (decoded is! Map<String, dynamic>) {
          throw const FormatException(
            'The server returned an invalid response.',
          );
        }

        final dynamic rawEmotion =
            decoded['predicted_emotion'] ?? decoded['emotion'];

        if (rawEmotion == null || rawEmotion.toString().trim().isEmpty) {
          throw const FormatException(
            'No emotion prediction was returned by the server.',
          );
        }

        double? confidence;
        final dynamic rawConfidence = decoded['confidence'];

        if (rawConfidence is num) {
          confidence = rawConfidence.toDouble();

          // Supports confidence values such as 0.85 or 85.
          if (confidence >= 0 && confidence <= 1) {
            confidence *= 100;
          }

          confidence = confidence.clamp(0, 100).toDouble();
        }

        final emotion = rawEmotion.toString().trim();

        // Stop the loading indicator before navigating.
        setState(() {
          _isAnalyzing = false;
        });

        // Show the result on a completely separate screen.
        final bool? analyzeAnother = await Navigator.push<bool>(
          context,
          MaterialPageRoute(
            builder: (_) => TextEmotionResultScreen(
              emotion: emotion,
              confidence: confidence,
            ),
          ),
        );

        if (!mounted) return;

        // Clear the input only when the user chooses "Analyze Another Text".
        if (analyzeAnother == true) {
          _clearText();
        } else {
          _showAlert(
            'Analysis complete. Your text is still here '
                'if you want to edit it.',
            isError: false,
          );
        }
      } else {
        var message = 'Unable to analyze your text. Please try again.';

        try {
          final dynamic decoded = jsonDecode(response.body);

          if (decoded is Map) {
            message =
                (decoded['message'] ?? decoded['error'] ?? message).toString();
          }
        } catch (_) {
          // Keep the default error message.
        }

        _showAlert(message, isError: true);
      }
    } on FormatException catch (e) {
      if (!mounted) return;

      _showAlert(e.message, isError: true);
    } catch (_) {
      if (!mounted) return;

      _showAlert(
        'Could not connect to the analysis service. '
            'Please check your internet connection and backend.',
        isError: true,
      );
    } finally {
      if (mounted) {
        setState(() {
          _isAnalyzing = false;
        });
      }
    }
  }

  void _useSuggestion(String suggestion) {
    setState(() {
      _textController.text = suggestion;
      _textController.selection = TextSelection.collapsed(
        offset: suggestion.length,
      );
    });
  }

  void _clearText() {
    setState(() {
      _textController.clear();
    });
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
                'Text Emotion',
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
                  'Understand your feelings 💬',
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

  /// Desktop: fixed left info panel + independently scrolling right workspace.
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
              child: _buildWorkspace(),
            ),
          ),
        ),
      ],
    );
  }

  /// Mobile / tablet: single scrolling column.
  Widget _buildNarrowBody(double hPad, bool medium) {
    return ScrollConfiguration(
      behavior: ScrollConfiguration.of(context).copyWith(scrollbars: false),
      child: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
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
                const SizedBox(height: 18),
                _buildWorkspace(),
                const SizedBox(height: 18),
                _buildPrivacyNote(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Input card, suggestions, analyze button and error — shared by both layouts.
  Widget _buildWorkspace() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildTextInput(),
        const SizedBox(height: 18),
        _buildSuggestions(),
        const SizedBox(height: 18),
        _buildAnalyzeButton(),
      ],
    );
  }

  // ---------------------------------------------------------------------------
  // SHARED BUILDING BLOCKS
  // ---------------------------------------------------------------------------

  Widget _card({
    required Widget child,
    EdgeInsets? padding,
    Color? borderColor,
  }) {
    return Container(
      width: double.infinity,
      padding: padding ?? const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: borderColor ?? AppColors.borderMint,
          width: borderColor != null ? 1.4 : 1,
        ),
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

  Widget _cardHeader(
      IconData icon,
      String title,
      String subtitle, {
        Widget? trailing,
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
        if (trailing != null) ...[
          const SizedBox(width: 10),
          trailing,
        ],
      ],
    );
  }

  Widget _valueChip(String text, {bool active = true}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: active ? AppColors.mint : AppColors.lightMint,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: active ? Colors.white : AppColors.navy,
          fontSize: 12,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // INTRO
  // ---------------------------------------------------------------------------

  Widget _buildIntro({required bool wide}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          wide ? 'Understand your\nemotions.' : 'Understand your emotions.',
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
          'Write what is on your mind and explore the feelings '
              'expressed in your words.',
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
  // HERO CARD (dark gradient, same style as the Journey Score card)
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
                  Icons.chat_bubble_outline_rounded,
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
                      'YOUR WORDS',
                      style: TextStyle(
                        color: AppColors.mint,
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.4,
                      ),
                    ),
                    SizedBox(height: 5),
                    Text(
                      'Emotion check-in',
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
            'Take a moment to check in with yourself. Your text is '
                'analyzed to estimate the main emotion it expresses.',
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.65),
              fontSize: 12.5,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 18),
          _heroStep(Icons.edit_note_rounded, 'Write',
              'Share your thoughts in your own words.'),
          const SizedBox(height: 10),
          _heroStep(Icons.psychology_alt_rounded, 'Explore',
              'See the emotion detected in your text.'),
          const SizedBox(height: 10),
          _heroStep(Icons.favorite_border_rounded, 'Reflect',
              'Use the result as a prompt to reflect.'),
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
  // TEXT INPUT
  // ---------------------------------------------------------------------------

  Widget _buildTextInput() {
    final characterCount = _textController.text.length;
    final nearLimit = characterCount >= _maxCharacters * 0.9;

    return _card(
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 14, 0),
            child: _cardHeader(
              Icons.notes_rounded,
              'Express yourself',
              'Write naturally. There is no right or wrong way.',
              trailing: characterCount > 0
                  ? MouseRegion(
                cursor: SystemMouseCursors.click,
                child: TextButton(
                  onPressed: _isAnalyzing ? null : _clearText,
                  style: TextButton.styleFrom(
                    foregroundColor: AppColors.mint,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  child: const Text(
                    'Clear',
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              )
                  : null,
            ),
          ),
          const SizedBox(height: 6),
          TextField(
            controller: _textController,
            enabled: !_isAnalyzing,
            minLines: 6,
            maxLines: 10,
            maxLength: _maxCharacters,
            maxLengthEnforcement: MaxLengthEnforcement.enforced,
            textCapitalization: TextCapitalization.sentences,
            textDirection: TextDirection.ltr,
            textAlign: TextAlign.left,
            cursorColor: AppColors.mint,
            style: const TextStyle(
              color: AppColors.navy,
              fontSize: 14,
              height: 1.7,
            ),
            decoration: InputDecoration(
              hintText: 'What has been on your mind lately?\n\n'
                  'Write about your day, your feelings, '
                  'or something you are working through...',
              hintStyle: TextStyle(
                color: AppColors.navy.withValues(alpha: 0.4),
                fontSize: 13.5,
                height: 1.7,
              ),
              contentPadding: const EdgeInsets.fromLTRB(20, 12, 20, 14),
              border: InputBorder.none,
              enabledBorder: InputBorder.none,
              focusedBorder: InputBorder.none,
              disabledBorder: InputBorder.none,
              counterText: '',
            ),
            onChanged: (_) => setState(() {}),
          ),
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 20),
            height: 1,
            color: AppColors.borderMint.withValues(alpha: 0.65),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 14),
            child: Row(
              children: [
                _valueChip('English', active: false),
                const Spacer(),
                Text(
                  '$characterCount / $_maxCharacters',
                  style: TextStyle(
                    color: nearLimit
                        ? const Color(0xFFB85445)
                        : AppColors.navy.withValues(alpha: 0.5),
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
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
  // SUGGESTIONS
  // ---------------------------------------------------------------------------

  Widget _buildSuggestions() {
    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _cardHeader(
            Icons.lightbulb_outline_rounded,
            'Not sure where to start?',
            'Tap a prompt to use it as a starting point.',
          ),
          const SizedBox(height: 14),
          ..._suggestions.map(_buildSuggestionTile),
        ],
      ),
    );
  }

  Widget _buildSuggestionTile(String suggestion) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: MouseRegion(
        cursor: _isAnalyzing
            ? SystemMouseCursors.basic
            : SystemMouseCursors.click,
        child: Material(
          color: AppColors.lightMint.withValues(alpha: 0.6),
          borderRadius: BorderRadius.circular(15),
          child: InkWell(
            onTap: _isAnalyzing ? null : () => _useSuggestion(suggestion),
            borderRadius: BorderRadius.circular(15),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 13),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(15),
                border: Border.all(
                  color: AppColors.borderMint.withValues(alpha: 0.8),
                ),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.add_circle_outline_rounded,
                    color: AppColors.mint,
                    size: 19,
                  ),
                  const SizedBox(width: 11),
                  Expanded(
                    child: Text(
                      suggestion,
                      style: const TextStyle(
                        color: AppColors.navy,
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        height: 1.4,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Icon(
                    Icons.arrow_forward_ios_rounded,
                    color: AppColors.navy.withValues(alpha: 0.35),
                    size: 13,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // ANALYZE BUTTON
  // ---------------------------------------------------------------------------

  Widget _buildAnalyzeButton() {
    return MouseRegion(
      cursor:
      _isAnalyzing ? SystemMouseCursors.basic : SystemMouseCursors.click,
      child: SizedBox(
        width: double.infinity,
        height: 54,
        child: ElevatedButton(
          onPressed: _isAnalyzing ? null : _analyzeEmotion,
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.mint,
            disabledBackgroundColor: AppColors.mint.withValues(alpha: 0.6),
            foregroundColor: Colors.white,
            disabledForegroundColor: Colors.white,
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
          ),
          child: _isAnalyzing
              ? const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SizedBox(
                width: 19,
                height: 19,
                child: CircularProgressIndicator(
                  strokeWidth: 2.2,
                  color: Colors.white,
                ),
              ),
              SizedBox(width: 12),
              Text(
                'Analyzing your words…',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          )
              : const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.auto_awesome_rounded, size: 19),
              SizedBox(width: 9),
              Text(
                'Analyze My Emotions',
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
    );
  }

  // ---------------------------------------------------------------------------
  // ERROR + PRIVACY
  // ---------------------------------------------------------------------------

  /// Success: mint background + white check-circle icon.
  /// Error: 0xFFC96F5C background + white error icon + matching 1px border.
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
            Icons.shield_outlined,
            color: AppColors.mint,
            size: 19,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'Your feelings are personal. Share only what you feel '
                  'comfortable submitting. Your result is an AI-generated '
                  'estimate, not a mental-health diagnosis.',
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
