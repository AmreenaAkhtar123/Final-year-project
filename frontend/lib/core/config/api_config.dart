
import 'package:flutter_dotenv/flutter_dotenv.dart';

class ApiConfig {
  static final String baseUrl =
      dotenv.env['API_BASE_URL'] ?? '';

  static String get chatUrl =>
      '$baseUrl/api/chat';

  static String get moodAnalysisUrl =>
      '$baseUrl/api/mood/analyze';

  static String get studentWellbeingUrl =>
      '$baseUrl/api/student-wellbeing';

  static String get latestStudentWellbeingUrl =>
      '$baseUrl/api/student-wellbeing/latest';

  static String get moodTrackerUrl =>
      '$baseUrl/api/mood-tracker';

  // Text Emotion Analysis
  static String get textEmotionUrl =>
      '$baseUrl/api/emotion/text';

  // Voice Emotion Analysis (English and Urdu)
  static String get voiceEmotionUrl =>
      '$baseUrl/api/emotion/voice';

  // New Facial Emotion Analysis (ViT - 4 Classes)
  static String get facialEmotionVitUrl =>
      '$baseUrl/api/emotion/facial-vit';

  // Emergency Contact Management
  static String get emergencyContactsUrl =>
      '$baseUrl/api/emergency-contacts';

  // Profile Image Management
  static String get profileImageUrl =>
      '$baseUrl/api/profile/image';

  static String get uploadProfileImageUrl =>
      '$baseUrl/api/profile/image';

  static String get deleteProfileImageUrl =>
      '$baseUrl/api/profile/image';


  // Password Recovery (OTP)

  static String get forgotPasswordUrl =>
      '$baseUrl/api/auth/forgot-password';

  static String get verifyResetOtpUrl =>
      '$baseUrl/api/auth/verify-reset-otp';

  static String get resetPasswordUrl =>
      '$baseUrl/api/auth/reset-password';

  // Facial Emotion History
  static String get facialEmotionHistoryUrl =>
      '$baseUrl/api/emotion/facial-history';

  static String get deleteFacialEmotionHistoryUrl =>
      '$baseUrl/api/emotion/facial-history';

}

