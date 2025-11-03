import 'dart:convert';
import 'dart:math';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user_model.dart';
import '../models/device_model.dart';
import 'credit_service.dart';

class TransactionService {
  static late SharedPreferences _prefs;
  static const String _transactionsKey = 'transactions';
  static const String _userKey = 'current_user';
  static const String _kioskSessionKey = 'kiosk_session';
  static const String _isLoggedInKey = 'is_logged_in';

  static Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  static bool isLoggedIn() {
    return _prefs.getBool(_isLoggedInKey) ?? false;
  }

  static Future<void> setLoginState(bool isLoggedIn) async {
    await _prefs.setBool(_isLoggedInKey, isLoggedIn);
  }

  static User? getCurrentUser() {
    if (!isLoggedIn()) return null;

    final jsonString = _prefs.getString(_userKey);
    if (jsonString == null) return null;

    try {
      final json = jsonDecode(jsonString);
      return User.fromJson(json);
    } catch (e) {
      return null;
    }
  }

  static Future<void> updateUser(User user) async {
    await _prefs.setString(_userKey, jsonEncode(user.toJson()));
    await setLoginState(true);

    // Initialize credits for demo users if they have totalCredits > 0 but CreditService shows 0
    final currentServiceCredits = CreditService.getTotalCredits();
    if (user.totalCredits > 0 && currentServiceCredits == 0) {
      // This is a demo user logging in for the first time
      await CreditService.clearAllData(); // Clear any previous data
      await CreditService.addCredits(user.totalCredits);

      // Generate some sample recycling history for demo users
      if (user.email != 'admin@ecodrop.com') {
        await _generateSampleHistory(user);
      }
    }
  }

  static Future<void> _generateSampleHistory(User user) async {
    // Generate realistic recycling history based on user tier
    final devices = DeviceModel.availableDevices;
    final random = Random();

    int itemsToGenerate = 0;
    switch (user.tier) {
      case UserTier.silver:
        itemsToGenerate = 3;
        break;
      case UserTier.gold:
        itemsToGenerate = 6;
        break;
      case UserTier.platinum:
        itemsToGenerate = 10;
        break;
      default:
        itemsToGenerate = 0;
    }

    // Add demo bio and profile photo for non-admin demo users
    if (user.email != 'admin@ecodrop.com') {
      final updatedUser = User(
        id: user.id,
        name: user.name,
        email: user.email,
        joinDate: user.joinDate,
        totalCredits: user.totalCredits,
        tier: user.tier,
        bio: "EcoDrop demo user! Join me in recycling electronics 🗑️♻️",
        profilePhotoUrl: "https://api.dicebear.com/6.x/adventurer/svg?seed=${user
            .name.replaceAll(' ', '')}",
      );
      await updateUser(updatedUser);
    }

