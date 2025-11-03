import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../utils/app_theme.dart';
import '../services/credit_service.dart';

class RewardsScreen extends StatefulWidget {
  const RewardsScreen({super.key});

  @override
  State<RewardsScreen> createState() => _RewardsScreenState();
}

class _RewardsScreenState extends State<RewardsScreen> {
  int _userCredits = 0;
  String _selectedCategory = 'All';

  final List<String> _categories = [
    'All',
    'Electronics',
    'Eco Products',
    'Gift Cards',
    'Donations',
    'Coupons'
  ];

  final List<Map<String, dynamic>> _allRewards = [
    {
      'id': 'reward_1',
      'name': 'Eco-Friendly Phone Case',
      'description': 'Biodegradable phone case made from recycled materials',
      'credits': 25,
      'category': 'Electronics',
      'icon': Icons.phone_android,
      'color': AppColors.primaryGreen,
      'originalPrice': '\$15',
      'discount': '50% OFF',
    },
    {
      'id': 'reward_2',
      'name': 'Refurbished Bluetooth Headphones',
      'description': 'High-quality refurbished wireless headphones',
      'credits': 75,
      'category': 'Electronics',
      'icon': Icons.headphones,
      'color': AppColors.blue,
      'originalPrice': '\$120',
      'discount': '60% OFF',
    },
    {
      'id': 'reward_3',
      'name': 'Plant a Tree Certificate',
      'description': 'Plant a tree in your name and get a digital certificate',
      'credits': 15,
      'category': 'Donations',
      'icon': Icons.forest,
      'color': AppColors.lightGreen,
      'originalPrice': '\$10',
      'discount': 'FREE',
    },
    {
      'id': 'reward_4',
      'name': 'Refurbished Power Bank',
      'description': '10,000mAh portable charger from recycled components',
      'credits': 50,
      'category': 'Electronics',
      'icon': Icons.battery_charging_full,
      'color': AppColors.warning,
      'originalPrice': '\$35',
      'discount': '30% OFF',
    },
    {
      'id': 'reward_5',
      'name': 'Eco-Friendly Water Bottle',
      'description': 'Stainless steel bottle made from recycled materials',
      'credits': 30,
      'category': 'Eco Products',
      'icon': Icons.water_drop,
      'color': AppColors.cyan,
      'originalPrice': '\$20',
      'discount': '40% OFF',
    },
    {
      'id': 'reward_6',
      'name': 'Amazon Gift Card',
      'description': '\$10 Amazon gift card for eco-friendly purchases',
      'credits': 80,
      'category': 'Gift Cards',
      'icon': Icons.card_giftcard,
      'color': AppColors.gold,
      'originalPrice': '\$10',
      'discount': '20% BONUS',
    },
    {
      'id': 'reward_7',
      'name': 'Ocean Cleanup Donation',
      'description': 'Support ocean cleanup efforts with your credits',
      'credits': 20,
      'category': 'Donations',
      'icon': Icons.waves,
      'color': AppColors.info,
      'originalPrice': '\$15',
      'discount': 'IMPACT',
    },
    {
      'id': 'reward_8',
      'name': '50% Off Laptop Repair',
      'description': 'Discount coupon for certified laptop repair services',
      'credits': 40,
      'category': 'Coupons',
      'icon': Icons.laptop,
      'color': AppColors.primaryGreen,
      'originalPrice': '\$100',
      'discount': '50% OFF',
    },
  ];

  @override
  void initState() {
    super.initState();
    _loadUserCredits();
  }

  void _loadUserCredits() {
    setState(() {
      _userCredits = CreditService.getTotalCredits();
    });
  }

  List<Map<String, dynamic>> get _filteredRewards {
    if (_selectedCategory == 'All') {
      return _allRewards;
    }
    return _allRewards
        .where((reward) => reward['category'] == _selectedCategory)
        .toList();
  }

