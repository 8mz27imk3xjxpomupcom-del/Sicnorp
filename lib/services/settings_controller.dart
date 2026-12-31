import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsController extends ChangeNotifier {
  static const _kLocale = 'app_locale';
  static const _kTheme = 'app_theme';
  static const _kOpenKeypad = 'open_to_keypad';
  static const _kAutoConnectFlip = 'auto_connect_flip';
  static const _kSpamBannerDismissed = 'spam_banner_dismissed';
  static const _kProfileBannerDismissed = 'profile_banner_dismissed';

  Locale? _locale;
  ThemeMode _themeMode = ThemeMode.dark;
  bool _openToKeypad = false;
  bool _autoConnectOnFlip = false;
  bool _spamBannerDismissed = false;
  bool _profileBannerDismissed = false;

  Locale? get locale => _locale;
  ThemeMode get themeMode => _themeMode;
  bool get openToKeypad => _openToKeypad;
  bool get autoConnectOnFlip => _autoConnectOnFlip;
  bool get spamBannerDismissed => _spamBannerDismissed;
  bool get profileBannerDismissed => _profileBannerDismissed;

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final lang = prefs.getString(_kLocale);
    _locale = (lang == null || lang == 'system') ? null : Locale(lang);

    final theme = prefs.getString(_kTheme) ?? 'dark';
    _themeMode = switch (theme) {
      'light' => ThemeMode.light,
      'system' => ThemeMode.system,
      _ => ThemeMode.dark,
    };

    _openToKeypad = prefs.getBool(_kOpenKeypad) ?? false;
    _autoConnectOnFlip = prefs.getBool(_kAutoConnectFlip) ?? false;
    _spamBannerDismissed = prefs.getBool(_kSpamBannerDismissed) ?? false;
    _profileBannerDismissed = prefs.getBool(_kProfileBannerDismissed) ?? false;
    notifyListeners();
  }

  Future<void> setLocaleCode(String code) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kLocale, code);
    _locale = code == 'system' ? null : Locale(code);
    notifyListeners();
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = switch (mode) {
      ThemeMode.light => 'light',
      ThemeMode.system => 'system',
      ThemeMode.dark => 'dark',
    };
    await prefs.setString(_kTheme, raw);
    _themeMode = mode;
    notifyListeners();
  }

  Future<void> setOpenToKeypad(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_kOpenKeypad, value);
    _openToKeypad = value;
    notifyListeners();
  }

  Future<void> setAutoConnectOnFlip(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_kAutoConnectFlip, value);
    _autoConnectOnFlip = value;
    notifyListeners();
  }

  Future<void> dismissSpamBanner() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_kSpamBannerDismissed, true);
    _spamBannerDismissed = true;
    notifyListeners();
  }

  Future<void> dismissProfileBanner() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_kProfileBannerDismissed, true);
    _profileBannerDismissed = true;
    notifyListeners();
  }
}