import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../constants/app_constants.dart';

class AppProvider extends ChangeNotifier {
  Locale _locale = const Locale('en');
  bool _notificationsEnabled = true;
  bool _onboarded = false;

  Locale get locale => _locale;
  bool get notificationsEnabled => _notificationsEnabled;
  bool get onboarded => _onboarded;

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final lang = prefs.getString(AppConstants.keyLanguage) ?? 'en';
    _locale = Locale(lang);
    _notificationsEnabled = prefs.getBool(AppConstants.keyNotificationsEnabled) ?? true;
    _onboarded = prefs.getBool(AppConstants.keyOnboarded) ?? false;
    notifyListeners();
  }

  Future<void> setLocale(String langCode) async {
    _locale = Locale(langCode);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(AppConstants.keyLanguage, langCode);
    notifyListeners();
  }

  Future<void> setNotifications(bool val) async {
    _notificationsEnabled = val;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(AppConstants.keyNotificationsEnabled, val);
    notifyListeners();
  }

  Future<void> completeOnboarding() async {
    _onboarded = true;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(AppConstants.keyOnboarded, true);
    notifyListeners();
  }
}
