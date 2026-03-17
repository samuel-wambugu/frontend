import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AppLanguageProvider with ChangeNotifier {
  static const String _storageKey = 'app_language_code';

  String _languageCode = 'en';

  String get languageCode => _languageCode;
  bool get isSwahili => _languageCode == 'sw';

  Future<void> loadLanguage() async {
    final prefs = await SharedPreferences.getInstance();
    _languageCode = prefs.getString(_storageKey) ?? 'en';
    notifyListeners();
  }

  Future<void> setLanguage(String code) async {
    if (code != 'en' && code != 'sw') {
      return;
    }
    _languageCode = code;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_storageKey, code);
    notifyListeners();
  }
}
