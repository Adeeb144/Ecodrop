const express = require('express');
const { optionalAuth } = require('../middleware/auth');
const logger = require('../utils/logger');

const router = express.Router();

// Mock device data for demo purposes
const deviceTypes = [
  {
    id: 'mobile-phone',
    name: 'Mobile Phone',
    description: 'Smartphones, feature phones, and tablets',
    baseCredits: 100,
    category: 'communication',
    acceptedConditions: ['working', 'broken', 'damaged'],
    estimatedWeight: 0.2, // kg
    recyclingTips: [
      'Remove SIM card and memory card',
      'Delete all personal data',
      'Remove protective cases'
    ],
    environmentalImpact: {
      co2Saved: 70, // kg CO2 per device
      materialsRecovered: ['Gold', 'Silver', 'Copper', 'Rare Earth Elements']
    }
  },
  {
    id: 'laptop-part',
    name: 'Laptop Part',
    description: 'Laptop components, keyboards, screens',
    baseCredits: 80,
    category: 'computing',
    acceptedConditions: ['working', 'broken', 'damaged'],
    estimatedWeight: 0.5,
    recyclingTips: [
      'Remove hard drive if contains sensitive data',
      'Separate battery if removable',
      'Clean off any stickers'
    ],
    environmentalImpact: {
      co2Saved: 120,
      materialsRecovered: ['Aluminum', 'Plastic', 'Rare Metals', 'Glass']
    }
  },
  {
    id: 'battery',
    name: 'Battery',
    description: 'Rechargeable and disposable batteries',
    baseCredits: 60,
    category: 'power',
    acceptedConditions: ['working', 'broken', 'damaged'],
    estimatedWeight: 0.1,
    recyclingTips: [
      'Never dispose in regular trash',
      'Tape terminals to prevent short circuits',
      'Keep different battery types separate'
    ],
    environmentalImpact: {
      co2Saved: 5,
      materialsRecovered: ['Lithium', 'Cobalt', 'Nickel', 'Manganese']
    }
  },
  {
    id: 'charger',
    name: 'Charger',
    description: 'Phone chargers, adapters, cables',
    baseCredits: 40,
    category: 'accessories',
    acceptedConditions: ['working', 'broken', 'damaged'],
    estimatedWeight: 0.15,
    recyclingTips: [
      'Wind cables neatly',
      'Include all adapters and tips',
      'Check for any damage to cords'
    ],
    environmentalImpact: {
      co2Saved: 15,
      materialsRecovered: ['Copper', 'Plastic', 'Metal Alloys']
    }
  },
  {
    id: 'headphones',
    name: 'Headphones',
    description: 'Earphones, headsets, speakers',
    baseCredits: 30,
    category: 'audio',
    acceptedConditions: ['working', 'broken', 'damaged'],
    estimatedWeight: 0.08,
    recyclingTips: [
      'Remove any foam padding',
      'Separate wireless from wired',
      'Include charging cases for wireless earbuds'
    ],
    environmentalImpact: {
      co2Saved: 8,
      materialsRecovered: ['Plastic', 'Metal', 'Magnets', 'Electronic Components']
    }
  },
  {
    id: 'other',
    name: 'Other',
    description: 'Other electronic devices',
    baseCredits: 20,
    category: 'miscellaneous',
    acceptedConditions: ['working', 'broken', 'damaged'],
    estimatedWeight: 0.1,
    recyclingTips: [
      'Remove batteries if possible',
      'Provide brief description of device',
      'Include any accessories'
    ],
    environmentalImpact: {
      co2Saved: 10,
      materialsRecovered: ['Various Electronic Materials']
    }
  }
];

// @route   GET /api/v1/devices
// @desc    Get all supported device types
// @access  Public
router.get('/', optionalAuth, async (req, res) => {
  try {
    const { category, search } = req.query;
    let filteredDevices = [...deviceTypes];

    // Filter by category if provided
    if (category) {
      filteredDevices = filteredDevices.filter(device => 
        device.category === category
      );
    }

    // Search functionality
    if (search) {
      const searchTerm = search.toLowerCase();
      filteredDevices = filteredDevices.filter(device =>
        device.name.toLowerCase().includes(searchTerm) ||
        device.description.toLowerCase().includes(searchTerm)
      );
    }

    res.json({
      success: true,
      data: {
        devices: filteredDevices,
        categories: [...new Set(deviceTypes.map(d => d.category))],
      },
    });

  } catch (error) {
    logger.error('Get devices error:', error);
    res.status(500).json({
      success: false,
      error: 'Failed to fetch device types',
    });
  }
});

// @route   GET /api/v1/devices/:id
// @desc    Get specific device type details
// @access  Public
router.get('/:id', optionalAuth, async (req, res) => {
  try {
    const device = deviceTypes.find(d => d.id === req.params.id);

    if (!device) {
      return res.status(404).json({
        success: false,
        error: 'Device type not found',
      });
    }

    res.json({
      success: true,
      data: {
        device,
      },
    });

  } catch (error) {
    logger.error('Get device error:', error);
    res.status(500).json({
      success: false,
      error: 'Failed to fetch device details',
    });
  }
});

// @route   GET /api/v1/devices/categories
// @desc    Get all device categories
// @access  Public
router.get('/categories', async (req, res) => {
  try {
    const categories = [...new Set(deviceTypes.map(d => d.category))];
    
    const categoriesWithCounts = categories.map(category => ({
      name: category,
      count: deviceTypes.filter(d => d.category === category).length,
      devices: deviceTypes.filter(d => d.category === category).map(d => ({
        id: d.id,
        name: d.name,
        baseCredits: d.baseCredits
      }))
    }));

    res.json({
      success: true,
      data: {
        categories: categoriesWithCounts,
      },
    });

  } catch (error) {
    logger.error('Get categories error:', error);
    res.status(500).json({
      success: false,
      error: 'Failed to fetch categories',
    });
  }
});

// @route   POST /api/v1/devices/estimate
// @desc    Get credit estimate for device
// @access  Public
router.post('/estimate', [
  body('deviceId').notEmpty().withMessage('Device ID is required'),
  body('condition').isIn(['working', 'broken', 'damaged']).withMessage('Valid condition required'),
  body('weight').optional().isFloat({ min: 0 }).withMessage('Weight must be positive'),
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

    const { deviceId, condition, weight } = req.body;
    const device = deviceTypes.find(d => d.id === deviceId);

    if (!device) {
      return res.status(404).json({
        success: false,
        error: 'Device type not found',
      });
    }

    // Calculate estimated credits
    const baseCredits = device.baseCredits;
    const conditionMultiplier = condition === 'working' ? 1.5 : 1.0;
    const weightMultiplier = weight && weight > device.estimatedWeight ? 1.2 : 1.0;
    
    const estimatedCredits = Math.round(baseCredits * conditionMultiplier * weightMultiplier);
    const bonusCredits = estimatedCredits - baseCredits;

    res.json({
      success: true,
      data: {
        device: {
          id: device.id,
          name: device.name,
        },
        estimate: {
          baseCredits,
          bonusCredits,
          totalCredits: estimatedCredits,
          factors: {
            condition: {
              value: condition,
              multiplier: conditionMultiplier
            },
            weight: weight ? {
              value: weight,
              multiplier: weightMultiplier
            } : null
          }
        }
      },
    });

  } catch (error) {
    logger.error('Device estimate error:', error);
    res.status(500).json({
      success: false,
      error: 'Failed to calculate estimate',
    });
  }
});

module.exports = router;