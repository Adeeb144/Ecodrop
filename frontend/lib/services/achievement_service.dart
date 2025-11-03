import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/achievement_model.dart';
import 'credit_service.dart';

class AchievementService {
  static late SharedPreferences _prefs;
  static const String _userStatsKey = 'user_stats';
  static const String _achievementsKey = 'achievements';

  static Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  static UserStats getUserStats() {
    final jsonString = _prefs.getString(_userStatsKey);
    if (jsonString == null) return UserStats();

    final json = jsonDecode(jsonString);
    return UserStats.fromJson(json);
  }

  static Future<void> _saveUserStats(UserStats stats) async {
    await _prefs.setString(_userStatsKey, jsonEncode(stats.toJson()));
  }

  static List<Achievement> getAchievements() {
    final jsonString = _prefs.getString(_achievementsKey);
    final achievements = Achievement.allAchievements;

    if (jsonString == null) return achievements;

    try {
      final List<dynamic> jsonList = jsonDecode(jsonString);
      final Map<String, bool> unlockedMap = {};

      for (final item in jsonList) {
        if (item is Map<String, dynamic>) {
          unlockedMap[item['id']] = item['isUnlocked'] ?? false;
        }
      }

      return achievements.map((achievement) {
        final isUnlocked = unlockedMap[achievement.id] ?? false;
        return achievement.copyWith(isUnlocked: isUnlocked);
      }).toList();
    } catch (e) {
      return achievements;
    }
  }

  static Future<void> _saveAchievements(List<Achievement> achievements) async {
    final jsonList = achievements.map((a) => a.toJson()).toList();
    await _prefs.setString(_achievementsKey, jsonEncode(jsonList));
  }

  static Future<List<Achievement>> updateStatsAndCheckAchievements({
    int? itemsRecycled,
    int? creditsEarned,
    double? eWasteSaved,
  }) async {
    final currentStats = getUserStats();
    final now = DateTime.now();

    // Calculate streak
    int newStreak = currentStats.currentStreak;
    if (currentStats.lastRecycleDate != null) {
      final daysDifference = now
          .difference(currentStats.lastRecycleDate!)
          .inDays;
      if (daysDifference == 1) {
        newStreak += 1; // Continue streak
      } else if (daysDifference > 1) {
        newStreak = 1; // Reset streak
      }
      // If same day, keep current streak
    } else {
      newStreak = 1; // First time
    }

    // Update stats
    final updatedStats = currentStats.copyWith(
      totalItemsRecycled: currentStats.totalItemsRecycled +
          (itemsRecycled ?? 0),
      totalCreditsEarned: currentStats.totalCreditsEarned +
          (creditsEarned ?? 0),
      totalEWasteSaved: currentStats.totalEWasteSaved + (eWasteSaved ?? 0.0),
      currentStreak: newStreak,
      lastRecycleDate: now,
    );

    await _saveUserStats(updatedStats);

    // Check for new achievements
    return await _checkAndUnlockAchievements(updatedStats);
  }

  static Future<List<Achievement>> _checkAndUnlockAchievements(
      UserStats stats) async {
    final achievements = getAchievements();
    final newlyUnlocked = <Achievement>[];

    for (int i = 0; i < achievements.length; i++) {
      final achievement = achievements[i];

      if (!achievement.isUnlocked &&
          _shouldUnlockAchievement(achievement, stats)) {
        achievements[i] = achievement.copyWith(isUnlocked: true);
        newlyUnlocked.add(achievements[i]);

        // Award bonus credits for unlocking achievement
        await CreditService.addCredits(achievement.rewardCredits);
      }
    }

    if (newlyUnlocked.isNotEmpty) {
      await _saveAchievements(achievements);
    }

    return newlyUnlocked;
  }

  static bool _shouldUnlockAchievement(Achievement achievement,
      UserStats stats) {
    switch (achievement.type) {
      case AchievementType.recycling:
        return stats.totalItemsRecycled >= achievement.requiredCount;
      case AchievementType.credits:
        return stats.totalCreditsEarned >= achievement.requiredCount;
      case AchievementType.streak:
        return stats.currentStreak >= achievement.requiredCount;
      case AchievementType.environmental:
        return stats.totalEWasteSaved >= achievement.requiredCount;
      case AchievementType.social:
      // Placeholder for future social features
        return false;
    }
  }

  static Future<void> resetAllAchievements() async {
    await _prefs.remove(_userStatsKey);
    await _prefs.remove(_achievementsKey);
  }

  static double getProgressForAchievement(Achievement achievement,
      UserStats stats) {
    if (achievement.isUnlocked) return 1.0;

    double current = 0;
    switch (achievement.type) {
      case AchievementType.recycling:
        current = stats.totalItemsRecycled.toDouble();
        break;
      case AchievementType.credits:
        current = stats.totalCreditsEarned.toDouble();
        break;
      case AchievementType.streak:
        current = stats.currentStreak.toDouble();
        break;
      case AchievementType.environmental:
        current = stats.totalEWasteSaved;
        break;
      case AchievementType.social:
        current = 0;
        break;
    }

    return (current / achievement.requiredCount).clamp(0.0, 1.0);
  }

  static List<Achievement> getUnlockedAchievements() {
    return getAchievements().where((a) => a.isUnlocked).toList();
  }

  static List<Achievement> getLockedAchievements() {
    return getAchievements().where((a) => !a.isUnlocked).toList();
  }

  static Achievement? getNextAchievement() {
    final stats = getUserStats();
    final locked = getLockedAchievements();

    locked.sort((a, b) {
      final progressA = getProgressForAchievement(a, stats);
      final progressB = getProgressForAchievement(b, stats);
      return progressB.compareTo(progressA);
    });

    return locked.isNotEmpty ? locked.first : null;
  }
}