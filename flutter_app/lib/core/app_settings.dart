import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Stored currency for price display (independent from UI language).
enum AppCurrency {
  tjs,
  usd,
  rub;

  static AppCurrency fromCode(String? raw) {
    switch (raw) {
      case 'usd':
        return AppCurrency.usd;
      case 'rub':
        return AppCurrency.rub;
      default:
        return AppCurrency.tjs;
    }
  }

  String get code => name;
}

/// Global locale, theme mode, and currency. Drives full [MaterialApp] rebuild via [notifyListeners].
class AppSettings extends ChangeNotifier {
  AppSettings();

  static const _kLocale = 'app_locale_tag';
  static const _kTheme = 'app_theme_mode';
  static const _kCurrency = 'app_currency';

  Locale _locale = const Locale('ru');
  ThemeMode _themeMode = ThemeMode.light;
  AppCurrency _currency = AppCurrency.tjs;

  Locale get locale => _locale;
  ThemeMode get themeMode => _themeMode;
  AppCurrency get currency => _currency;

  Future<void> load() async {
    final p = await SharedPreferences.getInstance();
    var tag = p.getString(_kLocale);
    if (tag == null || tag.isEmpty) {
      tag = p.getString('app_language');
      if (tag != null && tag.isNotEmpty) {
        await p.setString(_kLocale, tag);
      }
    }
    _locale = _localeFromTag(tag);

    final th = p.getString(_kTheme);
    if (th != null && th.isNotEmpty) {
      _themeMode = switch (th) {
        'light' => ThemeMode.light,
        'dark' => ThemeMode.dark,
        _ => ThemeMode.light,
      };
    } else {
      final legacy = p.getString('app_theme');
      _themeMode = legacy == 'dark'
          ? ThemeMode.dark
          : legacy == 'light'
              ? ThemeMode.light
              : ThemeMode.light;
      await p.setString(
        _kTheme,
        switch (_themeMode) {
          ThemeMode.light => 'light',
          ThemeMode.dark => 'dark',
          ThemeMode.system => 'system',
        },
      );
    }

    final cur = p.getString(_kCurrency);
    _currency = cur != null && cur.isNotEmpty
        ? AppCurrency.fromCode(cur)
        : suggestedCurrencyForLocale();
    if (cur == null || cur.isEmpty) {
      await p.setString(_kCurrency, _currency.code);
    }
    notifyListeners();
  }

  Locale _localeFromTag(String? tag) {
    switch (tag) {
      case 'en':
        return const Locale('en');
      case 'tg':
        return const Locale('tg');
      default:
        return const Locale('ru');
    }
  }

  String _tagFromLocale(Locale l) {
    if (l.languageCode == 'en') return 'en';
    if (l.languageCode == 'tg') return 'tg';
    return 'ru';
  }

  Future<void> setLocale(Locale value) async {
    if (_locale == value) return;
    _locale = value;
    notifyListeners();
    final p = await SharedPreferences.getInstance();
    await p.setString(_kLocale, _tagFromLocale(value));
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    if (_themeMode == mode) return;
    _themeMode = mode;
    notifyListeners();
    final p = await SharedPreferences.getInstance();
    await p.setString(
      _kTheme,
      switch (mode) {
        ThemeMode.light => 'light',
        ThemeMode.dark => 'dark',
        ThemeMode.system => 'system',
      },
    );
  }

  Future<void> setCurrency(AppCurrency c) async {
    if (_currency == c) return;
    _currency = c;
    notifyListeners();
    final p = await SharedPreferences.getInstance();
    await p.setString(_kCurrency, c.code);
  }

  /// Default currency hint from UI language when user picks "auto" later.
  AppCurrency suggestedCurrencyForLocale() {
    return AppCurrency.tjs;
  }
}
