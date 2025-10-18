import 'package:body_count_detector/models/encounter.dart';
import 'package:body_count_detector/services/storage_service.dart';

class StatsService {
  final StorageService _storageService;

  StatsService(this._storageService);

  /// Load all encounters
  Future<List<Encounter>> loadEncounters() async {
    return await _storageService.loadEncounters();
  }

  /// Get total encounter count
  Future<int> getTotalEncounters() async {
    final encounters = await loadEncounters();
    return encounters.length;
  }

  /// Get average rating
  Future<double> getAverageRating() async {
    final encounters = await loadEncounters();
    if (encounters.isEmpty) return 0.0;

    final totalRating =
        encounters.fold<int>(0, (sum, encounter) => sum + encounter.rating);
    return totalRating / encounters.length;
  }

  /// Get monthly breakdown of encounters
  Future<Map<String, int>> getMonthlyBreakdown() async {
    final encounters = await loadEncounters();
    final monthlyData = <String, int>{};

    for (final encounter in encounters) {
      final monthKey =
          '${encounter.date.year}-${encounter.date.month.toString().padLeft(2, '0')}';
      monthlyData[monthKey] = (monthlyData[monthKey] ?? 0) + 1;
    }

    return monthlyData;
  }

  /// Get encounters by rating
  Future<Map<int, int>> getRatingDistribution() async {
    final encounters = await loadEncounters();
    final ratingData = <int, int>{};

    for (int i = 1; i <= 10; i++) {
      ratingData[i] = 0;
    }

    for (final encounter in encounters) {
      ratingData[encounter.rating] = (ratingData[encounter.rating] ?? 0) + 1;
    }

    return ratingData;
  }

  /// Get the longest streak of consecutive days with encounters
  Future<int> getLongestStreak() async {
    final encounters = await loadEncounters();
    if (encounters.isEmpty) return 0;

    // Sort encounters by date
    final sortedEncounters = List<Encounter>.from(encounters)
      ..sort((a, b) => a.date.compareTo(b.date));

    int currentStreak = 1;
    int maxStreak = 1;

    for (int i = 1; i < sortedEncounters.length; i++) {
      final prevDate = DateTime(sortedEncounters[i - 1].date.year,
          sortedEncounters[i - 1].date.month, sortedEncounters[i - 1].date.day);
      final currentDate = DateTime(sortedEncounters[i].date.year,
          sortedEncounters[i].date.month, sortedEncounters[i].date.day);

      final difference = currentDate.difference(prevDate).inDays;

      if (difference == 1) {
        currentStreak++;
        if (currentStreak > maxStreak) {
          maxStreak = currentStreak;
        }
      } else if (difference > 1) {
        currentStreak = 1;
      }
      // If difference is 0 (same day), we don't increment the streak
    }

    return maxStreak;
  }
}
