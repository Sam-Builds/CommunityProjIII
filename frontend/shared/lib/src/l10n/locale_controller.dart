import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

abstract interface class LocaleStorage {
  Future<String?> readLocaleCode();
  Future<void> writeLocaleCode(String code);
}

class PrefsLocaleStorage implements LocaleStorage {
  PrefsLocaleStorage({String key = 'shop_pos_locale'}) : _key = key;

  final String _key;

  @override
  Future<String?> readLocaleCode() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_key);
  }

  @override
  Future<void> writeLocaleCode(String code) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, code);
  }
}

class InMemoryLocaleStorage implements LocaleStorage {
  InMemoryLocaleStorage([this._code]);

  String? _code;

  @override
  Future<String?> readLocaleCode() async => _code;

  @override
  Future<void> writeLocaleCode(String code) async {
    _code = code;
  }
}

class LocaleController extends ChangeNotifier {
  LocaleController({
    LocaleStorage? storage,
    Locale initialLocale = const Locale('en'),
  })  : _storage = storage ?? PrefsLocaleStorage(),
        _locale = _normalize(initialLocale);

  final LocaleStorage _storage;
  Locale _locale;

  Locale get locale => _locale;
  bool get isKannada => _locale.languageCode == 'kn';

  static Locale _normalize(Locale locale) {
    return locale.languageCode == 'kn'
        ? const Locale('kn')
        : const Locale('en');
  }

  Future<void> load() async {
    try {
      final saved = await _storage.readLocaleCode();
      if (saved != null && saved.isNotEmpty) {
        final next = _normalize(Locale(saved));
        if (next != _locale) {
          _locale = next;
          notifyListeners();
        }
      }
    } catch (_) {
      // Fall back to default English locale if storage is unavailable.
    }
  }

  Future<void> setLocale(Locale locale) async {
    final next = _normalize(locale);
    if (next == _locale) return;
    _locale = next;
    notifyListeners();
    try {
      await _storage.writeLocaleCode(next.languageCode);
    } catch (_) {
      // Keep in-memory locale even if persistence fails.
    }
  }

  Future<void> toggle() {
    return setLocale(isKannada ? const Locale('en') : const Locale('kn'));
  }
}
