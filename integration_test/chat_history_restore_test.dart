import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:gbv_application/providers/app_language_provider.dart';
import 'package:gbv_application/providers/app_settings_provider.dart';
import 'package:gbv_application/screens/home/safety_chatbot_screen.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('Chat history is restored when chatbot screen opens',
      (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({
      'app_language_code': 'en',
      'safety_chatbot_history': jsonEncode([
        {
          'isUser': false,
          'text': 'Stored assistant message',
          'escalateToEmergency': false,
        },
        {
          'isUser': true,
          'text': 'Stored user message',
          'escalateToEmergency': false,
        },
      ]),
    });

    final languageProvider = AppLanguageProvider();
    await languageProvider.loadLanguage();

    final settingsProvider = AppSettingsProvider();
    await settingsProvider.loadSettings();

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<AppLanguageProvider>.value(
            value: languageProvider,
          ),
          ChangeNotifierProvider<AppSettingsProvider>.value(
            value: settingsProvider,
          ),
        ],
        child: const MaterialApp(
          home: SafetyChatbotScreen(),
        ),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('Stored assistant message'), findsOneWidget);
    expect(find.text('Stored user message'), findsOneWidget);
  });
}
