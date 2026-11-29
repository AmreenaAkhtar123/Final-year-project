import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/constants/app_colors.dart';
import '../../core/config/api_config.dart';

// Breakpoints are measured on the content width
// (screen minus the shell's sidebar).
const double _kMedium = 600;
const double _kWide = 880;

class MoodScreen extends StatefulWidget {
  const MoodScreen({super.key});

  @override
  State<MoodScreen> createState() => _MoodScreenState();
}

class _MoodScreenState extends State<MoodScreen> {
  int? _selectedMood;
  double? _intensity;

  String? _moodError;
  String? _intensityError;
  String? _reasonError;
  String? _commentError;

  final List<Map<String, dynamic>> _moods = const [
    {'emoji': '😄', 'label': 'Very Happy', 'color': Color(0xFFF5C96A)},
    {'emoji': '🙂', 'label': 'Happy', 'color': Color(0xFF8CCF9F)},
    {'emoji': '😐', 'label': 'Okay', 'color': Color(0xFF8DB3C7)},
    {'emoji': '😔', 'label': 'Sad', 'color': Color(0xFF8A9BD1)},
    {'emoji': '😞', 'label': 'Very Sad', 'color': Color(0xFF9A82B8)},
  ];

  final List<String> _factors = const [
    'Studies',
    'Work',
    'Family',
    'Friends',
    'Sleep',
    'Health',
    'Relationships',
    'Other',
  ];

  final Set<String> _selectedFactors = {};

  final TextEditingController _noteController = TextEditingController();

  List<Map<String, dynamic>> _moodHistory = [];
  bool _isLoadingHistory = true;

  @override
  void initState() {
    super.initState();
    _loadMoodHistory();
  }

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  // ==========================================================
  // LOGIC (unchanged)
  // ==========================================================

  void _toggleFactor(String factor) {
    setState(() {
      if (_selectedFactors.contains(factor)) {
        _selectedFactors.remove(factor);
      } else {
        _selectedFactors.add(factor);
      }

      if (_selectedFactors.isNotEmpty) {
        _reasonError = null;
      }
    });
  }

  Future<void> _saveMood() async {
    setState(() {
      _moodError = null;
      _intensityError = null;
      _reasonError = null;
      _commentError = null;

      if (_selectedMood == null) {
        _moodError = 'Please select your mood.';
      }

      if (_intensity == null) {
        _intensityError = 'Please select your mood intensity.';
      }

      if (_selectedFactors.isEmpty) {
        _reasonError = 'Please select at least one reason.';
      }

      if (_noteController.text.trim().isEmpty) {
        _commentError = 'Write a short note about how you are feeling.';
      }
    });

    if (_moodError != null ||
        _intensityError != null ||
        _reasonError != null ||
        _commentError != null) {
      return;
    }

    try {
      final prefs = await SharedPreferences.getInstance();

      final savedEmail = prefs.getString('logged_in_email');

      if (savedEmail == null || savedEmail.trim().isEmpty) {
        if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Unable to identify your account.'),
          ),
        );

        return;
      }

      final moodLabel = _moods[_selectedMood!]['label'];

      String mood;

      switch (moodLabel) {
        case 'Very Happy':
          mood = 'Great';
          break;
        case 'Happy':
          mood = 'Good';
          break;
        case 'Okay':
          mood = 'Okay';
          break;
        case 'Sad':
        case 'Very Sad':
          mood = 'Low';
          break;
        default:
          mood = 'Okay';
      }

