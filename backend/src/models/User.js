const mongoose = require('mongoose');
const bcrypt = require('bcryptjs');

const userSchema = new mongoose.Schema({
  name: {
    type: String,
    required: [true, 'Name is required'],
    trim: true,
    maxlength: [100, 'Name cannot exceed 100 characters'],
  },
  email: {
    type: String,
    required: [true, 'Email is required'],
    unique: true,
    lowercase: true,
    trim: true,
    match: [
      /^[^\s@]+@[^\s@]+\.[^\s@]+$/,
      'Please provide a valid email address',
    ],
  },
  password: {
    type: String,
    required: [true, 'Password is required'],
    minlength: [6, 'Password must be at least 6 characters long'],
  },
  profilePhoto: {
    type: String,
    default: null,
  },
  bio: {
    type: String,
    maxlength: [500, 'Bio cannot exceed 500 characters'],
    default: '',
  },
  tier: {
    type: String,
    enum: ['bronze', 'silver', 'gold', 'platinum'],
    default: 'bronze',
  },
  totalCredits: {
    type: Number,
    default: 0,
    min: [0, 'Total credits cannot be negative'],
  },
  availableCredits: {
    type: Number,
    default: 0,
    min: [0, 'Available credits cannot be negative'],
  },
  totalItemsRecycled: {
    type: Number,
    default: 0,
    min: [0, 'Total items recycled cannot be negative'],
  },
  totalEWasteSaved: {
    type: Number,
    default: 0,
    min: [0, 'Total e-waste saved cannot be negative'],
  },
  currentStreak: {
    type: Number,
    default: 0,
    min: [0, 'Current streak cannot be negative'],
  },
  lastRecycleDate: {
    type: Date,
    default: null,
  },
  address: {
    street: String,
    city: String,
    state: String,
    zipCode: String,
    country: { type: String, default: 'USA' },
  },
  preferences: {
    notifications: {
      email: { type: Boolean, default: true },
      push: { type: Boolean, default: true },
      achievements: { type: Boolean, default: true },
      rewards: { type: Boolean, default: true },
    },
    theme: {
      type: String,
      enum: ['light', 'dark', 'system'],
      default: 'system',
    },
    language: {
      type: String,
      default: 'en',
    },
  },
  isActive: {
    type: Boolean,
    default: true,
  },
  isEmailVerified: {
    type: Boolean,
    default: false,
  },
  emailVerificationToken: String,
  emailVerificationExpires: Date,
  passwordResetToken: String,
  passwordResetExpires: Date,
  lastLogin: Date,
  refreshToken: String,
}, {
  timestamps: true,
  toJSON: { virtuals: true },
  toObject: { virtuals: true },
});

// Indexes for better query performance
userSchema.index({ email: 1 });
userSchema.index({ tier: 1 });
userSchema.index({ totalCredits: -1 });
userSchema.index({ createdAt: -1 });

// Virtual for user's full address
userSchema.virtual('fullAddress').get(function() {
  if (!this.address.street) return null;
  
  return `${this.address.street}, ${this.address.city}, ${this.address.state} ${this.address.zipCode}, ${this.address.country}`;
});

// Virtual for tier requirements
userSchema.virtual('tierInfo').get(function() {
  const tiers = {
    bronze: { minItems: 0, creditMultiplier: 1.0, color: '#CD7F32' },
    silver: { minItems: 5, creditMultiplier: 1.1, color: '#C0C0C0' },
    gold: { minItems: 15, creditMultiplier: 1.25, color: '#FFD700' },
    platinum: { minItems: 30, creditMultiplier: 1.5, color: '#E5E4E2' },
  };
  
  return tiers[this.tier];
});

// Pre-save middleware to hash password
userSchema.pre('save', async function(next) {
  // Only hash the password if it has been modified (or is new)
  if (!this.isModified('password')) return next();
  
  try {
    const saltRounds = parseInt(process.env.BCRYPT_ROUNDS) || 12;
    this.password = await bcrypt.hash(this.password, saltRounds);
    next();
  } catch (error) {
    next(error);
  }
});

// Pre-save middleware to update tier based on items recycled
userSchema.pre('save', function(next) {
  if (this.isModified('totalItemsRecycled')) {
    if (this.totalItemsRecycled >= 30) {
      this.tier = 'platinum';
    } else if (this.totalItemsRecycled >= 15) {
      this.tier = 'gold';
    } else if (this.totalItemsRecycled >= 5) {
      this.tier = 'silver';
    } else {
      this.tier = 'bronze';
    }
  }
  next();
});

// Instance method to check password
userSchema.methods.comparePassword = async function(candidatePassword) {
  return bcrypt.compare(candidatePassword, this.password);
};

// Instance method to get public profile
userSchema.methods.toPublicJSON = function() {
  const user = this.toObject();
  delete user.password;
  delete user.refreshToken;
  delete user.emailVerificationToken;
  delete user.emailVerificationExpires;
  delete user.passwordResetToken;
  delete user.passwordResetExpires;
  return user;
};

// Static method to find by email
userSchema.statics.findByEmail = function(email) {
  return this.findOne({ email: email.toLowerCase() });
};

// Static method to get leaderboard
userSchema.statics.getLeaderboard = function(limit = 10) {
  return this.find({ isActive: true })
    .select('name profilePhoto tier totalCredits totalItemsRecycled totalEWasteSaved')
    .sort({ totalCredits: -1 })
    .limit(limit);
};

// Static method to get user statistics
userSchema.statics.getStatistics = async function() {
  const stats = await this.aggregate([
    {
      $group: {
        _id: null,
        totalUsers: { $sum: 1 },
        activeUsers: { $sum: { $cond: ['$isActive', 1, 0] } },
        totalCreditsEarned: { $sum: '$totalCredits' },
        totalItemsRecycled: { $sum: '$totalItemsRecycled' },
        totalEWasteSaved: { $sum: '$totalEWasteSaved' },
        averageCreditsPerUser: { $avg: '$totalCredits' },
      },
    },
  ]);
  
  const tierDistribution = await this.aggregate([
    {
      $group: {
        _id: '$tier',
        count: { $sum: 1 },
      },
    },
  ]);
  
  return {
    ...stats[0],
    tierDistribution,
  };
};

module.exports = mongoose.model('User', userSchema);