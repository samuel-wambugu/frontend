import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'dart:async';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'screens/splash_screen.dart';
import 'screens/auth/login_screen.dart';
import 'screens/auth/register_screen.dart';
import 'screens/auth/email_otp_verification_screen.dart';
import 'screens/home/home_screen.dart';
import 'screens/emergency/emergency_screen.dart';
import 'screens/emergency/emergency_alert_delivery_screen.dart';
import 'screens/voice/voice_recording_screen.dart';
import 'screens/incidents/incident_list_screen.dart';
import 'screens/incidents/create_incident_screen.dart';
import 'screens/contacts/emergency_contacts_screen.dart';
import 'screens/home/authorities_list_screen.dart';
import 'screens/home/authorities_map_screen.dart';
import 'screens/home/live_safety_sessions_screen.dart';
import 'screens/home/safe_checkins_screen.dart';
import 'screens/home/safety_chatbot_screen.dart';
import 'screens/profile/profile_screen.dart';
import 'screens/profile/alert_delivery_history_screen.dart';
import 'screens/profile/owner_inbox_screen.dart';
import 'screens/profile/owner_inbox_thread_screen.dart';
import 'screens/profile/settings_screen.dart';
import 'providers/auth_provider.dart';
import 'providers/app_language_provider.dart';
import 'providers/app_settings_provider.dart';
import 'providers/location_provider.dart';
import 'providers/sensor_provider.dart';
import 'providers/voice_provider.dart';
import 'services/push_notification_service.dart';
import 'utils/api_config.dart';
import 'utils/app_text.dart';
import 'utils/theme.dart';