      final response = await http.post(
        Uri.parse(ApiConfig.moodTrackerUrl),
        headers: {
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'email': savedEmail.trim().toLowerCase(),
          'mood': mood,
          'moodIntensity': _intensity!.round(),
          'factors': _selectedFactors.toList(),
          'note': _noteController.text.trim(),
        }),
      );

      debugPrint('Mood tracker response: ${response.statusCode}');
      debugPrint('Mood tracker body: ${response.body}');

      if (!mounted) return;

      if (response.statusCode == 201) {
        final selectedMoodLabel = _moods[_selectedMood!]['label'];
        final selectedEmoji = _moods[_selectedMood!]['emoji'];
        final intensityValue = _intensity!.round();

        _showResultDialog(
          icon: Icons.check_rounded,
          title: 'Mood Check-In Complete',
          message: 'Thank you for taking a moment to check in with yourself.',
          summary: Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.lightMint,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Column(
              children: [
                Text(selectedEmoji, style: const TextStyle(fontSize: 34)),
                const SizedBox(height: 6),
                Text(
                  selectedMoodLabel,
                  style: const TextStyle(
                    color: AppColors.navy,
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Intensity: $intensityValue / 10',
                  style: TextStyle(
                    color: AppColors.navy.withValues(alpha: 0.6),
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          // Close the dialog, then close this screen.
          closeScreenAfter: true,
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Failed to save your mood. Please try again.'),
          ),
        );
      }
    } catch (error) {
      debugPrint('Save mood tracker error: $error');

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Unable to save your mood. Please try again.'),
        ),
      );
    }
  }

  Future<void> _loadMoodHistory() async {
    try {
      final prefs = await SharedPreferences.getInstance();

      final savedEmail = prefs.getString('logged_in_email');

      if (savedEmail == null || savedEmail.trim().isEmpty) {
        if (mounted) {
          setState(() {
            _isLoadingHistory = false;
          });
        }
        return;
      }

      final response = await http.get(
        Uri.parse(
          '${ApiConfig.moodTrackerUrl}'
              '?email=${Uri.encodeComponent(savedEmail.trim().toLowerCase())}',
        ),
      );

      debugPrint('Mood history response: ${response.statusCode}');
      debugPrint('Mood history body: ${response.body}');

      if (!mounted) return;

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        final moods = data['moods'];

        setState(() {
          _moodHistory =
          moods is List ? List<Map<String, dynamic>>.from(moods) : [];
          _isLoadingHistory = false;
        });
      } else {
        setState(() {
          _moodHistory = [];
          _isLoadingHistory = false;
        });
      }
    } catch (error) {
      debugPrint('Load mood history error: $error');

      if (!mounted) return;

      setState(() {
        _moodHistory = [];
        _isLoadingHistory = false;
      });
    }
  }

  Future<void> _deleteMood(String moodId) async {
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          title: const Text(
            'Delete Mood Entry?',
            style: TextStyle(
              color: AppColors.navy,
              fontSize: 18,
              fontWeight: FontWeight.w800,
            ),
          ),
          content: Text(
            'Are you sure you want to delete this mood entry? '
                'This action cannot be undone.',
            style: TextStyle(
              color: AppColors.navy.withValues(alpha: 0.7),
              fontSize: 13.5,
              height: 1.5,
            ),
          ),
          actionsPadding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text(
                'Cancel',
                style: TextStyle(
                  color: AppColors.navy,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              style: FilledButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text(
                'Delete',
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
              ),
            ),
          ],
        );
      },
    );

    if (shouldDelete != true) {
      return;
    }

    try {
      final response = await http.delete(
        Uri.parse('${ApiConfig.moodTrackerUrl}/$moodId'),
      );

      debugPrint('Delete mood response: ${response.statusCode}');
      debugPrint('Delete mood body: ${response.body}');

      if (!mounted) return;

      if (response.statusCode == 200) {
        setState(() {
          _moodHistory.removeWhere(
                (entry) => entry['_id']?.toString() == moodId,
          );
        });

        _showResultDialog(
          icon: Icons.delete_outline_rounded,
          title: 'Mood Entry Deleted',
          message: 'Your mood entry has been successfully deleted.',
          closeScreenAfter: false,
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Failed to delete mood entry. Please try again.'),
          ),
        );
      }
    } catch (error) {
      debugPrint('Delete mood error: $error');

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Unable to delete mood entry. Please try again.'),
        ),
      );
    }
  }

  /// Shared success dialog used after saving and after deleting.
  void _showResultDialog({
    required IconData icon,
    required String title,
    required String message,
    Widget? summary,
    required bool closeScreenAfter,
  }) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return Dialog(
          backgroundColor: Colors.white,
          insetPadding: const EdgeInsets.all(20),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(28),
          ),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 400),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 28, 24, 22),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 72,
                    height: 72,
                    decoration: BoxDecoration(
                      color: AppColors.lightMint,
                      shape: BoxShape.circle,
                      border: Border.all(color: AppColors.borderMint),
                    ),
                    child: Icon(icon, color: AppColors.mint, size: 36),
                  ),
                  const SizedBox(height: 18),
                  Text(
                    title,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: AppColors.navy,
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.2,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    message,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: AppColors.navy.withValues(alpha: 0.6),
                      fontSize: 13,
                      height: 1.5,
                    ),
                  ),
                  if (summary != null) ...[
                    const SizedBox(height: 20),
                    summary,
                  ],
                  const SizedBox(height: 22),
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: FilledButton(
                      onPressed: () {
                        Navigator.of(dialogContext).pop();

                        // `context` here is this screen's context, so this
                        // closes the Mood screen only (not the app shell).
                        if (closeScreenAfter && mounted) {
                          Navigator.of(context).pop();
                        }
                      },
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.mint,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(15),
                        ),
                      ),
                      child: const Text(
                        'Continue',
                        style: TextStyle(
                          fontSize: 14,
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

  // ==========================================================
  // HELPERS (unchanged)
  // ==========================================================

  String _displayMood(String mood) {
    switch (mood) {
      case 'Great':
        return 'Very Happy';
      case 'Good':
        return 'Happy';
      case 'Okay':
        return 'Okay';
      case 'Low':
        return 'Sad';
      default:
        return mood;
    }
  }

  String _getMoodEmoji(String mood) {
    switch (mood) {
      case 'Great':
        return '😄';
      case 'Good':
        return '🙂';
      case 'Okay':
        return '😐';
      case 'Low':
        return '😔';
      default:
        return '😐';
    }
  }

  Color _getMoodColor(String mood) {
    switch (mood) {
      case 'Great':
        return const Color(0xFFF5C96A);
      case 'Good':
        return const Color(0xFF8CCF9F);
      case 'Okay':
        return const Color(0xFF8DB3C7);
      case 'Low':
        return const Color(0xFF8A9BD1);
      default:
        return AppColors.mint;
    }
  }

  String _formatMoodDate(DateTime date) {
    final localDate = date.toLocal();

    final day = localDate.day.toString().padLeft(2, '0');
    final month = localDate.month.toString().padLeft(2, '0');
    final year = localDate.year;

    final hour = localDate.hour == 0
        ? 12
        : localDate.hour > 12
        ? localDate.hour - 12
        : localDate.hour;

    final minute = localDate.minute.toString().padLeft(2, '0');

    final period = localDate.hour >= 12 ? 'PM' : 'AM';

    return '$day/$month/$year • $hour:$minute $period';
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
            final wide = w >= _kWide;
            final medium = !wide && w >= _kMedium;

            final hPad = wide
                ? 40.0
                : medium
                ? 28.0
                : 18.0;

            return Align(
              alignment: Alignment.topCenter,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1200),
                child: Column(
                  children: [
                    Padding(
                      padding: EdgeInsets.fromLTRB(
                        hPad,
                        wide ? 26 : 14,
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

  /// Desktop: form on the left, hero + history on the right.
  Widget _buildWideBody(double hPad) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          flex: 6,
          child: ScrollConfiguration(
            behavior: ScrollConfiguration.of(context).copyWith(
              scrollbars: false,
            ),
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: EdgeInsets.fromLTRB(hPad, 14, 14, 40),
              child: Column(
                children: [
                  ..._formSections(roomy: true),
                  const SizedBox(height: 22),
                  _buildSaveButton(),
                ],
              ),
            ),
          ),
        ),
        Expanded(
          flex: 5,
          child: ScrollConfiguration(
            behavior: ScrollConfiguration.of(context).copyWith(
              scrollbars: false,
            ),
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: EdgeInsets.fromLTRB(14, 14, hPad, 40),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildHeroCard(),
                  const SizedBox(height: 26),
                  _buildMoodHistory(),
                  const SizedBox(height: 22),
                  _buildPrivacyNote(),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  /// Mobile / tablet: one scrolling column.
  Widget _buildNarrowBody(double hPad, bool medium) {
    return ScrollConfiguration(
      behavior: ScrollConfiguration.of(context).copyWith(
        scrollbars: false,
      ),
      child: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: EdgeInsets.fromLTRB(hPad, 14, hPad, 36),
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 820),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildHeroCard(),
                const SizedBox(height: 18),
                ..._formSections(roomy: medium),
                const SizedBox(height: 22),
                _buildSaveButton(),
                const SizedBox(height: 30),
                _buildMoodHistory(),
                const SizedBox(height: 22),
                _buildPrivacyNote(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  List<Widget> _formSections({required bool roomy}) {
    const gap = SizedBox(height: 18);

    return [
      _buildMoodCard(roomy),
      gap,
      _buildIntensityCard(),
      gap,
      _buildFactorsCard(),
      gap,
      _buildNoteCard(),
    ];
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
                'Mood Tracker',
                style: TextStyle(
                  color: AppColors.navy,
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.2,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                'Record how you feel and see your history',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: AppColors.navy.withValues(alpha: 0.5),
                  fontSize: 12,
                ),
              ),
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
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.history_rounded,
                color: AppColors.mint,
                size: 15,
              ),
              const SizedBox(width: 7),
              Text(
                _isLoadingHistory ? '--' : '${_moodHistory.length}',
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
  // SHARED BUILDING BLOCKS
  // ==========================================================

  /// White rounded card. Border turns red when [error] is set.
  Widget _card({required Widget child, String? error}) {
    final hasError = error != null;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      width: double.infinity,
      padding: const EdgeInsets.all(20),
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

  Widget _valueChip(String text, {required bool active}) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 160),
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

  Widget _buildInlineError(String error) {
    return Padding(
      padding: const EdgeInsets.only(top: 12, left: 2),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.error_outline_rounded,
            color: Colors.red,
            size: 16,
          ),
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

  // ==========================================================
  // HERO
  // ==========================================================

  Widget _buildHeroCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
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
      child: Row(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: AppColors.mint.withValues(alpha: 0.16),
              borderRadius: BorderRadius.circular(17),
            ),
            child: const Icon(
              Icons.mood_rounded,
              color: AppColors.mint,
              size: 30,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Daily Mood Check',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  'Take a moment to check in with yourself.',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.68),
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

  // ==========================================================
  // FORM CARDS
  // ==========================================================

  Widget _buildMoodCard(bool roomy) {
    return _card(
      error: _moodError,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _cardHeader(
            Icons.sentiment_satisfied_alt_rounded,
            'How are you feeling?',
            'Choose the mood that best describes you right now.',
          ),
          const SizedBox(height: 18),
          Row(
            children: List.generate(_moods.length, (index) {
              final mood = _moods[index];
              final selected = _selectedMood == index;
              final color = mood['color'] as Color;

              return Expanded(
                child: Padding(
                  padding: EdgeInsets.only(
                    right: index == _moods.length - 1 ? 0 : (roomy ? 12 : 7),
                  ),
                  child: MouseRegion(
                    cursor: SystemMouseCursors.click,
                    child: GestureDetector(
                      onTap: () {
                        setState(() {
                          _selectedMood = index;
                          _moodError = null;
                        });
                      },
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 180),
                        padding: EdgeInsets.symmetric(
                          vertical: roomy ? 16 : 12,
                          horizontal: 2,
                        ),
                        decoration: BoxDecoration(
                          color: selected
                              ? color.withValues(alpha: 0.18)
                              : AppColors.background,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(
                            color: selected ? color : AppColors.borderMint,
                            width: selected ? 1.8 : 1,
                          ),
                          boxShadow: selected
                              ? [
                            BoxShadow(
                              color: color.withValues(alpha: 0.25),
                              blurRadius: 14,
                              offset: const Offset(0, 5),
                            ),
                          ]
                              : null,
                        ),
                        child: Column(
                          children: [
                            AnimatedScale(
                              scale: selected ? 1.15 : 1,
                              duration: const Duration(milliseconds: 180),
                              child: Text(
                                mood['emoji'] as String,
                                style: TextStyle(fontSize: roomy ? 32 : 26),
                              ),
                            ),
                            SizedBox(height: roomy ? 9 : 6),
                            Text(
                              mood['label'] as String,
                              textAlign: TextAlign.center,
                              maxLines: 2,
                              style: TextStyle(
                                color: selected
                                    ? AppColors.navy
                                    : AppColors.navy.withValues(alpha: 0.6),
                                fontSize: roomy ? 12.5 : 10.5,
                                height: 1.15,
                                fontWeight: selected
                                    ? FontWeight.w800
                                    : FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }

  Widget _buildIntensityCard() {
    final selected = _intensity != null;

    return _card(
      error: _intensityError,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _cardHeader(
            Icons.speed_rounded,
            'Mood intensity',
            'How strongly are you feeling this mood?',
            trailing: _valueChip(
              selected ? '${_intensity!.round()}/10' : 'Select',
              active: selected,
            ),
          ),
          const SizedBox(height: 14),
          SliderTheme(
            data: SliderTheme.of(context).copyWith(
              activeTrackColor: AppColors.mint,
              inactiveTrackColor: AppColors.lightMint,
              thumbColor: AppColors.mint,
              overlayColor: AppColors.mint.withValues(alpha: 0.14),
              trackHeight: 6,
              thumbShape: const RoundSliderThumbShape(
                enabledThumbRadius: 10,
              ),
            ),
            child: Slider(
              value: _intensity ?? 5,
              min: 1,
              max: 10,
              divisions: 9,
              onChanged: (value) {
                setState(() {
                  _intensity = value;
                  _intensityError = null;
                });
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Very low',
                  style: TextStyle(
                    color: AppColors.navy.withValues(alpha: 0.4),
                    fontSize: 11,
                  ),
                ),
                Text(
                  'Very high',
                  style: TextStyle(
                    color: AppColors.navy.withValues(alpha: 0.4),
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFactorsCard() {
    return _card(
      error: _reasonError,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _cardHeader(
            Icons.hub_outlined,
            'What may be affecting your mood?',
            'Select all that apply.',
            trailing: _valueChip(
              '${_selectedFactors.length} selected',
              active: _selectedFactors.isNotEmpty,
            ),
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 9,
            runSpacing: 10,
            children: _factors.map((factor) {
              final selected = _selectedFactors.contains(factor);

              return MouseRegion(
                cursor: SystemMouseCursors.click,
                child: GestureDetector(
                  onTap: () => _toggleFactor(factor),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 160),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 15,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: selected ? AppColors.lightMint : Colors.white,
                      borderRadius: BorderRadius.circular(22),
                      border: Border.all(
                        color:
                        selected ? AppColors.mint : AppColors.borderMint,
                        width: selected ? 1.4 : 1,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (selected) ...[
                          const Icon(
                            Icons.check_rounded,
                            color: AppColors.mint,
                            size: 15,
                          ),
                          const SizedBox(width: 5),
                        ],
                        Text(
                          factor,
                          style: TextStyle(
                            color: selected
                                ? AppColors.navy
                                : AppColors.navy.withValues(alpha: 0.65),
                            fontSize: 12.5,
                            fontWeight:
                            selected ? FontWeight.w700 : FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildNoteCard() {
    return _card(
      error: _commentError,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _cardHeader(
            Icons.edit_note_rounded,
            'Add a note',
            'Write anything you would like to remember.',
          ),
          const SizedBox(height: 16),
          Container(
            decoration: BoxDecoration(
              color: AppColors.background,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppColors.borderMint),
            ),
            child: TextField(
              controller: _noteController,
              maxLines: 5,
              maxLength: 300,
              onChanged: (value) {
                if (value.trim().isNotEmpty && _commentError != null) {
                  setState(() {
                    _commentError = null;
                  });
                }
              },
              style: const TextStyle(
                color: AppColors.navy,
                fontSize: 14,
                height: 1.5,
              ),
              decoration: InputDecoration(
                hintText: 'How are you feeling today?',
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
          ),
        ],
      ),
    );
  }

  Widget _buildSaveButton() {
    return SizedBox(
      width: double.infinity,
      height: 56,
      child: FilledButton(
        onPressed: _saveMood,
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.mint,
          foregroundColor: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(17),
          ),
        ),
        child: const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.check_circle_outline_rounded, size: 20),
            SizedBox(width: 9),
            Text(
              'Save Mood',
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
            ),
          ],
        ),
      ),
    );
  }

  // ==========================================================
  // HISTORY
  // ==========================================================

  Widget _buildMoodHistory() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Container(
              width: 4,
              height: 38,
              margin: const EdgeInsets.only(right: 12),
              decoration: BoxDecoration(
                color: AppColors.mint,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Mood History',
                    style: TextStyle(
                      color: AppColors.navy,
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.3,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Look back at how your mood has been changing.',
                    style: TextStyle(
                      color: AppColors.navy.withValues(alpha: 0.58),
                      fontSize: 12.5,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 18),
        if (_isLoadingHistory)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(32),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: AppColors.borderMint),
            ),
            child: const Center(
              child: CircularProgressIndicator(
                color: AppColors.mint,
                strokeWidth: 2.5,
              ),
            ),
          )
        else if (_moodHistory.isEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(26),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(22),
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
                    Icons.history_rounded,
                    color: AppColors.mint,
                    size: 28,
                  ),
                ),
                const SizedBox(height: 14),
                const Text(
                  'No mood history yet',
                  style: TextStyle(
                    color: AppColors.navy,
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Your saved mood entries will appear here.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: AppColors.navy.withValues(alpha: 0.55),
                    fontSize: 12.5,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          )
        else
          Column(
            children:
            _moodHistory.map((entry) => _buildMoodHistoryCard(entry)).toList(),
          ),
      ],
    );
  }

  Widget _buildMoodHistoryCard(Map<String, dynamic> entry) {
    final mood = entry['mood']?.toString() ?? 'Okay';
    final intensity = (entry['moodIntensity'] ?? 0).toString();

    final factors = entry['factors'] is List
        ? List<String>.from(
      entry['factors'].map((factor) => factor.toString()),
    )
        : <String>[];

    final note = entry['note']?.toString() ?? '';

    final createdAt = DateTime.tryParse(
      entry['createdAt']?.toString() ?? '',
    );

    final moodEmoji = _getMoodEmoji(mood);
    final moodColor = _getMoodColor(mood);

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.borderMint),
        boxShadow: [
          BoxShadow(
            color: AppColors.navy.withValues(alpha: 0.03),
            blurRadius: 14,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  color: moodColor.withValues(alpha: 0.18),
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Text(
                    moodEmoji,
                    style: const TextStyle(fontSize: 26),
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _displayMood(mood),
                      style: const TextStyle(
                        color: AppColors.navy,
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      createdAt != null
                          ? _formatMoodDate(createdAt)
                          : 'Date unavailable',
                      style: TextStyle(
                        color: AppColors.navy.withValues(alpha: 0.5),
                        fontSize: 11.5,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  MouseRegion(
                    cursor: SystemMouseCursors.click,
                    child: GestureDetector(
                      onTap: () {
                        final moodId = entry['_id']?.toString();

                        if (moodId != null && moodId.isNotEmpty) {
                          _deleteMood(moodId);
                        }
                      },
                      child: Container(
                        width: 34,
                        height: 34,
                        decoration: BoxDecoration(
                          color: Colors.red.withValues(alpha: 0.08),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(
                          Icons.delete_outline_rounded,
                          color: Colors.red,
                          size: 18,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.lightMint,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      '$intensity / 10',
                      style: const TextStyle(
                        color: AppColors.mint,
                        fontSize: 11.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
          if (factors.isNotEmpty) ...[
            const SizedBox(height: 14),
            Wrap(
              spacing: 7,
              runSpacing: 7,
              children: factors.map((factor) {
                return Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 11,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.lightMint,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    factor,
                    style: const TextStyle(
                      color: AppColors.navy,
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                );
              }).toList(),
            ),
          ],
          if (note.trim().isNotEmpty) ...[
            const SizedBox(height: 14),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(13),
              decoration: BoxDecoration(
                color: AppColors.background,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Text(
                note,
                style: TextStyle(
                  color: AppColors.navy.withValues(alpha: 0.7),
                  fontSize: 13,
                  height: 1.5,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  // ==========================================================
  // PRIVACY
  // ==========================================================

  Widget _buildPrivacyNote() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.7),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.borderMint),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.lock_outline_rounded,
            color: AppColors.navy.withValues(alpha: 0.45),
            size: 18,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'Your mood entries are private and are currently stored '
                  'only for this session.',
              style: TextStyle(
                color: AppColors.navy.withValues(alpha: 0.55),
                fontSize: 12,
                height: 1.45,
              ),
            ),
          ),
        ],
      ),
    );
  }
}