    for (int i = 0; i < itemsToGenerate; i++) {
      final device = devices[random.nextInt(devices.length)];
      final daysAgo = random.nextInt(30) + 1;
      final timestamp = DateTime.now().subtract(Duration(days: daysAgo));

      final item = RecycledItem(
        deviceName: device.name,
        credits: device.credits,
        wasWorking: false,
        // All demo items are recycled (not working)
        timestamp: timestamp,
        id: 'demo_${user.id}_$i',
      );

      await CreditService.addRecycledItem(item);
    }
  }

  static Future<void> logout() async {
    await _prefs.remove(_userKey);
    await _prefs.remove(_transactionsKey);
    await CreditService.clearAllData();
    await setLoginState(false);
  }

  static List<Transaction> getAllTransactions() {
    if (!isLoggedIn()) return [];

    final jsonString = _prefs.getString(_transactionsKey);
    if (jsonString == null) return [];

    try {
      final List<dynamic> jsonList = jsonDecode(jsonString);
      return jsonList.map((json) => Transaction.fromJson(json)).toList();
    } catch (e) {
      return [];
    }
  }

  static Future<void> _saveTransactions(List<Transaction> transactions) async {
    final jsonList = transactions.map((t) => t.toJson()).toList();
    await _prefs.setString(_transactionsKey, jsonEncode(jsonList));
  }

  /// Simulates the kiosk processing workflow
  static Future<Transaction> processKioskTransaction({
    required DeviceModel device,
    required bool isWorking,
    String? kioskId,
  }) async {
    final user = getCurrentUser();
    if (user == null) throw Exception('No user logged in');

    // Simulate kiosk identification and verification
    final transactionId = 'txn_${DateTime
        .now()
        .millisecondsSinceEpoch}';
    final receiptCode = _generateReceiptCode();
    final deviceWeight = _getDeviceWeight(device.name);

    // Calculate credits with tier multiplier
    final baseCredits = isWorking ? 0 : device.credits;
    final tierMultiplier = user.tier.creditMultiplier;
    final bonusCredits = ((baseCredits * tierMultiplier) - baseCredits).round();
    final totalCredits = baseCredits + bonusCredits;

    // Create transaction
    final transaction = Transaction(
      id: transactionId,
      userId: user.id,
      itemType: device.name,
      baseCredits: baseCredits,
      bonusCredits: bonusCredits,
      totalCredits: totalCredits,
      itemWeight: deviceWeight,
      timestamp: DateTime.now(),
      status: TransactionStatus.pending,
      kioskId: kioskId ?? 'KIOSK_${Random().nextInt(999) + 1}',
      receiptCode: receiptCode,
    );

    // Save transaction
    final transactions = getAllTransactions();
    transactions.add(transaction);
    await _saveTransactions(transactions);

    // Simulate backend processing
    await _simulateBackendProcessing(transaction);

    return transaction;
  }

  static Future<void> _simulateBackendProcessing(
      Transaction transaction) async {
    // Simulate network delay
    await Future.delayed(const Duration(milliseconds: 1500));

    // Update transaction status to verified
    await _updateTransactionStatus(transaction.id, TransactionStatus.verified);

    // Another delay for credit processing
    await Future.delayed(const Duration(milliseconds: 1000));

    // Credit the user account and mark as credited
    if (transaction.totalCredits > 0) {
      await CreditService.addCredits(transaction.totalCredits);
      await _updateTransactionStatus(
          transaction.id, TransactionStatus.credited);

      // Create recycled item record
      final item = RecycledItem(
        deviceName: transaction.itemType,
        credits: transaction.totalCredits,
        wasWorking: transaction.baseCredits == 0,
        timestamp: transaction.timestamp,
        id: transaction.id,
      );
      await CreditService.addRecycledItem(item);

      // Update user tier if necessary
      await _checkAndUpdateUserTier();
    }
  }

  static Future<void> _updateTransactionStatus(String transactionId,
      TransactionStatus status) async {
    final transactions = getAllTransactions();
    final index = transactions.indexWhere((t) => t.id == transactionId);

    if (index != -1) {
      final updatedTransaction = Transaction(
        id: transactions[index].id,
        userId: transactions[index].userId,
        itemType: transactions[index].itemType,
        baseCredits: transactions[index].baseCredits,
        bonusCredits: transactions[index].bonusCredits,
        totalCredits: transactions[index].totalCredits,
        itemWeight: transactions[index].itemWeight,
        timestamp: transactions[index].timestamp,
        status: status,
        kioskId: transactions[index].kioskId,
        receiptCode: transactions[index].receiptCode,
      );

      transactions[index] = updatedTransaction;
      await _saveTransactions(transactions);
    }
  }

  static Future<void> _checkAndUpdateUserTier() async {
    final user = getCurrentUser();
    if (user == null) return;

    final newTier = _calculateUserTier(user);
    if (newTier != user.tier) {
      final updatedUser = User(
        id: user.id,
        name: user.name,
        email: user.email,
        joinDate: user.joinDate,
        totalCredits: CreditService.getTotalCredits(),
        tier: newTier,
        profilePhotoUrl: user.profilePhotoUrl,
        bio: user.bio,
      );

      await updateUser(updatedUser);
    }
  }

  static UserTier _calculateUserTier(User user) {
    final totalItems = CreditService.getTotalItemsRecycled();

    if (totalItems >= UserTier.platinum.requiredItems) return UserTier.platinum;
    if (totalItems >= UserTier.gold.requiredItems) return UserTier.gold;
    if (totalItems >= UserTier.silver.requiredItems) return UserTier.silver;
    return UserTier.bronze;
  }

  static double _getDeviceWeight(String deviceName) {
    switch (deviceName) {
      case 'Mobile Phone':
        return 0.2; // 200g
      case 'Laptop Part':
        return 0.5; // 500g
      case 'Battery':
        return 0.1; // 100g
      case 'Charger':
        return 0.15; // 150g
      case 'Headphones':
        return 0.08; // 80g
      case 'Other':
        return 0.1; // 100g
      default:
        return 0.1;
    }
  }

  static String _generateReceiptCode() {
    const chars = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789';
    Random rnd = Random();
    return String.fromCharCodes(Iterable.generate(
        8, (_) => chars.codeUnitAt(rnd.nextInt(chars.length))
    ));
  }

  /// Get transactions with status filters
  static List<Transaction> getTransactionsByStatus(TransactionStatus status) {
    return getAllTransactions().where((t) => t.status == status).toList();
  }

  /// Get recent transactions (last 30 days)
  static List<Transaction> getRecentTransactions() {
    final thirtyDaysAgo = DateTime.now().subtract(const Duration(days: 30));
    return getAllTransactions()
        .where((t) => t.timestamp.isAfter(thirtyDaysAgo))
        .toList()
      ..sort((a, b) => b.timestamp.compareTo(a.timestamp));
  }

  /// Calculate total environmental impact
  static Map<String, dynamic> getEnvironmentalImpact() {
    final transactions = getAllTransactions()
        .where((t) => t.status == TransactionStatus.credited)
        .toList();

    final totalWeight = transactions.fold<double>(
        0, (sum, t) => sum + t.itemWeight);
    final totalCredits = transactions.fold<int>(
        0, (sum, t) => sum + t.totalCredits);
    final co2Saved = totalWeight * 2.1; // 2.1kg CO2 per kg of e-waste

    return {
      'totalWeight': totalWeight,
      'totalCredits': totalCredits,
      'co2Saved': co2Saved,
      'totalTransactions': transactions.length,
    };
  }

  /// Simulate kiosk sync (for demo purposes)
  static Future<List<Transaction>> simulateKioskSync(String kioskId) async {
    // Simulate network delay
    await Future.delayed(const Duration(seconds: 2));

    // Return transactions from this kiosk
    return getAllTransactions()
        .where((t) => t.kioskId == kioskId)
        .toList();
  }

  /// Clear all data (for testing)
  static Future<void> clearAllData() async {
    await _prefs.remove(_transactionsKey);
    await _prefs.remove(_userKey);
    await _prefs.remove(_kioskSessionKey);
    await CreditService.clearAllData();
    await setLoginState(false);
  }

  /// Get credit source breakdown (for transparency)
  static Map<String, int> getCreditSourceBreakdown() {
    final transactions = getAllTransactions()
        .where((t) => t.status == TransactionStatus.credited)
        .toList();

    final breakdown = <String, int>{};

    for (final transaction in transactions) {
      final source = _getCreditSource(transaction.itemType);
      breakdown[source] = (breakdown[source] ?? 0) + transaction.totalCredits;
    }

    return breakdown;
  }

  static String _getCreditSource(String itemType) {
    // Simulate different credit sources
    switch (itemType) {
      case 'Mobile Phone':
        return 'Recycler Partnership';
      case 'Laptop Part':
        return 'Corporate CSR Fund';
      case 'Battery':
        return 'Government Green Credits';
      case 'Charger':
        return 'EcoCommerce Partners';
      case 'Headphones':
        return 'Recycler Partnership';
      default:
        return 'General Fund';
    }
  }
}