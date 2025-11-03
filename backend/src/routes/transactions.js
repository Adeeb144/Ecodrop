const express = require('express');
const { body, validationResult } = require('express-validator');
const { auth } = require('../middleware/auth');
const logger = require('../utils/logger');

const router = express.Router();

// Mock data for demo purposes - in production this would be a database model
const transactions = [];

// @route   POST /api/v1/transactions
// @desc    Create a new transaction (e-waste drop)
// @access  Private
router.post('/', auth, [
  body('itemType')
    .notEmpty()
    .withMessage('Item type is required'),
  body('weight')
    .isFloat({ min: 0 })
    .withMessage('Weight must be a positive number'),
  body('condition')
    .isIn(['working', 'broken', 'damaged'])
    .withMessage('Condition must be working, broken, or damaged'),
], async (req, res) => {
  try {
    const errors = validationResult(req);
    if (!errors.isEmpty()) {
      return res.status(400).json({
        success: false,
        error: 'Validation failed',
        details: errors.array(),
      });
    }

    const { itemType, weight, condition, kioskId } = req.body;
    
    // Calculate credits based on item type and condition
    const creditRates = {
      'Mobile Phone': 100,
      'Laptop Part': 80,
      'Battery': 60,
      'Charger': 40,
      'Headphones': 30,
      'Other': 20,
    };

    const baseCredits = creditRates[itemType] || 20;
    const conditionMultiplier = condition === 'working' ? 1.5 : 1.0;
    const weightMultiplier = weight > 1 ? 1.2 : 1.0;
    
    const totalCredits = Math.round(baseCredits * conditionMultiplier * weightMultiplier);

    const transaction = {
      id: `txn_${Date.now()}_${Math.random().toString(36).substr(2, 9)}`,
      userId: req.user.userId,
      itemType,
      weight,
      condition,
      baseCredits,
      bonusCredits: totalCredits - baseCredits,
      totalCredits,
      kioskId: kioskId || `KIOSK_${Math.floor(Math.random() * 999) + 1}`,
      status: 'pending',
      createdAt: new Date(),
      processedAt: null,
    };

    transactions.push(transaction);

    // Simulate processing delay
    setTimeout(() => {
      const txn = transactions.find(t => t.id === transaction.id);
      if (txn) {
        txn.status = 'completed';
        txn.processedAt = new Date();
        logger.info(`Transaction processed: ${transaction.id}`);
      }
    }, 2000);

    logger.info(`New transaction created: ${transaction.id}`, {
      userId: req.user.userId,
      itemType,
      credits: totalCredits,
    });

    res.status(201).json({
      success: true,
      message: 'Transaction created successfully',
      data: {
        transaction,
      },
    });

  } catch (error) {
    logger.error('Create transaction error:', error);
    res.status(500).json({
      success: false,
      error: 'Failed to create transaction',
    });
  }
});

// @route   GET /api/v1/transactions
// @desc    Get user transactions
// @access  Private
router.get('/', auth, async (req, res) => {
  try {
    const { page = 1, limit = 10, status } = req.query;
    const skip = (page - 1) * limit;

    let userTransactions = transactions.filter(t => t.userId === req.user.userId);

    if (status) {
      userTransactions = userTransactions.filter(t => t.status === status);
    }

    // Sort by creation date (newest first)
    userTransactions.sort((a, b) => new Date(b.createdAt) - new Date(a.createdAt));

    const paginatedTransactions = userTransactions.slice(skip, skip + parseInt(limit));
    const total = userTransactions.length;

    res.json({
      success: true,
      data: {
        transactions: paginatedTransactions,
        pagination: {
          page: parseInt(page),
          limit: parseInt(limit),
          total,
          pages: Math.ceil(total / limit),
        },
      },
    });

  } catch (error) {
    logger.error('Get transactions error:', error);
    res.status(500).json({
      success: false,
      error: 'Failed to fetch transactions',
    });
  }
});

// @route   GET /api/v1/transactions/:id
// @desc    Get specific transaction
// @access  Private
router.get('/:id', auth, async (req, res) => {
  try {
    const transaction = transactions.find(
      t => t.id === req.params.id && t.userId === req.user.userId
    );

    if (!transaction) {
      return res.status(404).json({
        success: false,
        error: 'Transaction not found',
      });
    }

    res.json({
      success: true,
      data: {
        transaction,
      },
    });

  } catch (error) {
    logger.error('Get transaction error:', error);
    res.status(500).json({
      success: false,
      error: 'Failed to fetch transaction',
    });
  }
});

// @route   GET /api/v1/transactions/stats
// @desc    Get transaction statistics for user
// @access  Private
router.get('/stats', auth, async (req, res) => {
  try {
    const userTransactions = transactions.filter(t => t.userId === req.user.userId);
    const completedTransactions = userTransactions.filter(t => t.status === 'completed');

    const stats = {
      total: userTransactions.length,
      completed: completedTransactions.length,
      pending: userTransactions.filter(t => t.status === 'pending').length,
      totalCredits: completedTransactions.reduce((sum, t) => sum + t.totalCredits, 0),
      totalWeight: completedTransactions.reduce((sum, t) => sum + t.weight, 0),
      itemTypes: {},
    };

    // Count by item type
    completedTransactions.forEach(t => {
      stats.itemTypes[t.itemType] = (stats.itemTypes[t.itemType] || 0) + 1;
    });

    res.json({
      success: true,
      data: {
        stats,
      },
    });

  } catch (error) {
    logger.error('Get transaction stats error:', error);
    res.status(500).json({
      success: false,
      error: 'Failed to fetch transaction statistics',
    });
  }
});

module.exports = router;