import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:http/http.dart' as http;

import '../models/voice_recording.dart';
import '../utils/api_config.dart';
import 'auth_service.dart';

class VoiceService {
  final AuthService _authService = AuthService();

  Future<http.MultipartRequest> _buildUploadRequest({
    required String language,
    Map<String, dynamic>? location,
  }) async {
    final token = await _authService.getToken();
    final request = http.MultipartRequest(
      'POST',
      Uri.parse(ApiConfig.voiceRecordingsUrl),
    );

    if (token != null && token.isNotEmpty) {
      request.headers['Authorization'] = 'Bearer $token';
    }

    request.fields['language'] = language;
    if (location != null) {
      request.fields['location'] = jsonEncode(location);
    }

    return request;
  }

  Future<VoiceRecording> _sendUploadRequest(
      http.MultipartRequest request) async {
    final streamed = await request.send().timeout(ApiConfig.timeout);
    final response = await http.Response.fromStream(streamed);

    if (response.statusCode != 201) {
      throw Exception('Failed to upload recording: ${response.body}');
    }

    return VoiceRecording.fromJson(
      jsonDecode(response.body) as Map<String, dynamic>,
    );
  }

  Future<List<VoiceRecording>> getVoiceRecordings() async {
    final headers = await _authService.getAuthHeaders();
    final response = await http
        .get(Uri.parse(ApiConfig.voiceRecordingsUrl), headers: headers)
        .timeout(ApiConfig.timeout);

    if (response.statusCode != 200) {
      throw Exception('Failed to load voice recordings: ${response.body}');
    }

    final payload = jsonDecode(response.body) as List<dynamic>;
    return payload
        .map((item) => VoiceRecording.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<VoiceRecording> uploadVoiceRecording({
    required String filePath,
    String language = 'en',
    Map<String, dynamic>? location,
  }) async {
    final request = await _buildUploadRequest(
      language: language,
      location: location,
    );

    request.files.add(
      await http.MultipartFile.fromPath(
        'audio_file',
        filePath,
        filename: File(filePath).uri.pathSegments.last,
      ),
    );

    return _sendUploadRequest(request);
  }

  Future<VoiceRecording> uploadVoiceRecordingBytes({
    required Uint8List fileBytes,
    required String filename,
    String language = 'en',
    Map<String, dynamic>? location,
  }) async {
    final request = await _buildUploadRequest(
      language: language,
      location: location,
    );

    request.files.add(
      http.MultipartFile.fromBytes(
        'audio_file',
        fileBytes,
        filename: filename,
      ),
    );

    return _sendUploadRequest(request);
  }
}
