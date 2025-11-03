const express = require('express');
const { auth } = require('../middleware/auth');
const logger = require('../utils/logger');

const router = express.Router();

// Mock achievements data
const achievementsData = [
  {
    id: 'first_recycle',
    title: 'First Steps',
    description: 'Recycle your first device',
    icon: 'eco',
    requiredCount: 1,
    type: 'recycling',
    color: '#4CAF50',
    rewardCredits: 10,
  },
  {
    id: 'eco_warrior',
    title: 'Eco Warrior',
    description: 'Recycle 5 devices',
    icon: 'shield',
    requiredCount: 5,
    type: 'recycling',
    color: '#2196F3',
    rewardCredits: 25,
  },
  {
    id: 'planet_saver',
    title: 'Planet Saver',
    description: 'Recycle 10 devices',
    icon: 'public',
    requiredCount: 10,
    type: 'recycling',
    color: '#9C27B0',
    rewardCredits: 50,
  },
  {
    id: 'credit_collector',
    title: 'Credit Collector',
    description: 'Earn 100 EcoCredits',
    icon: 'monetization_on',
    requiredCount: 100,
    type: 'credits',
    color: '#FF9800',
    rewardCredits: 20,
  },
  {
    id: 'green_champion',
    title: 'Green Champion',
    description: 'Earn 500 EcoCredits',
    icon: 'emoji_events',
    requiredCount: 500,
    type: 'credits',
    color: '#FFD700',
    rewardCredits: 100,
  },
  {
    id: 'streak_master',
    title: 'Streak Master',
    description: 'Recycle for 7 consecutive days',
    icon: 'local_fire_department',
    requiredCount: 7,
    type: 'streak',
    color: '#FF5722',
    rewardCredits: 75,
  },
  {
    id: 'earth_guardian',
    title: 'Earth Guardian',
    description: 'Save 2kg of e-waste',
    icon: 'nature',
    requiredCount: 2,
    type: 'environmental',
    color: '#4CAF50',
    rewardCredits: 40,
  },
  {
    id: 'recycling_legend',
    title: 'Recycling Legend',
    description: 'Recycle 25 devices',
    icon: 'star',
    requiredCount: 25,
    type: 'recycling',
    color: '#E91E63',
    rewardCredits: 150,
  },
];

// Mock user achievements (in production this would be in database)
const userAchievements = new Map();

// @route   GET /api/v1/achievements
// @desc    Get all achievements with user progress
// @access  Private
router.get('/', auth, async (req, res) => {
  try {
    const userId = req.user.userId;
    const userProgress = userAchievements.get(userId) || {
      unlockedAchievements: [],
      totalItemsRecycled: 0,
      totalCreditsEarned: 0,
      totalEWasteSaved: 0,
      currentStreak: 0,
    };

    // Calculate progress for each achievement
    const achievementsWithProgress = achievementsData.map(achievement => {
      const isUnlocked = userProgress.unlockedAchievements.includes(achievement.id);
      let currentProgress = 0;

      switch (achievement.type) {
        case 'recycling':
          currentProgress = userProgress.totalItemsRecycled;
          break;
        case 'credits':
          currentProgress = userProgress.totalCreditsEarned;
          break;
        case 'streak':
          currentProgress = userProgress.currentStreak;
          break;
        case 'environmental':
          currentProgress = userProgress.totalEWasteSaved;
          break;
      }

      return {
        ...achievement,
        isUnlocked,
        progress: isUnlocked ? 1.0 : Math.min(currentProgress / achievement.requiredCount, 1.0),
        currentValue: currentProgress,
      };
    });

    res.json({
      success: true,
      data: {
        achievements: achievementsWithProgress,
        userStats: userProgress,
      },
    });

  } catch (error) {
    logger.error('Get achievements error:', error);
    res.status(500).json({
      success: false,
      error: 'Failed to fetch achievements',
    });
  }
});

// @route   GET /api/v1/achievements/unlocked
// @desc    Get user's unlocked achievements
// @access  Private
router.get('/unlocked', auth, async (req, res) => {
  try {
    const userId = req.user.userId;
    const userProgress = userAchievements.get(userId) || { unlockedAchievements: [] };

    const unlockedAchievements = achievementsData.filter(achievement =>
      userProgress.unlockedAchievements.includes(achievement.id)
    );

    res.json({
      success: true,
      data: {
        achievements: unlockedAchievements,
        count: unlockedAchievements.length,
        totalCreditsEarned: unlockedAchievements.reduce((sum, a) => sum + a.rewardCredits, 0),
      },
    });

  } catch (error) {
    logger.error('Get unlocked achievements error:', error);
    res.status(500).json({
      success: false,
      error: 'Failed to fetch unlocked achievements',
    });
  }
});

