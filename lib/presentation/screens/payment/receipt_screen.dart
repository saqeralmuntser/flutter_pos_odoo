import 'package:flutter/material.dart';
import '../../../data/models/order_model.dart';

class ReceiptScreen extends StatelessWidget {
  final OrderModel order;
  const ReceiptScreen({super.key, required this.order});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Receipt')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Text('Order: ${order.name}\nTotal: ${order.amountTotal}'),
      ),
    );
  }
}
