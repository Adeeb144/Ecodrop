import 'package:flutter/material.dart';

enum AchievementType {
  recycling,
  credits,
  streak,
  environmental,
  social,
}

class Achievement {
  final String id;
  final String title;
  final String description;
  final IconData icon;
  final int requiredCount;
  final AchievementType type;
  final Color color;
  final int rewardCredits;
  final bool isUnlocked;

  const Achievement({
    required this.id,
    required this.title,
    required this.description,
    required this.icon,
    required this.requiredCount,
    required this.type,
    required this.color,
    required this.rewardCredits,
    this.isUnlocked = false,
  });

  Achievement copyWith({bool? isUnlocked}) {
    return Achievement(
      id: id,
      title: title,
      description: description,
      icon: icon,
      requiredCount: requiredCount,
      type: type,
      color: color,
      rewardCredits: rewardCredits,
      isUnlocked: isUnlocked ?? this.isUnlocked,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'isUnlocked': isUnlocked,
    };
  }

  static Achievement fromJson(Map<String, dynamic> json, Achievement template) {
    return template.copyWith(
      isUnlocked: json['isUnlocked'] ?? false,
    );
  }

  static List<Achievement> get allAchievements =>
      [
        const Achievement(
          id: 'first_recycle',
          title: 'First Steps',
          description: 'Recycle your first device',
          icon: Icons.eco,
          requiredCount: 1,
          type: AchievementType.recycling,
          color: Color(0xFF4CAF50),
          rewardCredits: 10,
        ),
        const Achievement(
          id: 'eco_warrior',
          title: 'Eco Warrior',
          description: 'Recycle 5 devices',
          icon: Icons.shield,
          requiredCount: 5,
          type: AchievementType.recycling,
          color: Color(0xFF2196F3),
          rewardCredits: 25,
        ),
        const Achievement(
          id: 'planet_saver',
          title: 'Planet Saver',
          description: 'Recycle 10 devices',
          icon: Icons.public,
          requiredCount: 10,
          type: AchievementType.recycling,
          color: Color(0xFF9C27B0),
          rewardCredits: 50,
        ),
        const Achievement(
          id: 'credit_collector',
          title: 'Credit Collector',
          description: 'Earn 100 EcoCredits',
          icon: Icons.monetization_on,
          requiredCount: 100,
          type: AchievementType.credits,
          color: Color(0xFFFF9800),
          rewardCredits: 20,
        ),
        const Achievement(
          id: 'green_champion',
          title: 'Green Champion',
          description: 'Earn 500 EcoCredits',
          icon: Icons.emoji_events,
          requiredCount: 500,
          type: AchievementType.credits,
          color: Color(0xFFFFD700),
          rewardCredits: 100,
        ),
        const Achievement(
          id: 'streak_master',
          title: 'Streak Master',
          description: 'Recycle for 7 consecutive days',
          icon: Icons.local_fire_department,
          requiredCount: 7,
          type: AchievementType.streak,
          color: Color(0xFFFF5722),
          rewardCredits: 75,
        ),
        const Achievement(
          id: 'earth_guardian',
          title: 'Earth Guardian',
          description: 'Save 2kg of e-waste',
          icon: Icons.nature,
          requiredCount: 2,
          type: AchievementType.environmental,
          color: Color(0xFF4CAF50),
          rewardCredits: 40,
        ),
        const Achievement(
          id: 'recycling_legend',
          title: 'Recycling Legend',
          description: 'Recycle 25 devices',
          icon: Icons.star,
          requiredCount: 25,
          type: AchievementType.recycling,
          color: Color(0xFFE91E63),
          rewardCredits: 150,
        ),
      ];
}

class UserStats {
  final int totalItemsRecycled;
  final int totalCreditsEarned;
  final double totalEWasteSaved;
  final int currentStreak;
  final DateTime? lastRecycleDate;
  final List<String> unlockedAchievements;

  UserStats({
    this.totalItemsRecycled = 0,
    this.totalCreditsEarned = 0,
    this.totalEWasteSaved = 0.0,
    this.currentStreak = 0,
    this.lastRecycleDate,
    this.unlockedAchievements = const [],
  });

  UserStats copyWith({
    int? totalItemsRecycled,
    int? totalCreditsEarned,
    double? totalEWasteSaved,
    int? currentStreak,
    DateTime? lastRecycleDate,
    List<String>? unlockedAchievements,
  }) {
    return UserStats(
      totalItemsRecycled: totalItemsRecycled ?? this.totalItemsRecycled,
      totalCreditsEarned: totalCreditsEarned ?? this.totalCreditsEarned,
      totalEWasteSaved: totalEWasteSaved ?? this.totalEWasteSaved,
      currentStreak: currentStreak ?? this.currentStreak,
      lastRecycleDate: lastRecycleDate ?? this.lastRecycleDate,
      unlockedAchievements: unlockedAchievements ?? this.unlockedAchievements,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'totalItemsRecycled': totalItemsRecycled,
      'totalCreditsEarned': totalCreditsEarned,
      'totalEWasteSaved': totalEWasteSaved,
      'currentStreak': currentStreak,
      'lastRecycleDate': lastRecycleDate?.millisecondsSinceEpoch,
      'unlockedAchievements': unlockedAchievements,
    };
  }

  factory UserStats.fromJson(Map<String, dynamic> json) {
    return UserStats(
      totalItemsRecycled: json['totalItemsRecycled'] ?? 0,
      totalCreditsEarned: json['totalCreditsEarned'] ?? 0,
      totalEWasteSaved: json['totalEWasteSaved'] ?? 0.0,
      currentStreak: json['currentStreak'] ?? 0,
      lastRecycleDate: json['lastRecycleDate'] != null
          ? DateTime.fromMillisecondsSinceEpoch(json['lastRecycleDate'])
          : null,
      unlockedAchievements: List<String>.from(
          json['unlockedAchievements'] ?? []),
    );
  }
}