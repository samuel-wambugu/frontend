import 'package:flutter/foundation.dart';
import '../models/user.dart';
import '../services/auth_service.dart';
import '../services/push_notification_service.dart';

class AuthProvider with ChangeNotifier {
  User? _user;
  bool _isLoading = false;
  String? _errorMessage;
  String? _pendingOtpEmail;
  String? _pendingOtpUsername;
  String? _pendingOtpPassword;
  String? _debugOtp;

  final AuthService _authService = AuthService();

  User? get user => _user;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get isAuthenticated => _user != null;
  bool get requiresLoginOtp => _pendingOtpEmail != null;
  String? get pendingOtpEmail => _pendingOtpEmail;
  String? get debugOtp => _debugOtp;

  Future<bool> login(String username, String password) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final payload = await _authService.requestLoginOtp(username, password);
      _pendingOtpEmail = payload['email'] as String?;
      _pendingOtpUsername = username;
      _pendingOtpPassword = password;
      _debugOtp = payload['debug_otp'] as String?;
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> verifyLoginOtp(String otp) async {
    if (_pendingOtpUsername == null || _pendingOtpPassword == null) {
      _errorMessage = 'Missing login context. Please try logging in again.';
      notifyListeners();
      return false;
    }

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _user = await _authService.verifyLoginOtp(
        _pendingOtpUsername!,
        _pendingOtpPassword!,
        otp,
      );
      _pendingOtpEmail = null;
      _pendingOtpUsername = null;
      _pendingOtpPassword = null;
      _debugOtp = null;
      await PushNotificationService.instance.syncDeviceToken();
      PushNotificationService.instance.processPendingNavigation();
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> resendLoginOtp() async {
    if (_pendingOtpUsername == null || _pendingOtpPassword == null) {
      _errorMessage = 'Missing login context. Please try logging in again.';
      notifyListeners();
      return false;
    }

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final payload = await _authService.resendLoginOtp(
        _pendingOtpUsername!,
        _pendingOtpPassword!,
      );
      _debugOtp = payload['debug_otp'] as String?;
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> register(String username, String email, String password,
      String? phoneNumber) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _authService.register(username, email, password, phoneNumber);
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<void> logout() async {
    await _authService.logout();
    _user = null;
    _pendingOtpEmail = null;
    _pendingOtpUsername = null;
    _pendingOtpPassword = null;
    _debugOtp = null;
    notifyListeners();
  }

  Future<void> loadUser() async {
    try {
      _user = await _authService.getCurrentUser();
      if (_user != null) {
        await PushNotificationService.instance.syncDeviceToken();
        PushNotificationService.instance.processPendingNavigation();
      }
      notifyListeners();
    } catch (e) {
      _user = null;
      notifyListeners();
    }
  }
}
