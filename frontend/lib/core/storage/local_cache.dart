import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

/// التخزين المحلي للإعدادات وسجل البحث ونتائج البحث المؤقتة للوضع دون اتصال
class LocalCache {
  static const _onboardingKey = 'saerli_onboarding_done';
  static const _recentSearchesKey = 'saerli_recent_searches';
  static const _lastSearchResultsKey = 'saerli_last_search_results';

  final SharedPreferences _prefs;

  LocalCache(this._prefs);

  bool get hasSeenOnboarding => _prefs.getBool(_onboardingKey) ?? false;

  Future<void> setOnboardingSeen() async {
    await _prefs.setBool(_onboardingKey, true);
  }

  List<String> getRecentSearches() {
    return _prefs.getStringList(_recentSearchesKey) ?? [];
  }

  Future<void> addRecentSearch(String query) async {
    final trimmed = query.trim();
    if (trimmed.isEmpty) return;
    final current = getRecentSearches()
      ..removeWhere((e) => e == trimmed)
      ..insert(0, trimmed);
    if (current.length > 8) {
      current.removeRange(8, current.length);
    }
    await _prefs.setStringList(_recentSearchesKey, current);
  }

  Future<void> clearRecentSearches() async {
    await _prefs.remove(_recentSearchesKey);
  }

  Future<void> cacheLastSearchResults(List<Map<String, dynamic>> items) async {
    await _prefs.setString(_lastSearchResultsKey, jsonEncode(items));
  }

  List<Map<String, dynamic>> getCachedSearchResults() {
    final raw = _prefs.getString(_lastSearchResultsKey);
    if (raw == null || raw.isEmpty) return [];
    try {
      final decoded = jsonDecode(raw) as List<dynamic>;
      return decoded.cast<Map<String, dynamic>>();
    } catch (_) {
      return [];
    }
  }
}
