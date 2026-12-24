import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Stores the selected locale. All translated text comes from generated L10n.
class LocaleController extends ChangeNotifier {
  LocaleController._();

  static final LocaleController instance = LocaleController._();
  static const _preferenceKey = 'app_language';
  static const supportedLanguageCodes = ['vi', 'en', 'ja', 'zh'];

  Locale _locale = const Locale('vi');
  Locale get locale => _locale;

  Future<void> load() async {
    final preferences = await SharedPreferences.getInstance();
    final code = preferences.getString(_preferenceKey) ?? 'vi';
    _locale = Locale(
      supportedLanguageCodes.contains(code) ? code : 'vi',
    );
  }

  Future<void> setLocale(Locale locale) async {
    if (!supportedLanguageCodes.contains(locale.languageCode)) return;
    _locale = Locale(locale.languageCode);
    notifyListeners();
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(_preferenceKey, locale.languageCode);
  }
}