/// Top-level background FCM handler — runs in a separate isolate when the app
/// is in the background or terminated.  For emergency-contact alerts we show a
/// full-screen local notification through the `emergency_alarm` channel so the
/// recipient's device rings at maximum volume like an alarm.
@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp();

  if (message.data['scope'] != 'emergency-contact') return;

  final plugin = FlutterLocalNotificationsPlugin();
  const initSettings = InitializationSettings(
    android: AndroidInitializationSettings('@mipmap/ic_launcher'),
  );
  await plugin.initialize(initSettings);

  final alertId = int.tryParse(message.data['alert_id']?.toString() ?? '') ?? 0;
  final triggeredBy = message.data['triggered_by'] ?? 'Someone you know';
  final body = message.notification?.body ??
      '$triggeredBy needs help immediately. Open the app for details.';

  await plugin.show(
    alertId > 0 ? alertId : 999,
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
    payload: alertId > 0 ? alertId.toString() : null,
  );
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  assert(() {
    debugPrint('Resolved API base URL: ${ApiConfig.baseUrl}');
    return true;
  }());
  FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);
  await PushNotificationService.instance.initializeRouting();
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  StreamSubscription<int>? _foregroundInboxSubscription;
  StreamSubscription<int>? _foregroundEmergencyAlertSubscription;

  @override
  void initState() {
    super.initState();
    _foregroundInboxSubscription = PushNotificationService
        .instance.foregroundOwnerInboxThreadStream
        .listen(_showForegroundInboxAlert);
    _foregroundEmergencyAlertSubscription = PushNotificationService
        .instance.foregroundEmergencyAlertStream
        .listen(_showForegroundEmergencyAlert);
  }

  @override
  void dispose() {
    _foregroundInboxSubscription?.cancel();
    _foregroundEmergencyAlertSubscription?.cancel();
    super.dispose();
  }

  void _showForegroundInboxAlert(int threadId) {
    final messenger =
        PushNotificationService.instance.scaffoldMessengerKey.currentState;
    if (messenger == null) {
      return;
    }

    messenger.clearSnackBars();
    messenger.showSnackBar(
      SnackBar(
        content: Text(AppText.text(context, 'owner_inbox_new_reply')),
        action: SnackBarAction(
          label: AppText.text(context, 'open_thread'),
          onPressed: () {
            PushNotificationService.instance.navigatorKey.currentState
                ?.pushNamed('/owner-inbox-thread', arguments: threadId);
          },
        ),
      ),
    );
  }

  void _showForegroundEmergencyAlert(int alertId) {
    final messenger =
        PushNotificationService.instance.scaffoldMessengerKey.currentState;
    if (messenger == null) {
      return;
    }

    messenger.clearSnackBars();
    messenger.showSnackBar(
      SnackBar(
        content:
            const Text('Emergency alert received from your trusted contact.'),
        action: SnackBarAction(
          label: 'Open',
          onPressed: () {
            PushNotificationService.instance.navigatorKey.currentState
                ?.pushNamed('/emergency-alert-delivery', arguments: alertId);
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(
            create: (_) => AppLanguageProvider()..loadLanguage()),
        ChangeNotifierProvider(
            create: (_) => AppSettingsProvider()..loadSettings()),
        ChangeNotifierProvider(create: (_) => LocationProvider()),
        ChangeNotifierProvider(create: (_) => SensorProvider()),
        ChangeNotifierProvider(create: (_) => VoiceProvider()),
      ],
      child: Consumer2<AppLanguageProvider, AppSettingsProvider>(
        builder: (context, _, settingsProvider, __) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            PushNotificationService.instance.processPendingNavigation();
          });

          return MaterialApp(
            navigatorKey: PushNotificationService.instance.navigatorKey,
            scaffoldMessengerKey:
                PushNotificationService.instance.scaffoldMessengerKey,
            title: settingsProvider.stealthModeEnabled
                ? 'Daily Notes'
                : AppText.text(context, 'app_title'),
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            themeMode: settingsProvider.themeMode,
            debugShowCheckedModeBanner: false,
            initialRoute: '/',
            routes: {
              '/': (context) => const SplashScreen(),
              '/login': (context) => const LoginScreen(),
              '/register': (context) => const RegisterScreen(),
              '/verify-email-otp': (context) {
                final arg = ModalRoute.of(context)?.settings.arguments;
                final email = (arg is String) ? arg : '';
                return EmailOtpVerificationScreen(email: email);
              },
              '/home': (context) => const HomeScreen(),
              '/emergency': (context) => const EmergencyScreen(),
              '/voice-recording': (context) => const VoiceRecordingScreen(),
              '/incidents': (context) => const IncidentListScreen(),
              '/create-incident': (context) => const CreateIncidentScreen(),
              '/emergency-contacts': (context) =>
                  const EmergencyContactsScreen(),
              '/safe-checkins': (context) => const SafeCheckInsScreen(),
              '/live-sessions': (context) => const LiveSafetySessionsScreen(),
              '/safety-assistant': (context) => const SafetyChatbotScreen(),
              '/authorities-list': (context) => const AuthoritiesListScreen(),
              '/authorities-map': (context) => const AuthoritiesMapScreen(),
              '/owner-inbox': (context) => const OwnerInboxScreen(),
              '/alert-delivery-history': (context) =>
                  const AlertDeliveryHistoryScreen(),
              '/settings': (context) => const SettingsScreen(),
              '/profile': (context) => const ProfileScreen(),
            },
            onGenerateRoute: (settings) {
              if (settings.name == '/emergency-alert-delivery') {
                final arg = settings.arguments;
                final alertId = switch (arg) {
                  int value => value,
                  String value => int.tryParse(value) ?? 0,
                  _ => 0,
                };

                if (alertId <= 0) {
                  return MaterialPageRoute(
                    builder: (_) => const HomeScreen(),
                  );
                }

                return MaterialPageRoute(
                  builder: (_) =>
                      EmergencyAlertDeliveryScreen(alertId: alertId),
                );
              }

              if (settings.name == '/owner-inbox-thread') {
                final arg = settings.arguments;
                final threadId = switch (arg) {
                  int value => value,
                  String value => int.tryParse(value) ?? 0,
                  _ => 0,
                };

                if (threadId <= 0) {
                  return MaterialPageRoute(
                    builder: (_) => const OwnerInboxScreen(),
                  );
                }

                return MaterialPageRoute(
                  builder: (_) => OwnerInboxThreadScreen(threadId: threadId),
                );
              }
              return null;
            },
          );
        },
      ),
    );
  }
}
