const express = require('express');
const { auth } = require('../middleware/auth');
const logger = require('../utils/logger');

const router = express.Router();

// Mock rewards data
const rewardsData = [
  {
    id: 'coffee-voucher',
    title: '$5 Coffee Voucher',
    description: 'Enjoy a free coffee at participating cafes',
    cost: 100,
    category: 'food',
    image: '/images/rewards/coffee.jpg',
    partnerName: 'Green Bean Cafe',
    expiryDays: 30,
    termsAndConditions: [
      'Valid at participating locations only',
      'Cannot be combined with other offers',
      'One voucher per transaction'
    ],
    availability: 'limited',
    stock: 50
  },
  {
    id: 'tree-planting',
    title: 'Plant a Tree',
    description: 'Plant a tree in your name through our forest partners',
    cost: 200,
    category: 'environmental',
    image: '/images/rewards/tree.jpg',
    partnerName: 'Forest Future Initiative',
    expiryDays: 0, // No expiry
    termsAndConditions: [
      'Tree will be planted within 30 days',
      'Certificate will be emailed',
      'GPS coordinates provided'
    ],
    availability: 'unlimited',
    stock: null
  },
  {
    id: 'eco-tote',
    title: 'Eco-Friendly Tote Bag',
    description: 'Sustainable tote bag made from recycled materials',
    cost: 150,
    category: 'merchandise',
    image: '/images/rewards/tote.jpg',
    partnerName: 'EcoDrop Store',
    expiryDays: 0,
    termsAndConditions: [
      'Free shipping within 3-5 business days',
      'Made from 100% recycled materials',
      'Machine washable'
    ],
    availability: 'limited',
    stock: 25
  },
  {
    id: 'donation-charity',
    title: 'Charity Donation',
    description: 'Donate to environmental charities',
    cost: 50,
    category: 'charity',
    image: '/images/rewards/charity.jpg',
    partnerName: 'Various Environmental NGOs',
    expiryDays: 0,
    termsAndConditions: [
      'Donation receipt provided',
      'Choose from approved charity list',
      'Tax deductible where applicable'
    ],
    availability: 'unlimited',
    stock: null
  },
  {
    id: 'movie-ticket',
    title: 'Movie Theater Ticket',
    description: 'Free movie ticket at participating theaters',
    cost: 300,
    category: 'entertainment',
    image: '/images/rewards/movie.jpg',
    partnerName: 'CinemaGreen Theaters',
    expiryDays: 60,
    termsAndConditions: [
      'Valid for regular shows only',
      'Subject to availability',
      'No weekend surcharge'
    ],
    availability: 'limited',
    stock: 15
  },
  {
    id: 'phone-case',
    title: 'Recycled Phone Case',
    description: 'Phone case made from recycled e-waste materials',
    cost: 250,
    category: 'merchandise',
    image: '/images/rewards/phone-case.jpg',
    partnerName: 'GreenTech Accessories',
    expiryDays: 0,
    termsAndConditions: [
      'Available for most phone models',
      'Durable and eco-friendly',
      'One year warranty'
    ],
    availability: 'limited',
    stock: 30
  }
];

// Mock user redemptions (in production this would be in database)
const userRedemptions = new Map();

// @route   GET /api/v1/rewards
// @desc    Get all available rewards
// @access  Private
router.get('/', auth, async (req, res) => {
  try {
    const { category, minCost, maxCost, available } = req.query;
    let filteredRewards = [...rewardsData];

    // Filter by category
    if (category) {
      filteredRewards = filteredRewards.filter(reward => reward.category === category);
    }

    // Filter by cost range
    if (minCost) {
      filteredRewards = filteredRewards.filter(reward => reward.cost >= parseInt(minCost));
    }
    if (maxCost) {
      filteredRewards = filteredRewards.filter(reward => reward.cost <= parseInt(maxCost));
    }

    // Filter by availability
    if (available === 'true') {
      filteredRewards = filteredRewards.filter(reward => 
        reward.availability === 'unlimited' || (reward.stock && reward.stock > 0)
      );
    }

    // Add user affordability info
    const userCredits = 500; // This would come from user service/database
    const rewardsWithAffordability = filteredRewards.map(reward => ({
      ...reward,
      canAfford: userCredits >= reward.cost,
      isAvailable: reward.availability === 'unlimited' || (reward.stock && reward.stock > 0)
    }));

    res.json({
      success: true,
      data: {
        rewards: rewardsWithAffordability,
        categories: [...new Set(rewardsData.map(r => r.category))],
        userCredits,
      },
    });

  } catch (error) {
    logger.error('Get rewards error:', error);
    res.status(500).json({
      success: false,
      error: 'Failed to fetch rewards',
    });
  }
});

// @route   GET /api/v1/rewards/:id
// @desc    Get specific reward details
// @access  Private
router.get('/:id', auth, async (req, res) => {
  try {
    const reward = rewardsData.find(r => r.id === req.params.id);

    if (!reward) {
      return res.status(404).json({
        success: false,
        error: 'Reward not found',
      });
    }

    const userCredits = 500; // This would come from user service/database
    const rewardWithInfo = {
      ...reward,
      canAfford: userCredits >= reward.cost,
      isAvailable: reward.availability === 'unlimited' || (reward.stock && reward.stock > 0)
    };

    res.json({
      success: true,
      data: {
        reward: rewardWithInfo,
        userCredits,
      },
    });

  } catch (error) {
    logger.error('Get reward error:', error);
    res.status(500).json({
      success: false,
      error: 'Failed to fetch reward details',
    });
  }
});

