import 'package:intl/intl.dart' as intl;
import 'package:master_chas/core/app_settings.dart';

/// Amounts in [AppData] are stored as **somoni (TJS)** integers. Converts for USD/RUB display.
abstract final class MoneyFormat {
  /// Rough display rates (TJS base). Tune for production feeds.
  static const double _tjsPerUsd = 11.0;
  static const double _tjsPerRub = 0.13;

  // `intl` does not accept the bare `tg` locale in this project setup.
  // Keep the UI language as Tajik, but format numbers with a safe locale.
  static String _normalizeLocaleTag(String localeTag, AppCurrency c) {
    if (c == AppCurrency.usd) {
      return switch (localeTag) {
        'tg' => 'en_US',
        'ru' => 'en_US',
        _ => localeTag,
      };
    }

    return switch (localeTag) {
      'tg' => 'ru_RU',
      'ru' => 'ru_RU',
      'en' => 'en_US',
      _ => localeTag,
    };
  }

  static double _inDisplayUnit(int amountTjs, AppCurrency c) {
    return switch (c) {
      AppCurrency.tjs => amountTjs.toDouble(),
      AppCurrency.usd => amountTjs / _tjsPerUsd,
      AppCurrency.rub => amountTjs / _tjsPerRub,
    };
  }

  static String format(int amountTjs, AppCurrency c, String localeTag) {
    final normalizedLocale = _normalizeLocaleTag(localeTag, c);
    final v = _inDisplayUnit(amountTjs, c);
    if (c == AppCurrency.usd) {
      return intl.NumberFormat.simpleCurrency(
        locale: normalizedLocale,
      ).format(v);
    }
    if (c == AppCurrency.rub) {
      return intl.NumberFormat.currency(
        locale: 'ru_RU',
        symbol: '\u20BD',
        decimalDigits: 0,
      ).format(v);
    }
    return '${intl.NumberFormat.decimalPattern(normalizedLocale).format(amountTjs)} \u0441.';
  }

  static String formatRange(
    int minTjs,
    int maxTjs,
    AppCurrency c,
    String localeTag,
  ) {
    return '${format(minTjs, c, localeTag)} \u2014 ${format(maxTjs, c, localeTag)}';
  }
}
