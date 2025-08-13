import 'package:flutter/material.dart';

class AuthProvider extends ChangeNotifier {
  String? _sessionId;
  String? get sessionId => _sessionId;

  Future<bool> login(String username, String password) async {
    // TODO: integrate with Odoo auth
    _sessionId = 'dummy_session';
    notifyListeners();
    return true;
  }

  void logout() {
    _sessionId = null;
    notifyListeners();
  }
}
