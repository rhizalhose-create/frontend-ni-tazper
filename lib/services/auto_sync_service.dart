import 'dart:async';
import 'package:flutter/material.dart';

/// AutoSyncService provides automatic data synchronization for screens
/// Handles periodic refresh and on-demand sync with debouncing
class AutoSyncService {
  static final AutoSyncService _instance = AutoSyncService._internal();

  factory AutoSyncService() {
    return _instance;
  }

  AutoSyncService._internal();

  // Timer for periodic syncs
  Timer? _syncTimer;

  // Callbacks for different data types
  final Map<String, VoidCallback> _syncCallbacks = {};

  // Debounce timers
  final Map<String, Timer> _debounceTimers = {};

  /// Register a sync callback for a specific data type
  void registerSyncCallback(String dataType, VoidCallback callback) {
    _syncCallbacks[dataType] = callback;
  }

  /// Unregister a sync callback
  void unregisterSyncCallback(String dataType) {
    _syncCallbacks.remove(dataType);
  }

  /// Start periodic sync (default: every 15 seconds)
  void startPeriodicSync({Duration interval = const Duration(seconds: 15)}) {
    stopPeriodicSync();

    _syncTimer = Timer.periodic(interval, (_) {
      _syncAll();
    });
  }

  /// Stop periodic sync
  void stopPeriodicSync() {
    _syncTimer?.cancel();
    _syncTimer = null;
  }

  /// Sync all registered callbacks
  Future<void> _syncAll() async {
    print(
      '🔄 AutoSync running - ${_syncCallbacks.length} callbacks registered',
    );
    for (var callback in _syncCallbacks.values) {
      try {
        callback();
      } catch (e) {
        print('❌ Error during sync: $e');
      }
    }
  }

  /// Trigger sync for a specific data type with debounce
  Future<void> syncData(
    String dataType, {
    Duration debounceTime = const Duration(milliseconds: 500),
  }) async {
    // Cancel existing debounce timer for this data type
    _debounceTimers[dataType]?.cancel();

    // Create new debounced call
    _debounceTimers[dataType] = Timer(debounceTime, () {
      final callback = _syncCallbacks[dataType];
      if (callback != null) {
        try {
          callback();
        } catch (e) {
          print('Error syncing $dataType: $e');
        }
      }
      _debounceTimers.remove(dataType);
    });
  }

  /// Immediate sync without debounce
  Future<void> syncDataImmediate(String dataType) async {
    _debounceTimers[dataType]?.cancel();
    _debounceTimers.remove(dataType);

    final callback = _syncCallbacks[dataType];
    if (callback != null) {
      try {
        callback();
      } catch (e) {
        print('Error syncing $dataType: $e');
      }
    }
  }

  /// Cleanup
  void dispose() {
    stopPeriodicSync();
    for (var timer in _debounceTimers.values) {
      timer.cancel();
    }
    _debounceTimers.clear();
    _syncCallbacks.clear();
  }
}

/// Mixin for screens that need auto-sync functionality
mixin AutoSyncMixin<T extends StatefulWidget> on State<T> {
  final AutoSyncService _syncService = AutoSyncService();

  /// Register a sync callback
  void registerAutoSync(String dataType, VoidCallback callback) {
    _syncService.registerSyncCallback(dataType, callback);
  }

  /// Start auto-sync with interval
  void startAutoSync({Duration interval = const Duration(seconds: 15)}) {
    _syncService.startPeriodicSync(interval: interval);
  }

  /// Stop auto-sync
  void stopAutoSync() {
    _syncService.stopPeriodicSync();
  }

  /// Manual sync with debounce
  Future<void> manualSync(String dataType) async {
    await _syncService.syncData(dataType);
  }

  /// Immediate sync
  Future<void> immediateSyncData(String dataType) async {
    await _syncService.syncDataImmediate(dataType);
  }

  @override
  void dispose() {
    stopAutoSync();
    super.dispose();
  }
}

/// RefreshableScreen widget that provides pull-to-refresh capability
class RefreshableScreen extends StatefulWidget {
  final Widget child;
  final VoidCallback onRefresh;
  final EdgeInsets margin;

  const RefreshableScreen({
    Key? key,
    required this.child,
    required this.onRefresh,
    this.margin = const EdgeInsets.all(0),
  }) : super(key: key);

  @override
  State<RefreshableScreen> createState() => _RefreshableScreenState();
}

class _RefreshableScreenState extends State<RefreshableScreen> {
  bool _isRefreshing = false;

  Future<void> _handleRefresh() async {
    setState(() => _isRefreshing = true);
    try {
      widget.onRefresh();
      await Future.delayed(const Duration(milliseconds: 500));
    } finally {
      if (mounted) {
        setState(() => _isRefreshing = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: _handleRefresh,
      strokeWidth: 2.5,
      color: Colors.blue.shade600,
      backgroundColor: Colors.white,
      displacement: 40,
      child: Stack(
        children: [
          widget.child,
          if (_isRefreshing)
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: Container(
                height: 3,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Colors.blue.shade400, Colors.blue.shade600],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
