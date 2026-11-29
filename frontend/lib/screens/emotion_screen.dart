import 'dart:convert';
import 'dart:typed_data';

import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import 'package:image/image.dart' as img;
import 'package:shared_preferences/shared_preferences.dart';
import '../core/config/api_config.dart';
import '../core/constants/app_colors.dart';
import 'emotion_result_screen.dart';

// Same responsive breakpoints as CheckInScreen.
const double _kTablet = 600;
const double _kDesktop = 900;

const Color _kDanger = Color(0xFFB54747);

class EmotionScreen extends StatefulWidget {
  const EmotionScreen({super.key});

  @override
  State<EmotionScreen> createState() => _EmotionScreenState();
}

class _EmotionScreenState extends State<EmotionScreen> {
  CameraController? _cameraController;
  List<CameraDescription> _cameras = [];

  bool _isCameraInitialized = false;
  bool _isLoadingCamera = true;
  bool _cameraError = false;
  bool _isDetecting = false;
  bool _isCapturing = false;

  Uint8List? _capturedImageBytes;

  final List<Map<String, dynamic>> _emotionHistory = [];

  @override
  void initState() {
    super.initState();
    _initializeCamera();
    _loadEmotionHistory();
  }

  Future<void> _loadEmotionHistory() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('auth_token');

      if (token == null || token.isEmpty) {
        debugPrint('No authentication token found.');
        return;
      }

