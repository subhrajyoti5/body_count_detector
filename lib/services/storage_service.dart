import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:body_count_detector/models/encounter.dart';

class StorageService {
  static const String _encountersKey = 'encounters';

  /// Save an encounter to SharedPreferences
  Future<void> saveEncounter(Encounter encounter) async {
    final prefs = await SharedPreferences.getInstance();
    final encounters = await loadEncounters();
    encounters.add(encounter);
    await _saveEncounters(encounters);
  }

  /// Load all encounters from SharedPreferences
  Future<List<Encounter>> loadEncounters() async {
    final prefs = await SharedPreferences.getInstance();
    final encountersJson = prefs.getStringList(_encountersKey) ?? [];
    return encountersJson
        .map((jsonString) => Encounter.fromJson(jsonDecode(jsonString)))
        .toList();
  }

  /// Update an existing encounter
  Future<void> updateEncounter(Encounter updatedEncounter) async {
    final encounters = await loadEncounters();
    final index = encounters
        .indexWhere((encounter) => encounter.date == updatedEncounter.date);
    if (index != -1) {
      encounters[index] = updatedEncounter;
      await _saveEncounters(encounters);
    }
  }

  /// Delete an encounter
  Future<void> deleteEncounter(Encounter encounterToDelete) async {
    final encounters = await loadEncounters();
    encounters
        .removeWhere((encounter) => encounter.date == encounterToDelete.date);
    await _saveEncounters(encounters);
  }

  /// Save the list of encounters to SharedPreferences
  Future<void> _saveEncounters(List<Encounter> encounters) async {
    final prefs = await SharedPreferences.getInstance();
    final encountersJson =
        encounters.map((encounter) => jsonEncode(encounter.toJson())).toList();
    await prefs.setStringList(_encountersKey, encountersJson);
  }

  /// Clear all encounters (useful for testing)
  Future<void> clearAllEncounters() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_encountersKey);
  }
}
