import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user.dart';
import '../utils/api_config.dart';

class AuthService {
  String _buildErrorMessage(String fallbackPrefix, http.Response response) {
    try {
      final payload = jsonDecode(response.body);
      if (payload is Map<String, dynamic>) {
        final detail = payload['detail'];
        if (detail is String && detail.trim().isNotEmpty) {
          return '$fallbackPrefix: ${detail.trim()}';
        }

        for (final entry in payload.entries) {
          final value = entry.value;
          if (value is List && value.isNotEmpty) {
            return '$fallbackPrefix: ${value.first}';
          }
          if (value is String && value.trim().isNotEmpty) {
            return '$fallbackPrefix: ${value.trim()}';
          }
        }
      }
    } catch (_) {
      // Fall back to raw body below when response is not JSON.
    }

    return '$fallbackPrefix: ${response.body}';
  }

  Future<Map<String, dynamic>> requestLoginOtp(
      String username, String password) async {
    final response = await http
        .post(
          Uri.parse(ApiConfig.loginUrl),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({
            'username': username,
            'password': password,
          }),
        )
        .timeout(ApiConfig.timeout);

    if (response.statusCode == 200) {
      return jsonDecode(response.body) as Map<String, dynamic>;
    }

    throw Exception(_buildErrorMessage('Login failed', response));
  }

  Future<User> verifyLoginOtp(
      String username, String password, String otp) async {
    final response = await http
        .post(
          Uri.parse(ApiConfig.loginVerifyOtpUrl),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({
            'username': username,
            'password': password,
            'otp': otp,
          }),
        )
        .timeout(ApiConfig.timeout);

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body) as Map<String, dynamic>;

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('access_token', data['access']);
      await prefs.setString('refresh_token', data['refresh']);

      final user = await fetchCurrentProfile(accessToken: data['access']);
      await prefs.setString('user', jsonEncode(user.toJson()));

      return user;
    }

    throw Exception(_buildErrorMessage('OTP verification failed', response));
  }

  Future<void> register(String username, String email, String password,
      String? phoneNumber) async {
    final response = await http
        .post(
          Uri.parse(ApiConfig.registerUrl),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({
            'username': username,
            'email': email,
            'password': password,
            'password_confirm': password,
            if (phoneNumber != null) 'phone_number': phoneNumber,
          }),
        )
        .timeout(ApiConfig.timeout);

    if (response.statusCode != 201) {
      throw Exception(_buildErrorMessage('Registration failed', response));
    }
  }

  Future<Map<String, dynamic>> resendLoginOtp(
      String username, String password) async {
    final response = await http
        .post(
          Uri.parse(ApiConfig.loginResendOtpUrl),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({
            'username': username,
            'password': password,
          }),
        )
        .timeout(ApiConfig.timeout);

    if (response.statusCode != 200) {
      throw Exception(_buildErrorMessage('Resend OTP failed', response));
    }

    return jsonDecode(response.body) as Map<String, dynamic>;
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('access_token');
    await prefs.remove('refresh_token');
    await prefs.remove('user');
  }

  Future<User?> getCurrentUser() async {
    final prefs = await SharedPreferences.getInstance();
    final userString = prefs.getString('user');

    if (userString != null) {
      return User.fromJson(jsonDecode(userString));
    }

    return null;
  }

  Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('access_token');
  }

  Future<Map<String, String>> getAuthHeaders() async {
    final token = await getToken();
    return {
      'Content-Type': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  Future<User> fetchCurrentProfile({String? accessToken}) async {
    final headers = {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer ${accessToken ?? await getToken() ?? ''}',
    };

    final response = await http
        .get(Uri.parse(ApiConfig.profileMeUrl), headers: headers)
        .timeout(ApiConfig.timeout);

    if (response.statusCode == 200) {
      return User.fromJson(jsonDecode(response.body));
    }

    throw Exception(_buildErrorMessage('Unable to load profile', response));
  }

  Future<void> updateFcmToken(String fcmToken) async {
    final headers = await getAuthHeaders();
    final response = await http
        .post(
          Uri.parse(ApiConfig.profileUpdateFcmTokenUrl),
          headers: headers,
          body: jsonEncode({'fcm_token': fcmToken}),
        )
        .timeout(ApiConfig.timeout);

    if (response.statusCode != 200) {
      throw Exception(
          _buildErrorMessage('Unable to update FCM token', response));
    }
  }
}
