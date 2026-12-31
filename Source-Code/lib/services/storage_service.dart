import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../core/constants.dart';
import '../models/app_settings.dart';
import '../models/checklist_progress.dart';
import '../models/wallet_document.dart';

abstract interface class DocuraStorage {
  Future<Map<String, ChecklistProgress>> loadChecklists();
  Future<void> saveChecklists(Map<String, ChecklistProgress> data);

  Future<Map<String, WalletEntry>> loadWallet();
  Future<void> saveWallet(Map<String, WalletEntry> data);

  Future<Set<String>> loadBookmarks();
  Future<void> saveBookmarks(Set<String> serviceIds);

  Future<AppSettings> loadSettings();
  Future<void> saveSettings(AppSettings settings);

  Future<bool> loadOnboardingComplete();
  Future<void> saveOnboardingComplete(bool completed);

  Future<List<String>> loadRecentSearches();
  Future<void> saveRecentSearches(List<String> queries);

  Future<void> clearAll();
}

class SharedPrefsStorageService implements DocuraStorage {
  SharedPrefsStorageService({this._prefs});

  SharedPreferences? _prefs;

  Future<SharedPreferences> _instance() async {
    return _prefs ??= await SharedPreferences.getInstance();
  }

  @override
  Future<Map<String, ChecklistProgress>> loadChecklists() async {
    final prefs = await _instance();
    final raw = prefs.getString(AppConstants.keyChecklists);
    if (raw == null || raw.isEmpty) return {};

    try {
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      final result = <String, ChecklistProgress>{};
      decoded.forEach((key, value) {
        if (value is Map<String, dynamic>) {
          final item = ChecklistProgress.fromJson(value);
          if (item.serviceId.isNotEmpty && item.scenarioId.isNotEmpty) {
            result[key] = item;
          }
        }
      });
      return result;
    } catch (_) {
      return {};
    }
  }

  @override
  Future<void> saveChecklists(Map<String, ChecklistProgress> data) async {
    final prefs = await _instance();
    final encoded = jsonEncode(
      data.map((key, value) => MapEntry(key, value.toJson())),
    );
    await prefs.setString(AppConstants.keyChecklists, encoded);
  }

  @override
  Future<Map<String, WalletEntry>> loadWallet() async {
    final prefs = await _instance();
    final raw = prefs.getString(AppConstants.keyWallet);
    if (raw == null || raw.isEmpty) return {};

    try {
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      final result = <String, WalletEntry>{};
      decoded.forEach((key, value) {
        if (value is Map<String, dynamic>) {
          final entry = WalletEntry.fromJson(value);
          if (entry.masterDocId.isNotEmpty) {
            result[key] = entry;
          }
        }
      });
      return result;
    } catch (_) {
      return {};
    }
  }

  @override
  Future<void> saveWallet(Map<String, WalletEntry> data) async {
    final prefs = await _instance();
    final encoded = jsonEncode(
      data.map((key, value) => MapEntry(key, value.toJson())),
    );
    await prefs.setString(AppConstants.keyWallet, encoded);
  }

  @override
  Future<Set<String>> loadBookmarks() async {
    final prefs = await _instance();
    return (prefs.getStringList(AppConstants.keyBookmarks) ?? []).toSet();
  }

  @override
  Future<void> saveBookmarks(Set<String> serviceIds) async {
    final prefs = await _instance();
    await prefs.setStringList(AppConstants.keyBookmarks, serviceIds.toList());
  }

  @override
  Future<AppSettings> loadSettings() async {
    final prefs = await _instance();
    final raw = prefs.getString(AppConstants.keySettings);
    if (raw == null || raw.isEmpty) return const AppSettings();

    try {
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      return AppSettings.fromJson(decoded);
    } catch (_) {
      return const AppSettings();
    }
  }

  @override
  Future<void> saveSettings(AppSettings settings) async {
    final prefs = await _instance();
    await prefs.setString(AppConstants.keySettings, jsonEncode(settings.toJson()));
  }

  @override
  Future<bool> loadOnboardingComplete() async {
    final prefs = await _instance();
    return prefs.getBool(AppConstants.keyOnboardingComplete) ?? false;
  }

  @override
  Future<void> saveOnboardingComplete(bool completed) async {
    final prefs = await _instance();
    await prefs.setBool(AppConstants.keyOnboardingComplete, completed);
  }

  @override
  Future<List<String>> loadRecentSearches() async {
    final prefs = await _instance();
    return List<String>.from(prefs.getStringList(AppConstants.keyRecentSearches) ?? const []);
  }

  @override
  Future<void> saveRecentSearches(List<String> queries) async {
    final prefs = await _instance();
    await prefs.setStringList(AppConstants.keyRecentSearches, queries);
  }

  @override
  Future<void> clearAll() async {
    final prefs = await _instance();
    await prefs.remove(AppConstants.keyChecklists);
    await prefs.remove(AppConstants.keyWallet);
    await prefs.remove(AppConstants.keyBookmarks);
    await prefs.remove(AppConstants.keySettings);
    await prefs.remove(AppConstants.keyRecentSearches);
    await prefs.remove(AppConstants.keyOnboardingComplete);
  }
}
