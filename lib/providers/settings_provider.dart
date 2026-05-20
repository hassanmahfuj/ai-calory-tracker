import 'package:flutter/material.dart';
import '../services/storage_service.dart';

class SettingsProvider extends ChangeNotifier {
  final StorageService _storage;
  String _baseUrl;
  String _apiKey;
  String _model;

  SettingsProvider(this._storage)
      : _baseUrl = _storage.getBaseUrl(),
        _apiKey = _storage.getApiKey(),
        _model = _storage.getModel();

  String get baseUrl => _baseUrl;
  String get apiKey => _apiKey;
  String get model => _model;

  bool get isConfigured => _apiKey.isNotEmpty;

  Future<void> updateBaseUrl(String url) async {
    _baseUrl = url;
    await _storage.saveBaseUrl(url);
    notifyListeners();
  }

  Future<void> updateApiKey(String key) async {
    _apiKey = key;
    await _storage.saveApiKey(key);
    notifyListeners();
  }

  Future<void> updateModel(String model) async {
    _model = model;
    await _storage.saveModel(model);
    notifyListeners();
  }
}
