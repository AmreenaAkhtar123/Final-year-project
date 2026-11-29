import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'package:record/record.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:http_parser/http_parser.dart';
import '../core/config/api_config.dart';
import '../core/constants/app_colors.dart';

// Same responsive breakpoints as CheckInScreen and EmotionScreen.
const double _kTablet = 600;
const double _kDesktop = 900;

const Color _kDanger = Color(0xFFB54747);

class VoiceScreen extends StatefulWidget {
  const VoiceScreen({super.key});

  @override
  State<VoiceScreen> createState() => _VoiceScreenState();
}

class _VoiceScreenState extends State<VoiceScreen>
    with SingleTickerProviderStateMixin {
  final AudioRecorder _recorder = AudioRecorder();
  final AudioPlayer _audioPlayer = AudioPlayer();

  StreamSubscription<void>? _playerCompleteSubscription;

  bool _isRecording = false;
  bool _isPlaying = false;
  bool _isAnalyzing = false;

  String? _recordedPath;
  String? _errorMessage;
  String _selectedLanguage = 'english';

  String? _detectedMood;
  int? _confidence;
  String? _moodDescription;

  late final AnimationController _pulseController;

  @override
  void initState() {
    super.initState();

    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat(reverse: true);

    // Subscribe once instead of adding a new listener on every playback.
    _playerCompleteSubscription = _audioPlayer.onPlayerComplete.listen((_) {
      if (mounted) {
        setState(() => _isPlaying = false);
      }
    });
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _playerCompleteSubscription?.cancel();
    _recorder.dispose();
    _audioPlayer.dispose();
    super.dispose();
  }

  // ============================================================
  // EMOTION HELPERS (logic unchanged)
  // ============================================================

  String _getMoodEmoji() {
    switch (_detectedMood?.toLowerCase()) {
      case 'happy':
      case 'joy':
      case 'love':
        return '😊';
      case 'calm':
        return '😌';
      case 'sad':
      case 'sadness':
        return '😔';
      case 'angry':
      case 'anger':
        return '😠';
      case 'fearful':
      case 'fear':
      case 'anxious':
        return '😟';
      case 'disgust':
        return '😖';
      case 'surprised':
      case 'surprise':
        return '😮';
      case 'neutral':
        return '😐';
      default:
        return '🎙️';
    }
  }

  String _describeEmotion(String emotion) {
    switch (emotion.toLowerCase()) {
      case 'happy':
      case 'joy':
        return 'The voice model detected a happy emotional pattern. '
            'Consider what may be contributing to how you feel.';

      case 'calm':
        return 'The voice model detected a calm emotional pattern. '
            'Take a moment to reflect on your current wellbeing.';

      case 'sad':
      case 'sadness':
        return 'The voice model detected a sadness-related emotional '
            'pattern. If you are feeling low, consider taking a gentle '
            'moment for yourself.';

      case 'angry':
      case 'anger':
        return 'The voice model detected an anger-related emotional '
            'pattern. A pause and a few comfortable breaths may help '
            'you reflect.';

      case 'fearful':
      case 'fear':
        return 'The voice model detected a fear-related emotional '
            'pattern. Take your time and notice what would help you '
            'feel supported.';

      case 'disgust':
        return 'The voice model detected a disgust-related emotional '
            'pattern. Reflect on your experience and what may be behind it.';

      case 'surprised':
      case 'surprise':
        return 'The voice model detected a surprise-related emotional '
            'pattern. Consider what may have prompted this response.';

      case 'neutral':
        return 'The voice model detected a neutral emotional pattern. '
            'You can use this moment to check in with yourself.';

      default:
        return 'The voice model detected a $emotion emotional pattern. '
            'Use this result as a starting point for personal reflection.';
    }
  }

  String _normalizeEmotion(String emotion) {
    return emotion
        .trim()
        .toLowerCase()
        .split(RegExp(r'[\s_-]+'))
        .where((word) => word.isNotEmpty)
        .map((word) => '${word[0].toUpperCase()}${word.substring(1)}')
        .join(' ');
  }

  /// Accent colour per detected emotion (display only).
  Color _accentColor() {
    switch (_detectedMood?.toLowerCase()) {
      case 'happy':
      case 'joy':
      case 'love':
        return const Color(0xFFE5A93B);
      case 'calm':
        return AppColors.mint;
      case 'sad':
      case 'sadness':
        return const Color(0xFF5B8DEF);
      case 'angry':
      case 'anger':
        return const Color(0xFFD65A5A);
      case 'fearful':
      case 'fear':
      case 'anxious':
        return const Color(0xFF9B7EDE);
      case 'disgust':
        return const Color(0xFF6FA84F);
      case 'surprised':
      case 'surprise':
        return const Color(0xFFEA8B4A);
      case 'neutral':
      default:
        return const Color(0xFF7A8CA5);
    }
  }

  String get _confidenceLabel {
    final c = _confidence ?? 0;
    if (c >= 80) return 'High';
    if (c >= 60) return 'Moderate';
    return 'Low';
  }

  // ============================================================
  // RECORDING (logic unchanged)
  // ============================================================


  Future<void> _startRecording() async {
    if (_isRecording || _isAnalyzing) return;

    try {
      setState(() {
        _errorMessage = null;
        _detectedMood = null;
        _confidence = null;
        _moodDescription = null;
      });

      final hasPermission = await _recorder.hasPermission();

      if (!hasPermission) {
        if (!mounted) return;

        setState(() {
          _errorMessage =
          'Microphone permission is required to record your voice.';
        });
        return;
      }

      String path = '';

      // Native platforms require a real temporary file path.
      // Web uses a browser Blob URL, so no temporary directory is needed.
      if (!kIsWeb) {
        final directory = await getTemporaryDirectory();

        path = '${directory.path}/mindmate_voice_'
            '${DateTime.now().millisecondsSinceEpoch}.wav';
      }

      const config = RecordConfig(
        encoder: AudioEncoder.wav,
        sampleRate: 16000,
        numChannels: 1,
      );

      await _recorder.start(config, path: path);

      if (!mounted) {
        await _recorder.stop();
        return;
      }

      setState(() {
        _isRecording = true;
        _recordedPath = null;
        _isPlaying = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _isRecording = false;
        _errorMessage = 'Unable to start recording. '
            'Please check microphone permission and try again. Details: $e';
      });
    }
  }



  Future<void> _stopRecording() async {
    if (!_isRecording) return;

    try {
      final path = await _recorder.stop();

      if (!mounted) return;

      if (path == null || path.isEmpty) {
        setState(() {
          _isRecording = false;
          _recordedPath = null;
          _errorMessage =
          'The recording could not be saved. Please record again.';
        });
        return;
      }

      // Chrome returns a Blob URL, not a filesystem path.
      if (kIsWeb) {
        setState(() {
          _isRecording = false;
          _recordedPath = path;
          _errorMessage = null;
        });
        return;
      }

      // Android and other native platforms use a real file path.
      final file = File(path);

      if (!await file.exists() || await file.length() == 0) {
        setState(() {
          _isRecording = false;
          _recordedPath = null;
          _errorMessage =
          'The recording is empty. Please try recording again.';
        });
        return;
      }

      setState(() {
        _isRecording = false;
        _recordedPath = path;
        _errorMessage = null;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _isRecording = false;
        _errorMessage = 'Unable to stop recording: $e';
      });
    }
  }


  // ============================================================
  // PLAYBACK (logic unchanged)
  // ============================================================


  Future<void> _togglePlayback() async {
    final path = _recordedPath;

    if (path == null || _isAnalyzing || _isRecording) return;

    try {
      if (_isPlaying) {
        await _audioPlayer.stop();

        if (mounted) {
          setState(() => _isPlaying = false);
        }
      } else {
        if (kIsWeb) {
          await _audioPlayer.play(UrlSource(path));
        } else {
          await _audioPlayer.play(DeviceFileSource(path));
        }

        if (mounted) {
          setState(() => _isPlaying = true);
        }
      }
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _isPlaying = false;
        _errorMessage = 'Unable to play the recording: $e';
      });
    }
  }


  // ============================================================
  // DELETE RECORDING (logic unchanged)
  // ============================================================

  Future<void> _deleteRecording() async {
    if (_isAnalyzing || _isRecording) return;

    try {
      final path = _recordedPath;

      if (_isPlaying) {
        await _audioPlayer.stop();
      }

      // Only native platforms need filesystem deletion.
      // Chrome stores recordings as browser Blob URLs.
      if (!kIsWeb && path != null) {
        final file = File(path);

        if (await file.exists()) {
          await file.delete();
        }
      }

      if (!mounted) return;

      setState(() {
        _recordedPath = null;
        _isPlaying = false;
        _detectedMood = null;
        _confidence = null;
        _moodDescription = null;
        _errorMessage = null;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _errorMessage = 'Unable to delete the recording: $e';
      });
    }
  }

  // ============================================================
  // VOICE EMOTION ANALYSIS (logic unchanged)
  // ============================================================

  Future<void> _analyzeVoice() async {
    if (_isAnalyzing || _isRecording) return;

    final path = _recordedPath;

    if (path == null) {
      setState(() {
        _errorMessage = 'Please record your voice first.';
      });
      return;
    }

    try {
      if (kIsWeb) {
        // Chrome recordings are stored as browser Blob URLs.
        final audioResponse = await http.get(Uri.parse(path));

        if (audioResponse.statusCode != 200 ||
            audioResponse.bodyBytes.isEmpty) {
          throw Exception('The browser recording is empty or unavailable.');
        }
      } else {
        // Android and other native platforms use filesystem paths.
        final audioFile = File(path);

        if (!await audioFile.exists() || await audioFile.length() == 0) {
          throw Exception('The recording is empty or no longer exists.');
        }
      }
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _errorMessage = 'Unable to read the recording: '
            '${e.toString().replaceFirst('Exception: ', '')} '
            'Please record again.';
      });
      return;
    }

    if (!mounted) return;

    setState(() {
      _errorMessage = null;
      _isAnalyzing = true;
      _detectedMood = null;
      _confidence = null;
      _moodDescription = null;
    });

    try {
      final request = http.MultipartRequest(
        'POST',
        Uri.parse(ApiConfig.voiceEmotionUrl),
      );

      request.fields['language'] = _selectedLanguage;


      if (kIsWeb) {
        final audioResponse = await http.get(Uri.parse(path));

        if (audioResponse.statusCode != 200 ||
            audioResponse.bodyBytes.isEmpty) {
          throw Exception('Unable to read the browser recording.');
        }

        request.files.add(
          http.MultipartFile.fromBytes(
            'file',
            audioResponse.bodyBytes,
            filename: 'voice_recording.wav',
            contentType: MediaType('audio', 'wav'),
          ),
        );
      } else {
        request.files.add(
          await http.MultipartFile.fromPath(
            'file',
            path,
            filename: 'voice_recording.wav',
            contentType: MediaType('audio', 'wav'),
          ),
        );
      }


      final streamedResponse = await request.send().timeout(
        const Duration(seconds: 130),
      );

      final response = await http.Response.fromStream(streamedResponse);

      Map<String, dynamic> result;

      try {
        final decoded = jsonDecode(response.body);

        if (decoded is! Map) {
          throw const FormatException('Unexpected response format.');
        }

        result = Map<String, dynamic>.from(decoded);
      } on FormatException {
        throw Exception(
          'The server returned an invalid response. '
              'Please check the backend logs.',
        );
      }

      if (response.statusCode < 200 ||
          response.statusCode >= 300 ||
          result['success'] != true) {
        final serverMessage = result['message'] ?? result['detail'];

        throw Exception(
          serverMessage?.toString() ??
              'Voice analysis failed with HTTP ${response.statusCode}.',
        );
      }

      final emotionValue = result['predicted_emotion'] ?? result['emotion'];

      final confidenceValue = result['confidence'];

      if (emotionValue is! String || confidenceValue is! num) {
        throw Exception(
          'The server response is missing the emotion or confidence.',
        );
      }

      final rawEmotion = emotionValue.trim();

      if (rawEmotion.isEmpty) {
        throw Exception('The model returned an empty emotion label.');
      }

      final rawConfidence = confidenceValue.toDouble();

      if (!rawConfidence.isFinite || rawConfidence < 0 || rawConfidence > 100) {
        throw Exception('The server returned an invalid confidence value.');
      }

      // Model APIs usually return 0–1; also accept 0–100.
      final confidencePercent = rawConfidence <= 1
          ? (rawConfidence * 100).round()
          : rawConfidence.round();

      final boundedConfidence = confidencePercent.clamp(0, 100).toInt();

      final normalizedEmotion = _normalizeEmotion(rawEmotion);
      final description = _describeEmotion(rawEmotion);

      if (!mounted) return;

      setState(() {
        _isAnalyzing = false;
        _detectedMood = normalizedEmotion;
        _confidence = boundedConfidence;
        _moodDescription = description;
        _errorMessage = null;
      });
    } on TimeoutException {
      if (!mounted) return;

      setState(() {
        _isAnalyzing = false;
        _errorMessage = 'Voice analysis timed out. Please check that both '
            'backend services are running and try again.';
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _isAnalyzing = false;
        _errorMessage = e.toString().replaceFirst('Exception: ', '');
      });
    } finally {
      if (mounted && _isAnalyzing) {
        setState(() => _isAnalyzing = false);
      }
    }
  }

  void _tryAgain() {
    setState(() {
      _detectedMood = null;
      _confidence = null;
      _moodDescription = null;
      _errorMessage = null;
    });
  }

  // ============================================================
  // ABOUT DETECTION (same content, restyled)
  // ============================================================

  void _showDetectionInfo() {
    showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return Dialog(
          backgroundColor: Colors.white,
          insetPadding: const EdgeInsets.all(20),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(28),
          ),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 460),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 26, 24, 22),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 66,
                      height: 66,
                      decoration: BoxDecoration(
                        color: AppColors.lightMint,
                        shape: BoxShape.circle,
                        border: Border.all(color: AppColors.borderMint),
                      ),
                      child: const Icon(
                        Icons.graphic_eq_rounded,
                        color: AppColors.mint,
                        size: 30,
                      ),
                    ),
                    const SizedBox(height: 17),
                    const Text(
                      'About Voice Analysis',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: AppColors.navy,
                        fontSize: 21,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.3,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'MindMate uses a trained voice emotion model to '
                          'estimate emotional patterns in your recording.\n\n'
                          'The prediction may be incorrect and does not diagnose '
                          'a mental health condition. Your own understanding of '
                          'your feelings matters more than a model prediction.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: AppColors.navy.withValues(alpha: 0.68),
                        fontSize: 13.5,
                        height: 1.6,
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
                            borderRadius: BorderRadius.circular(15),
                          ),
                        ),
                        child: const Text(
                          'Close',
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
          ),
        );
      },
    );
  }

  // ============================================================
  // PROGRESS STEPS (derived from existing state only)
  // ============================================================

  List<_StepInfo> get _steps => [
    _StepInfo(
      'Record your voice',
      _recordedPath != null,
      _isRecording,
    ),
    _StepInfo(
      'Analyze recording',
      _detectedMood != null,
      _isAnalyzing,
    ),
  ];

  String _statusLine() {
    if (_isRecording) return 'Listening…';
    if (_isAnalyzing) return 'Analyzing your voice…';
    if (_detectedMood != null) return 'Insight ready';
    if (_recordedPath != null) return 'Recording ready to analyze';
    return 'Ready to record';
  }

  // ============================================================
  // SHARED BUILDING BLOCKS
  // ============================================================

  Widget _card({
    required Widget child,
    Color? borderColor,
    EdgeInsets? padding,
  }) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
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

  // ============================================================
  // BUILD
  // ============================================================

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

  // ============================================================
  // HEADER
  // ============================================================

  Widget _buildTopBar({required bool wide}) {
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
                'Voice Support',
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
                  _statusLine(),
                  style: TextStyle(
                    color: AppColors.navy.withValues(alpha: 0.5),
                    fontSize: 12,
                  ),
                ),
              ],
            ],
          ),
        ),
        _buildLanguageMenu(),
      ],
    );
  }

  // ============================================================
  // LANGUAGE MENU (header)
  // ============================================================

  Widget _buildLanguageMenu() {
    final isUrdu = _selectedLanguage == 'urdu';

    return PopupMenuButton<String>(
      tooltip: 'Voice language',
      onSelected: (value) {
        setState(() {
          _selectedLanguage = value;
        });
      },
      offset: const Offset(0, 48),
      color: Colors.white,
      elevation: 6,
      shadowColor: AppColors.navy.withValues(alpha: 0.18),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: AppColors.borderMint),
      ),
      itemBuilder: (context) => [
        _languageMenuItem('english', 'English', Icons.language_rounded),
        _languageMenuItem('urdu', 'اردو (Urdu)', Icons.translate_rounded),
      ],
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
          decoration: BoxDecoration(
            color: AppColors.lightMint,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.borderMint),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.translate_rounded,
                  color: AppColors.mint, size: 15),
              const SizedBox(width: 7),
              Text(
                isUrdu ? 'اردو' : 'English',
                style: const TextStyle(
                  color: AppColors.navy,
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(width: 3),
              const Icon(
                Icons.keyboard_arrow_down_rounded,
                color: AppColors.navy,
                size: 18,
              ),
            ],
          ),
        ),
      ),
    );
  }

  PopupMenuItem<String> _languageMenuItem(
      String value,
      String label,
      IconData icon,
      ) {
    final selected = _selectedLanguage == value;

    return PopupMenuItem<String>(
      value: value,
      height: 46,
      child: Row(
        children: [
          Icon(
            icon,
            size: 18,
            color: selected
                ? AppColors.mint
                : AppColors.navy.withValues(alpha: 0.55),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                color: AppColors.navy,
                fontSize: 13.5,
                fontWeight: selected ? FontWeight.w800 : FontWeight.w500,
              ),
            ),
          ),
          if (selected)
            const Icon(Icons.check_rounded, color: AppColors.mint, size: 18),
        ],
      ),
    );
  }

  // ============================================================
  // LAYOUTS
  // ============================================================

  /// Desktop: fixed left panel (recorder) + scrolling right panel.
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
                  _buildRecorderCard(),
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
                  _buildProgressPanel(),
                  ..._buildStateSections(),
                  const SizedBox(height: 18),
                  _buildTipsCard(),
                  const SizedBox(height: 18),
                  _buildPrivacyCard(),
                ],
              ),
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
                const SizedBox(height: 18),
                _buildRecorderCard(),
                ..._buildStateSections(),
                const SizedBox(height: 18),
                if (medium)
                  IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(child: _buildTipsCard()),
                        const SizedBox(width: 18),
                        Expanded(child: _buildPrivacyCard()),
                      ],
                    ),
                  )
                else ...[
                  _buildTipsCard(),
                  const SizedBox(height: 18),
                  _buildPrivacyCard(),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Recording card, analyze button, loading, error and result, in order.
  /// Each block carries its own top spacing so nothing is left when hidden.
  List<Widget> _buildStateSections() {
    return [
      if (_recordedPath != null) ...[
        const SizedBox(height: 18),
        _buildRecordingCard(),
        const SizedBox(height: 14),
        _buildAnalyzeButton(),
      ],
      if (_isAnalyzing) ...[
        const SizedBox(height: 18),
        _buildAnalyzingCard(),
      ],
      if (_errorMessage != null) ...[
        const SizedBox(height: 18),
        _buildError(),
      ],
      if (_detectedMood != null) ...[
        const SizedBox(height: 18),
        _buildAnalysisResult(),
      ],
    ];
  }

  // ============================================================
  // INTRO
  // ============================================================

  Widget _buildIntro({required bool wide}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          wide ? 'Your voice\ntells a story.' : 'Your voice tells a story.',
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
          'Take a moment to speak naturally. '
              'MindMate will help you check in with yourself.',
          style: TextStyle(
            color: AppColors.navy.withValues(alpha: 0.6),
            fontSize: 14,
            height: 1.5,
          ),
        ),
      ],
    );
  }

  // ============================================================
  // PROGRESS
  // ============================================================

  Widget _buildProgressCompact() {
    final steps = _steps;
    final done = steps.where((s) => s.done).length;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.navy, Color(0xFF29495A)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: AppColors.navy.withValues(alpha: 0.14),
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
              const Expanded(
                child: Text(
                  'Your voice check-in',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              Text(
                '$done of ${steps.length} steps',
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.65),
                  fontSize: 11.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              for (int i = 0; i < steps.length; i++) ...[
                Expanded(child: _stepSegment(steps[i])),
                if (i != steps.length - 1) const SizedBox(width: 8),
              ],
            ],
          ),
        ],
      ),
    );
  }

  Widget _stepSegment(_StepInfo step) {
    final active = step.done || step.active;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: SizedBox(
            height: 5,
            child: step.active && !step.done
                ? LinearProgressIndicator(
              backgroundColor: Colors.white.withValues(alpha: 0.14),
              valueColor: const AlwaysStoppedAnimation(AppColors.mint),
            )
                : AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              color: step.done
                  ? AppColors.mint
                  : Colors.white.withValues(alpha: 0.14),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          step.label,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: Colors.white.withValues(alpha: active ? 1 : 0.55),
            fontSize: 10.5,
            height: 1.3,
            fontWeight: active ? FontWeight.w700 : FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Widget _buildProgressPanel() {
    final steps = _steps;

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
          const Text(
            'Your voice check-in',
            style: TextStyle(
              color: Colors.white,
              fontSize: 17,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            _statusLine(),
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.65),
              fontSize: 12.5,
            ),
          ),
          const SizedBox(height: 16),
          Container(height: 1, color: Colors.white.withValues(alpha: 0.1)),
          const SizedBox(height: 10),
          for (final step in steps)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Row(
                children: [
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    width: 22,
                    height: 22,
                    decoration: BoxDecoration(
                      color: step.done
                          ? AppColors.mint
                          : Colors.white.withValues(alpha: 0.08),
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: step.done
                            ? AppColors.mint
                            : Colors.white.withValues(alpha: 0.2),
                      ),
                    ),
                    child: step.done
                        ? const Icon(
                      Icons.check_rounded,
                      color: Colors.white,
                      size: 14,
                    )
                        : step.active
                        ? const Padding(
                      padding: EdgeInsets.all(5),
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: AppColors.mint,
                      ),
                    )
                        : null,
                  ),
                  const SizedBox(width: 12),
                  Text(
                    step.label,
                    style: TextStyle(
                      color: Colors.white.withValues(
                        alpha: (step.done || step.active) ? 1 : 0.6,
                      ),
                      fontSize: 13.5,
                      fontWeight: (step.done || step.active)
                          ? FontWeight.w700
                          : FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  // ============================================================
  // RECORDER CARD (mic, live bars, start/stop)
  // ============================================================

  Widget _buildRecorderCard() {
    final VoidCallback? onTap = _isAnalyzing
        ? null
        : (_isRecording ? _stopRecording : _startRecording);

    final String title = _isRecording
        ? 'Listening to you…'
        : _isAnalyzing
        ? 'Understanding your voice…'
        : _recordedPath != null
        ? 'Recording saved'
        : 'Tap to start speaking';

    final String subtitle = _isRecording
        ? 'Speak freely. There is no right or wrong way.'
        : _recordedPath != null
        ? 'Start again to replace it, or analyze it below.'
        : 'Find a quiet moment and speak naturally.';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(22, 22, 22, 22),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(26),
        border: Border.all(
          color: _isRecording
              ? AppColors.mint.withValues(alpha: 0.8)
              : AppColors.borderMint,
          width: _isRecording ? 1.6 : 1,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.navy.withValues(alpha: 0.05),
            blurRadius: 22,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              _statePill(),
              const Spacer(),
              Icon(
                Icons.mic_rounded,
                color: AppColors.navy.withValues(alpha: 0.3),
                size: 18,
              ),
            ],
          ),
          const SizedBox(height: 22),
          AnimatedBuilder(
            animation: _pulseController,
            builder: (context, _) {
              final t = _pulseController.value;

              return SizedBox(
                width: 190,
                height: 190,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    if (_isRecording) ...[
                      Transform.scale(
                        scale: 1 + t * 0.12,
                        child: Container(
                          width: 190,
                          height: 190,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: AppColors.mint.withValues(alpha: 0.10),
                          ),
                        ),
                      ),
                      Transform.scale(
                        scale: 1 + t * 0.06,
                        child: Container(
                          width: 164,
                          height: 164,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: AppColors.mint.withValues(alpha: 0.16),
                          ),
                        ),
                      ),
                    ] else
                      Container(
                        width: 170,
                        height: 170,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: AppColors.lightMint.withValues(alpha: 0.6),
                        ),
                      ),
                    MouseRegion(
                      cursor: onTap == null
                          ? SystemMouseCursors.basic
                          : SystemMouseCursors.click,
                      child: GestureDetector(
                        onTap: onTap,
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 220),
                          width: 132,
                          height: 132,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: _isRecording
                                  ? const [AppColors.mint, AppColors.navy]
                                  : const [Colors.white, AppColors.lightMint],
                            ),
                            border: Border.all(
                              color: AppColors.mint.withValues(alpha: 0.55),
                              width: 2,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.mint.withValues(alpha: 0.22),
                                blurRadius: 24,
                                spreadRadius: 2,
                              ),
                            ],
                          ),
                          child: Icon(
                            _isRecording
                                ? Icons.stop_rounded
                                : Icons.mic_none_rounded,
                            size: 56,
                            color:
                            _isRecording ? Colors.white : AppColors.navy,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
          const SizedBox(height: 14),
          SizedBox(
            height: 40,
            child: _buildLiveBars(),
          ),
          const SizedBox(height: 14),
          Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppColors.navy,
              fontSize: 17,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.2,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: AppColors.navy.withValues(alpha: 0.58),
              fontSize: 12.5,
              height: 1.45,
            ),
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            height: 56,
            child: ElevatedButton(
              onPressed: onTap,
              style: ElevatedButton.styleFrom(
                backgroundColor:
                _isRecording ? AppColors.navy : AppColors.mint,
                disabledBackgroundColor:
                AppColors.mint.withValues(alpha: 0.5),
                disabledForegroundColor: Colors.white,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(17),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    _isRecording
                        ? Icons.stop_circle_outlined
                        : Icons.mic_rounded,
                    size: 21,
                  ),
                  const SizedBox(width: 9),
                  Text(
                    _isRecording
                        ? 'Finish recording'
                        : (_recordedPath != null
                        ? 'Record again'
                        : 'Start speaking'),
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _statePill() {
    final Color dot;
    final String text;

    if (_isRecording) {
      dot = _kDanger;
      text = 'Recording';
    } else if (_isAnalyzing) {
      dot = const Color(0xFFE5A93B);
      text = 'Analyzing';
    } else if (_recordedPath != null) {
      dot = AppColors.mint;
      text = 'Recorded';
    } else {
      dot = AppColors.navy.withValues(alpha: 0.3);
      text = 'Idle';
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.lightMint,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.borderMint),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(color: dot, shape: BoxShape.circle),
          ),
          const SizedBox(width: 7),
          Text(
            text,
            style: const TextStyle(
              color: AppColors.navy,
              fontSize: 11,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }

  /// Animated bars while recording, flat resting bars otherwise.
  Widget _buildLiveBars() {
    const count = 25;

    return AnimatedBuilder(
      animation: _pulseController,
      builder: (context, _) {
        return Row(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: List.generate(count, (i) {
            double h = 5;

            if (_isRecording) {
              final phase = (_pulseController.value + i * 0.09) % 1.0;
              final envelope = 0.45 + 0.55 * math.sin(i / (count - 1) * math.pi);
              h = 6 +
                  30 *
                      envelope *
                      (0.5 + 0.5 * math.sin(phase * 2 * math.pi));
            }

            return AnimatedContainer(
              duration: const Duration(milliseconds: 120),
              width: 3.5,
              height: h,
              margin: const EdgeInsets.symmetric(horizontal: 2),
              decoration: BoxDecoration(
                color: _isRecording
                    ? AppColors.mint
                    : AppColors.mint.withValues(alpha: 0.28),
                borderRadius: BorderRadius.circular(10),
              ),
            );
          }),
        );
      },
    );
  }

  // ============================================================
  // RECORDING CARD
  // ============================================================

  Widget _buildRecordingCard() {
    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: const BoxDecoration(
                  color: AppColors.lightMint,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.audiotrack_rounded,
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
                      'Voice recording ready',
                      style: TextStyle(
                        color: AppColors.navy,
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    SizedBox(height: 3),
                    Text(
                      'WAV audio · ready to analyze',
                      style: TextStyle(
                        color: Color(0x8C0F2A3D),
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              Tooltip(
                message: _isPlaying ? 'Stop playback' : 'Play recording',
                child: IconButton(
                  onPressed: _isAnalyzing ? null : _togglePlayback,
                  style: IconButton.styleFrom(
                    backgroundColor: AppColors.lightMint,
                    fixedSize: const Size(42, 42),
                  ),
                  icon: Icon(
                    _isPlaying
                        ? Icons.stop_rounded
                        : Icons.play_arrow_rounded,
                    color: AppColors.navy,
                  ),
                ),
              ),
              const SizedBox(width: 4),
              Tooltip(
                message: 'Delete recording',
                child: IconButton(
                  onPressed: _isAnalyzing ? null : _deleteRecording,
                  style: IconButton.styleFrom(
                    fixedSize: const Size(42, 42),
                  ),
                  icon: const Icon(
                    Icons.delete_outline_rounded,
                    color: _kDanger,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 14),
            decoration: BoxDecoration(
              color: AppColors.background,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.borderMint),
            ),
            child: _buildWaveform(),
          ),
        ],
      ),
    );
  }

  Widget _buildWaveform() {
    const heights = <double>[
      12, 20, 15, 28, 18, 34, 22, 16, 30, 20, 38, 25,
      16, 27, 18, 32, 21, 14, 26, 18, 30, 20, 13, 24,
    ];

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: heights.map((height) {
        return AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          width: 3.5,
          height: height,
          margin: const EdgeInsets.symmetric(horizontal: 2),
          decoration: BoxDecoration(
            color: _isPlaying
                ? AppColors.mint
                : AppColors.mint.withValues(alpha: 0.5),
            borderRadius: BorderRadius.circular(10),
          ),
        );
      }).toList(),
    );
  }

  // ============================================================
  // ANALYZE BUTTON
  // ============================================================

  Widget _buildAnalyzeButton() {
    return SizedBox(
      width: double.infinity,
      height: 56,
      child: ElevatedButton(
        onPressed: _isAnalyzing || _isRecording ? null : _analyzeVoice,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.mint,
          foregroundColor: Colors.white,
          disabledBackgroundColor: AppColors.mint.withValues(alpha: 0.6),
          disabledForegroundColor: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(17),
          ),
        ),
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 200),
          child: _isAnalyzing
              ? const Row(
            key: ValueKey('analyzing'),
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2.3,
                  color: Colors.white,
                ),
              ),
              SizedBox(width: 10),
              Text(
                'Analyzing…',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          )
              : const Row(
            key: ValueKey('analyze'),
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.auto_awesome_rounded, size: 20),
              SizedBox(width: 9),
              Text(
                'Analyze my voice',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ============================================================
  // ANALYZING CARD
  // ============================================================

  Widget _buildAnalyzingCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: AppColors.lightMint.withValues(alpha: 0.7),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.borderMint),
      ),
      child: Column(
        children: [
          const SizedBox(
            width: 34,
            height: 34,
            child: CircularProgressIndicator(
              strokeWidth: 3,
              valueColor: AlwaysStoppedAnimation<Color>(AppColors.mint),
            ),
          ),
          const SizedBox(height: 15),
          const Text(
            'Analyzing your voice',
            style: TextStyle(
              color: AppColors.navy,
              fontSize: 16,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'MindMate is preparing your mood insight…',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: AppColors.navy.withValues(alpha: 0.6),
              fontSize: 12.5,
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // ANALYSIS RESULT
  // ============================================================

  Widget _buildAnalysisResult() {
    final confidence = _confidence ?? 0;
    final accent = _accentColor();

    return _card(
      padding: const EdgeInsets.fromLTRB(22, 22, 22, 18),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: const BoxDecoration(
                  color: AppColors.mint,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                'VOICE MOOD',
                style: TextStyle(
                  color: AppColors.navy.withValues(alpha: 0.55),
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.3,
                ),
              ),
              const Spacer(),
              Container(
                padding:
                const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: AppColors.lightMint,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.borderMint),
                ),
                child: const Text(
                  'MODEL RESULT',
                  style: TextStyle(
                    color: AppColors.navy,
                    fontSize: 9.5,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.7,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Container(
            width: 124,
            height: 124,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: accent.withValues(alpha: 0.14),
              border: Border.all(
                color: accent.withValues(alpha: 0.6),
                width: 2,
              ),
              boxShadow: [
                BoxShadow(
                  color: accent.withValues(alpha: 0.2),
                  blurRadius: 24,
                  spreadRadius: 2,
                ),
              ],
            ),
            child: Center(
              child: Text(
                _getMoodEmoji(),
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 54, height: 1),
              ),
            ),
          ),
          const SizedBox(height: 18),
          Text(
            'Detected mood',
            style: TextStyle(
              color: AppColors.navy.withValues(alpha: 0.55),
              fontSize: 12.5,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            _detectedMood ?? '',
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppColors.navy,
              fontSize: 30,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.5,
            ),
          ),
          const SizedBox(height: 22),
          Row(
            children: [
              const Text(
                'Confidence',
                style: TextStyle(
                  color: AppColors.navy,
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding:
                const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: AppColors.lightMint,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  _confidenceLabel,
                  style: const TextStyle(
                    color: AppColors.navy,
                    fontSize: 10.5,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              const Spacer(),
              Text(
                '$confidence%',
                style: const TextStyle(
                  color: AppColors.mint,
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: LinearProgressIndicator(
              value: confidence / 100,
              minHeight: 8,
              backgroundColor: AppColors.lightMint,
              valueColor: const AlwaysStoppedAnimation<Color>(AppColors.mint),
            ),
          ),
          const SizedBox(height: 22),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.lightMint.withValues(alpha: 0.55),
              borderRadius: BorderRadius.circular(18),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.auto_awesome_rounded,
                    color: AppColors.mint,
                    size: 18,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Your wellbeing insight',
                        style: TextStyle(
                          color: AppColors.navy,
                          fontSize: 13.5,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        _moodDescription ?? '',
                        style: TextStyle(
                          color: AppColors.navy.withValues(alpha: 0.7),
                          fontSize: 12.5,
                          height: 1.55,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: _showDetectionInfo,
              borderRadius: BorderRadius.circular(15),
              child: Container(
                width: double.infinity,
                padding:
                const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
                decoration: BoxDecoration(
                  border: Border.all(color: AppColors.borderMint),
                  borderRadius: BorderRadius.circular(15),
                ),
                child: const Row(
                  children: [
                    Icon(
                      Icons.info_outline_rounded,
                      color: AppColors.mint,
                      size: 18,
                    ),
                    SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'About this insight',
                        style: TextStyle(
                          color: AppColors.navy,
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    Icon(
                      Icons.chevron_right_rounded,
                      color: AppColors.navy,
                      size: 20,
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            height: 50,
            child: OutlinedButton.icon(
              onPressed: _tryAgain,
              icon: const Icon(Icons.refresh_rounded, size: 18),
              label: const Text(
                'Analyze another recording',
                style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700),
              ),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.navy,
                backgroundColor: Colors.white,
                side: const BorderSide(color: AppColors.borderMint),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // ERROR (inline alert, same pattern as check-in validation)
  // ============================================================

  Widget _buildError() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 14, 6, 14),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF5F5),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: Colors.red.withValues(alpha: 0.5),
          width: 1.4,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.only(top: 1),
            child: Icon(
              Icons.error_outline_rounded,
              color: Colors.red,
              size: 20,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Text(
                _errorMessage ?? '',
                style: const TextStyle(
                  color: Colors.red,
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  height: 1.45,
                ),
              ),
            ),
          ),
          IconButton(
            tooltip: 'Dismiss',
            onPressed: () => setState(() => _errorMessage = null),
            visualDensity: VisualDensity.compact,
            icon: const Icon(Icons.close_rounded, color: Colors.red, size: 18),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // TIPS + PRIVACY
  // ============================================================

  Widget _buildTipsCard() {
    const tips = [
      (Icons.volume_off_outlined, 'Find a quiet place with little background noise.'),
      (Icons.record_voice_over_outlined, 'Speak in your own words, at a natural pace.'),
      (Icons.translate_rounded, 'Choose your language from the menu in the top bar.'),
    ];

    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _cardHeader(
            Icons.tips_and_updates_outlined,
            'For best results',
            'A few seconds of natural speech is enough.',
          ),
          const SizedBox(height: 14),
          for (final tip in tips)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(tip.$1, color: AppColors.mint, size: 19),
                  const SizedBox(width: 11),
                  Expanded(
                    child: Text(
                      tip.$2,
                      style: TextStyle(
                        color: AppColors.navy.withValues(alpha: 0.7),
                        fontSize: 12.5,
                        height: 1.45,
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildPrivacyCard() {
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
              Icons.lock_outline_rounded,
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
                  'Your privacy matters',
                  style: TextStyle(
                    color: AppColors.navy,
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  'Your recording is sent to the MindMate backend for '
                      'emotion analysis. Avoid including sensitive personal '
                      'information in your recording.',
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
}

// ============================================================
// SMALL HELPER TYPE
// ============================================================

class _StepInfo {
  final String label;
  final bool done;
  final bool active;

  const _StepInfo(this.label, this.done, this.active);
}
