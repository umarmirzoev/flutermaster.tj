import 'package:shared_preferences/shared_preferences.dart';

/// Кроссплатформенная обертка для localStorage.
/// Работает и в вебе, и на Android/iOS через shared_preferences.
class StorageHelper {
  static SharedPreferences? _prefs;

  /// Обязательно вызвать перед использованием (в main).
  static Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  static String? getString(String key) {
    return _prefs?.getString(key);
  }

  static Future<void> setString(String key, String value) async {
    await _prefs?.setString(key, value);
  }

  static Future<void> remove(String key) async {
    await _prefs?.remove(key);
  }

  static Iterable<String> get keys => _prefs?.getKeys() ?? const <String>[];
}
