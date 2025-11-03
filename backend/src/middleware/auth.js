const jwt = require('jsonwebtoken');
const User = require('../models/User');
const logger = require('../utils/logger');

/**
 * JWT Authentication Middleware
 * Protects routes by verifying JWT tokens
 */
const auth = async (req, res, next) => {
  try {
    // Get token from header
    const authHeader = req.header('Authorization');
    
    if (!authHeader) {
      return res.status(401).json({
        success: false,
        error: 'Access denied',
        message: 'No authorization header provided',
      });
    }

    // Check if token starts with 'Bearer '
    if (!authHeader.startsWith('Bearer ')) {
      return res.status(401).json({
        success: false,
        error: 'Access denied',
        message: 'Invalid token format. Use Bearer token',
      });
    }

    // Extract token
    const token = authHeader.substring(7); // Remove 'Bearer '

    if (!token) {
      return res.status(401).json({
        success: false,
        error: 'Access denied',
        message: 'No token provided',
      });
    }

    // Verify token
    const decoded = jwt.verify(token, process.env.JWT_SECRET);
    
    // Find user and check if still exists and is active
    const user = await User.findById(decoded.userId).select('-password -refreshToken');
    
    if (!user) {
      return res.status(401).json({
        success: false,
        error: 'Access denied',
        message: 'User not found',
      });
    }

    if (!user.isActive) {
      return res.status(401).json({
        success: false,
        error: 'Access denied',
        message: 'Account deactivated',
      });
    }

    // Add user to request object
    req.user = {
      userId: user._id,
      email: user.email,
      name: user.name,
      tier: user.tier,
    };

    next();

  } catch (error) {
    if (error.name === 'JsonWebTokenError') {
      return res.status(401).json({
        success: false,
        error: 'Access denied',
        message: 'Invalid token',
      });
    }

    if (error.name === 'TokenExpiredError') {
      return res.status(401).json({
        success: false,
        error: 'Access denied',
        message: 'Token expired',
      });
    }

    logger.error('Auth middleware error:', error);
    res.status(500).json({
      success: false,
      error: 'Authentication failed',
      message: 'Internal server error',
    });
  }
};

/**
 * Optional Auth Middleware
 * Similar to auth but doesn't return error if no token provided
 * Used for routes that have both public and private features
 */
const optionalAuth = async (req, res, next) => {
  try {
    const authHeader = req.header('Authorization');
    
    if (!authHeader || !authHeader.startsWith('Bearer ')) {
      // No token provided, continue without user
      req.user = null;
      return next();
    }

    const token = authHeader.substring(7);
    
    if (!token) {
      req.user = null;
      return next();
    }

    // Verify token
    const decoded = jwt.verify(token, process.env.JWT_SECRET);
    
    // Find user
    const user = await User.findById(decoded.userId).select('-password -refreshToken');
    
    if (user && user.isActive) {
      req.user = {
        userId: user._id,
        email: user.email,
        name: user.name,
        tier: user.tier,
      };
    } else {
      req.user = null;
    }

    next();

  } catch (error) {
    // If token is invalid, just continue without user
    req.user = null;
    next();
  }
};

/**
 * Admin Auth Middleware
 * Requires authentication and admin privileges
 */
const adminAuth = async (req, res, next) => {
  try {
    // First run regular auth
    await new Promise((resolve, reject) => {
      auth(req, res, (err) => {
        if (err) reject(err);
        else resolve();
      });
    });

    // Check if user has admin privileges
    const user = await User.findById(req.user.userId);
    
    // For demo purposes, admin check can be based on email or a dedicated field
    // Here we'll check if user email contains 'admin'
    if (!user.email.includes('admin')) {
      return res.status(403).json({
        success: false,
        error: 'Access forbidden',
        message: 'Admin privileges required',
      });
    }

    next();

  } catch (error) {
    logger.error('Admin auth middleware error:', error);
    res.status(500).json({
      success: false,
      error: 'Authorization failed',
      message: 'Internal server error',
    });
  }
};

/**
 * Tier-based Auth Middleware Factory
 * Returns middleware that checks if user has required tier
 */
const tierAuth = (requiredTier) => {
  const tierLevels = {
    bronze: 0,
    silver: 1,
    gold: 2,
    platinum: 3,
  };

  return async (req, res, next) => {
    try {
      // First run regular auth
      await new Promise((resolve, reject) => {
        auth(req, res, (err) => {
          if (err) reject(err);
          else resolve();
        });
      });

      const userTierLevel = tierLevels[req.user.tier] || 0;
      const requiredTierLevel = tierLevels[requiredTier] || 0;

      if (userTierLevel < requiredTierLevel) {
        return res.status(403).json({
          success: false,
          error: 'Insufficient tier level',
          message: `${requiredTier} tier or higher required`,
        });
      }

      next();

    } catch (error) {
      logger.error('Tier auth middleware error:', error);
      res.status(500).json({
        success: false,
        error: 'Authorization failed',
        message: 'Internal server error',
      });
    }
  };
};

module.exports = {
  auth,
  optionalAuth,
  adminAuth,
  tierAuth,
};