import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/cart_provider.dart';
import '../../providers/product_provider.dart';
import '../../providers/customer_provider.dart';
import '../../providers/sync_provider.dart';
import 'product_grid.dart';
import 'cart_panel.dart';
import '../../widgets/sync_status_widget.dart';
import '../../../config/routes.dart';
import '../../providers/session_provider.dart';

class PosScreen extends StatefulWidget {
  const PosScreen({Key? key}) : super(key: key);
  @override
  State<PosScreen> createState() => _PosScreenState();
}

class _PosScreenState extends State<PosScreen> {
  String selectedCategory = 'All';
  String searchQuery = '';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadInitialData();
    });
  }

  Future<void> _loadInitialData() async {
    try {
      final productProvider = context.read<ProductProvider>();
      final customerProvider = context.read<CustomerProvider>();
      final sessionProvider = context.read<SessionProvider>();
      
      await Future.wait([
        productProvider.loadProducts(),
        customerProvider.loadCustomers(),
        sessionProvider.loadLastSession(),
      ]);
    } catch (e) {
      // Handle errors gracefully
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error loading data: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      body: Row(
        children: [
          Expanded(
            flex: 6,
            child: Column(
              children: [
                Container(
                  color: Theme.of(context).primaryColor,
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.store, color: Colors.white, size: 28),
                          const SizedBox(width: 12),
                          const Text('Odoo POS', style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)),
                          const Spacer(),
                          const SyncStatusWidget(),
                          const SizedBox(width: 16),
                          IconButton(
                            icon: const Icon(Icons.people, color: Colors.white),
                            onPressed: () => Navigator.pushNamed(context, Routes.customerList),
                          ),
                          IconButton(
                            icon: const Icon(Icons.receipt_long, color: Colors.white),
                            onPressed: () => Navigator.pushNamed(context, Routes.orderList),
                          ),
                          IconButton(
                            icon: const Icon(Icons.settings, color: Colors.white),
                            onPressed: () => Navigator.pushNamed(context, Routes.settingsRoute),
                          ),
                          const SizedBox(width: 8),
                          Consumer<SessionProvider>(
                            builder: (context, sessionProvider, child) {
                              if (sessionProvider.currentSession == null) return const SizedBox.shrink();
                              
                              return PopupMenuButton<String>(
                                icon: const Icon(Icons.account_circle, color: Colors.white),
                                onSelected: (value) async {
                                  switch (value) {
                                    case 'pause':
                                      await sessionProvider.pauseSession();
                                      break;
                                    case 'resume':
                                      await sessionProvider.resumeSession();
                                      break;
                                    case 'close':
                                      final confirmed = await showDialog<bool>(
                                        context: context,
                                        builder: (context) => AlertDialog(
                                          title: const Text('Close Session'),
                                          content: const Text('Are you sure you want to close this session?'),
                                          actions: [
                                            TextButton(
                                              onPressed: () => Navigator.pop(context, false),
                                              child: const Text('Cancel'),
                                            ),
                                            ElevatedButton(
                                              onPressed: () => Navigator.pop(context, true),
                                              child: const Text('Close Session'),
                                            ),
                                          ],
                                        ),
                                      );
                                      if (confirmed == true) {
                                        await sessionProvider.closeSession();
                                        if (mounted) {
                                          Navigator.pushReplacementNamed(context, Routes.login);
                                        }
                                      }
                                      break;
                                  }
                                },
                                itemBuilder: (context) => [
                                  if (sessionProvider.currentSession?.state == 'open')
                                    const PopupMenuItem(
                                      value: 'pause',
                                      child: Row(
                                        children: [
                                          Icon(Icons.pause),
                                          SizedBox(width: 8),
                                          Text('Pause Session'),
                                        ],
                                      ),
                                    ),
                                  if (sessionProvider.currentSession?.state == 'paused')
                                    const PopupMenuItem(
                                      value: 'resume',
                                      child: Row(
                                        children: [
                                          Icon(Icons.play_arrow),
                                          SizedBox(width: 8),
                                          Text('Resume Session'),
                                        ],
                                      ),
                                    ),
                                  const PopupMenuItem(
                                    value: 'close',
                                    child: Row(
                                      children: [
                                        Icon(Icons.close),
                                        SizedBox(width: 8),
                                        Text('Close Session'),
                                      ],
                                    ),
                                  ),
                                ],
                              );
                            },
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      // Session Info Row
                      Consumer<SessionProvider>(
                        builder: (context, sessionProvider, child) {
                          final session = sessionProvider.currentSession;
                          if (session == null) return const SizedBox.shrink();
                          
                          return Container(
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.2),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Row(
                              children: [
                                Icon(Icons.point_of_sale, color: Colors.white, size: 16),
                                const SizedBox(width: 8),
                                Text(
                                  '${session.posConfigName} | ${session.cashRegisterName} | ${session.userName} (${session.userRole})',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 14,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                const Spacer(),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: session.state == 'open' ? Colors.green : Colors.orange,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Text(
                                    session.state.toUpperCase(),
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.all(16),
                  color: Colors.white,
                  child: TextField(
                    decoration: InputDecoration(
                      hintText: 'Search products...',
                      prefixIcon: const Icon(Icons.search),
                      suffixIcon: IconButton(
                        icon: const Icon(Icons.qr_code_scanner),
                        onPressed: _scanBarcode,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16),
                    ),
                    onChanged: (value) => setState(() => searchQuery = value),
                  ),
                ),
                Container(
                  height: 50, color: Colors.white,
                  child: Consumer<ProductProvider>(
                    builder: (context, provider, child) {
                      final categories = ['All', ...provider.categories];
                      return ListView.builder(
                        scrollDirection: Axis.horizontal,
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        itemCount: categories.length,
                        itemBuilder: (context, index) {
                          final category = categories[index];
                          final isSelected = selectedCategory == category;
                          return Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 4),
                            child: ChoiceChip(
                              label: Text(category),
                              selected: isSelected,
                              selectedColor: Theme.of(context).primaryColor,
                              labelStyle: TextStyle(
                                color: isSelected ? Colors.white : Colors.black87,
                                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                              ),
                              onSelected: (_) => setState(() => selectedCategory = category),
                            ),
                          );
                        },
                      );
                    },
                  ),
                ),
                Expanded(child: ProductGrid(category: selectedCategory, searchQuery: searchQuery)),
              ],
            ),
          ),
          const Expanded(flex: 4, child: CartPanel()),
        ],
      ),
    );
  }

  void _scanBarcode() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Barcode scanning not implemented yet')),
    );
  }
}
