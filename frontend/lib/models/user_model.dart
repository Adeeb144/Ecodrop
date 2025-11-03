import 'package:flutter/material.dart';

class User {
  final String id;
  final String name;
  final String email;
  final DateTime joinDate;
  final int totalCredits;
  final UserTier tier;
  final String? profilePhotoUrl;
  final String? bio;

  const User({
    required this.id,
    required this.name,
    required this.email,
    required this.joinDate,
    required this.totalCredits,
    required this.tier,
    this.profilePhotoUrl,
    this.bio,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'joinDate': joinDate.millisecondsSinceEpoch,
      'totalCredits': totalCredits,
      'tier': tier.index,
      'profilePhotoUrl': profilePhotoUrl,
      'bio': bio,
    };
  }

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'],
      name: json['name'],
      email: json['email'],
      joinDate: DateTime.fromMillisecondsSinceEpoch(json['joinDate']),
      totalCredits: json['totalCredits'],
      tier: UserTier.values[json['tier'] ?? 0],
      profilePhotoUrl: json['profilePhotoUrl'],
      bio: json['bio'],
    );
  }
}

enum UserTier {
  bronze,
  silver,
  gold,
  platinum,
}

extension UserTierExtension on UserTier {
  String get name {
    switch (this) {
      case UserTier.bronze:
        return 'Bronze Recycler';
      case UserTier.silver:
        return 'Silver Eco-Warrior';
      case UserTier.gold:
        return 'Gold Planet Saver';
      case UserTier.platinum:
        return 'Platinum Earth Guardian';
    }
  }

  Color get color {
    switch (this) {
      case UserTier.bronze:
        return const Color(0xFFCD7F32);
      case UserTier.silver:
        return const Color(0xFFC0C0C0);
      case UserTier.gold:
        return const Color(0xFFFFD700);
      case UserTier.platinum:
        return const Color(0xFFE5E4E2);
    }
  }

  IconData get icon {
    switch (this) {
      case UserTier.bronze:
        return Icons.workspace_premium;
      case UserTier.silver:
        return Icons.military_tech;
      case UserTier.gold:
        return Icons.emoji_events;
      case UserTier.platinum:
        return Icons.diamond;
    }
  }

  int get requiredItems {
    switch (this) {
      case UserTier.bronze:
        return 0;
      case UserTier.silver:
        return 5;
      case UserTier.gold:
        return 15;
      case UserTier.platinum:
        return 30;
    }
  }

  double get creditMultiplier {
    switch (this) {
      case UserTier.bronze:
        return 1.0;
      case UserTier.silver:
        return 1.1;
      case UserTier.gold:
        return 1.25;
      case UserTier.platinum:
        return 1.5;
    }
  }
}

class Transaction {
  final String id;
  final String userId;
  final String itemType;
  final int baseCredits;
  final int bonusCredits;
  final int totalCredits;
  final double itemWeight;
  final DateTime timestamp;
  final TransactionStatus status;
  final String? kioskId;
  final String? receiptCode;

  Transaction({
    required this.id,
    required this.userId,
    required this.itemType,
    required this.baseCredits,
    required this.bonusCredits,
    required this.totalCredits,
    required this.itemWeight,
    required this.timestamp,
    required this.status,
    this.kioskId,
    this.receiptCode,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'itemType': itemType,
      'baseCredits': baseCredits,
      'bonusCredits': bonusCredits,
      'totalCredits': totalCredits,
      'itemWeight': itemWeight,
      'timestamp': timestamp.millisecondsSinceEpoch,
      'status': status.index,
      'kioskId': kioskId,
      'receiptCode': receiptCode,
    };
  }

  factory Transaction.fromJson(Map<String, dynamic> json) {
    return Transaction(
      id: json['id'],
      userId: json['userId'],
      itemType: json['itemType'],
      baseCredits: json['baseCredits'],
      bonusCredits: json['bonusCredits'],
      totalCredits: json['totalCredits'],
      itemWeight: json['itemWeight'],
      timestamp: DateTime.fromMillisecondsSinceEpoch(json['timestamp']),
      status: TransactionStatus.values[json['status'] ?? 0],
      kioskId: json['kioskId'],
      receiptCode: json['receiptCode'],
    );
  }
}

enum TransactionStatus {
  pending,
  verified,
  credited,
  failed,
}

extension TransactionStatusExtension on TransactionStatus {
  String get displayName {
    switch (this) {
      case TransactionStatus.pending:
        return 'Processing';
      case TransactionStatus.verified:
        return 'Verified';
      case TransactionStatus.credited:
        return 'Completed';
      case TransactionStatus.failed:
        return 'Failed';
    }
  }

  Color get color {
    switch (this) {
      case TransactionStatus.pending:
        return const Color(0xFFFF9800);
      case TransactionStatus.verified:
        return const Color(0xFF2196F3);
      case TransactionStatus.credited:
        return const Color(0xFF4CAF50);
      case TransactionStatus.failed:
        return const Color(0xFFFF5722);
    }
  }

  IconData get icon {
    switch (this) {
      case TransactionStatus.pending:
        return Icons.hourglass_empty;
      case TransactionStatus.verified:
        return Icons.verified;
      case TransactionStatus.credited:
        return Icons.check_circle;
      case TransactionStatus.failed:
        return Icons.error;
    }
  }
}