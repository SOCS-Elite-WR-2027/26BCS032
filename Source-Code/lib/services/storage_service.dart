import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/vehicle.dart';
import '../models/maintenance_record.dart';

class StorageService {
  static const _vehiclesKey = 'vehicles';
  static const _activeVehicleKey = 'active_vehicle_id';
  static const _bookmarksKey = 'bookmarked_guides';
  static const _progressKey = 'guide_progress'; // guideId -> stepIndex
  static const _safetyAckKey = 'guide_safety_ack'; // guideId -> bool (session-persisted but reset on new start by policy? we reset on app start via flag)
  static const _completedStepsKey = 'guide_completed_steps'; // guideId -> list<int>
  static const _historyKey = 'maintenance_history';
  static const _themeKey = 'theme_mode'; // system/light/dark
  static const _textScaleKey = 'text_scale';
  static const _captionsKey = 'captions_enabled';

  final SharedPreferences _prefs;
  StorageService(this._prefs);

  static Future<StorageService> create() async {
    final prefs = await SharedPreferences.getInstance();
    return StorageService(prefs);
  }

  // Vehicles
  List<Vehicle> loadVehicles() {
    final raw = _prefs.getString(_vehiclesKey);
    if (raw == null) return [];
    final list = jsonDecode(raw) as List<dynamic>;
    return list.map((e) => Vehicle.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<void> saveVehicles(List<Vehicle> vehicles) async {
    await _prefs.setString(
      _vehiclesKey,
      jsonEncode(vehicles.map((v) => v.toJson()).toList()),
    );
  }

  String? get activeVehicleId => _prefs.getString(_activeVehicleKey);
  Future<void> setActiveVehicleId(String? id) async {
    if (id == null) {
      await _prefs.remove(_activeVehicleKey);
    } else {
      await _prefs.setString(_activeVehicleKey, id);
    }
  }

  // Bookmarks
  List<String> loadBookmarks() {
    return _prefs.getStringList(_bookmarksKey) ?? [];
  }

  Future<void> saveBookmarks(List<String> ids) async {
    await _prefs.setStringList(_bookmarksKey, ids);
  }

  // Progress (step index per guide)
  Map<String, int> loadProgress() {
    final raw = _prefs.getString(_progressKey);
    if (raw == null) return {};
    final map = jsonDecode(raw) as Map<String, dynamic>;
    return map.map((k, v) => MapEntry(k, (v as num).toInt()));
  }

  Future<void> saveProgress(Map<String, int> progress) async {
    await _prefs.setString(_progressKey, jsonEncode(progress));
  }

  // Completed steps
  Map<String, List<int>> loadCompletedSteps() {
    final raw = _prefs.getString(_completedStepsKey);
    if (raw == null) return {};
    final map = jsonDecode(raw) as Map<String, dynamic>;
    return map.map((k, v) => MapEntry(
          k,
          (v as List<dynamic>).map((e) => (e as num).toInt()).toList(),
        ));
  }

  Future<void> saveCompletedSteps(Map<String, List<int>> data) async {
    await _prefs.setString(_completedStepsKey, jsonEncode(data));
  }

  // Safety acknowledgement - stored but we enforce re-acknowledgment on resume by clearing on load in provider
  Map<String, bool> loadSafetyAck() {
    final raw = _prefs.getString(_safetyAckKey);
    if (raw == null) return {};
    final map = jsonDecode(raw) as Map<String, dynamic>;
    return map.map((k, v) => MapEntry(k, v as bool));
  }

  Future<void> saveSafetyAck(Map<String, bool> data) async {
    await _prefs.setString(_safetyAckKey, jsonEncode(data));
  }

  // Maintenance history
  List<MaintenanceRecord> loadHistory() {
    final raw = _prefs.getString(_historyKey);
    if (raw == null) return [];
    final list = jsonDecode(raw) as List<dynamic>;
    return list
        .map((e) => MaintenanceRecord.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<void> saveHistory(List<MaintenanceRecord> records) async {
    await _prefs.setString(
      _historyKey,
      jsonEncode(records.map((r) => r.toJson()).toList()),
    );
  }

  // Settings
  String get themeMode => _prefs.getString(_themeKey) ?? 'system';
  Future<void> setThemeMode(String value) => _prefs.setString(_themeKey, value);

  double get textScale => _prefs.getDouble(_textScaleKey) ?? 1.0;
  Future<void> setTextScale(double value) => _prefs.setDouble(_textScaleKey, value);

  bool get captionsEnabled => _prefs.getBool(_captionsKey) ?? true;
  Future<void> setCaptionsEnabled(bool value) => _prefs.setBool(_captionsKey, value);

  Future<void> clearAll() async {
    await _prefs.clear();
  }
}