  void _redeemReward(Map<String, dynamic> reward) {
    final credits = reward['credits'] as int;

    if (_userCredits < credits) {
      _showInsufficientCreditsDialog(reward);
      return;
    }

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: (reward['color'] as Color).withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  reward['icon'],
                  color: reward['color'],
                  size: 24,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Redeem Reward?',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                reward['name'],
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 16,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                reward['description'],
                style: TextStyle(
                  color: Colors.grey[600],
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.lightMint.withValues(alpha: 0.3),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.eco,
                      color: AppColors.primaryGreen,
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Cost: $credits credits',
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        color: AppColors.primaryGreen,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Remaining credits: ${_userCredits - credits}',
                style: TextStyle(
                  color: Colors.grey[600],
                  fontSize: 12,
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.of(context).pop();
                _processRedemption(reward);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: reward['color'],
                foregroundColor: AppColors.white,
              ),
              child: const Text('Redeem Now'),
            ),
          ],
        );
      },
    );
  }

  void _processRedemption(Map<String, dynamic> reward) async {
    final credits = reward['credits'] as int;

    // Show loading
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return const AlertDialog(
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircularProgressIndicator(),
              SizedBox(height: 16),
              Text('Processing redemption...'),
            ],
          ),
        );
      },
    );

    // Simulate processing delay
    await Future.delayed(const Duration(seconds: 2));

    // Deduct credits
    await CreditService.spendCredits(credits);

    setState(() {
      _userCredits -= credits;
    });

    // Close loading dialog
    if (mounted) Navigator.of(context).pop();

    // Show success
    if (mounted) {
      _showRedemptionSuccess(reward);
    }
  }

  void _showRedemptionSuccess(Map<String, dynamic> reward) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.success.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.check_circle,
                  color: AppColors.success,
                  size: 24,
                ),
              ),
              const SizedBox(width: 12),
              const Text('Success!'),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '🎉 Congratulations! 🎉',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      color: AppColors.success,
                      fontWeight: FontWeight.bold,
                    ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              Text(
                'You have successfully redeemed:',
                style: Theme.of(context).textTheme.bodyMedium,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                reward['name'],
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 16,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.lightMint.withValues(alpha: 0.3),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Column(
                  children: [
                    Icon(
                      Icons.email,
                      color: AppColors.primaryGreen,
                      size: 20,
                    ),
                    SizedBox(height: 4),
                    Text(
                      'Check your email for redemption details',
                      style: TextStyle(
                        fontSize: 12,
                        color: AppColors.primaryGreen,
                      ),
                      textAlign: TextAlign.center,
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
                backgroundColor: AppColors.success,
                foregroundColor: AppColors.white,
              ),
              child: const Text('Great!'),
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
            const Icon(Icons.check_circle, color: Colors.white),
            const SizedBox(width: 8),
            Expanded(child: Text('${reward['name']} redeemed successfully!')),
          ],
        ),
        backgroundColor: AppColors.success,
      ),
    );
  }

  void _showInsufficientCreditsDialog(Map<String, dynamic> reward) {
    final credits = reward['credits'] as int;
    final needed = credits - _userCredits;

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.warning.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.warning,
                  color: AppColors.warning,
                  size: 24,
                ),
              ),
              const SizedBox(width: 12),
              const Text('Insufficient Credits'),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'You need $needed more credits to redeem this reward.',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Required:',
                      style: Theme.of(context).textTheme.bodySmall),
                  Text('$credits credits',
                      style: const TextStyle(fontWeight: FontWeight.w600)),
                ],
              ),
              const SizedBox(height: 4),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('You have:',
                      style: Theme.of(context).textTheme.bodySmall),
                  Text('$_userCredits credits',
                      style: const TextStyle(fontWeight: FontWeight.w600)),
                ],
              ),
              const SizedBox(height: 4),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Need more:',
                      style: Theme.of(context).textTheme.bodySmall),
                  Text('$needed credits',
                      style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          color: AppColors.warning)),
                ],
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.lightMint.withValues(alpha: 0.3),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Row(
                  children: [
                    Icon(
                      Icons.recycling,
                      color: AppColors.primaryGreen,
                      size: 20,
                    ),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Keep recycling to earn more credits!',
                        style: TextStyle(
                          fontSize: 12,
                          color: AppColors.primaryGreen,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Maybe Later'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.of(context).pop();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Go to Home tab to scan devices!'),
                    backgroundColor: AppColors.primaryGreen,
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryGreen,
                foregroundColor: AppColors.white,
              ),
              child: const Text('Start Recycling'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor:
          isDark ? AppColors.darkBackground : AppColors.lightBackground,
      body: RefreshIndicator(
        onRefresh: () async {
          _loadUserCredits();
        },
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header with credits
                  _buildHeader(isDark)
                      .animate()
                      .fadeIn(duration: 600.ms)
                      .slideY(begin: -0.3, end: 0),

                  const SizedBox(height: 24),

                  // Category filters
                  _buildCategoryFilters(isDark)
                      .animate()
                      .fadeIn(delay: 200.ms, duration: 600.ms)
                      .slideX(begin: -0.3, end: 0),

                  const SizedBox(height: 24),

                  // Rewards grid
                  _buildRewardsGrid(isDark)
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

  Widget _buildHeader(bool isDark) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColors.primaryGreen,
            AppColors.primaryGreen.withValues(alpha: 0.8),
          ],
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryGreen.withValues(alpha: 0.3),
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
                    'Rewards Store 🎁',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          color: AppColors.white,
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Redeem your eco-credits',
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
                  Icons.shopping_bag,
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
                  'Available Credits: $_userCredits',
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

  Widget _buildCategoryFilters(bool isDark) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Categories',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
                color: isDark ? AppColors.white : AppColors.darkText,
              ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 40,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: _categories.length,
            itemBuilder: (context, index) {
              final category = _categories[index];
              final isSelected = category == _selectedCategory;

              return Padding(
                padding: EdgeInsets.only(
                    right: index < _categories.length - 1 ? 8 : 0),
                child: FilterChip(
                  label: Text(
                    category,
                    style: TextStyle(
                      color: isSelected
                          ? AppColors.white
                          : (isDark ? AppColors.white : AppColors.darkText),
                      fontWeight:
                          isSelected ? FontWeight.w600 : FontWeight.normal,
                    ),
                  ),
                  selected: isSelected,
                  onSelected: (selected) {
                    setState(() {
                      _selectedCategory = category;
                    });
                  },
                  backgroundColor:
                      isDark ? AppColors.darkCard : AppColors.white,
                  selectedColor: AppColors.primaryGreen,
                  checkmarkColor: AppColors.white,
                  side: BorderSide(
                    color: isSelected
                        ? AppColors.primaryGreen
                        : AppColors.lightGrey,
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildRewardsGrid(bool isDark) {
    final rewards = _filteredRewards;

    if (rewards.isEmpty) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(40),
        child: Column(
          children: [
            Icon(
              Icons.search_off,
              size: 64,
              color: isDark ? AppColors.lightGrey : AppColors.darkGrey,
            ),
            const SizedBox(height: 16),
            Text(
              'No rewards found',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: isDark ? AppColors.lightGrey : AppColors.darkGrey,
                  ),
            ),
            const SizedBox(height: 8),
            Text(
              'Try selecting a different category',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: isDark ? AppColors.lightGrey : AppColors.darkGrey,
                  ),
            ),
          ],
        ),
      );
    }

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 0.8,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
      ),
      itemCount: rewards.length,
      itemBuilder: (context, index) {
        final reward = rewards[index];
        final canAfford = _userCredits >= reward['credits'];

        return GestureDetector(
          onTap: () => _redeemReward(reward),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: isDark ? AppColors.darkCard : AppColors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: canAfford
                    ? (reward['color'] as Color).withValues(alpha: 0.3)
                    : AppColors.lightGrey.withValues(alpha: 0.3),
                width: canAfford ? 2 : 1,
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
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color:
                            (reward['color'] as Color).withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Icon(
                        reward['icon'],
                        color: canAfford ? reward['color'] : Colors.grey,
                        size: 20,
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: reward['discount'] == 'FREE'
                            ? AppColors.success
                            : AppColors.warning,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        reward['discount'],
                        style: const TextStyle(
                          color: AppColors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  reward['name'],
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: canAfford
                            ? (isDark ? AppColors.white : AppColors.darkText)
                            : Colors.grey,
                      ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 6),
                Text(
                  reward['description'],
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color:
                            isDark ? AppColors.lightGrey : AppColors.darkGrey,
                        height: 1.3,
                      ),
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                ),
                const Spacer(),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${reward['credits']} credits',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: canAfford
                                ? AppColors.primaryGreen
                                : Colors.grey,
                            fontSize: 14,
                          ),
                        ),
                        Text(
                          reward['originalPrice'],
                          style: const TextStyle(
                            decoration: TextDecoration.lineThrough,
                            color: Colors.grey,
                            fontSize: 10,
                          ),
                        ),
                      ],
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: canAfford
                            ? AppColors.primaryGreen
                            : Colors.grey[300],
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        canAfford
                            ? 'Redeem'
                            : 'Need ${reward['credits'] - _userCredits}',
                        style: TextStyle(
                          color: canAfford ? AppColors.white : Colors.grey[600],
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}