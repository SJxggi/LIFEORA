import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/journal_entry.dart';

class JournalStore {
  static const String _storageKey = 'lifeora_journal_entries_v1';

  static List<JournalEntry> load(SharedPreferences preferences) {
    try {
      final raw = preferences.getString(_storageKey);
      if (raw == null || raw.isEmpty) return [];

      final decoded = jsonDecode(raw) as List<dynamic>;
      final entries = decoded
          .map((item) =>
              JournalEntry.fromJson(item as Map<String, dynamic>))
          .toList();

      entries.sort((a, b) => b.entryDate.compareTo(a.entryDate));
      return entries;
    } catch (_) {
      return [];
    }
  }

  static Future<void> save(
    SharedPreferences preferences,
    List<JournalEntry> entries,
  ) async {
    final encoded = jsonEncode(
      entries.map((entry) => entry.toJson()).toList(),
    );
    await preferences.setString(_storageKey, encoded);
  }
}
