import 'dart:async';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:audioplayers/audioplayers.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'auth_service.dart';

class PushNotificationService {
  PushNotificationService._();

  static final PushNotificationService instance = PushNotificationService._();

  final AuthService _authService = AuthService();
  final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();
  final GlobalKey<ScaffoldMessengerState> scaffoldMessengerKey =
      GlobalKey<ScaffoldMessengerState>();
  final ValueNotifier<int> inboxRefreshSignal = ValueNotifier<int>(0);

  static const String _pendingOwnerInboxThreadIdKey =
      'pending_owner_inbox_thread_id';
  static const Duration _dedupeWindow = Duration(seconds: 20);

  /// Android notification channel used for emergency alarm notifications.
  /// Registered at app start so FCM messages that carry channel_id='emergency_alarm'
  /// are routed through this high-importance channel and ring loudly even when
  /// the app is in the background or killed.
  static const AndroidNotificationChannel _emergencyAlarmChannel =
      AndroidNotificationChannel(
    'emergency_alarm',
    'Emergency Alarm',
    description:
        'Rings as an alarm when someone in your care sends an emergency alert',
    importance: Importance.max,
    playSound: true,
    enableVibration: true,
    enableLights: true,
    ledColor: Color(0xFFFF0000),
  );

  final FlutterLocalNotificationsPlugin _localNotifications =
      FlutterLocalNotificationsPlugin();

  bool _initialized = false;
  bool _routingInitialized = false;
  int? _pendingOwnerInboxThreadId;
  final Map<int, DateTime> _recentOwnerInboxEvents = <int, DateTime>{};
  final StreamController<int> _foregroundOwnerInboxThreadController =
      StreamController<int>.broadcast();
  final StreamController<int> _foregroundEmergencyAlertController =
      StreamController<int>.broadcast();
  final AudioPlayer _emergencyAlertPlayer = AudioPlayer();
  StreamSubscription<String>? _tokenRefreshSubscription;
  StreamSubscription<RemoteMessage>? _messageOpenedSubscription;
  StreamSubscription<RemoteMessage>? _foregroundMessageSubscription;

  Stream<int> get foregroundOwnerInboxThreadStream =>
      _foregroundOwnerInboxThreadController.stream;
  Stream<int> get foregroundEmergencyAlertStream =>
      _foregroundEmergencyAlertController.stream;

  Future<void> initializeRouting() async {
    if (!_supportsPushRegistration()) {
      return;
    }

    try {
      await _ensureInitialized();
      if (_routingInitialized) {
        return;
      }

      _messageOpenedSubscription ??=
          FirebaseMessaging.onMessageOpenedApp.listen(_handleNotificationOpen);
      _foregroundMessageSubscription ??=
          FirebaseMessaging.onMessage.listen(_handleForegroundMessage);

      final initialMessage =
          await FirebaseMessaging.instance.getInitialMessage();
      if (initialMessage != null) {
        _handleNotificationOpen(initialMessage);
      }

      _routingInitialized = true;
    } catch (error) {
      debugPrint('Push routing init skipped: $error');
    }
  }

  void processPendingNavigation() {
    _routePendingIfAny();
  }

  Future<void> syncDeviceToken() async {
    if (!_supportsPushRegistration()) {
      return;
    }

    try {
      await _ensureInitialized();
      final token = await FirebaseMessaging.instance.getToken();
      if (token == null || token.isEmpty) {
        return;
      }
      await _authService.updateFcmToken(token);
    } catch (error) {
      debugPrint('Push token sync skipped: $error');
    }
  }

  void _handleNotificationOpen(RemoteMessage message) {
    final threadId = _extractOwnerInboxThreadId(message);
    if (threadId != null) {
      if (_shouldDropDuplicate(threadId)) {
        return;
      }

      _navigateOrPersistPendingThread(threadId);
      return;
    }

    final emergencyAlertId = _extractEmergencyAlertId(message);
    if (emergencyAlertId == null || emergencyAlertId <= 0) {
      return;
    }

    navigatorKey.currentState
        ?.pushNamed('/emergency-alert-delivery', arguments: emergencyAlertId);
  }

