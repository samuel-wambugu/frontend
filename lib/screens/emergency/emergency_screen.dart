import 'dart:math' as math;
import 'dart:typed_data';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/app_language_provider.dart';
import '../../providers/location_provider.dart';
import '../../services/alert_service.dart';
import '../../utils/app_text.dart';

class EmergencyScreen extends StatefulWidget {
  const EmergencyScreen({super.key});

  @override
  State<EmergencyScreen> createState() => _EmergencyScreenState();
}

class _EmergencyScreenState extends State<EmergencyScreen> {
  final AudioPlayer _alarmPlayer = AudioPlayer();
  bool _isSending = false;
  bool _isAlarmPlaying = false;

  @override
  void initState() {
    super.initState();
    _alarmPlayer.onPlayerComplete.listen((_) {
      if (!mounted) {
        return;
      }
      setState(() {
        _isAlarmPlaying = false;
      });
    });
  }

  @override
  void dispose() {
    _alarmPlayer.dispose();
    super.dispose();
  }

  Future<void> _playEmergencySound() async {
    await _alarmPlayer.stop();
    await _alarmPlayer.setReleaseMode(ReleaseMode.stop);
    if (mounted) {
      setState(() {
        _isAlarmPlaying = true;
      });
    }
    await _alarmPlayer.play(BytesSource(_buildAlarmBytes()));
  }

