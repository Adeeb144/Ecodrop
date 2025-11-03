import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../utils/app_theme.dart';
import '../services/achievement_service.dart';
import '../services/credit_service.dart';
import '../models/achievement_model.dart';

class AchievementsScreen extends StatefulWidget {
  const AchievementsScreen({super.key});

  @override
  State<AchievementsScreen> createState() => _AchievementsScreenState();
}

class _AchievementsScreenState extends State<AchievementsScreen> {
  List<Achievement> _achievements = [];
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadAchievements();
  }

  void _loadAchievements() {
    setState(() {
      _achievements = AchievementService.getUnlockedAchievements();
    });
  }

  double _calculateProgress(Achievement achievement) {
    // Get current user stats to calculate progress
    final totalCredits = CreditService.getTotalCredits();
    final recycledItems = CreditService.getRecycledItems();
    final totalRecycled = recycledItems.length;
    final totalWeight = recycledItems.fold<double>(
        0.0, (sum, item) => sum + 0.2); // Approximate weight per item

    switch (achievement.type) {
      case AchievementType.recycling:
        return totalRecycled / achievement.requiredCount;
      case AchievementType.credits:
        return totalCredits / achievement.requiredCount;
      case AchievementType.environmental:
        return totalWeight / achievement.requiredCount;
      case AchievementType.streak:
        // For demo purposes, we'll show a simulated streak
        return 0.6; // 60% progress on streak
      case AchievementType.social:
        return 0.3; // 30% progress on social achievements
    }
  }

  int _getCurrentProgress(Achievement achievement) {
    // Get current user stats to calculate current progress
    final totalCredits = CreditService.getTotalCredits();
    final recycledItems = CreditService.getRecycledItems();
    final totalRecycled = recycledItems.length;
    final totalWeight = recycledItems.fold<double>(
        0.0, (sum, item) => sum + 0.2); // Approximate weight per item

    switch (achievement.type) {
      case AchievementType.recycling:
        return totalRecycled;
      case AchievementType.credits:
        return totalCredits;
      case AchievementType.environmental:
        return totalWeight.round();
      case AchievementType.streak:
        // For demo purposes, simulated streak
        return (achievement.requiredCount * 0.6).round();
      case AchievementType.social:
        return (achievement.requiredCount * 0.3).round();
    }
  }

  void _claimAchievement(Achievement achievement) async {
    if (!achievement.isUnlocked) return;

    setState(() {
      _isLoading = true;
    });

    // Show claiming animation
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const CircularProgressIndicator(
                valueColor:
                    AlwaysStoppedAnimation<Color>(AppColors.primaryGreen),
              ),
              const SizedBox(height: 16),
              Text(
                'Claiming ${achievement.title}...',
                style: Theme.of(context).textTheme.titleMedium,
                textAlign: TextAlign.center,
              ),
            ],
          ),
        );
      },
    );

    // Simulate claiming delay
    await Future.delayed(const Duration(seconds: 2));

    // Add credits for the achievement
    await CreditService.addCredits(achievement.rewardCredits);

    setState(() {
      _isLoading = false;
    });

    // Close loading dialog
    if (mounted) Navigator.of(context).pop();

    // Reload achievements
    _loadAchievements();

    // Show success dialog
    if (mounted) {
      _showClaimSuccessDialog(achievement);
    }
  }

  void _showClaimSuccessDialog(Achievement achievement) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.gold.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  achievement.icon,
                  color: AppColors.gold,
                  size: 24,
                ),
              ),
              const SizedBox(width: 12),
              const Text('Achievement Claimed!'),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '🏆 ${achievement.title} 🏆',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      color: AppColors.gold,
                      fontWeight: FontWeight.bold,
                    ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              Text(
                achievement.description,
                style: Theme.of(context).textTheme.bodyMedium,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.lightMint.withValues(alpha: 0.3),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.eco,
                      color: AppColors.primaryGreen,
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '+${achievement.rewardCredits} credits earned!',
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        color: AppColors.primaryGreen,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          actions: [
            ElevatedButton(
              onPressed: () => Navigator.of(context).pop(),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.gold,
                foregroundColor: AppColors.white,
              ),
              child: const Text('Awesome!'),
            ),
          ],
        );
      },
    );

    // Show snackbar
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.emoji_events, color: Colors.white),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                  '${achievement.title} claimed! +${achievement.rewardCredits} credits'),
            ),
          ],
        ),
        backgroundColor: AppColors.gold,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final unlockedCount = _achievements.where((a) => a.isUnlocked).length;
    final totalRewards = _achievements.fold<int>(
        0, (sum, a) => sum + (a.isUnlocked ? a.rewardCredits : 0));

    return Scaffold(
      backgroundColor:
          isDark ? AppColors.darkBackground : AppColors.lightBackground,
      body: RefreshIndicator(
        onRefresh: () async {
          _loadAchievements();
        },
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header
                  _buildHeader(isDark, unlockedCount, totalRewards)
                      .animate()
                      .fadeIn(duration: 600.ms)
                      .slideY(begin: -0.3, end: 0),

                  const SizedBox(height: 24),

                  // Progress stats
                  _buildProgressStats(isDark, unlockedCount)
                      .animate()
                      .fadeIn(delay: 200.ms, duration: 600.ms)
                      .slideX(begin: -0.3, end: 0),

                  const SizedBox(height: 24),

                  // Achievements list
                  _buildAchievementsList(isDark)
                      .animate()
                      .fadeIn(delay: 400.ms, duration: 600.ms)
                      .slideY(begin: 0.3, end: 0),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(bool isDark, int unlocked, int totalRewards) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColors.gold,
            AppColors.gold.withValues(alpha: 0.8),
          ],
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppColors.gold.withValues(alpha: 0.3),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Achievements 🏆',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          color: AppColors.white,
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Unlock rewards for eco-actions',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: AppColors.white.withValues(alpha: 0.9),
                        ),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.white.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.emoji_events,
                  color: AppColors.white,
                  size: 28,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.white.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.eco,
                  color: AppColors.white,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Text(
                  'Total Earned: $totalRewards credits',
                  style: const TextStyle(
                    color: AppColors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProgressStats(bool isDark, int unlocked) {
    final total = _achievements.length;
    final unlockedProgress = total > 0 ? unlocked / total : 0.0;

    return Row(
      children: [
        Expanded(
          child: _buildStatCard(
            'Unlocked',
            '$unlocked/$total',
            unlockedProgress,
            AppColors.info,
            Icons.lock_open,
            isDark,
          ),
        ),
      ],
    );
  }

  Widget _buildStatCard(String title, String value, double progress,
      Color color, IconData icon, bool isDark) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCard : AppColors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: color.withValues(alpha: 0.2),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.black.withValues(alpha: 0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, color: color, size: 20),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w500,
                            color: isDark
                                ? AppColors.lightGrey
                                : AppColors.darkGrey,
                          ),
                    ),
                    Text(
                      value,
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: color,
                          ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          LinearProgressIndicator(
            value: progress > 1.0 ? 1.0 : progress,
            backgroundColor: color.withValues(alpha: 0.1),
            valueColor: AlwaysStoppedAnimation<Color>(color),
            borderRadius: BorderRadius.circular(4),
          ),
        ],
      ),
    );
  }

  Widget _buildAchievementsList(bool isDark) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Your Achievements',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
                color: isDark ? AppColors.white : AppColors.darkText,
              ),
        ),
        const SizedBox(height: 16),
        ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: _achievements.length,
          itemBuilder: (context, index) {
            final achievement = _achievements[index];
            return Padding(
              padding: EdgeInsets.only(
                  bottom: index < _achievements.length - 1 ? 12 : 0),
              child: _buildAchievementCard(achievement, isDark),
            );
          },
        ),
      ],
    );
  }

  Widget _buildAchievementCard(Achievement achievement, bool isDark) {
    final isCompleted = achievement.isUnlocked;
    final progress = _calculateProgress(achievement);
    final currentProgress = _getCurrentProgress(achievement);

    Color cardColor = isCompleted ? AppColors.gold : AppColors.lightGrey;

    if (!isCompleted) {
      cardColor = isDark ? AppColors.darkGrey : AppColors.lightGrey;
    }

    return GestureDetector(
      onTap: isCompleted ? () => _claimAchievement(achievement) : null,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkCard : AppColors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: cardColor.withValues(alpha: 0.3),
            width: isCompleted ? 2 : 1,
          ),
          boxShadow: [
            BoxShadow(
              color: isCompleted
                  ? cardColor.withValues(alpha: 0.2)
                  : AppColors.black.withValues(alpha: 0.05),
              blurRadius: isCompleted ? 12 : 8,
              offset: Offset(0, isCompleted ? 6 : 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color:
                        cardColor.withValues(alpha: isCompleted ? 0.15 : 0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    achievement.icon,
                    color: isCompleted ? cardColor : Colors.grey,
                    size: 28,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        achievement.title,
                        style:
                            Theme.of(context).textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: isCompleted
                                      ? (isDark
                                          ? AppColors.white
                                          : AppColors.darkText)
                                      : Colors.grey,
                                ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        achievement.description,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: isDark
                                  ? AppColors.lightGrey
                                  : AppColors.darkGrey,
                              height: 1.3,
                            ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Progress',
                            style:
                                Theme.of(context).textTheme.bodySmall?.copyWith(
                                      fontWeight: FontWeight.w500,
                                      color: isDark
                                          ? AppColors.lightGrey
                                          : AppColors.darkGrey,
                                    ),
                          ),
                          Text(
                            '$currentProgress/${achievement.requiredCount}',
                            style: Theme.of(context)
                                .textTheme
                                .bodySmall
                                ?.copyWith(
                                  fontWeight: FontWeight.w600,
                                  color: isCompleted ? cardColor : Colors.grey,
                                ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      LinearProgressIndicator(
                        value: progress > 1.0 ? 1.0 : progress,
                        backgroundColor: cardColor.withValues(alpha: 0.1),
                        valueColor: AlwaysStoppedAnimation<Color>(
                          isCompleted ? cardColor : Colors.grey,
                        ),
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Row(
                      children: [
                        const Icon(
                          Icons.eco,
                          color: AppColors.primaryGreen,
                          size: 16,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '${achievement.rewardCredits}',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            color: AppColors.primaryGreen,
                            fontSize: 16,
                          ),
                        ),
                      ],
                    ),
                    const Text(
                      'credits',
                      style: TextStyle(
                        fontSize: 10,
                        color: AppColors.primaryGreen,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}