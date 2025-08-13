import 'package:flutter/material.dart';
import '../../data/models/customer_model.dart';
import '../../data/datasources/local/database_helper.dart';

class CustomerProvider extends ChangeNotifier {
  List<CustomerModel> _customers = [];
  bool _isLoading = false;

  List<CustomerModel> get customers => _customers;
  bool get isLoading => _isLoading;

  Future<void> loadCustomers() async {
    _isLoading = true;
    notifyListeners();
    try {
      final db = await DatabaseHelper().database;
      final results = await db.query('customers', orderBy: 'name ASC');
      _customers = results.map((m) => CustomerModel.fromLocalDb(m)).toList();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<CustomerModel?> createCustomer({
    required String name,
    String? email,
    String? phone,
    String? street,
    String? city,
    String? country,
    String? vat,
  }) async {
    try {
      final db = await DatabaseHelper().database;
      final customer = CustomerModel(
        id: DateTime.now().millisecondsSinceEpoch,
        name: name,
        email: email,
        phone: phone,
        street: street,
        city: city,
        country: country,
        vat: vat,
        synced: false,
      );
      await db.insert('customers', customer.toLocalDb());
      await loadCustomers();
      return customer;
    } catch (e) {
      return null;
    }
  }
}
