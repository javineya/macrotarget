import 'package:hive_flutter/hive_flutter.dart';

import 'tracking_models.dart';

class TrackingStorage {
  TrackingStorage._();

  static final TrackingStorage instance = TrackingStorage._();

  static const String _prefsBoxName = 'prefs_box';
  static const String _dailyLogsBoxName = 'daily_logs_box';
  static const String _userDraftKey = 'user_info_draft';
  static const String _customFoodsKey = 'custom_foods';

  late final Box<dynamic> _prefsBox;
  late final Box<dynamic> _dailyLogsBox;
  bool _isInitialized = false;

  Future<void> init() async {
    if (_isInitialized) {
      return;
    }

    await Hive.initFlutter();
    _prefsBox = await Hive.openBox<dynamic>(_prefsBoxName);
    _dailyLogsBox = await Hive.openBox<dynamic>(_dailyLogsBoxName);
    _isInitialized = true;
  }

  Future<Map<String, dynamic>?> loadUserDraftRaw() async {
    final dynamic raw = _prefsBox.get(_userDraftKey);
    if (raw is Map) {
      return _deepStringKeyMap(raw);
    }
    return null;
  }

  Future<void> saveUserDraftRaw(Map<String, dynamic> raw) async {
    await _prefsBox.put(_userDraftKey, raw);
    await _prefsBox.flush();
  }

  List<Map<String, dynamic>> loadCustomFoodsRaw() {
    final dynamic raw = _prefsBox.get(_customFoodsKey);
    if (raw is! List) {
      return <Map<String, dynamic>>[];
    }

    return raw
        .whereType<Map>()
        .map((Map<dynamic, dynamic> item) => _deepStringKeyMap(item))
        .toList(growable: false);
  }

  Future<void> saveCustomFoodsRaw(List<Map<String, dynamic>> foods) async {
    await _prefsBox.put(_customFoodsKey, foods);
    await _prefsBox.flush();
  }

  Future<DailyLog?> loadDailyLog(String dateKey) async {
    final dynamic raw = _dailyLogsBox.get(dateKey);
    if (raw is Map) {
      try {
        return DailyLog.fromJson(_deepStringKeyMap(raw));
      } catch (_) {
        // Keep the app usable even if a previously stored payload is malformed.
        return null;
      }
    }
    return null;
  }

  static Map<String, dynamic> _deepStringKeyMap(Map<dynamic, dynamic> input) {
    final Map<String, dynamic> result = <String, dynamic>{};
    input.forEach((dynamic key, dynamic value) {
      result[key.toString()] = _normalizeValue(value);
    });
    return result;
  }

  static dynamic _normalizeValue(dynamic value) {
    if (value is Map) {
      return _deepStringKeyMap(Map<dynamic, dynamic>.from(value));
    }
    if (value is List) {
      return value.map(_normalizeValue).toList(growable: false);
    }
    return value;
  }

  Future<void> saveDailyLog(DailyLog log) async {
    await _dailyLogsBox.put(log.dateKey, log.toJson());
    await _dailyLogsBox.flush();
  }

  Future<Map<String, DailyLog>> loadDailyLogsForMonth({
    required int year,
    required int month,
  }) async {
    final Map<String, DailyLog> result = <String, DailyLog>{};

    for (final dynamic key in _dailyLogsBox.keys) {
      if (key is! String || key.length != 10) {
        continue;
      }

      final List<String> parts = key.split('-');
      if (parts.length != 3) {
        continue;
      }

      final int? keyYear = int.tryParse(parts[0]);
      final int? keyMonth = int.tryParse(parts[1]);
      if (keyYear != year || keyMonth != month) {
        continue;
      }

      final DailyLog? log = await loadDailyLog(key);
      if (log != null) {
        result[key] = log;
      }
    }

    return result;
  }

  Future<void> flushAll() async {
    if (!_isInitialized) {
      return;
    }
    await _prefsBox.flush();
    await _dailyLogsBox.flush();
  }

  static String dateKeyForBoundary(DayBoundary boundary, {DateTime? now}) {
    final DateTime localNow = now ?? DateTime.now();
    final DateTime boundaryToday = DateTime(
      localNow.year,
      localNow.month,
      localNow.day,
      boundary.hour,
      boundary.minute,
    );

    final DateTime effectiveDay = localNow.isBefore(boundaryToday)
        ? localNow.subtract(const Duration(days: 1))
        : localNow;

    final String y = effectiveDay.year.toString().padLeft(4, '0');
    final String m = effectiveDay.month.toString().padLeft(2, '0');
    final String d = effectiveDay.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }
}
