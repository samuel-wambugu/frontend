import 'dart:typed_data';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'package:provider/provider.dart';
import 'package:record/record.dart';

import '../../models/voice_recording.dart';
import '../../providers/location_provider.dart';
import '../../services/voice_service.dart';
import '../../utils/app_text.dart';

abstract class VoiceRecorder {
  Future<bool> hasPermission();
  Future<void> start(RecordConfig config, {required String path});
  Future<String?> stop();
  Future<void> dispose();
}

class RecordVoiceRecorder implements VoiceRecorder {
  RecordVoiceRecorder() : _delegate = AudioRecorder();

  final AudioRecorder _delegate;

  @override
  Future<bool> hasPermission() => _delegate.hasPermission();

  @override
  Future<void> start(RecordConfig config, {required String path}) {
    return _delegate.start(config, path: path);
  }

  @override
  Future<String?> stop() => _delegate.stop();

  @override
  Future<void> dispose() => _delegate.dispose();
}

class VoiceRecordingScreen extends StatefulWidget {
  const VoiceRecordingScreen({
    super.key,
    VoiceService? voiceService,
    VoiceRecorder? recorder,
  })  : _voiceService = voiceService,
        _recorder = recorder;

  final VoiceService? _voiceService;
  final VoiceRecorder? _recorder;

  @override
  State<VoiceRecordingScreen> createState() => _VoiceRecordingScreenState();
}

class _VoiceRecordingScreenState extends State<VoiceRecordingScreen> {
  late final VoiceService _voiceService;
  late final VoiceRecorder _recorder;

  List<VoiceRecording> _recordings = [];
  bool _isLoading = true;
  bool _isRecording = false;
  bool _isUploading = false;
  String? _recordingPath;
  String? _recordingFilename;
  DateTime? _lastSavedAt;
  String? _lastSavedPath;

  @override
  void initState() {
    super.initState();
    _voiceService = widget._voiceService ?? VoiceService();
    _recorder = widget._recorder ?? RecordVoiceRecorder();
    _loadRecordings();
  }

  @override
  void dispose() {
    _recorder.dispose();
    super.dispose();
  }

  RecordConfig get _recordConfig {
    if (kIsWeb) {
      return const RecordConfig(encoder: AudioEncoder.opus);
    }

    return const RecordConfig(
      encoder: AudioEncoder.aacLc,
      bitRate: 128000,
      sampleRate: 44100,
    );
  }

  String _buildRecordingFilename() {
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    return kIsWeb ? 'voice_$timestamp.webm' : 'voice_$timestamp.m4a';
  }

  Future<String> _buildRecordingTargetPath() async {
    final filename = _buildRecordingFilename();
    if (kIsWeb) {
      return filename;
    }

    final tempDir = await getTemporaryDirectory();
    return '${tempDir.path}/$filename';
  }

  Future<Uint8List> _loadWebRecordingBytes(String blobUrl) async {
    final response = await http.get(Uri.parse(blobUrl));
    if (response.statusCode >= 400) {
      throw Exception('Failed to read browser recording blob');
    }
    return response.bodyBytes;
  }

