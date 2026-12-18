import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class WatchlistStorage {
  static const _key = 'watchlist_ids';

  static final ValueNotifier<List<String>> ids = ValueNotifier([]);

  static Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    ids.value = prefs.getStringList(_key) ?? [];
  }

  static bool isSaved(String id) => ids.value.contains(id);

  static Future<void> toggle(String id) async {
    final updated = isSaved(id)
        ? ids.value.where((savedId) => savedId != id).toList()
        : [id, ...ids.value];

    ids.value = updated;

    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_key, updated);
  }
}