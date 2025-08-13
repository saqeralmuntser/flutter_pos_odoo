import 'package:flutter/material.dart';
import '../../services/sync_service.dart';
import '../../core/network/network_info.dart';

class SyncProvider extends ChangeNotifier {
  final _syncService = SyncService();
  bool _isSyncing = false;
  bool _isOnline = false;
  DateTime? _lastSyncTime;
  String? _syncError;

  bool get isSyncing => _isSyncing;
  bool get isOnline => _isOnline;
  DateTime? get lastSyncTime => _lastSyncTime;
  String? get syncError => _syncError;

  SyncProvider() {
    _checkConnection();
    _syncService.startAutoSync();
  }

  Future<void> _checkConnection() async {
    _isOnline = await NetworkInfo.isConnected;
    notifyListeners();
  }

  Future<void> syncNow() async {
    if (_isSyncing) return;
    _isSyncing = true;
    _syncError = null;
    notifyListeners();
    try {
      await _checkConnection();
      if (!_isOnline) {
        _syncError = 'No internet connection';
      } else {
        final success = await _syncService.syncAll();
        if (success) {
          _lastSyncTime = DateTime.now();
        } else {
          _syncError = 'Sync failed';
        }
      }
    } catch (e) {
      _syncError = e.toString();
    } finally {
      _isSyncing = false;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _syncService.stopAutoSync();
    super.dispose();
  }
}
