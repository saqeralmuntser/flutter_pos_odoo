import 'dart:async';
import 'package:sqflite/sqflite.dart';
import '../data/datasources/local/database_helper.dart';
import '../data/datasources/remote/odoo_remote_datasource.dart';
import '../config/app_config.dart';
import '../core/network/network_info.dart';

class SyncService {
  static final SyncService _instance = SyncService._internal();
  factory SyncService() => _instance;
  SyncService._internal();

  final _db = DatabaseHelper();
  final _remote = OdooRemoteDataSource();
  Timer? _syncTimer;
  bool _isSyncing = false;

  void startAutoSync() {
    stopAutoSync();
    _syncTimer = Timer.periodic(
      Duration(minutes: AppConfig.syncIntervalMinutes),
      (_) => syncAll(),
    );
  }

  void stopAutoSync() {
    _syncTimer?.cancel();
    _syncTimer = null;
  }

  Future<bool> syncAll() async {
    if (_isSyncing) return false;
    if (!await NetworkInfo.isConnected) return false;
    _isSyncing = true;
    try {
      await _syncProducts();
      await _syncCategories();
      await _syncCustomers();
      await _syncOfflineOrders();
      await _syncSessions();
      return true;
    } catch (e) {
      return false;
    } finally {
      _isSyncing = false;
    }
  }

  Future<void> _syncProducts() async {
    try {
      final products = await _remote.fetchProducts();
      final db = await _db.database;
      for (final product in products) {
        await db.insert('products', product.toLocalDb(),
            conflictAlgorithm: ConflictAlgorithm.replace);
      }
    } catch (_) {}
  }

  Future<void> _syncCategories() async {
    try {
      final categories = await _remote.fetchCategories();
      final db = await _db.database;
      for (final c in categories) {
        await db.insert('categories', c.toLocalDb(),
            conflictAlgorithm: ConflictAlgorithm.replace);
      }
    } catch (_) {}
  }

  Future<void> _syncCustomers() async {
    try {
      final customers = await _remote.fetchCustomers();
      final db = await _db.database;
      for (final cust in customers) {
        await db.insert('customers', cust.toLocalDb(),
            conflictAlgorithm: ConflictAlgorithm.replace);
      }
    } catch (_) {}
  }

  Future<void> _syncOfflineOrders() async {
    try {
      final db = await _db.database;
      final offlineOrders = await db.query('orders',
          where: 'offline = ? AND synced = ?', whereArgs: [1, 0]);
      for (final orderData in offlineOrders) {
        try {
          final lines = await db.query('order_lines',
              where: 'order_id = ?', whereArgs: [orderData['id']]);
          final payments = await db.query('payments',
              where: 'order_id = ?', whereArgs: [orderData['id']]);
          final odooId = await _remote.createOrder(
            orderData: orderData,
            lines: lines,
            payments: payments,
          );
          await db.update('orders', {'odoo_id': odooId, 'synced': 1},
              where: 'id = ?', whereArgs: [orderData['id']]);
        } catch (_) {}
      }
    } catch (_) {}
  }

  Future<void> _syncSessions() async {
    try {
      final sessions = await _remote.fetchSessions();
      final db = await _db.database;
      for (final s in sessions) {
        await db.insert('sessions', s.toLocalDb(),
            conflictAlgorithm: ConflictAlgorithm.replace);
      }
    } catch (_) {}
  }
}
