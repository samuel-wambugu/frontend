import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:record/record.dart';

import 'package:gbv_application/models/voice_recording.dart';
import 'package:gbv_application/providers/app_language_provider.dart';
import 'package:gbv_application/providers/location_provider.dart';
import 'package:gbv_application/screens/voice/voice_recording_screen.dart';
import 'package:gbv_application/services/voice_service.dart';

class _FakeVoiceService extends VoiceService {
  @override
  Future<List<VoiceRecording>> getVoiceRecordings() async {
    return const [];
  }
}

class _FakeVoiceRecorder implements VoiceRecorder {
  _FakeVoiceRecorder({required this.hasPermissionResult});

  final bool hasPermissionResult;
  bool startCalled = false;

  @override
  Future<bool> hasPermission() async => hasPermissionResult;

  @override
  Future<void> start(RecordConfig config, {required String path}) async {
    startCalled = true;
  }

  @override
  Future<String?> stop() async => null;

  @override
  Future<void> dispose() async {}
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets(
    'permission denial shows feedback without provider assertion',
    (tester) async {
      final recorder = _FakeVoiceRecorder(hasPermissionResult: false);

      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider<AppLanguageProvider>(
              create: (_) => AppLanguageProvider(),
            ),
            ChangeNotifierProvider<LocationProvider>(
              create: (_) => LocationProvider(),
            ),
          ],
          child: MaterialApp(
            home: VoiceRecordingScreen(
              voiceService: _FakeVoiceService(),
              recorder: recorder,
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      await tester.tap(find.text('Start Recording'));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(recorder.startCalled, isFalse);
      expect(find.text('Microphone permission is required.'), findsOneWidget);
    },
  );
}
