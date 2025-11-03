import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/device_model.dart';

class CreditService {
  static late SharedPreferences _prefs;
  static const String _creditsKey = 'eco_credits';
  static const String _recycledItemsKey = 'recycled_items';

  static Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  static int getTotalCredits() {
    return _prefs.getInt(_creditsKey) ?? 0;
  }

  static Future<void> addCredits(int credits) async {
    final currentCredits = getTotalCredits();
    await _prefs.setInt(_creditsKey, currentCredits + credits);
  }

  static Future<void> spendCredits(int credits) async {
    final currentCredits = getTotalCredits();
    if (currentCredits >= credits) {
      await _prefs.setInt(_creditsKey, currentCredits - credits);
    }
  }

  static Future<void> addRecycledItem(RecycledItem item) async {
    final items = getRecycledItems();
    items.add(item);

    final jsonList = items.map((item) => item.toJson()).toList();
    await _prefs.setString(_recycledItemsKey, jsonEncode(jsonList));
  }

  static List<RecycledItem> getRecycledItems() {
    final jsonString = _prefs.getString(_recycledItemsKey);
    if (jsonString == null) return [];

    final jsonList = jsonDecode(jsonString) as List;
    return jsonList.map((json) => RecycledItem.fromJson(json)).toList();
  }

  static double getTotalEWasteSaved() {
    final items = getRecycledItems();
    double totalWeight = 0;

    for (final item in items) {
      // Simulate weight based on device type and working status
      double weight = 0;
      switch (item.deviceName) {
        case 'Mobile Phone':
          weight = 0.2; // 200g
          break;
        case 'Laptop Part':
          weight = 0.5; // 500g
          break;
        case 'Battery':
          weight = 0.1; // 100g
          break;
        case 'Charger':
          weight = 0.15; // 150g
          break;
        case 'Headphones':
          weight = 0.08; // 80g
          break;
        case 'Other':
          weight = 0.1; // 100g
          break;
      }
      totalWeight += weight;
    }

    return totalWeight;
  }

  static int getTotalItemsRecycled() {
    return getRecycledItems().length;
  }

  static Future<void> clearAllData() async {
    await _prefs.remove(_creditsKey);
    await _prefs.remove(_recycledItemsKey);
  }
}