// @route   POST /api/v1/rewards/:id/redeem
// @desc    Redeem a reward
// @access  Private
router.post('/:id/redeem', auth, async (req, res) => {
  try {
    const userId = req.user.userId;
    const rewardId = req.params.id;
    const reward = rewardsData.find(r => r.id === rewardId);

    if (!reward) {
      return res.status(404).json({
        success: false,
        error: 'Reward not found',
      });
    }

    // Check availability
    if (reward.availability === 'limited' && (!reward.stock || reward.stock <= 0)) {
      return res.status(400).json({
        success: false,
        error: 'Reward is out of stock',
      });
    }

    // Check user credits (this would be fetched from user service/database)
    const userCredits = 500; // Mock user credits
    if (userCredits < reward.cost) {
      return res.status(400).json({
        success: false,
        error: 'Insufficient credits',
        message: `You need ${reward.cost} credits but only have ${userCredits}`,
      });
    }

    // Create redemption record
    const redemption = {
      id: `redemption_${Date.now()}_${Math.random().toString(36).substr(2, 9)}`,
      userId,
      rewardId,
      rewardTitle: reward.title,
      creditsCost: reward.cost,
      status: 'processing',
      redeemedAt: new Date(),
      expiresAt: reward.expiryDays > 0 ? 
        new Date(Date.now() + reward.expiryDays * 24 * 60 * 60 * 1000) : null,
      voucherCode: reward.category === 'merchandise' ? null : `VOUCHER_${Math.random().toString(36).substr(2, 9).toUpperCase()}`,
      trackingInfo: reward.category === 'merchandise' ? {
        trackingNumber: `TR${Math.random().toString().substr(2, 10)}`,
        carrier: 'EcoExpress',
        estimatedDelivery: new Date(Date.now() + 5 * 24 * 60 * 60 * 1000)
      } : null
    };

    // Store redemption
    if (!userRedemptions.has(userId)) {
      userRedemptions.set(userId, []);
    }
    userRedemptions.get(userId).push(redemption);

    // Update stock if limited
    if (reward.availability === 'limited' && reward.stock) {
      reward.stock -= 1;
    }

    // Simulate processing delay
    setTimeout(() => {
      const userReds = userRedemptions.get(userId);
      const red = userReds.find(r => r.id === redemption.id);
      if (red) {
        red.status = 'completed';
      }
    }, 3000);

    logger.info(`Reward redeemed: ${rewardId}`, {
      userId,
      rewardTitle: reward.title,
      creditsCost: reward.cost,
    });

    res.json({
      success: true,
      message: 'Reward redeemed successfully',
      data: {
        redemption,
        remainingCredits: userCredits - reward.cost,
      },
    });

  } catch (error) {
    logger.error('Redeem reward error:', error);
    res.status(500).json({
      success: false,
      error: 'Failed to redeem reward',
    });
  }
});

// @route   GET /api/v1/rewards/redemptions
// @desc    Get user's redemption history
// @access  Private
router.get('/redemptions', auth, async (req, res) => {
  try {
    const userId = req.user.userId;
    const { status, page = 1, limit = 10 } = req.query;
    
    let redemptions = userRedemptions.get(userId) || [];

    // Filter by status if provided
    if (status) {
      redemptions = redemptions.filter(r => r.status === status);
    }

    // Sort by redemption date (newest first)
    redemptions.sort((a, b) => new Date(b.redeemedAt) - new Date(a.redeemedAt));

    // Pagination
    const skip = (page - 1) * limit;
    const paginatedRedemptions = redemptions.slice(skip, skip + parseInt(limit));
    const total = redemptions.length;

    res.json({
      success: true,
      data: {
        redemptions: paginatedRedemptions,
        pagination: {
          page: parseInt(page),
          limit: parseInt(limit),
          total,
          pages: Math.ceil(total / limit),
        },
      },
    });

  } catch (error) {
    logger.error('Get redemptions error:', error);
    res.status(500).json({
      success: false,
      error: 'Failed to fetch redemptions',
    });
  }
});

// @route   GET /api/v1/rewards/categories
// @desc    Get all reward categories
// @access  Public
router.get('/categories', async (req, res) => {
  try {
    const categories = [...new Set(rewardsData.map(r => r.category))];
    
    const categoriesWithCounts = categories.map(category => ({
      name: category,
      count: rewardsData.filter(r => r.category === category).length,
      priceRange: {
        min: Math.min(...rewardsData.filter(r => r.category === category).map(r => r.cost)),
        max: Math.max(...rewardsData.filter(r => r.category === category).map(r => r.cost))
      }
    }));

    res.json({
      success: true,
      data: {
        categories: categoriesWithCounts,
      },
    });

  } catch (error) {
    logger.error('Get reward categories error:', error);
    res.status(500).json({
      success: false,
      error: 'Failed to fetch categories',
    });
  }
});

module.exports = router;