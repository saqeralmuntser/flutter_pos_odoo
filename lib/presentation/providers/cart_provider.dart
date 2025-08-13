import 'package:flutter/material.dart';
import '../../data/models/product_model.dart';
import '../../data/models/customer_model.dart';
import '../../data/models/order_line_model.dart';
import '../../config/app_config.dart';

class CartProvider extends ChangeNotifier {
  List<OrderLineModel> _items = [];
  CustomerModel? _selectedCustomer;
  double _globalDiscount = 0;

  List<OrderLineModel> get items => _items;
  CustomerModel? get selectedCustomer => _selectedCustomer;
  double get globalDiscount => _globalDiscount;

  double get subtotal => _items.fold(0, (sum, item) => sum + item.priceSubtotal);
  double get taxAmount => subtotal * AppConfig.taxRate;
  double get totalAmount {
    final discountAmount = subtotal * (_globalDiscount / 100);
    return subtotal - discountAmount + taxAmount;
  }

  void addProduct(ProductModel product) {
    final index = _items.indexWhere((i) => i.productId == product.id);
    if (index != -1) {
      updateQuantity(index, _items[index].qty + 1);
    } else {
      final priceSubtotal = product.price;
      final priceSubtotalIncl = priceSubtotal * (1 + AppConfig.taxRate);
      _items.add(OrderLineModel(
        productId: product.id,
        productName: product.name,
        qty: 1,
        priceUnit: product.price,
        discount: 0,
        priceSubtotal: priceSubtotal,
        priceSubtotalIncl: priceSubtotalIncl,
      ));
      notifyListeners();
    }
  }

  void updateQuantity(int index, double newQty) {
    if (newQty <= 0) {
      removeItem(index);
      return;
    }
    final item = _items[index];
    final priceSubtotal = item.priceUnit * newQty * (1 - item.discount / 100);
    final priceSubtotalIncl = priceSubtotal * (1 + AppConfig.taxRate);
    _items[index] = item.copyWith(
      qty: newQty,
      priceSubtotal: priceSubtotal,
      priceSubtotalIncl: priceSubtotalIncl,
    );
    notifyListeners();
  }

  void updateDiscount(int index, double discount) {
    final item = _items[index];
    final priceSubtotal = item.priceUnit * item.qty * (1 - discount / 100);
    final priceSubtotalIncl = priceSubtotal * (1 + AppConfig.taxRate);
    _items[index] = item.copyWith(
      discount: discount,
      priceSubtotal: priceSubtotal,
      priceSubtotalIncl: priceSubtotalIncl,
    );
    notifyListeners();
  }

  void removeItem(int index) {
    _items.removeAt(index);
    notifyListeners();
  }

  void clearCart() {
    _items = [];
    _selectedCustomer = null;
    _globalDiscount = 0;
    notifyListeners();
  }

  void setCustomer(CustomerModel? customer) {
    _selectedCustomer = customer;
    notifyListeners();
  }

  void applyGlobalDiscount(double discount) {
    _globalDiscount = discount;
    for (int i = 0; i < _items.length; i++) {
      updateDiscount(i, discount);
    }
  }
}
