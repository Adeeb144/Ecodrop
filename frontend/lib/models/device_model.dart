import 'package:flutter/material.dart';

class DeviceModel {
  final String name;
  final IconData icon;
  final int credits;
  final String description;

  const DeviceModel({
    required this.name,
    required this.icon,
    required this.credits,
    required this.description,
  });

  static List<DeviceModel> get availableDevices =>
      [
        const DeviceModel(
          name: 'Mobile Phone',
          icon: Icons.smartphone,
          credits: 100,
          description: 'Smartphones, feature phones, and tablets',
        ),
        const DeviceModel(
          name: 'Laptop Part',
          icon: Icons.laptop,
          credits: 80,
          description: 'Laptop components, keyboards, screens',
        ),
        const DeviceModel(
          name: 'Battery',
          icon: Icons.battery_full,
          credits: 60,
          description: 'Rechargeable and disposable batteries',
        ),
        const DeviceModel(
          name: 'Charger',
          icon: Icons.cable,
          credits: 40,
          description: 'Phone chargers, adapters, cables',
        ),
        const DeviceModel(
          name: 'Headphones',
          icon: Icons.headphones,
          credits: 30,
          description: 'Earphones, headsets, speakers',
        ),
        const DeviceModel(
          name: 'Other',
          icon: Icons.devices_other,
          credits: 20,
          description: 'Other electronic devices',
        ),
      ];
}

class RecycledItem {
  final String deviceName;
  final int credits;
  final bool wasWorking;
  final DateTime timestamp;
  final String id;

  RecycledItem({
    required this.deviceName,
    required this.credits,
    required this.wasWorking,
    required this.timestamp,
    required this.id,
  });

  Map<String, dynamic> toJson() {
    return {
      'deviceName': deviceName,
      'credits': credits,
      'wasWorking': wasWorking,
      'timestamp': timestamp.millisecondsSinceEpoch,
      'id': id,
    };
  }

  factory RecycledItem.fromJson(Map<String, dynamic> json) {
    return RecycledItem(
      deviceName: json['deviceName'],
      credits: json['credits'],
      wasWorking: json['wasWorking'],
      timestamp: DateTime.fromMillisecondsSinceEpoch(json['timestamp']),
      id: json['id'],
    );
  }
}