      final response = await http.get(
        Uri.parse(ApiConfig.facialEmotionHistoryUrl),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      debugPrint('Facial history status: ${response.statusCode}');
      debugPrint('Facial history response: ${response.body}');

      if (response.statusCode != 200) {
        throw Exception('Failed to load emotion history.');
      }

      final decoded = jsonDecode(response.body);

      if (decoded is! Map || decoded['success'] != true) {
        throw Exception('Invalid emotion history response.');
      }

      final records = decoded['history'];

      if (records is! List) {
        throw Exception('Invalid history data received.');
      }

      final loadedHistory = records.map<Map<String, dynamic>>((record) {
        final emotion = record['emotion'].toString();
        final confidence = (record['confidence'] as num).toDouble();

        return {
          '_id': record['_id'].toString(),
          'emotion': emotion,
          'emoji': _emojiFor(emotion),
          'confidence': confidence,
          'time': _formatHistoryTime(record['createdAt']?.toString()),
        };
      }).toList();

      if (!mounted) return;

      setState(() {
        _emotionHistory
          ..clear()
          ..addAll(loadedHistory);
      });
    } catch (e, stackTrace) {
      debugPrint('Load emotion history error: $e');
      debugPrintStack(stackTrace: stackTrace);
    }
  }

  String _formatHistoryTime(String? dateString) {
    if (dateString == null) return 'Unknown date';

    final date = DateTime.tryParse(dateString)?.toLocal();

    if (date == null) return 'Unknown date';

    final now = DateTime.now();
    final hour = date.hour % 12 == 0 ? 12 : date.hour % 12;
    final minute = date.minute.toString().padLeft(2, '0');
    final period = date.hour >= 12 ? 'PM' : 'AM';

    final time = '$hour:$minute $period';

    if (date.year == now.year &&
        date.month == now.month &&
        date.day == now.day) {
      return 'Today, $time';
    }

    final yesterday = now.subtract(const Duration(days: 1));

    if (date.year == yesterday.year &&
        date.month == yesterday.month &&
        date.day == yesterday.day) {
      return 'Yesterday, $time';
    }

    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];

    return '${months[date.month - 1]} ${date.day}, $time';
  }

  // ==========================================================
  // CAMERA INITIALIZATION (logic unchanged)
  // ==========================================================


  Future<void> _initializeCamera() async {
    CameraController? controller;

    try {
      _cameras = await availableCameras();

      if (_cameras.isEmpty) {
        throw Exception('No camera is available on this device.');
      }

      CameraDescription selectedCamera = _cameras.first;

      for (final camera in _cameras) {
        if (camera.lensDirection == CameraLensDirection.front) {
          selectedCamera = camera;
          break;
        }
      }

      controller = CameraController(
        selectedCamera,
        ResolutionPreset.medium,
        enableAudio: false,
      );

      _cameraController = controller;

      await controller.initialize();

      if (!mounted) {
        await controller.dispose();
        return;
      }

      setState(() {
        _isCameraInitialized = true;
        _isLoadingCamera = false;
        _cameraError = false;
      });
    } catch (e) {
      debugPrint('Camera initialization error: $e');

      if (controller != null) {
        await controller.dispose();
        if (identical(_cameraController, controller)) {
          _cameraController = null;
        }
      }

      if (!mounted) return;

      setState(() {
        _cameraError = true;
        _isLoadingCamera = false;
        _isCameraInitialized = false;
      });
    }
  }


  Future<void> _switchCamera() async {
    if (_cameras.length < 2 ||
        _cameraController == null ||
        _isCapturing ||
        _isDetecting) {
      return;
    }

    final currentDirection = _cameraController!.description.lensDirection;

    final newCamera = _cameras.firstWhere(
          (camera) => camera.lensDirection != currentDirection,
      orElse: () => _cameras.first,
    );

    setState(() {
      _isCameraInitialized = false;
      _isLoadingCamera = true;
    });

    final oldController = _cameraController;
    _cameraController = null;

    await oldController?.dispose();

    if (!mounted) return;

    await Future.delayed(const Duration(milliseconds: 300));

    if (!mounted) return;

    try {
      final controller = CameraController(
        newCamera,
        ResolutionPreset.medium,
        enableAudio: false,
      );

      _cameraController = controller;

      await controller.initialize();

      if (!mounted) return;

      setState(() {
        _isCameraInitialized = true;
        _isLoadingCamera = false;
        _cameraError = false;
      });
    } catch (e) {
      debugPrint('Camera switch error: $e');

      if (!mounted) return;

      setState(() {
        _cameraError = true;
        _isLoadingCamera = false;
        _isCameraInitialized = false;
      });
    }
  }

  // ==========================================================
  // CAPTURE PHOTO (logic unchanged)
  // ==========================================================


  Future<void> _captureFace() async {
    final controller = _cameraController;

    if (!_isCameraInitialized ||
        controller == null ||
        _isCapturing ||
        _isDetecting) {
      return;
    }

    try {
      setState(() {
        _isCapturing = true;
      });

      final capturedFile = await controller.takePicture();
      final imageBytes = await capturedFile.readAsBytes();

      if (imageBytes.isEmpty) {
        throw Exception('The captured image is empty.');
      }

      if (!mounted) return;

      setState(() {
        // Keep the original captured image. Do not flip it.
        _capturedImageBytes = imageBytes;
        _isCapturing = false;
      });
    } catch (e, stackTrace) {
      debugPrint('Image capture error: $e');
      debugPrintStack(stackTrace: stackTrace);

      if (!mounted) return;

      setState(() {
        _isCapturing = false;
      });

      _showMessage(
        'Could not capture the image. Please try again.',
        isError: true,
      );
    }
  }


  // ==========================================================
  // FACIAL EMOTION MODEL API (logic unchanged)
  // ==========================================================

  Future<void> _continueFromCapture() async {
    if (_capturedImageBytes == null || _isDetecting) return;

    setState(() {
      _isDetecting = true;
    });

    try {
      final originalBytes = _capturedImageBytes!;

      final decodedImage = img.decodeImage(originalBytes);

      if (decodedImage == null) {
        throw Exception(
          'Could not read the captured image. Please retake the photo.',
        );
      }

      final jpegBytes = Uint8List.fromList(
        img.encodeJpg(decodedImage, quality: 90),
      );

      if (jpegBytes.isEmpty) {
        throw Exception('The JPEG image could not be created.');
      }

      debugPrint('Original image size: ${originalBytes.length} bytes');
      debugPrint('JPEG image size: ${jpegBytes.length} bytes');

      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('auth_token');

      if (token == null || token.isEmpty) {
        throw Exception('Your session has expired. Please log in again.');
      }

      final request = http.MultipartRequest(
        'POST',
        Uri.parse(ApiConfig.facialEmotionVitUrl),
      );

      request.headers['Authorization'] = 'Bearer $token';

      request.files.add(
        http.MultipartFile.fromBytes(
          'file',
          jpegBytes,
          filename: 'face.jpg',
          contentType: MediaType('image', 'jpeg'),
        ),
      );

      final streamedResponse = await request.send().timeout(
        const Duration(seconds: 90),
      );

      final response = await http.Response.fromStream(streamedResponse);

      debugPrint('Facial API status: ${response.statusCode}');
      debugPrint('Facial API response: ${response.body}');

      dynamic decoded;

      try {
        decoded = jsonDecode(response.body);
      } catch (_) {
        throw Exception(
          'The server returned an invalid response: ${response.body}',
        );
      }

      if (response.statusCode < 200 || response.statusCode >= 300) {
        final message = decoded is Map
            ? decoded['detail'] ?? decoded['error'] ?? decoded['message']
            : null;

        throw Exception(
          message?.toString() ??
              'Facial analysis failed (${response.statusCode}).',
        );
      }

      if (decoded is! Map || decoded['success'] != true) {
        throw Exception('The server did not return a successful prediction.');
      }

      final rawEmotion = (decoded['predicted_emotion'] ?? decoded['emotion'])
          ?.toString()
          .trim()
          .toLowerCase();

      if (rawEmotion == null || rawEmotion.isEmpty) {
        throw Exception('The server did not return a predicted emotion.');
      }

      final confidenceValue = decoded['confidence'];

      if (confidenceValue is! num) {
        throw Exception('The server did not return a valid confidence score.');
      }

      final confidence = confidenceValue.toDouble();

      if (!confidence.isFinite || confidence < 0 || confidence > 1) {
        throw Exception('The confidence score must be between 0 and 1.');
      }

      final emotion = switch (rawEmotion) {
        'happy' => 'Happy',
        'sad' => 'Sad',
        'angry' => 'Angry',
        'neutral' => 'Neutral',
        _ => throw Exception(
          'Unknown ViT emotion returned by the model: $rawEmotion',
        ),
      };

      if (!mounted) return;

      final now = DateTime.now();
      final hour = now.hour % 12 == 0 ? 12 : now.hour % 12;
      final minute = now.minute.toString().padLeft(2, '0');
      final period = now.hour >= 12 ? 'PM' : 'AM';

      setState(() {
        _emotionHistory.insert(0, {
          '_id': decoded['historyId']?.toString(),
          'emotion': emotion,
          'emoji': _emojiFor(emotion),
          'confidence': confidence,
          'time': 'Today, $hour:$minute $period',
        });

        if (_emotionHistory.length > 10) {
          _emotionHistory.removeLast();
        }
      });

      await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => EmotionResultScreen(
            emotion: emotion,
            confidence: confidence,
          ),
        ),
      );
    } catch (e, stackTrace) {
      debugPrint('Facial emotion analysis error: $e');
      debugPrintStack(stackTrace: stackTrace);

      if (!mounted) return;

      _showMessage(
        'Could not analyze the face. '
            '${e.toString().replaceFirst('Exception: ', '')}',
        isError: true,
      );
    } finally {
      if (mounted) {
        setState(() {
          _isDetecting = false;
        });
      }
    }
  }

  // ==========================================================
  // HELPERS
  // ==========================================================

  String _emojiFor(String emotion) {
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

  /// Accent colour per emotion, used for tints and bars in the history.
  Color _emotionColor(String emotion) {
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

  void _showMessage(String message, {bool isError = false}) {
    const errorColor = Color(0xFFC96F5C);

    ScaffoldMessenger.of(context).clearSnackBars();

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 5),
        backgroundColor: isError ? errorColor : AppColors.mint,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: isError
              ? const BorderSide(
            color: errorColor,
            width: 1,
          )
              : BorderSide.none,
        ),
        content: Row(
          children: [
            Icon(
              isError
                  ? Icons.error_outline_rounded
                  : Icons.check_circle_rounded,
              color: Colors.white,
              size: 20,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                message,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _retakePhoto() async {
    if (_isDetecting || _isCapturing || !mounted) return;

    final oldController = _cameraController;

    setState(() {
      _capturedImageBytes = null;
      _cameraController = null;
      _isCameraInitialized = false;
      _isLoadingCamera = true;
      _cameraError = false;
    });

    try {
      // Dispose of the previous camera session.
      await oldController?.dispose();

      if (!mounted) return;

// Give the browser time to release the previous camera stream.
      await Future.delayed(const Duration(milliseconds: 300));

      if (!mounted) return;

// Start a fresh camera session.
      await _initializeCamera();
    } catch (e, stackTrace) {
      debugPrint('Camera restart error: $e');
      debugPrintStack(stackTrace: stackTrace);

      if (!mounted) return;

      setState(() {
        _isCameraInitialized = false;
        _isLoadingCamera = false;
        _cameraError = true;
      });
    }
  }


  // ==========================================================
  // PROGRESS STEPS (derived from existing state only)
  // ==========================================================

  List<_StepInfo> get _steps => [
    _StepInfo(
      'Frame your face',
      _isCameraInitialized || _capturedImageBytes != null,
      false,
    ),
    _StepInfo(
      'Capture a photo',
      _capturedImageBytes != null,
      _isCapturing,
    ),
    _StepInfo('Analyze expression', false, false),
  ];

  // ==========================================================
  // HISTORY ACTIONS (logic unchanged)
  // ==========================================================

  Future<void> _clearEmotionHistory() async {
    if (_emotionHistory.isEmpty) return;

    final shouldClear = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return Dialog(
          backgroundColor: Colors.white,
          insetPadding: const EdgeInsets.all(20),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(28),
          ),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 440),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 26, 24, 22),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 66,
                    height: 66,
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFEEEE),
                      shape: BoxShape.circle,
                      border: Border.all(color: const Color(0xFFF3D4D4)),
                    ),
                    child: const Icon(
                      Icons.delete_outline_rounded,
                      color: _kDanger,
                      size: 30,
                    ),
                  ),
                  const SizedBox(height: 17),
                  const Text(
                    'Clear emotion history?',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: AppColors.navy,
                      fontSize: 21,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.3,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'This will remove all emotion entries currently '
                        'shown in your history. This action cannot be undone.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: AppColors.navy.withValues(alpha: 0.65),
                      fontSize: 13.5,
                      height: 1.55,
                    ),
                  ),
                  const SizedBox(height: 24),
                  Row(
                    children: [
                      Expanded(
                        child: SizedBox(
                          height: 50,
                          child: OutlinedButton(
                            onPressed: () => Navigator.pop(dialogContext, false),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: AppColors.navy,
                              side: const BorderSide(
                                color: AppColors.borderMint,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(15),
                              ),
                            ),
                            child: const Text(
                              'Cancel',
                              style: TextStyle(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: SizedBox(
                          height: 50,
                          child: ElevatedButton(
                            onPressed: () => Navigator.pop(dialogContext, true),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: _kDanger,
                              foregroundColor: Colors.white,
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(15),
                              ),
                            ),
                            child: const Text(
                              'Clear all',
                              style: TextStyle(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );

    if (shouldClear != true || !mounted) return;

    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('auth_token');

      if (token == null || token.isEmpty) {
        throw Exception('Your session has expired. Please log in again.');
      }

      final response = await http.delete(
        Uri.parse(ApiConfig.deleteFacialEmotionHistoryUrl),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      debugPrint('Clear history status: ${response.statusCode}');
      debugPrint('Clear history response: ${response.body}');

      if (response.statusCode < 200 || response.statusCode >= 300) {
        final decoded = jsonDecode(response.body);

        throw Exception(
          decoded is Map
              ? decoded['message']?.toString() ??
              'Unable to clear emotion history.'
              : 'Unable to clear emotion history.',
        );
      }

      if (!mounted) return;

      setState(() {
        _emotionHistory.clear();
      });

      _showMessage('Emotion history cleared.');
    } catch (e, stackTrace) {
      debugPrint('Clear emotion history error: $e');
      debugPrintStack(stackTrace: stackTrace);

      if (!mounted) return;

      _showMessage(
        'Could not clear emotion history. '
            '${e.toString().replaceFirst('Exception: ', '')}',
        isError: true,
      );
    }
  }

  Future<void> _deleteEmotionHistoryItem(
      Map<String, dynamic> item,
      ) async {
    if (!_emotionHistory.contains(item)) return;

    try {
      final id = item['_id']?.toString();

      if (id == null || id.isEmpty) {
        throw Exception('History record ID is missing.');
      }

      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('auth_token');

      if (token == null || token.isEmpty) {
        throw Exception('Your session has expired. Please log in again.');
      }

      final response = await http.delete(
        Uri.parse('${ApiConfig.deleteFacialEmotionHistoryUrl}/$id'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      debugPrint('Delete history status: ${response.statusCode}');
      debugPrint('Delete history response: ${response.body}');

      if (response.statusCode < 200 || response.statusCode >= 300) {
        final decoded = jsonDecode(response.body);

        throw Exception(
          decoded is Map
              ? decoded['message']?.toString() ??
              'Unable to delete history record.'
              : 'Unable to delete history record.',
        );
      }

      if (!mounted) return;

      setState(() {
        _emotionHistory.remove(item);
      });

      _showMessage('${item['emotion']} entry deleted.');
    } catch (e, stackTrace) {
      debugPrint('Delete emotion history error: $e');
      debugPrintStack(stackTrace: stackTrace);

      if (!mounted) return;

      _showMessage(
        'Could not delete history. '
            '${e.toString().replaceFirst('Exception: ', '')}',
        isError: true,
      );
    }
  }


  void _showEmotionHistoryDetails(Map<String, dynamic> item) {
    final confidence = ((item['confidence'] as num) * 100).round();
    final color = _emotionColor(item['emotion'].toString());

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      constraints: const BoxConstraints(maxWidth: 520),
      builder: (sheetContext) {
        return Container(
          padding: const EdgeInsets.fromLTRB(22, 12, 22, 28),
          decoration: const BoxDecoration(
            color: AppColors.background,
            borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
          ),
          child: SafeArea(
            top: false,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 42,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.borderMint,
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                const SizedBox(height: 22),
                Container(
                  width: 84,
                  height: 84,
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.14),
                    shape: BoxShape.circle,
                    border: Border.all(color: color.withValues(alpha: 0.35)),
                  ),
                  child: Center(
                    child: Text(
                      item['emoji'].toString(),
                      style: const TextStyle(fontSize: 42),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  item['emotion'].toString(),
                  style: const TextStyle(
                    color: AppColors.navy,
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.4,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  item['time'].toString(),
                  style: TextStyle(
                    color: AppColors.navy.withValues(alpha: 0.55),
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 22),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: AppColors.borderMint),
                  ),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          const Icon(
                            Icons.analytics_outlined,
                            color: AppColors.mint,
                            size: 22,
                          ),
                          const SizedBox(width: 12),
                          const Expanded(
                            child: Text(
                              'Detection confidence',
                              style: TextStyle(
                                color: AppColors.navy,
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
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
                      const SizedBox(height: 14),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: LinearProgressIndicator(
                          value: confidence / 100,
                          minHeight: 8,
                          backgroundColor: AppColors.lightMint,
                          valueColor:
                          const AlwaysStoppedAnimation(AppColors.mint),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(15),
                  decoration: BoxDecoration(
                    color: AppColors.lightMint.withValues(alpha: 0.55),
                    borderRadius: BorderRadius.circular(16),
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
                          'This is an AI estimate of a facial expression, '
                              'not a diagnosis or a reliable measure of '
                              'someone’s actual feelings.',
                          style: TextStyle(
                            color: AppColors.navy.withValues(alpha: 0.68),
                            fontSize: 11.5,
                            height: 1.5,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton(
                    onPressed: () => Navigator.pop(sheetContext),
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
        );
      },
    );
  }

  @override
  void dispose() {
    _cameraController?.dispose();
    super.dispose();
  }

  // ==========================================================
  // SHARED BUILDING BLOCKS
  // ==========================================================

  /// White rounded card, identical to CheckInScreen's card.
  Widget _card({required Widget child, EdgeInsets? padding}) {
    return Container(
      width: double.infinity,
      padding: padding ?? const EdgeInsets.all(20),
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

  // ==========================================================
  // HEADER
  // ==========================================================

  Widget _buildTopBar({required bool wide}) {
    return Row(
      children: [
        // Back button is shown on every screen size (mobile, tablet, web).
        ...[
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
        ],
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Facial Emotion',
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
                'AI Insight',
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

  String _statusLine() {
    if (_isDetecting) return 'Analyzing your expression…';
    if (_capturedImageBytes != null) return 'Photo ready to analyze';
    if (_isLoadingCamera) return 'Starting camera…';
    if (_cameraError) return 'Camera unavailable';
    return 'Ready to scan';
  }

  // ==========================================================
  // LAYOUTS
  // ==========================================================

  /// Desktop: fixed left panel (capture) + scrolling right panel (insights).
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
                  _buildCameraCard(480),
                  const SizedBox(height: 18),
                  _buildActionArea(),
                  const SizedBox(height: 16),
                  _buildDisclaimer(),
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
                  const SizedBox(height: 18),
                  _buildSnapshotCard(),
                  _buildEmotionHistory(),
                  const SizedBox(height: 18),
                  _buildTipsCard(),
                  const SizedBox(height: 18),
                  _buildPrivacyCard(),
                  const SizedBox(height: 18),
                  _buildHistoryInformationCard(),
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
    final cameraHeight = medium ? 440.0 : 410.0;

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
                _buildCameraCard(cameraHeight),
                const SizedBox(height: 18),
                _buildActionArea(),
                const SizedBox(height: 22),
                _buildSnapshotCard(),
                _buildEmotionHistory(),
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
                const SizedBox(height: 18),
                _buildHistoryInformationCard(),
                const SizedBox(height: 14),
                _buildDisclaimer(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ==========================================================
  // INTRO
  // ==========================================================

  Widget _buildIntro({required bool wide}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          wide ? 'Take a\nmoment.' : 'Take a moment.',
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
          'Look at the camera naturally. MindMate will '
              'analyze your facial expression.',
          style: TextStyle(
            color: AppColors.navy.withValues(alpha: 0.6),
            fontSize: 14,
            height: 1.5,
          ),
        ),
      ],
    );
  }

  // ==========================================================
  // PROGRESS (mobile compact + desktop panel)
  // ==========================================================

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
                  'Your scan',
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
            'Your scan',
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

  // ==========================================================
  // CAMERA CARD
  // ==========================================================

  Widget _buildCameraCard(double height) {
    return Container(
      width: double.infinity,
      height: height,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: AppColors.navy,
        borderRadius: BorderRadius.circular(26),
        boxShadow: [
          BoxShadow(
            color: AppColors.navy.withValues(alpha: 0.12),
            blurRadius: 25,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: _buildCameraContent(),
    );
  }

  Widget _pill({required Widget child, double alpha = 0.34}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: alpha),
        borderRadius: BorderRadius.circular(20),
      ),
      child: child,
    );
  }

  Widget _buildCameraContent() {
    if (_capturedImageBytes != null) {
      return _buildCapturedImagePreview();
    }

    if (_isLoadingCamera) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SizedBox(
              width: 34,
              height: 34,
              child: CircularProgressIndicator(
                strokeWidth: 2.5,
                color: AppColors.mint,
              ),
            ),
            SizedBox(height: 16),
            Text(
              'Starting camera…',
              style: TextStyle(
                color: Colors.white,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      );
    }

    if (_cameraError || _cameraController == null || !_isCameraInitialized) {
      return _buildCameraError();
    }

    return Stack(
      fit: StackFit.expand,
      children: [
        _buildCameraPreview(),
        Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Colors.black.withValues(alpha: 0.38),
                Colors.transparent,
                Colors.black.withValues(alpha: 0.42),
              ],
              stops: const [0.0, 0.48, 1.0],
            ),
          ),
        ),
        Positioned(
          top: 16,
          left: 16,
          right: 16,
          child: Row(
            children: [
              _pill(
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.circle, color: AppColors.mint, size: 8),
                    SizedBox(width: 6),
                    Text(
                      'Ready to scan',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              const Spacer(),
              if (_cameras.length > 1)
                Tooltip(
                  message: 'Switch camera',
                  child: Material(
                    color: Colors.black.withValues(alpha: 0.30),
                    shape: const CircleBorder(),
                    child: InkWell(
                      onTap: _switchCamera,
                      customBorder: const CircleBorder(),
                      child: const SizedBox(
                        width: 42,
                        height: 42,
                        child: Icon(
                          Icons.flip_camera_ios_rounded,
                          color: Colors.white,
                          size: 19,
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
        Positioned(
          left: 42,
          right: 42,
          top: 65,
          bottom: 62,
          child: CustomPaint(painter: _FaceGuidePainter()),
        ),
        Positioned(
          left: 0,
          right: 0,
          bottom: 20,
          child: Center(
            child: _pill(
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.face_rounded, color: Colors.white, size: 15),
                  SizedBox(width: 7),
                  Text(
                    'Center your face in the frame',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        if (_isCapturing)
          Container(color: Colors.white.withValues(alpha: 0.22)),
      ],
    );
  }

  // ==========================================================
  // CAPTURED PHOTO PREVIEW
  // ==========================================================

  Widget _buildCapturedImagePreview() {
    return Stack(
      fit: StackFit.expand,
      children: [
        Image.memory(
          _capturedImageBytes!,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) {
            return const Center(
              child: Icon(
                Icons.broken_image_outlined,
                color: Colors.white,
                size: 40,
              ),
            );
          },
        ),
        Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Colors.black.withValues(alpha: 0.35),
                Colors.transparent,
                Colors.black.withValues(alpha: 0.65),
              ],
              stops: const [0.0, 0.45, 1.0],
            ),
          ),
        ),
        Positioned(
          top: 16,
          left: 16,
          right: 16,
          child: Row(
            children: [
              _pill(
                alpha: 0.38,
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.check_circle_rounded,
                      color: AppColors.mint,
                      size: 15,
                    ),
                    SizedBox(width: 7),
                    Text(
                      'Face captured',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              const Spacer(),
              Tooltip(
                message: 'Retake photo',
                child: Material(
                  color: Colors.black.withValues(alpha: 0.34),
                  shape: const CircleBorder(),
                  child: InkWell(
                    onTap: _isDetecting || _isCapturing ? null : _retakePhoto,
                    customBorder: const CircleBorder(),
                    child: const SizedBox(
                      width: 42,
                      height: 42,
                      child: Icon(
                        Icons.refresh_rounded,
                        color: Colors.white,
                        size: 20,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        Positioned(
          left: 18,
          right: 18,
          bottom: 18,
          child: Column(
            children: [
              const Text(
                'Ready to analyze?',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                'Your photo will be sent to the AI model.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.8),
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildCameraPreview() {
    final controller = _cameraController!;
    final previewSize = controller.value.previewSize;

    if (previewSize == null) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.mint),
      );
    }

    return FittedBox(
      fit: BoxFit.cover,
      child: SizedBox(
        width: previewSize.height,
        height: previewSize.width,
        child: CameraPreview(controller),
      ),
    );
  }

  Widget _buildCameraError() {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.08),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.no_photography_outlined,
                color: Colors.white,
                size: 32,
              ),
            ),
            const SizedBox(height: 17),
            const Text(
              'Camera unavailable',
              style: TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 7),
            Text(
              'Allow camera permission and try again. '
                  'On web, use a supported browser and allow camera access.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.65),
                fontSize: 12,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: () {
                setState(() {
                  _cameraError = false;
                  _isLoadingCamera = true;
                });
                _initializeCamera();
              },
              icon: const Icon(Icons.refresh_rounded, size: 18),
              label: const Text(
                'Try again',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.mint,
                foregroundColor: Colors.white,
                elevation: 0,
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 14,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ==========================================================
  // ACTION BUTTON (capture → analyze) + retake link
  // ==========================================================

  Widget _buildActionArea() {
    final captured = _capturedImageBytes != null;

    final VoidCallback? onPressed;
    if (captured) {
      onPressed = _isDetecting ? null : _continueFromCapture;
    } else {
      onPressed = _isCameraInitialized && !_isCapturing && !_isDetecting
          ? _captureFace
          : null;
    }

    final Widget label;
    if (_isDetecting) {
      label = const _ButtonLabel(
        key: ValueKey('detecting'),
        text: 'Analyzing…',
        loading: true,
      );
    } else if (_isCapturing) {
      label = const _ButtonLabel(
        key: ValueKey('capturing'),
        text: 'Capturing face…',
        loading: true,
      );
    } else if (captured) {
      label = const _ButtonLabel(
        key: ValueKey('analyze'),
        text: 'Analyze expression',
        icon: Icons.auto_awesome_rounded,
      );
    } else {
      label = const _ButtonLabel(
        key: ValueKey('capture'),
        text: 'Capture face',
        icon: Icons.camera_alt_rounded,
      );
    }

    return Column(
      children: [
        SizedBox(
          width: double.infinity,
          height: 56,
          child: ElevatedButton(
            onPressed: onPressed,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.mint,
              disabledBackgroundColor: AppColors.mint.withValues(alpha: 0.6),
              disabledForegroundColor: Colors.white,
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(17),
              ),
            ),
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 200),
              child: label,
            ),
          ),
        ),
        if (captured) ...[
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            height: 48,
            child: OutlinedButton.icon(
              onPressed: _isDetecting || _isCapturing ? null : _retakePhoto,
              icon: const Icon(Icons.refresh_rounded, size: 18),
              label: const Text(
                'Retake photo',
                style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700),
              ),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.navy,
                side: const BorderSide(color: AppColors.borderMint),
                backgroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }

  // ==========================================================
  // SNAPSHOT (summary of the history) + HISTORY
  // ==========================================================

  Widget _buildSnapshotCard() {
    if (_emotionHistory.isEmpty) return const SizedBox.shrink();

    final total = _emotionHistory.length;
    final avg = _emotionHistory
        .map((e) => (e['confidence'] as num).toDouble())
        .reduce((a, b) => a + b) /
        total;

    final counts = <String, int>{};
    final emojis = <String, String>{};
    for (final e in _emotionHistory) {
      final name = e['emotion'].toString();
      counts[name] = (counts[name] ?? 0) + 1;
      emojis[name] = e['emoji'].toString();
    }

    final sorted = counts.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final top = sorted.first.key;

    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: _card(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _cardHeader(
              Icons.insights_rounded,
              'Your snapshot',
              'A quick look at your recent scans.',
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _statTile(
                    label: 'Scans',
                    value: '$total',
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _statTile(
                    label: 'Most frequent',
                    value: '${emojis[top]} $top',
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _statTile(
                    label: 'Avg. confidence',
                    value: '${(avg * 100).round()}%',
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            for (final entry in sorted)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Row(
                  children: [
                    SizedBox(
                      width: 26,
                      child: Text(
                        emojis[entry.key] ?? '😐',
                        style: const TextStyle(fontSize: 17),
                      ),
                    ),
                    SizedBox(
                      width: 66,
                      child: Text(
                        entry.key,
                        style: const TextStyle(
                          color: AppColors.navy,
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    Expanded(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(6),
                        child: LinearProgressIndicator(
                          value: entry.value / total,
                          minHeight: 8,
                          backgroundColor: AppColors.lightMint,
                          valueColor: AlwaysStoppedAnimation(
                            _emotionColor(entry.key),
                          ),
                        ),
                      ),
                    ),
                    SizedBox(
                      width: 34,
                      child: Text(
                        '${entry.value}×',
                        textAlign: TextAlign.right,
                        style: TextStyle(
                          color: AppColors.navy.withValues(alpha: 0.55),
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _statTile({required String label, required String value}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 13),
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
                fontSize: 17,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.3,
              ),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: AppColors.navy.withValues(alpha: 0.55),
              fontSize: 10.5,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmotionHistory() {
    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _cardHeader(
            Icons.history_rounded,
            'Recent emotion history',
            'Your latest facial expression results.',
            trailing: _emotionHistory.isNotEmpty
                ? TextButton(
              onPressed: _clearEmotionHistory,
              style: TextButton.styleFrom(
                foregroundColor: _kDanger,
                padding: const EdgeInsets.symmetric(
                  horizontal: 8,
                  vertical: 6,
                ),
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.delete_sweep_outlined, size: 17),
                  SizedBox(width: 4),
                  Text(
                    'Clear',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            )
                : null,
          ),
          const SizedBox(height: 16),
          if (_emotionHistory.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 8),
              child: Center(
                child: Column(
                  children: [
                    Container(
                      width: 64,
                      height: 64,
                      decoration: const BoxDecoration(
                        color: AppColors.lightMint,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.history_toggle_off_rounded,
                        color: AppColors.mint,
                        size: 31,
                      ),
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'No emotion history yet',
                      style: TextStyle(
                        color: AppColors.navy,
                        fontSize: 14.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      'Capture your face and analyze your expression '
                          'to see your results here.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: AppColors.navy.withValues(alpha: 0.6),
                        fontSize: 12,
                        height: 1.5,
                      ),
                    ),
                  ],
                ),
              ),
            )
          else
            ..._emotionHistory.map(_buildHistoryItem),
        ],
      ),
    );
  }

  Widget _buildHistoryItem(Map<String, dynamic> item) {
    final confidenceValue = (item['confidence'] as num).toDouble();
    final confidence = (confidenceValue * 100).round();
    final color = _emotionColor(item['emotion'].toString());

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(18),
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: () => _showEmotionHistoryDetails(item),
          child: Container(
            padding: const EdgeInsets.fromLTRB(12, 12, 6, 12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppColors.borderMint),
            ),
            child: Row(
              children: [
                Container(
                  width: 46,
                  height: 46,
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.14),
                    shape: BoxShape.circle,
                    border: Border.all(color: color.withValues(alpha: 0.3)),
                  ),
                  child: Center(
                    child: Text(
                      item['emoji'].toString(),
                      style: const TextStyle(fontSize: 22),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item['emotion'].toString(),
                        style: const TextStyle(
                          color: AppColors.navy,
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        item['time'].toString(),
                        style: TextStyle(
                          color: AppColors.navy.withValues(alpha: 0.52),
                          fontSize: 11,
                        ),
                      ),
                      const SizedBox(height: 8),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: LinearProgressIndicator(
                          value: confidenceValue.clamp(0.0, 1.0),
                          minHeight: 4,
                          backgroundColor: Colors.white,
                          valueColor: AlwaysStoppedAnimation(color),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  '$confidence%',
                  style: const TextStyle(
                    color: AppColors.navy,
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                IconButton(
                  tooltip: 'Delete this entry',
                  onPressed: () => _deleteEmotionHistoryItem(item),
                  visualDensity: VisualDensity.compact,
                  constraints: const BoxConstraints(
                    minWidth: 38,
                    minHeight: 38,
                  ),
                  padding: EdgeInsets.zero,
                  icon: const Icon(
                    Icons.delete_outline_rounded,
                    color: _kDanger,
                    size: 20,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ==========================================================
  // TIPS / PRIVACY / INFO
  // ==========================================================

  Widget _buildTipsCard() {
    const tips = [
      (Icons.wb_sunny_outlined, 'Sit facing a light source so your face is clear.'),
      (Icons.visibility_outlined, 'Look straight at the camera with a natural expression.'),
      (Icons.face_retouching_off_rounded, 'Remove hats, masks or anything covering your face.'),
    ];

    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _cardHeader(
            Icons.tips_and_updates_outlined,
            'For best results',
            'Three quick things that help accuracy.',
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
              Icons.shield_outlined,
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
                  'The captured photo is sent to your configured '
                      'backend for analysis. Avoid using this feature '
                      'with sensitive images.',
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

  Widget _buildHistoryInformationCard() {
    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _cardHeader(
            Icons.info_outline_rounded,
            'Understanding your results',
            'What this feature can and cannot do.',
          ),
          const SizedBox(height: 12),
          Text(
            'Facial emotion detection provides an AI-assisted estimate of '
                'visible facial expressions. It cannot determine your actual '
                'feelings or diagnose a mental health condition. Combine it '
                'with your daily check-ins for a fuller picture, and talk to '
                'a counselor or someone you trust if you are struggling.',
            style: TextStyle(
              color: AppColors.navy.withValues(alpha: 0.68),
              fontSize: 12.5,
              height: 1.55,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDisclaimer() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 1),
            child: Icon(
              Icons.lock_outline_rounded,
              color: AppColors.navy.withValues(alpha: 0.38),
              size: 13,
            ),
          ),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              'An AI-assisted estimate. It may not reflect how you actually feel.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppColors.navy.withValues(alpha: 0.45),
                fontSize: 11,
                height: 1.45,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ============================================================
// SMALL HELPER TYPES / WIDGETS
// ============================================================

class _StepInfo {
  final String label;
  final bool done;
  final bool active;

  const _StepInfo(this.label, this.done, this.active);
}

class _ButtonLabel extends StatelessWidget {
  final String text;
  final IconData? icon;
  final bool loading;

  const _ButtonLabel({
    super.key,
    required this.text,
    this.icon,
    this.loading = false,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (loading)
          const SizedBox(
            width: 19,
            height: 19,
            child: CircularProgressIndicator(
              strokeWidth: 2.2,
              color: Colors.white,
            ),
          )
        else if (icon != null)
          Icon(icon, size: 20),
        const SizedBox(width: 10),
        Text(
          text,
          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
        ),
      ],
    );
  }
}

// ============================================================
// FACE GUIDE PAINTER
// ============================================================

class _FaceGuidePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final glowPaint = Paint()
      ..color = AppColors.mint.withValues(alpha: 0.10)
      ..style = PaintingStyle.fill;

    final borderPaint = Paint()
      ..color = AppColors.mint.withValues(alpha: 0.90)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2;

    final innerPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.18)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;

    final ovalRect = Rect.fromCenter(
      center: Offset(size.width / 2, size.height / 2),
      width: size.width * 0.72,
      height: size.height * 0.78,
    );

    canvas.drawOval(ovalRect.inflate(12), glowPaint);
    canvas.drawOval(ovalRect, borderPaint);
    canvas.drawOval(ovalRect.deflate(7), innerPaint);

    // Corner brackets around the whole guide area.
    final bracketPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.75)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.4
      ..strokeCap = StrokeCap.round;

    const len = 22.0;
    final r = Rect.fromLTWH(0, 0, size.width, size.height);

    void corner(Offset o, double dx, double dy) {
      canvas.drawLine(o, Offset(o.dx + dx * len, o.dy), bracketPaint);
      canvas.drawLine(o, Offset(o.dx, o.dy + dy * len), bracketPaint);
    }

    corner(r.topLeft, 1, 1);
    corner(r.topRight, -1, 1);
    corner(r.bottomLeft, 1, -1);
    corner(r.bottomRight, -1, -1);

    final center = Offset(size.width / 2, size.height / 2);

    final markerPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.45)
      ..strokeWidth = 1.2;

    canvas.drawLine(
      Offset(center.dx - 9, center.dy),
      Offset(center.dx + 9, center.dy),
      markerPaint,
    );

    canvas.drawLine(
      Offset(center.dx, center.dy - 9),
      Offset(center.dx, center.dy + 9),
      markerPaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