  Future<void> _navigateOrPersistPendingThread(int threadId) async {
    final token = await _authService.getToken();
    if (token == null || token.isEmpty) {
      _pendingOwnerInboxThreadId = threadId;
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt(_pendingOwnerInboxThreadIdKey, threadId);
      _signalInboxRefresh();
      return;
    }

    final navigator = navigatorKey.currentState;
    if (navigator == null) {
      _pendingOwnerInboxThreadId = threadId;
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt(_pendingOwnerInboxThreadIdKey, threadId);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        processPendingNavigation();
      });
      _signalInboxRefresh();
      return;
    }

    navigator.pushNamed('/owner-inbox-thread', arguments: threadId);
    _signalInboxRefresh();
  }

  void _handleForegroundMessage(RemoteMessage message) {
    final threadId = _extractOwnerInboxThreadId(message);
    if (threadId != null) {
      if (_shouldDropDuplicate(threadId)) {
        return;
      }

      _foregroundOwnerInboxThreadController.add(threadId);
      _signalInboxRefresh();
      return;
    }

    final emergencyAlertId = _extractEmergencyAlertId(message);
    if (emergencyAlertId == null || emergencyAlertId <= 0) {
      return;
    }

    _foregroundEmergencyAlertController.add(emergencyAlertId);
    unawaited(_playEmergencyAlertSound());
    // Also show a heads-up local notification with the alarm channel so the
    // contact sees a visible alert even while the app is open.
    unawaited(_showForegroundAlarmNotification(message, emergencyAlertId));
  }

  Future<void> _showForegroundAlarmNotification(
    RemoteMessage message,
    int alertId,
  ) async {
    try {
      final triggeredBy =
          message.data['triggered_by']?.toString() ?? 'Someone you know';
      final body = message.notification?.body ??
          '$triggeredBy needs help immediately. Tap to open.';
      await _localNotifications.show(
        alertId,
        '🚨 Emergency Alert',
        body,
        const NotificationDetails(
          android: AndroidNotificationDetails(
            'emergency_alarm',
            'Emergency Alarm',
            channelDescription:
                'Rings as an alarm when someone in your care sends an emergency alert',
            importance: Importance.max,
            priority: Priority.max,
            fullScreenIntent: true,
            playSound: true,
            enableVibration: true,
            enableLights: true,
            ledColor: Color(0xFFFF0000),
            visibility: NotificationVisibility.public,
            category: AndroidNotificationCategory.alarm,
          ),
        ),
        payload: alertId.toString(),
      );
    } catch (error) {
      debugPrint('Foreground alarm notification failed: $error');
    }
  }

  Future<void> _playEmergencyAlertSound() async {
    try {
      await _emergencyAlertPlayer.stop();
      await _emergencyAlertPlayer.setReleaseMode(ReleaseMode.stop);
      await _emergencyAlertPlayer.play(BytesSource(_buildAlarmBytes()));
    } catch (error) {
      debugPrint('Foreground emergency alert sound failed: $error');
    }
  }

  Uint8List _buildAlarmBytes() {
    const sampleRate = 16000;
    const durationSeconds = 8;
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

  bool _shouldDropDuplicate(int threadId) {
    final now = DateTime.now();
    final lastSeen = _recentOwnerInboxEvents[threadId];
    _recentOwnerInboxEvents[threadId] = now;

    _recentOwnerInboxEvents.removeWhere(
      (_, seenAt) => now.difference(seenAt) > _dedupeWindow,
    );

    if (lastSeen == null) {
      return false;
    }
    return now.difference(lastSeen) <= _dedupeWindow;
  }

  void _signalInboxRefresh() {
    inboxRefreshSignal.value = inboxRefreshSignal.value + 1;
  }

  Future<void> _routePendingIfAny() async {
    var threadId = _pendingOwnerInboxThreadId;

    if (threadId == null) {
      final prefs = await SharedPreferences.getInstance();
      threadId = prefs.getInt(_pendingOwnerInboxThreadIdKey);
      _pendingOwnerInboxThreadId = threadId;
    }

    final token = await _authService.getToken();
    if (token == null || token.isEmpty) {
      return;
    }

    final navigator = navigatorKey.currentState;
    if (navigator == null) {
      return;
    }

    if (threadId == null || threadId <= 0) {
      return;
    }

    _pendingOwnerInboxThreadId = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_pendingOwnerInboxThreadIdKey);
    navigator.pushNamed('/owner-inbox-thread', arguments: threadId);
    _signalInboxRefresh();
  }

  int? _extractOwnerInboxThreadId(RemoteMessage message) {
    final scope = message.data['scope'];
    if (scope != 'ai-owner-inbox') {
      return null;
    }

    final rawThreadId = message.data['thread_id']?.toString() ?? '';
    return int.tryParse(rawThreadId);
  }

  int? _extractEmergencyAlertId(RemoteMessage message) {
    final scope = message.data['scope']?.toString() ?? '';
    if (scope != 'emergency-contact') {
      return null;
    }

    final rawAlertId = message.data['alert_id']?.toString() ?? '';
    return int.tryParse(rawAlertId);
  }

  bool _supportsPushRegistration() {
    if (kIsWeb) {
      return false;
    }

    return defaultTargetPlatform == TargetPlatform.android ||
        defaultTargetPlatform == TargetPlatform.iOS;
  }

  Future<void> _ensureInitialized() async {
    if (_initialized) {
      return;
    }

    if (Firebase.apps.isEmpty) {
      await Firebase.initializeApp();
    }

    await FirebaseMessaging.instance.requestPermission(
      alert: true,
      badge: true,
      sound: true,
      provisional: false,
    );

    // Initialise flutter_local_notifications and register the emergency alarm
    // channel on Android.  FCM messages that specify channel_id='emergency_alarm'
    // will automatically use this channel's settings (Importance.max = full
    // volume + vibration + heads-up even in background/killed state).
    const initSettings = InitializationSettings(
      android: AndroidInitializationSettings('@mipmap/ic_launcher'),
      iOS: DarwinInitializationSettings(
        requestSoundPermission: true,
        requestBadgePermission: true,
        requestAlertPermission: true,
      ),
    );
    await _localNotifications.initialize(
      initSettings,
      onDidReceiveNotificationResponse: (response) {
        final payload = response.payload;
        if (payload != null && payload.isNotEmpty) {
          final alertId = int.tryParse(payload);
          if (alertId != null && alertId > 0) {
            navigatorKey.currentState?.pushNamed(
              '/emergency-alert-delivery',
              arguments: alertId,
            );
          }
        }
      },
    );
    await _localNotifications
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(_emergencyAlarmChannel);

    _tokenRefreshSubscription ??=
        FirebaseMessaging.instance.onTokenRefresh.listen((token) async {
      try {
        await _authService.updateFcmToken(token);
      } catch (error) {
        debugPrint('Push token refresh sync failed: $error');
      }
    });

    _initialized = true;
  }
}
