import 'package:flutter_blueprint/core/logging/app_logger.dart';
import 'package:flutter_blueprint/core/storage/prefs/prefs_keys.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Non-sensitive local preferences contract backed by
/// `SharedPreferencesWithCache` (`shared_preferences >= 2.3`).
///
/// Reads are synchronous after [init] completes so UI state such as
/// `ThemeModeCubit` and `LocaleCubit` can hydrate immediately at startup.
/// For keys modified across background isolates (e.g., push background
/// handlers), prefer `SharedPreferencesAsync` directly or local SQLite.
abstract interface class IPrefsStorage {
  Future<void> init();

  String? getString(String key);
  Future<void> setString(String key, String value);

  bool? getBool(String key);
  Future<void> setBool(String key, bool value);

  int? getInt(String key);
  Future<void> setInt(String key, int value);

  List<String>? getStringList(String key);
  Future<void> setStringList(String key, List<String> value);

  Future<void> remove(String key);
  Future<void> clear();
}

/// Pure in-memory implementation of [IPrefsStorage] for unit/widget tests.
class InMemoryPrefsStorage implements IPrefsStorage {
  final Map<String, Object> _store = <String, Object>{};

  @override
  Future<void> init() async {}

  @override
  String? getString(String key) {
    final value = _store[key];
    return value is String ? value : null;
  }

  @override
  Future<void> setString(String key, String value) async {
    _store[key] = value;
  }

  @override
  bool? getBool(String key) {
    final value = _store[key];
    return value is bool ? value : null;
  }

  @override
  Future<void> setBool(String key, bool value) async {
    _store[key] = value;
  }

  @override
  int? getInt(String key) {
    final value = _store[key];
    return value is int ? value : null;
  }

  @override
  Future<void> setInt(String key, int value) async {
    _store[key] = value;
  }

  @override
  List<String>? getStringList(String key) {
    final value = _store[key];
    return value is List<String> ? List<String>.unmodifiable(value) : null;
  }

  @override
  Future<void> setStringList(String key, List<String> value) async {
    _store[key] = List<String>.from(value);
  }

  @override
  Future<void> remove(String key) async {
    _store.remove(key);
  }

  @override
  Future<void> clear() async {
    _store.clear();
  }
}

/// Production [IPrefsStorage] backed by `SharedPreferencesWithCache` using
/// [PrefsKeys.allowList]. Falls back gracefully to an in-memory map if the
/// platform store cannot be created (e.g., headless widget tests).
class SharedPrefsStorage implements IPrefsStorage {
  SharedPrefsStorage({
    this.allowList = PrefsKeys.allowList,
    this._logger,
  });

  static const String _tag = 'PREFS';

  final Set<String> allowList;
  final AppLogger? _logger;
  final InMemoryPrefsStorage _fallback = InMemoryPrefsStorage();

  SharedPreferencesWithCache? _prefs;
  Future<void>? _pendingInit;
  bool _initialized = false;

  @override
  Future<void> init() {
    if (_initialized) return Future<void>.value();
    return _pendingInit ??= _doInit().whenComplete(() {
      _pendingInit = null;
    });
  }

  Future<void> _doInit() async {
    try {
      _prefs = await SharedPreferencesWithCache.create(
        cacheOptions: SharedPreferencesWithCacheOptions(allowList: allowList),
      );
      _initialized = true;
    } catch (error) {
      _logger?.warning(
        'SharedPreferencesWithCache unavailable; using in-memory fallback ($error)',
        tag: _tag,
      );
      _prefs = null;
      _initialized = true;
    }
  }

  @override
  String? getString(String key) =>
      _prefs != null ? _prefs!.getString(key) : _fallback.getString(key);

  @override
  Future<void> setString(String key, String value) async {
    if (_prefs != null) {
      await _prefs!.setString(key, value);
    } else {
      await _fallback.setString(key, value);
    }
  }

  @override
  bool? getBool(String key) =>
      _prefs != null ? _prefs!.getBool(key) : _fallback.getBool(key);

  @override
  Future<void> setBool(String key, bool value) async {
    if (_prefs != null) {
      await _prefs!.setBool(key, value);
    } else {
      await _fallback.setBool(key, value);
    }
  }

  @override
  int? getInt(String key) =>
      _prefs != null ? _prefs!.getInt(key) : _fallback.getInt(key);

  @override
  Future<void> setInt(String key, int value) async {
    if (_prefs != null) {
      await _prefs!.setInt(key, value);
    } else {
      await _fallback.setInt(key, value);
    }
  }

  @override
  List<String>? getStringList(String key) => _prefs != null
      ? _prefs!.getStringList(key)
      : _fallback.getStringList(key);

  @override
  Future<void> setStringList(String key, List<String> value) async {
    if (_prefs != null) {
      await _prefs!.setStringList(key, value);
    } else {
      await _fallback.setStringList(key, value);
    }
  }

  @override
  Future<void> remove(String key) async {
    if (_prefs != null) {
      await _prefs!.remove(key);
    } else {
      await _fallback.remove(key);
    }
  }

  @override
  Future<void> clear() async {
    if (_prefs != null) {
      await _prefs!.clear();
    } else {
      await _fallback.clear();
    }
  }
}
