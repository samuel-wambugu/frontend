import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:gbv_application/providers/auth_provider.dart';
import 'package:gbv_application/screens/auth/email_otp_verification_screen.dart';

class _FakeAuthProvider extends AuthProvider {
  int verifyCalls = 0;
  bool _isLoading = false;
  final Completer<bool> verifyCompleter = Completer<bool>();

  @override
  bool get isLoading => _isLoading;

  @override
  String? get errorMessage => 'Invalid OTP.';

  @override
  String? get debugOtp => null;

  @override
  Future<bool> verifyLoginOtp(String otp) async {
    verifyCalls += 1;
    _isLoading = true;
    notifyListeners();

    final result = await verifyCompleter.future;
    _isLoading = false;
    notifyListeners();
    return result;
  }

  @override
  Future<bool> resendLoginOtp() async {
    return true;
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('OTP screen blocks duplicate verify submissions', (tester) async {
    final authProvider = _FakeAuthProvider();

    await tester.pumpWidget(
      ChangeNotifierProvider<AuthProvider>.value(
        value: authProvider,
        child: const MaterialApp(
          home: EmailOtpVerificationScreen(email: 'tester@example.com'),
        ),
      ),
    );

    await tester.enterText(find.byType(TextFormField), '123456');
    await tester.pump();

    expect(authProvider.verifyCalls, 1);

    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pump();

    expect(authProvider.verifyCalls, 1);

    authProvider.verifyCompleter.complete(false);
    await tester.pumpAndSettle();

    expect(find.text('Invalid OTP.'), findsOneWidget);
  });
}
