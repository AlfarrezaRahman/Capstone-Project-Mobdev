import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/mood_entry.dart';

class MoodStorageService {
  static const String _storageKey = 'mood_entries';

  Future<List<MoodEntry>> loadEntries() async {
    final prefs = await SharedPreferences.getInstance();
    final rawList = prefs.getStringList(_storageKey) ?? [];

    final entries = rawList
        .map(
          (item) =>
              MoodEntry.fromJson(jsonDecode(item) as Map<String, dynamic>),
        )
        .toList();

    entries.sort((a, b) => b.dateTime.compareTo(a.dateTime));
    return entries;
  }

  Future<void> saveEntries(List<MoodEntry> entries) async {
    final prefs = await SharedPreferences.getInstance();
    final rawList =
        entries.map((entry) => jsonEncode(entry.toJson())).toList();
    await prefs.setStringList(_storageKey, rawList);
  }

  Future<void> addEntry(MoodEntry entry) async {
    final entries = await loadEntries();
    entries.add(entry);
    await saveEntries(entries);
  }

  Future<void> updateEntry(MoodEntry updatedEntry) async {
    final entries = await loadEntries();
    final index = entries.indexWhere((e) => e.id == updatedEntry.id);
    if (index != -1) {
      entries[index] = updatedEntry;
      await saveEntries(entries);
    }
  }

  Future<void> deleteEntry(String id) async {
    final entries = await loadEntries();
    entries.removeWhere((e) => e.id == id);
    await saveEntries(entries);
  }
}