  Future<void> _stopEmergencySound() async {
    await _alarmPlayer.stop();
    if (!mounted) {
      return;
    }
    setState(() {
      _isAlarmPlaying = false;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Alarm stopped.')),
    );
  }

  Uint8List _buildAlarmBytes() {
    const sampleRate = 16000;
    const durationSeconds = 15;
    const sampleCount = sampleRate * durationSeconds;
    final pcm = Int16List(sampleCount);

    for (var index = 0; index < sampleCount; index++) {
      final time = index / sampleRate;
      final frequency = ((time * 4).floor() % 2 == 0) ? 880.0 : 660.0;
      final amplitude = math.sin(2 * math.pi * frequency * time);
      pcm[index] = (amplitude * 32767 * 0.45).toInt();
    }

    final byteData = ByteData(44 + pcm.lengthInBytes);
    void writeAscii(int offset, String value) {
      for (var index = 0; index < value.length; index++) {
        byteData.setUint8(offset + index, value.codeUnitAt(index));
      }
    }

    writeAscii(0, 'RIFF');
    byteData.setUint32(4, 36 + pcm.lengthInBytes, Endian.little);
    writeAscii(8, 'WAVE');
    writeAscii(12, 'fmt ');
    byteData.setUint32(16, 16, Endian.little);
    byteData.setUint16(20, 1, Endian.little);
    byteData.setUint16(22, 1, Endian.little);
    byteData.setUint32(24, sampleRate, Endian.little);
    byteData.setUint32(28, sampleRate * 2, Endian.little);
    byteData.setUint16(32, 2, Endian.little);
    byteData.setUint16(34, 16, Endian.little);
    writeAscii(36, 'data');
    byteData.setUint32(40, pcm.lengthInBytes, Endian.little);

    for (var index = 0; index < pcm.length; index++) {
      byteData.setInt16(44 + (index * 2), pcm[index], Endian.little);
    }

    return byteData.buffer.asUint8List();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.red,
      appBar: AppBar(
        backgroundColor: Colors.red[900],
        title: Text(AppText.text(context, 'emergency_mode')),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.warning_amber_rounded,
              size: 120,
              color: Colors.white,
            ),
            const SizedBox(height: 32),
            const Text(
              'EMERGENCY ALERT',
              style: TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 16),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 32),
              child: Text(
                AppText.text(context, 'emergency_broadcast_description'),
                style: const TextStyle(
                  fontSize: 16,
                  color: Colors.white70,
                ),
                textAlign: TextAlign.center,
              ),
            ),
            const SizedBox(height: 48),
            ElevatedButton(
              onPressed: _isSending ? null : () => _sendEmergencyAlert(context),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: Colors.red,
                padding:
                    const EdgeInsets.symmetric(horizontal: 48, vertical: 20),
                textStyle: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              child: _isSending
                  ? const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Text(AppText.text(context, 'send_alert_now')),
            ),
            const SizedBox(height: 24),
            if (_isAlarmPlaying)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: OutlinedButton.icon(
                  onPressed: _stopEmergencySound,
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: Colors.white),
                    foregroundColor: Colors.white,
                  ),
                  icon: const Icon(Icons.volume_off),
                  label: const Text('Stop Alarm'),
                ),
              ),
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(
                AppText.text(context, 'cancel'),
                style: TextStyle(color: Colors.white, fontSize: 16),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _sendEmergencyAlert(BuildContext context) async {
    setState(() {
      _isSending = true;
    });
    final isSwahili = context.read<AppLanguageProvider>().isSwahili;
    final locationProvider =
        Provider.of<LocationProvider>(context, listen: false);
    final location = await _captureEmergencyLocation(locationProvider);
    final hasLiveLocation = location != null;
    await _playEmergencySound();

    final alertService = AlertService();
    bool success = false;
    int? alertId;
    try {
      final payload = await alertService.sendManualAlertDetailed(
        message: 'EMERGENCY! I need help immediately.',
        location: location,
        priority: 5,
      );
      alertId = payload['alert_id'] as int?;
      success = true;
    } catch (_) {
      success = false;
    }

    if (context.mounted) {
      final navigator = Navigator.of(context);
      if (success) {
        setState(() {
          _isSending = false;
          _isAlarmPlaying = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(isSwahili
                ? (hasLiveLocation
                    ? 'Tahadhari ya dharura imetumwa kikamilifu pamoja na location yako!'
                    : 'Tahadhari ya dharura imetumwa. Location ya moja kwa moja haikupatikana.')
                : (hasLiveLocation
                    ? 'Emergency alert sent with your OpenStreetMap live location!'
                    : 'Emergency alert sent. Live location was unavailable on this attempt.')),
            backgroundColor: Colors.green,
          ),
        );
        if (alertId != null) {
          _showDeliveryUpdate(alertService, alertId);
          final viewDetails = await showDialog<bool>(
            context: context,
            builder: (dialogContext) => AlertDialog(
              title: const Text('Emergency alert sent'),
              content: const Text(
                'Do you want to open delivery details now to monitor SMS, push, email, and voice-call results?',
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(dialogContext).pop(false),
                  child: const Text('Not now'),
                ),
                FilledButton(
                  onPressed: () => Navigator.of(dialogContext).pop(true),
                  child: const Text('Open details'),
                ),
              ],
            ),
          );

          if (viewDetails == true && mounted) {
            navigator.pushNamed('/emergency-alert-delivery',
                arguments: alertId);
            return;
          }
        }
        navigator.pop();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(isSwahili
                ? 'Imeshindikana kutuma tahadhari. Tafadhali jaribu tena.'
                : 'Failed to send alert. Please try again.'),
            backgroundColor: Colors.orange,
          ),
        );
        setState(() {
          _isSending = false;
          _isAlarmPlaying = false;
        });
      }
    }
  }

  Future<void> _showDeliveryUpdate(
      AlertService alertService, int alertId) async {
    try {
      await Future<void>.delayed(const Duration(seconds: 2));
      final statusPayload = await alertService.getAlertDeliveryStatus(alertId);
      final channels =
          (statusPayload['channels'] as Map<String, dynamic>? ?? {});

      var sent = 0;
      var failed = 0;
      channels.forEach((_, dynamic value) {
        final item = value as Map<String, dynamic>;
        sent += (item['sent'] ?? 0) as int;
        failed += (item['failed'] ?? 0) as int;
      });

      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Delivery update: sent=$sent, failed=$failed'),
          duration: const Duration(seconds: 4),
        ),
      );
    } catch (_) {
      // Keep emergency flow uninterrupted if status polling fails.
    }
  }

  Future<Map<String, dynamic>?> _captureEmergencyLocation(
    LocationProvider locationProvider,
  ) async {
    var location = await locationProvider.getStrictEmergencyLocationJson();
    if (location != null || !mounted) {
      return location;
    }

    final shouldOpenSettings = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Location not available'),
        content: const Text(
          'Enable location so responders and trusted contacts can see where you are.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Open location settings'),
          ),
        ],
      ),
    );

    if (shouldOpenSettings == true) {
      final error = (locationProvider.errorMessage ?? '').toLowerCase();
      bool openedSettings;
      if (error.contains('disabled')) {
        openedSettings = await locationProvider.openDeviceLocationSettings();
      } else {
        openedSettings = await locationProvider.openAppPermissionSettings();
      }

      if (!openedSettings && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Open browser site settings and allow location access for this app.',
            ),
          ),
        );
      }

      location = await locationProvider.getStrictEmergencyLocationJson();
    }

    return location;
  }
}