  Future<void> _loadRecordings() async {
    try {
      final recordings = await _voiceService.getVoiceRecordings();
      if (!mounted) {
        return;
      }
      setState(() {
        _recordings = recordings;
        _isLoading = false;
      });
    } catch (_) {
      if (!mounted) {
        return;
      }
      setState(() {
        _isLoading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppText.textNoListen(context, 'voice_load_failed')),
        ),
      );
    }
  }

  Future<void> _startRecording() async {
    try {
      final hasPermission = await _recorder.hasPermission();
      if (!hasPermission) {
        if (!mounted) {
          return;
        }
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              AppText.textNoListen(context, 'voice_permission_required'),
            ),
          ),
        );
        return;
      }

      final path = await _buildRecordingTargetPath();
      await _recorder.start(_recordConfig, path: path);

      if (!mounted) {
        return;
      }
      setState(() {
        _isRecording = true;
        _recordingPath = path;
        _recordingFilename = path.split('/').last;
      });
    } catch (_) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppText.textNoListen(context, 'voice_start_failed')),
        ),
      );
    }
  }

  Future<void> _stopAndUpload() async {
    try {
      final finalPath = await _recorder.stop();
      final uploadSource = finalPath ?? _recordingPath;
      if (!mounted) {
        return;
      }
      setState(() {
        _isRecording = false;
        _isUploading = true;
        _recordingPath = uploadSource;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Recording stopped. Saving...')),
      );

      if ((uploadSource ?? '').isEmpty) {
        setState(() {
          _isUploading = false;
        });
        return;
      }

      final locationProvider = context.read<LocationProvider>();
      await locationProvider.getCurrentLocation();
      final location = locationProvider.getLocationJson();

      if (kIsWeb) {
        final bytes = await _loadWebRecordingBytes(uploadSource!);
        await _voiceService.uploadVoiceRecordingBytes(
          fileBytes: bytes,
          filename: _recordingFilename ?? _buildRecordingFilename(),
          location: location,
        );
      } else {
        await _voiceService.uploadVoiceRecording(
          filePath: uploadSource!,
          location: location,
        );
      }

      _lastSavedAt = DateTime.now();
      _lastSavedPath = kIsWeb ? _recordingFilename : uploadSource;
      await _loadRecordings();

      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            '${AppText.textNoListen(context, 'voice_upload_success')} (${_lastSavedAt?.toLocal().toString().split('.').first ?? ''})',
          ),
        ),
      );
    } catch (_) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppText.textNoListen(context, 'voice_upload_failed')),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isUploading = false;
        });
      }
    }
  }

  Widget _buildRecordingTile(VoiceRecording recording) {
    final subtitleParts = <String>[];
    subtitleParts.add(
      recording.processed
          ? AppText.text(context, 'voice_status_processed')
          : AppText.text(context, 'voice_status_processing'),
    );
    if (recording.isEmergency) {
      subtitleParts.add(AppText.text(context, 'voice_status_emergency'));
    }
    if (recording.transcription.isNotEmpty) {
      subtitleParts.add(recording.transcription);
    }

    final suggestedRoutes = _suggestedRoutesForRecording(recording);

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  recording.isEmergency
                      ? Icons.warning_amber_rounded
                      : Icons.mic,
                  color: recording.isEmergency ? Colors.red : Colors.blueGrey,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        recording.createdAt?.toLocal().toString() ??
                            AppText.text(context, 'voice_unknown_time'),
                      ),
                      const SizedBox(height: 4),
                      Text(subtitleParts.join(' • ')),
                    ],
                  ),
                ),
              ],
            ),
            if (suggestedRoutes.isNotEmpty) ...[
              const SizedBox(height: 10),
              Text(
                'Suggested actions from voice',
                style: Theme.of(context).textTheme.labelMedium,
              ),
              const SizedBox(height: 6),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: suggestedRoutes
                    .map(
                      (route) => ActionChip(
                        onPressed: () => Navigator.pushNamed(context, route),
                        label: Text(_labelForRoute(route)),
                      ),
                    )
                    .toList(),
              ),
            ],
          ],
        ),
      ),
    );
  }

  List<String> _suggestedRoutesForRecording(VoiceRecording recording) {
    final text = recording.transcription.toLowerCase();
    final suggestions = <String>{};

    if (recording.isEmergency ||
        _containsAny(
            text, const ['help', 'emergency', 'danger', 'panic', 'attack'])) {
      suggestions.add('/emergency');
    }

    if (_containsAny(text,
        const ['report incident', 'report case', 'file report', 'evidence'])) {
      suggestions.add('/create-incident');
    }

    if (_containsAny(text, const [
      'safety assistant',
      'assistant',
      'advice',
      'what should i do'
    ])) {
      suggestions.add('/safety-assistant');
    }

    if (_containsAny(text, const [
      'contact',
      'call contact',
      'trusted contact',
      'emergency contact'
    ])) {
      suggestions.add('/emergency-contacts');
    }

    return suggestions.toList();
  }

  bool _containsAny(String source, List<String> phrases) {
    for (final phrase in phrases) {
      if (source.contains(phrase)) {
        return true;
      }
    }
    return false;
  }

  String _labelForRoute(String route) {
    switch (route) {
      case '/emergency':
        return 'Open Emergency';
      case '/create-incident':
        return 'Report Incident';
      case '/safety-assistant':
        return 'Open Safety Assistant';
      case '/emergency-contacts':
        return 'Open Contacts';
      default:
        return 'Open';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(AppText.text(context, 'voice_recording'))),
      body: RefreshIndicator(
        onRefresh: _loadRecordings,
        child: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            AppText.text(context, 'voice_recording_help'),
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                          const SizedBox(height: 12),
                          FilledButton.icon(
                            onPressed: _isUploading
                                ? null
                                : _isRecording
                                    ? _stopAndUpload
                                    : _startRecording,
                            icon: Icon(_isRecording ? Icons.stop : Icons.mic),
                            label: Text(
                              _isRecording
                                  ? AppText.text(context, 'voice_stop_and_send')
                                  : AppText.text(
                                      context, 'voice_start_recording'),
                            ),
                          ),
                          if (_isUploading) ...[
                            const SizedBox(height: 12),
                            const LinearProgressIndicator(),
                          ] else if (_lastSavedAt != null) ...[
                            const SizedBox(height: 12),
                            Text(
                              'Saved: ${_lastSavedAt!.toLocal().toString().split('.').first}',
                              style: const TextStyle(
                                color: Colors.green,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            if ((_lastSavedPath ?? '').isNotEmpty)
                              Text(
                                _lastSavedPath!,
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: Colors.black54,
                                ),
                              ),
                          ],
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    AppText.text(context, 'voice_recent_recordings'),
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 8),
                  if (_recordings.isEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 24),
                      child: Center(
                        child: Text(
                          AppText.text(context, 'voice_no_recordings'),
                        ),
                      ),
                    )
                  else
                    ..._recordings.map(_buildRecordingTile),
                ],
              ),
      ),
    );
  }
}
