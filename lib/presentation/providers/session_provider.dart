import 'package:flutter/material.dart';
import '../../data/models/session_model.dart';
import '../../data/datasources/local/database_helper.dart';

class SessionProvider extends ChangeNotifier {
  SessionModel? _currentSession;
  bool _isLoading = false;
  String? _error;

  SessionModel? get currentSession => _currentSession;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get hasActiveSession => _currentSession != null && _currentSession!.state == 'open';

  Future<bool> startSession({
    required String posConfigId,
    required String posConfigName,
    required String cashRegisterId,
    required String cashRegisterName,
    required String userId,
    required String userName,
    required String userRole,
    double? cashRegisterBalanceStart,
  }) async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      // Create new session
      final session = SessionModel(
        id: DateTime.now().millisecondsSinceEpoch,
        name: 'Session ${DateTime.now().toString().substring(0, 19)}',
        posConfigId: posConfigId,
        posConfigName: posConfigName,
        cashRegisterId: cashRegisterId,
        cashRegisterName: cashRegisterName,
        userId: userId,
        userName: userName,
        userRole: userRole,
        startAt: DateTime.now(),
        state: 'open',
        cashRegisterBalanceStart: cashRegisterBalanceStart,
      );

      // Save to database
      final db = await DatabaseHelper().database;
      await db.insert('sessions', session.toLocalDb());

      _currentSession = session;
      return true;
    } catch (e) {
      _error = e.toString();
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> pauseSession() async {
    if (_currentSession == null) return false;

    try {
      _isLoading = true;
      notifyListeners();

      final updatedSession = _currentSession!.copyWith(
        state: 'paused',
      );

      final db = await DatabaseHelper().database;
      await db.update(
        'sessions',
        updatedSession.toLocalDb(),
        where: 'id = ?',
        whereArgs: [updatedSession.id],
      );

      _currentSession = updatedSession;
      return true;
    } catch (e) {
      _error = e.toString();
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> resumeSession() async {
    if (_currentSession == null || _currentSession!.state != 'paused') return false;

    try {
      _isLoading = true;
      notifyListeners();

      final updatedSession = _currentSession!.copyWith(
        state: 'open',
      );

      final db = await DatabaseHelper().database;
      await db.update(
        'sessions',
        updatedSession.toLocalDb(),
        where: 'id = ?',
        whereArgs: [updatedSession.id],
      );

      _currentSession = updatedSession;
      return true;
    } catch (e) {
      _error = e.toString();
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> closeSession({double? cashRegisterBalanceEnd}) async {
    if (_currentSession == null) return false;

    try {
      _isLoading = true;
      notifyListeners();

      final updatedSession = _currentSession!.copyWith(
        state: 'closed',
        stopAt: DateTime.now(),
        cashRegisterBalanceEnd: cashRegisterBalanceEnd,
      );

      final db = await DatabaseHelper().database;
      await db.update(
        'sessions',
        updatedSession.toLocalDb(),
        where: 'id = ?',
        whereArgs: [updatedSession.id],
      );

      _currentSession = updatedSession;
      return true;
    } catch (e) {
      _error = e.toString();
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadLastSession() async {
    try {
      _isLoading = true;
      notifyListeners();

      final db = await DatabaseHelper().database;
      final results = await db.query(
        'sessions',
        where: 'state = ?',
        whereArgs: ['open'],
        orderBy: 'start_at DESC',
        limit: 1,
      );

      if (results.isNotEmpty) {
        _currentSession = SessionModel.fromLocalDb(results.first);
      }
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }

  void clearSession() {
    _currentSession = null;
    _error = null;
    notifyListeners();
  }
}
