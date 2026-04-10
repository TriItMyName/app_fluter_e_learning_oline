import 'dart:async';
import 'package:shared_preferences/shared_preferences.dart';

/// Simple search history repository. Stores the most recent search keywords
/// in SharedPreferences under the key 'search_history'.
class SearchRepository {
  static const String _kHistoryKey = 'search_history';
  final int maxEntries;

  SearchRepository({this.maxEntries = 10});

  /// Return stored history as a list (most recent first).
  Future<List<String>> getHistory() async {
    final prefs = await SharedPreferences.getInstance();
    final list = prefs.getStringList(_kHistoryKey) ?? <String>[];
    return list;
  }

  /// Add a query to history. Keeps it unique (case-insensitive) and caps length.
  Future<void> addQuery(String query) async {
    final q = query.trim();
    if (q.isEmpty) return;
    final prefs = await SharedPreferences.getInstance();
    final list = prefs.getStringList(_kHistoryKey) ?? <String>[];

    // Remove existing same entry (case-insensitive)
    list.removeWhere((e) => e.toLowerCase() == q.toLowerCase());
    // Insert new at front
    list.insert(0, q);
    // Trim to maxEntries
    if (list.length > maxEntries) {
      list.removeRange(maxEntries, list.length);
    }

    await prefs.setStringList(_kHistoryKey, list);
  }

  /// Remove all history.
  Future<void> clearHistory() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_kHistoryKey);
  }
}

/// Utility: perform a simple local search over a list of maps (courses loaded
/// from API or local assets). This avoids coupling to a specific Course class.
///
/// items: list of Map<String,dynamic> where keys are field names (e.g. 'CourseName', 'Description')
/// query: search string
/// fields: which fields to check (case-sensitive keys). Defaults include common names.
List<Map<String, dynamic>> localSearchMaps(
  List<Map<String, dynamic>> items,
  String query, {
  List<String> fields = const [
    'CourseName',
    'Description',
    'Title',
    'name',
  ],
}) {
  final q = query.trim().toLowerCase();
  if (q.isEmpty) return items;

  return items.where((m) {
    for (final f in fields) {
      final val = m[f];
      if (val == null) continue;
      if (val is String && val.toLowerCase().contains(q)) return true;
    }
    return false;
  }).toList();
}

