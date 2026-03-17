import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../providers/auth_provider.dart';

class EmailOtpVerificationScreen extends StatefulWidget {
  final String email;

  const EmailOtpVerificationScreen({super.key, required this.email});

  @override
  State<EmailOtpVerificationScreen> createState() =>
      _EmailOtpVerificationScreenState();
}

class _EmailOtpVerificationScreenState
    extends State<EmailOtpVerificationScreen> {
  final _otpController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool _isSubmittingOtp = false;

  @override
  void dispose() {
    _otpController.dispose();
    super.dispose();
  }

  Future<void> _verifyOtp() async {
    if (_isSubmittingOtp) {
      return;
    }

    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isSubmittingOtp = true;
    });

    final authProvider = context.read<AuthProvider>();
    final success =
        await authProvider.verifyLoginOtp(_otpController.text.trim());

    if (mounted) {
      setState(() {
        _isSubmittingOtp = false;
      });
    }

    if (!mounted) {
      return;
    }

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Login verified successfully.'),
          backgroundColor: Colors.green,
        ),
      );
      Navigator.pushNamedAndRemoveUntil(context, '/home', (_) => false);
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(authProvider.errorMessage ?? 'OTP verification failed.'),
        backgroundColor: Colors.red,
      ),
    );
  }

  Future<void> _resendOtp() async {
    final authProvider = context.read<AuthProvider>();
    final success = await authProvider.resendLoginOtp();

    if (!mounted) {
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          success
              ? 'A new OTP has been sent to your email.'
              : (authProvider.errorMessage ?? 'Unable to resend OTP.'),
        ),
        backgroundColor: success ? Colors.green : Colors.orange,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Verify Email')),
      body: SafeArea(
        child: Consumer<AuthProvider>(
          builder: (context, authProvider, _) {
            final debugOtp = authProvider.debugOtp;
            if (debugOtp != null && _otpController.text.isEmpty) {
              _otpController.text = debugOtp;
              _otpController.selection = TextSelection.fromPosition(
                TextPosition(offset: _otpController.text.length),
              );
            }

            return Padding(
              padding: const EdgeInsets.all(24),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const SizedBox(height: 12),
                    const Text(
                      'Enter the 6-digit login code sent to:',
                      style: TextStyle(fontSize: 16),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      widget.email,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    if (debugOtp != null) ...[
                      const SizedBox(height: 8),
                      Text(
                        'Debug OTP: $debugOtp',
                        style: const TextStyle(
                          color: Colors.orange,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                    const SizedBox(height: 24),
                    AutofillGroup(
                      child: TextFormField(
                        controller: _otpController,
                        autofocus: true,
                        keyboardType: TextInputType.number,
                        textInputAction: TextInputAction.done,
                        autofillHints: const [AutofillHints.oneTimeCode],
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly
                        ],
                        maxLength: 6,
                        decoration: const InputDecoration(
                          labelText: 'Email OTP',
                          border: OutlineInputBorder(),
                          counterText: '',
                        ),
                        onFieldSubmitted: (_) => _verifyOtp(),
                        onChanged: (value) {
                          if (value.length == 6 && !_isSubmittingOtp) {
                            TextInput.finishAutofillContext();
                            _verifyOtp();
                          }
                        },
                        validator: (value) {
                          final text = (value ?? '').trim();
                          if (text.length != 6) {
                            return 'Enter the 6-digit OTP';
                          }
                          return null;
                        },
                      ),
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: (authProvider.isLoading || _isSubmittingOtp)
                          ? null
                          : _verifyOtp,
                      child: (authProvider.isLoading || _isSubmittingOtp)
                          ? const SizedBox(
                              height: 18,
                              width: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Text('Verify'),
                    ),
                    TextButton(
                      onPressed: (authProvider.isLoading || _isSubmittingOtp)
                          ? null
                          : _resendOtp,
                      child: const Text('Resend OTP'),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
