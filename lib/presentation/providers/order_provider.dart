import 'package:flutter/material.dart';
import '../../data/models/order_model.dart';
import '../../data/models/order_line_model.dart';
import '../../data/models/customer_model.dart';
import '../../data/models/payment_model.dart';
import '../../data/datasources/local/database_helper.dart';
import '../../core/network/network_info.dart';

class OrderProvider extends ChangeNotifier {
  List<OrderModel> _orders = [];
  bool _isLoading = false;

  List<OrderModel> get orders => _orders;
  bool get isLoading => _isLoading;

  Future<void> loadOrders() async {
    _isLoading = true;
    notifyListeners();
    try {
      final db = await DatabaseHelper().database;
      final results = await db.query('orders', orderBy: 'date_order DESC');
      _orders = results.map((m) => OrderModel(
        id: m['id'] as int?,
        odooId: m['odoo_id'] as int?,
        name: m['name'] as String,
        customerId: m['customer_id'] as int?,
        dateOrder: DateTime.parse(m['date_order'] as String),
        amountTotal: (m['amount_total'] as num).toDouble(),
        amountTax: (m['amount_tax'] as num?)?.toDouble(),
        amountPaid: (m['amount_paid'] as num?)?.toDouble(),
        state: m['state'] as String? ?? 'paid',
        sessionId: m['session_id'] as int?,
        userId: m['user_id'] as int?,
        synced: (m['synced'] as int) == 1,
        offline: (m['offline'] as int) == 1,
      )).toList();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<OrderModel?> createOrder({
    required List<OrderLineModel> cartItems,
    CustomerModel? customer,
    required String paymentMethod,
    required double amountPaid,
  }) async {
    try {
      final db = await DatabaseHelper().database;
      final isOnline = await NetworkInfo.isConnected;

      double subtotal = 0, tax = 0, total = 0;
      for (final item in cartItems) {
        subtotal += item.priceSubtotal;
        tax += item.priceSubtotalIncl - item.priceSubtotal;
        total += item.priceSubtotalIncl;
      }

      final orderName = 'POS/${DateTime.now().millisecondsSinceEpoch}';
      final order = OrderModel(
        name: orderName,
        customerId: customer?.id,
        dateOrder: DateTime.now(),
        amountTotal: total,
        amountTax: tax,
        amountPaid: amountPaid,
        state: 'paid',
        offline: !isOnline,
        synced: false,
      );

      final orderId = await db.insert('orders', order.toLocalDb());

      for (final item in cartItems) {
        await db.insert('order_lines', {
          ...item.toLocalDb(),
          'order_id': orderId,
        });
      }

      final payment = PaymentModel(
        orderId: orderId,
        amount: amountPaid,
        paymentMethod: paymentMethod,
        paymentDate: DateTime.now(),
      );
      await db.insert('payments', payment.toLocalDb());

      await loadOrders();
      return order.copyWith(id: orderId);
    } catch (e) {
      return null;
    }
  }
}
