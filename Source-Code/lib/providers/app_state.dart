import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../models/vehicle.dart';
import '../models/maintenance_record.dart';
import '../services/storage_service.dart';

class AppState extends ChangeNotifier {
  final StorageService storage;
  final _uuid = const Uuid();

  List<Vehicle> vehicles = [];
  String? activeVehicleId;
  List<String> bookmarkedGuideIds = [];
  Map<String, int> guideProgress = {}; // guideId -> current step index
  Map<String, List<int>> guideCompletedSteps = {};
  // Safety ack is intentionally NOT restored on resume - must be re-acknowledged.
  final Set<String> _safetyAckedThisSession = {};

  List<MaintenanceRecord> history = [];

  ThemeMode themeMode = ThemeMode.system;
  double textScale = 1.0;
  bool captionsEnabled = true;

  AppState(this.storage) {
    _load();
  }

  void _load() {
    vehicles = storage.loadVehicles();
    activeVehicleId = storage.activeVehicleId;
    // Ensure active vehicle exists
    if (activeVehicleId != null && !vehicles.any((v) => v.id == activeVehicleId)) {
      activeVehicleId = vehicles.isNotEmpty ? vehicles.first.id : null;
    }
    bookmarkedGuideIds = storage.loadBookmarks();
    guideProgress = storage.loadProgress();
    guideCompletedSteps = storage.loadCompletedSteps();
    history = storage.loadHistory();
    final tm = storage.themeMode;
    themeMode = tm == 'light'
        ? ThemeMode.light
        : tm == 'dark'
            ? ThemeMode.dark
            : ThemeMode.system;
    textScale = storage.textScale;
    captionsEnabled = storage.captionsEnabled;
    notifyListeners();
  }

  Vehicle? get activeVehicle {
    if (activeVehicleId == null) return null;
    for (final v in vehicles) {
      if (v.id == activeVehicleId) return v;
    }
    return null;
  }

  // Vehicles
  Future<void> addVehicle({
    required String manufacturer,
    required String model,
    required int year,
    required String engineOrPowertrain,
    required String fuelType,
    required int odometerKm,
  }) async {
    final v = Vehicle(
      id: _uuid.v4(),
      manufacturer: manufacturer,
      model: model,
      year: year,
      engineOrPowertrain: engineOrPowertrain,
      fuelType: fuelType,
      odometerKm: odometerKm,
    );
    vehicles = [...vehicles, v];
    activeVehicleId ??= v.id;
    await storage.saveVehicles(vehicles);
    await storage.setActiveVehicleId(activeVehicleId);
    notifyListeners();
  }

  Future<void> updateVehicle(Vehicle updated) async {
    vehicles = vehicles.map((v) => v.id == updated.id ? updated : v).toList();
    await storage.saveVehicles(vehicles);
    notifyListeners();
  }

  Future<void> deleteVehicle(String id) async {
    vehicles = vehicles.where((v) => v.id != id).toList();
    if (activeVehicleId == id) {
      activeVehicleId = vehicles.isNotEmpty ? vehicles.first.id : null;
      await storage.setActiveVehicleId(activeVehicleId);
    }
    // also remove history for vehicle? keep history but it's orphaned; better keep.
    await storage.saveVehicles(vehicles);
    notifyListeners();
  }

  Future<void> setActiveVehicle(String id) async {
    activeVehicleId = id;
    await storage.setActiveVehicleId(id);
    notifyListeners();
  }

  // Bookmarks
  bool isBookmarked(String guideId) => bookmarkedGuideIds.contains(guideId);

  Future<void> toggleBookmark(String guideId) async {
    if (isBookmarked(guideId)) {
      bookmarkedGuideIds = bookmarkedGuideIds.where((id) => id != guideId).toList();
    } else {
      bookmarkedGuideIds = [...bookmarkedGuideIds, guideId];
    }
    await storage.saveBookmarks(bookmarkedGuideIds);
    notifyListeners();
  }

  // Progress
  int progressFor(String guideId) => guideProgress[guideId] ?? 0;

  Future<void> setProgress(String guideId, int stepIndex) async {
    guideProgress = {...guideProgress, guideId: stepIndex};
    await storage.saveProgress(guideProgress);
    notifyListeners();
  }

  List<int> completedStepsFor(String guideId) =>
      guideCompletedSteps[guideId] ?? [];

  Future<void> toggleStepCompleted(String guideId, int stepIndex) async {
    final current = List<int>.from(completedStepsFor(guideId));
    if (current.contains(stepIndex)) {
      current.remove(stepIndex);
    } else {
      current.add(stepIndex);
    }
    guideCompletedSteps = {...guideCompletedSteps, guideId: current};
    await storage.saveCompletedSteps(guideCompletedSteps);
    notifyListeners();
  }

  // Safety acknowledgement - per session, must be re-acknowledged on resume/new session
  bool isSafetyAcked(String guideId) => _safetyAckedThisSession.contains(guideId);

  void acknowledgeSafety(String guideId) {
    _safetyAckedThisSession.add(guideId);
    // do not persist as "acknowledged forever" - requirement says require again before resuming
    notifyListeners();
  }

  void clearSafetyAck(String guideId) {
    _safetyAckedThisSession.remove(guideId);
    notifyListeners();
  }

  /// Called when resuming a guide - requires re-acknowledgment.
  void requireReacknowledgement(String guideId) {
    _safetyAckedThisSession.remove(guideId);
    // no notify needed if called before showing screen, but safe
  }

  // History
  Future<void> addHistory({
    required String vehicleId,
    required String guideId,
    required String title,
    required DateTime completedDate,
    required String notes,
    double? userCost,
    double? shopQuote,
  }) async {
    final record = MaintenanceRecord(
      id: _uuid.v4(),
      vehicleId: vehicleId,
      guideId: guideId,
      title: title,
      completedDate: completedDate,
      notes: notes,
      userCost: userCost,
      shopQuote: shopQuote,
    );
    history = [record, ...history];
    await storage.saveHistory(history);
    notifyListeners();
  }

  Future<void> updateHistory(MaintenanceRecord updated) async {
    history = history.map((r) => r.id == updated.id ? updated : r).toList();
    await storage.saveHistory(history);
    notifyListeners();
  }

  Future<void> deleteHistory(String id) async {
    history = history.where((r) => r.id != id).toList();
    await storage.saveHistory(history);
    notifyListeners();
  }

  // Settings
  Future<void> setThemeMode(ThemeMode mode) async {
    themeMode = mode;
    final value = mode == ThemeMode.light
        ? 'light'
        : mode == ThemeMode.dark
            ? 'dark'
            : 'system';
    await storage.setThemeMode(value);
    notifyListeners();
  }

  Future<void> setTextScale(double value) async {
    textScale = value;
    await storage.setTextScale(value);
    notifyListeners();
  }

  Future<void> setCaptionsEnabled(bool value) async {
    captionsEnabled = value;
    await storage.setCaptionsEnabled(value);
    notifyListeners();
  }

  Future<void> clearAllData() async {
    await storage.clearAll();
    vehicles = [];
    activeVehicleId = null;
    bookmarkedGuideIds = [];
    guideProgress = {};
    guideCompletedSteps = {};
    _safetyAckedThisSession.clear();
    history = [];
    themeMode = ThemeMode.system;
    textScale = 1.0;
    captionsEnabled = true;
    notifyListeners();
  }
}
