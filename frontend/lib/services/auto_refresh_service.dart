import 'dart:async';
import 'package:flutter/foundation.dart';

class AutoRefreshService extends ChangeNotifier {
  Timer? _timer;
  bool _isActive = false;
  int _refreshInterval = 1; // seconds

  bool get isActive => _isActive;

  int get refreshInterval => _refreshInterval;

  // Callbacks for different screens
  VoidCallback? onHomeRefresh;
  VoidCallback? onRewardsRefresh;
  VoidCallback? onProfileRefresh;
  VoidCallback? onTransactionRefresh;

  void startAutoRefresh() {
    if (_isActive) return;

    _isActive = true;
    _timer = Timer.periodic(Duration(seconds: _refreshInterval), (timer) {
      _triggerRefresh();
    });
    notifyListeners();
  }

  void stopAutoRefresh() {
    _timer?.cancel();
    _timer = null;
    _isActive = false;
    notifyListeners();
  }

  void setRefreshInterval(int seconds) {
    _refreshInterval = seconds;
    if (_isActive) {
      stopAutoRefresh();
      startAutoRefresh();
    }
  }

  void _triggerRefresh() {
    onHomeRefresh?.call();
    onRewardsRefresh?.call();
    onProfileRefresh?.call();
    onTransactionRefresh?.call();
  }

  @override
  void dispose() {
    stopAutoRefresh();
    super.dispose();
  }
}