import 'package:flutter/material.dart';
import '../models/food_entry.dart';
import '../services/storage_service.dart';
import '../services/api_service.dart';
import 'settings_provider.dart';

class DietProvider extends ChangeNotifier {
  final StorageService _storage;
  final SettingsProvider _settings;
  final ApiService _api = ApiService();

  Map<String, List<FoodEntry>> _entries = {};
  bool _loading = false;
  String? _toastMsg;
  bool _toastIsOk = true;

  DietProvider(this._storage, this._settings) {
    _entries = _storage.getEntries();
  }

  Map<String, List<FoodEntry>> get entries => _entries;
  bool get loading => _loading;
  String? get toastMsg => _toastMsg;
  bool get toastIsOk => _toastIsOk;

  String get todayKey {
    final now = DateTime.now();
    return '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
  }

  List<FoodEntry> get todayEntries => _entries[todayKey] ?? [];
  NutrientTotals get todayTotals => NutrientTotals.fromEntries(todayEntries);

  List<String> get historyDays =>
      _entries.keys.toList()..sort((a, b) => b.compareTo(a));

  List<FoodEntry> entriesForDay(String day) => _entries[day] ?? [];
  NutrientTotals totalsForDay(String day) =>
      NutrientTotals.fromEntries(entriesForDay(day));

  void clearToast() {
    _toastMsg = null;
    notifyListeners();
  }

  void _showToast(String msg, {bool isOk = true}) {
    _toastMsg = msg;
    _toastIsOk = isOk;
    notifyListeners();
    Future.delayed(const Duration(seconds: 3), () {
      if (_toastMsg == msg) {
        _toastMsg = null;
        notifyListeners();
      }
    });
  }

  Future<void> analyzeFood(String input) async {
    if (input.trim().isEmpty) return;
    if (!_settings.isConfigured) {
      _showToast('Please configure API settings first.', isOk: false);
      return;
    }

    _loading = true;
    notifyListeners();

    try {
      final entry = await _api.analyzeFood(
        input: input.trim(),
        baseUrl: _settings.baseUrl,
        apiKey: _settings.apiKey,
        model: _settings.model,
      );

      final updated = Map<String, List<FoodEntry>>.from(_entries);
      final day = todayKey;
      updated[day] = [...(updated[day] ?? []), entry];
      _entries = updated;
      await _storage.saveEntries(_entries);
      _showToast('Logged: ${entry.food}');
    } catch (e) {
      final msg = e.toString().replaceFirst('Exception: ', '');
      _showToast(msg.length > 80 ? '${msg.substring(0, 80)}...' : msg, isOk: false);
    }

    _loading = false;
    notifyListeners();
  }

  Future<void> deleteEntry(String day, int id) async {
    final updated = Map<String, List<FoodEntry>>.from(_entries);
    updated[day] = (updated[day] ?? []).where((e) => e.id != id).toList();
    if (updated[day]!.isEmpty) {
      updated.remove(day);
    }
    _entries = updated;
    await _storage.saveEntries(_entries);
    notifyListeners();
  }
}
