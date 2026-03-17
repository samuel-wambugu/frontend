import 'package:flutter/foundation.dart';
import 'package:record/record.dart';
import 'package:permission_handler/permission_handler.dart';
import 'dart:io';

class VoiceProvider with ChangeNotifier {
  final AudioRecorder _recorder = AudioRecorder();
  bool _isRecording = false;
  String? _recordingPath;
  String? _errorMessage;
  
  bool get isRecording => _isRecording;
  String? get recordingPath => _recordingPath;
  String? get errorMessage => _errorMessage;
  
  Future<bool> requestMicrophonePermission() async {
    var status = await Permission.microphone.status;
    
    if (!status.isGranted) {
      status = await Permission.microphone.request();
    }
    
    if (!status.isGranted) {
      _errorMessage = 'Microphone permission denied';
      notifyListeners();
      return false;
    }
    
    return true;
  }
  
  Future<void> startRecording() async {
    try {
      bool hasPermission = await requestMicrophonePermission();
      if (!hasPermission) return;
      
      if (await _recorder.hasPermission()) {
        // Create a temporary file path
        final directory = Directory.systemTemp;
        _recordingPath = '${directory.path}/recording_${DateTime.now().millisecondsSinceEpoch}.m4a';
        
        await _recorder.start(
          const RecordConfig(
            encoder: AudioEncoder.aacLc,
            bitRate: 128000,
            sampleRate: 44100,
          ),
          path: _recordingPath!,
        );
        
        _isRecording = true;
        _errorMessage = null;
        notifyListeners();
      }
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
    }
  }
  
  Future<String?> stopRecording() async {
    try {
      final path = await _recorder.stop();
      _isRecording = false;
      _recordingPath = path;
      notifyListeners();
      return path;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return null;
    }
  }
  
  Future<void> cancelRecording() async {
    await _recorder.cancel();
    _isRecording = false;
    _recordingPath = null;
    notifyListeners();
  }
  
  @override
  void dispose() {
    _recorder.dispose();
    super.dispose();
  }
}
