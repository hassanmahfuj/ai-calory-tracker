import 'package:shared_preferences/shared_preferences.dart';
import '../models/food_entry.dart';

class StorageService {
  static const _entriesKey = 'diet-log-entries';
  static const _baseUrlKey = 'settings-base-url';
  static const _apiKeyKey = 'settings-api-key';
  static const _modelKey = 'settings-model';

  final SharedPreferences _prefs;

  StorageService(this._prefs);

  static Future<StorageService> init() async {
    final prefs = await SharedPreferences.getInstance();
    return StorageService(prefs);
  }

  Map<String, List<FoodEntry>> getEntries() {
    final data = _prefs.getString(_entriesKey) ?? '';
    return FoodEntry.decodeEntries(data);
  }

  Future<void> saveEntries(Map<String, List<FoodEntry>> entries) async {
    await _prefs.setString(_entriesKey, FoodEntry.encodeEntries(entries));
  }

  String getBaseUrl() => _prefs.getString(_baseUrlKey) ?? 'https://api.openai.com/v1';
  Future<void> saveBaseUrl(String url) async => await _prefs.setString(_baseUrlKey, url);

  String getApiKey() => _prefs.getString(_apiKeyKey) ?? '';
  Future<void> saveApiKey(String key) async => await _prefs.setString(_apiKeyKey, key);

  String getModel() => _prefs.getString(_modelKey) ?? 'gpt-4o-mini';
  Future<void> saveModel(String model) async => await _prefs.setString(_modelKey, model);
}
