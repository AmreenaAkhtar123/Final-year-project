
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ProfileImageService {
  ProfileImageService._();

  static final ValueNotifier<Uint8List?> profileImageNotifier =
  ValueNotifier<Uint8List?>(null);

  static String get _profileImageUrl {
    final baseUrl = dotenv.env['API_BASE_URL'];

    if (baseUrl == null || baseUrl.isEmpty) {
      throw Exception('API base URL is not configured.');
    }

    return '$baseUrl/api/profile/image';
  }

  static Future<Map<String, String>> _getAccountDetails() async {
    final prefs = await SharedPreferences.getInstance();

    final token = prefs.getString('auth_token');
    final email = prefs.getString('logged_in_email');

    if (token == null ||
        token.isEmpty ||
        email == null ||
        email.isEmpty) {
      throw Exception('No authenticated account found.');
    }

    return {
      'token': token,
      'email': email,
    };
  }

  static String _getAccountCacheKey(String email) {
    final accountKey = base64Url.encode(
      utf8.encode(email.toLowerCase().trim()),
    );

    return 'mindmate_profile_image_$accountKey';
  }

  static Future<Uint8List?> _getCachedImage(String email) async {
    final prefs = await SharedPreferences.getInstance();
    final cachedImage = prefs.getString(_getAccountCacheKey(email));

    if (cachedImage == null || cachedImage.isEmpty) {
      return null;
    }

    try {
      return base64Decode(cachedImage);
    } catch (_) {
      await prefs.remove(_getAccountCacheKey(email));
      return null;
    }
  }

  static Future<void> _saveCachedImage(
      String email,
      Uint8List imageBytes,
      ) async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setString(
      _getAccountCacheKey(email),
      base64Encode(imageBytes),
    );
  }

  static Future<void> _clearCachedImage(String email) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_getAccountCacheKey(email));
  }

  /// Loads the authenticated account's profile picture from the server.
  static Future<Uint8List?> getProfileImage() async {
    try {
      final account = await _getAccountDetails();

      // Show this account's cached image while fetching from the server.
      final cachedImage = await _getCachedImage(account['email']!);
      profileImageNotifier.value = cachedImage;

      final response = await http.get(
        Uri.parse(_profileImageUrl),
        headers: {
          'Authorization': 'Bearer ${account['token']}',
        },
      );

      if (response.statusCode == 200) {
        final imageBytes = response.bodyBytes;

        await _saveCachedImage(
          account['email']!,
          imageBytes,
        );

        profileImageNotifier.value = imageBytes;
        return imageBytes;
      }

      if (response.statusCode == 404) {
        await _clearCachedImage(account['email']!);
        profileImageNotifier.value = null;
        return null;
      }

      // Keep the cached image if the server is temporarily unavailable.
      profileImageNotifier.value = cachedImage;
      return cachedImage;
    } catch (error) {
      // Use only the cache belonging to the authenticated account.
      try {
        final account = await _getAccountDetails();
        final cachedImage = await _getCachedImage(account['email']!);

        profileImageNotifier.value = cachedImage;
        return cachedImage;
      } catch (_) {
        profileImageNotifier.value = null;
        return null;
      }
    }
  }

  /// Initializes the shared profile image state.
  static Future<void> initialize() async {
    await getProfileImage();
  }

  /// Uploads JPEG image bytes and updates this account's local cache.
  static Future<void> uploadProfileImage(
      Uint8List imageBytes,
      ) async {
    final account = await _getAccountDetails();

    final request = http.MultipartRequest(
      'POST',
      Uri.parse(_profileImageUrl),
    );

    request.headers['Authorization'] =
    'Bearer ${account['token']}';

    request.files.add(
      http.MultipartFile.fromBytes(
        'file',
        imageBytes,
        filename: 'profile.jpg',
        contentType: MediaType('image', 'jpeg'),
      ),
    );

    final streamedResponse = await request.send();

    final response = await http.Response.fromStream(
      streamedResponse,
    );

    if (response.statusCode != 200) {
      throw Exception(
        'Profile picture upload failed: ${response.body}',
      );
    }

    await _saveCachedImage(
      account['email']!,
      imageBytes,
    );

    // Notify Home and Profile screens.
    profileImageNotifier.value = Uint8List.fromList(imageBytes);
  }

  /// Deletes the authenticated account's profile picture.
  static Future<void> removeProfileImage() async {
    final account = await _getAccountDetails();

    final response = await http.delete(
      Uri.parse(_profileImageUrl),
      headers: {
        'Authorization': 'Bearer ${account['token']}',
      },
    );

    if (response.statusCode != 200) {
      throw Exception(
        'Profile picture removal failed: ${response.body}',
      );
    }

    await _clearCachedImage(account['email']!);

    profileImageNotifier.value = null;
  }

  /// Clears the visible image when the current account logs out.
  /// It does not delete the server image or local cache.
  static void clearCurrentImage() {
    profileImageNotifier.value = null;
  }
}