// @route   POST /api/v1/achievements/update-progress
// @desc    Update user progress and check for new achievements
// @access  Private
router.post('/update-progress', auth, async (req, res) => {
  try {
    const userId = req.user.userId;
    const { itemsRecycled, creditsEarned, eWasteSaved } = req.body;

    // Get current user progress
    const currentProgress = userAchievements.get(userId) || {
      unlockedAchievements: [],
      totalItemsRecycled: 0,
      totalCreditsEarned: 0,
      totalEWasteSaved: 0,
      currentStreak: 0,
      lastRecycleDate: null,
    };

    // Update progress
    const now = new Date();
    let newStreak = currentProgress.currentStreak;

    if (itemsRecycled && itemsRecycled > 0) {
      if (currentProgress.lastRecycleDate) {
        const daysDiff = Math.floor((now - new Date(currentProgress.lastRecycleDate)) / (1000 * 60 * 60 * 24));
        if (daysDiff === 1) {
          newStreak += 1;
        } else if (daysDiff > 1) {
          newStreak = 1;
        }
      } else {
        newStreak = 1;
      }
    }

    const updatedProgress = {
      ...currentProgress,
      totalItemsRecycled: currentProgress.totalItemsRecycled + (itemsRecycled || 0),
      totalCreditsEarned: currentProgress.totalCreditsEarned + (creditsEarned || 0),
      totalEWasteSaved: currentProgress.totalEWasteSaved + (eWasteSaved || 0),
      currentStreak: newStreak,
      lastRecycleDate: itemsRecycled > 0 ? now : currentProgress.lastRecycleDate,
    };

    // Check for newly unlocked achievements
    const newlyUnlocked = [];
    
    for (const achievement of achievementsData) {
      if (updatedProgress.unlockedAchievements.includes(achievement.id)) {
        continue; // Already unlocked
      }

      let shouldUnlock = false;
      
      switch (achievement.type) {
        case 'recycling':
          shouldUnlock = updatedProgress.totalItemsRecycled >= achievement.requiredCount;
          break;
        case 'credits':
          shouldUnlock = updatedProgress.totalCreditsEarned >= achievement.requiredCount;
          break;
        case 'streak':
          shouldUnlock = updatedProgress.currentStreak >= achievement.requiredCount;
          break;
        case 'environmental':
          shouldUnlock = updatedProgress.totalEWasteSaved >= achievement.requiredCount;
          break;
      }

      if (shouldUnlock) {
        updatedProgress.unlockedAchievements.push(achievement.id);
        newlyUnlocked.push({
          ...achievement,
          unlockedAt: now,
        });
      }
    }

    // Save updated progress
    userAchievements.set(userId, updatedProgress);

    logger.info(`User progress updated: ${userId}`, {
      newlyUnlocked: newlyUnlocked.map(a => a.id),
      totalItemsRecycled: updatedProgress.totalItemsRecycled,
      totalCreditsEarned: updatedProgress.totalCreditsEarned,
    });

    res.json({
      success: true,
      message: 'Progress updated successfully',
      data: {
        newlyUnlocked,
        userStats: updatedProgress,
        totalBonusCredits: newlyUnlocked.reduce((sum, a) => sum + a.rewardCredits, 0),
      },
    });

  } catch (error) {
    logger.error('Update achievement progress error:', error);
    res.status(500).json({
      success: false,
      error: 'Failed to update progress',
    });
  }
});

// @route   GET /api/v1/achievements/leaderboard
// @desc    Get achievements leaderboard
// @access  Public
router.get('/leaderboard', async (req, res) => {
  try {
    const leaderboard = [];
    
    // Convert user achievements to leaderboard format
    for (const [userId, progress] of userAchievements.entries()) {
      leaderboard.push({
        userId,
        unlockedCount: progress.unlockedAchievements.length,
        totalItemsRecycled: progress.totalItemsRecycled,
        totalCreditsEarned: progress.totalCreditsEarned,
        totalEWasteSaved: progress.totalEWasteSaved,
        currentStreak: progress.currentStreak,
      });
    }

    // Sort by unlocked achievements count
    leaderboard.sort((a, b) => b.unlockedCount - a.unlockedCount);

    res.json({
      success: true,
      data: {
        leaderboard: leaderboard.slice(0, 10), // Top 10
      },
    });

  } catch (error) {
    logger.error('Get achievements leaderboard error:', error);
    res.status(500).json({
      success: false,
      error: 'Failed to fetch leaderboard',
    });
  }
});

module.exports = router;