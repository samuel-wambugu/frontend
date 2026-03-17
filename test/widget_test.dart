import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:gbv_application/main.dart';
import 'package:gbv_application/providers/app_language_provider.dart';
import 'package:gbv_application/providers/app_settings_provider.dart';
import 'package:gbv_application/utils/app_text.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('App renders splash screen', (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const MyApp());

    expect(find.text('GBV Safety App'), findsOneWidget);
    expect(find.text('Your safety, our priority'), findsOneWidget);

    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
  });

  testWidgets('Language switching updates localized text',
      (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});

    final languageProvider = AppLanguageProvider();
    await languageProvider.loadLanguage();

    await tester.pumpWidget(
      ChangeNotifierProvider<AppLanguageProvider>.value(
        value: languageProvider,
        child: MaterialApp(
          home: Consumer<AppLanguageProvider>(
            builder: (context, _, __) => Scaffold(
              body: Text(AppText.text(context, 'safety_dashboard')),
            ),
          ),
        ),
      ),
    );

    expect(find.text('Safety Dashboard'), findsOneWidget);

    await languageProvider.setLanguage('sw');
    await tester.pump();

    expect(find.text('Dashibodi ya Usalama'), findsOneWidget);
  });

  test('Settings persistence restores saved values', () async {
    SharedPreferences.setMockInitialValues({});

    final provider = AppSettingsProvider();
    await provider.loadSettings();
    await provider.setThemeMode(ThemeMode.dark);
    await provider.setHotlineNumber('+254700000001');
    await provider.setNotificationsEnabled(false);

    final restored = AppSettingsProvider();
    await restored.loadSettings();

    expect(restored.themeMode, ThemeMode.dark);
    expect(restored.hotlineNumber, '+254700000001');
    expect(restored.notificationsEnabled, false);
  });
}
