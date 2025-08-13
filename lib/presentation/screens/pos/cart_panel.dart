import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/cart_provider.dart';
import '../../providers/customer_provider.dart';
import '../../../config/app_config.dart';
import '../../../config/routes.dart';

class CartPanel extends StatelessWidget {
  const CartPanel({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.white,
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.grey[50],
              border: Border(bottom: BorderSide(color: Colors.grey[300]!)),
            ),
            child: Consumer<CartProvider>(
              builder: (context, cart, child) {
                return Row(
                  children: [
                    const Icon(Icons.person, color: Colors.grey),
                    const SizedBox(width: 12),
                    Expanded(
                      child: cart.selectedCustomer != null
                          ? Text(cart.selectedCustomer!.name,
                              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600))
                          : const Text('Walk-in Customer',
                              style: TextStyle(fontSize: 16, color: Colors.grey)),
                    ),
                    TextButton.icon(
                      icon: const Icon(Icons.edit),
                      label: const Text('Change'),
                      onPressed: () => _selectCustomer(context),
                    ),
                  ],
                );
              },
            ),
          ),
          Expanded(
            child: Consumer<CartProvider>(
              builder: (context, cart, child) {
                if (cart.items.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.shopping_cart, size: 64, color: Colors.grey[400]),
                        const SizedBox(height: 16),
                        Text('Cart is empty', style: TextStyle(fontSize: 18, color: Colors.grey[600])),
                        const SizedBox(height: 8),
                        Text('Add products to get started',
                            style: TextStyle(fontSize: 14, color: Colors.grey[500])),
                      ],
                    ),
                  );
                }
                return ListView.builder(
                  padding: const EdgeInsets.all(8),
                  itemCount: cart.items.length,
                  itemBuilder: (context, index) {
                    final item = cart.items[index];
                    return Card(
                      margin: const EdgeInsets.symmetric(vertical: 4),
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(item.productName,
                                      style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                                ),
                                IconButton(
                                  icon: const Icon(Icons.delete, size: 20),
                                  color: Colors.red,
                                  onPressed: () => cart.removeItem(index),
                                  padding: EdgeInsets.zero,
                                  constraints: const BoxConstraints(),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                Container(
                                  decoration: BoxDecoration(
                                    border: Border.all(color: Colors.grey[300]!),
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  child: Row(
                                    children: [
                                      IconButton(
                                        icon: const Icon(Icons.remove, size: 18),
                                        onPressed: () => cart.updateQuantity(index, item.qty - 1),
                                        padding: const EdgeInsets.all(4),
                                        constraints: const BoxConstraints(),
                                      ),
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 12),
                                        child: Text(item.qty.toStringAsFixed(0),
                                            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                                      ),
                                      IconButton(
                                        icon: const Icon(Icons.add, size: 18),
                                        onPressed: () => cart.updateQuantity(index, item.qty + 1),
                                        padding: const EdgeInsets.all(4),
                                        constraints: const BoxConstraints(),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Text('x ${AppConfig.currencySymbol}${item.priceUnit.toStringAsFixed(2)}',
                                    style: const TextStyle(fontSize: 14)),
                                const Spacer(),
                                Text('${AppConfig.currencySymbol}${item.priceSubtotalIncl.toStringAsFixed(2)}',
                                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                              ],
                            ),
                            if (item.discount > 0)
                              Padding(
                                padding: const EdgeInsets.only(top: 4),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: Colors.orange[100],
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  child: Text('Discount: ${item.discount}%',
                                      style: TextStyle(fontSize: 12, color: Colors.orange[800])),
                                ),
                              ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.grey[50],
              border: Border(top: BorderSide(color: Colors.grey[300]!)),
            ),
            child: Consumer<CartProvider>(
              builder: (context, cart, child) {
                return Column(
                  children: [
                    Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                      const Text('Tax:', style: TextStyle(fontSize: 14)),
                      Text('${AppConfig.currencySymbol}${cart.taxAmount.toStringAsFixed(2)}',
                          style: const TextStyle(fontSize: 14)),
                    ]),
                    const SizedBox(height: 8),
                    Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                      const Text('Total:', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                      Text('${AppConfig.currencySymbol}${cart.totalAmount.toStringAsFixed(2)}',
                          style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Theme.of(context).primaryColor)),
                    ]),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            icon: const Icon(Icons.discount),
                            label: const Text('Discount'),
                            onPressed: cart.items.isEmpty ? null : () => _applyDiscount(context),
                            style: OutlinedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 12)),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: OutlinedButton.icon(
                            icon: const Icon(Icons.clear),
                            label: const Text('Clear'),
                            onPressed: cart.items.isEmpty ? null : () => cart.clearCart(),
                            style: OutlinedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              foregroundColor: Colors.red,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        icon: const Icon(Icons.payment, size: 24),
                        label: const Text('PAYMENT', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                        onPressed: cart.items.isEmpty ? null : () => Navigator.pushNamed(context, Routes.payment),
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          backgroundColor: Colors.green,
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  void _selectCustomer(BuildContext context) async {
    final customerProvider = context.read<CustomerProvider>();
    final cartProvider = context.read<CartProvider>();
    await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Select Customer'),
        content: SizedBox(
          width: 400,
          height: 400,
          child: ListView.builder(
            itemCount: customerProvider.customers.length + 1,
            itemBuilder: (context, index) {
              if (index == 0) {
                return ListTile(
                  leading: const Icon(Icons.person_outline),
                  title: const Text('Walk-in Customer'),
                  onTap: () { cartProvider.setCustomer(null); Navigator.pop(context); },
                );
              }
              final customer = customerProvider.customers[index - 1];
              return ListTile(
                leading: const Icon(Icons.person),
                title: Text(customer.name),
                subtitle: customer.phone != null ? Text(customer.phone!) : null,
                onTap: () { cartProvider.setCustomer(customer); Navigator.pop(context); },
              );
            },
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton.icon(
            icon: const Icon(Icons.add), label: const Text('New Customer'),
            onPressed: () { Navigator.pop(context); Navigator.pushNamed(context, Routes.customerForm); },
          ),
        ],
      ),
    );
  }

  void _applyDiscount(BuildContext context) {
    final cartProvider = context.read<CartProvider>();
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Apply Discount'),
        content: TextField(
          controller: controller, keyboardType: TextInputType.number,
          decoration: const InputDecoration(labelText: 'Discount %', hintText: 'Enter discount percentage', suffixText: '%'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(onPressed: () {
            final discount = double.tryParse(controller.text) ?? 0;
            if (discount >= 0 && discount <= 100) {
              cartProvider.applyGlobalDiscount(discount);
              Navigator.pop(context);
            }
          }, child: const Text('Apply')),
        ],
      ),
    );
  }
}
