import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/session_provider.dart';
import '../../../config/routes.dart';
import '../../../config/theme.dart';

class SessionScreen extends StatefulWidget {
  const SessionScreen({super.key});

  @override
  State<SessionScreen> createState() => _SessionScreenState();
}

class _SessionScreenState extends State<SessionScreen> {
  String? selectedConfig;
  String? selectedCashRegister;
  String? selectedUser;
  bool _isLoading = false;
  final _formKey = GlobalKey<FormState>();

  // Mock data - in real app, this would come from Odoo API
  final List<Map<String, dynamic>> _posConfigs = [
    {'id': '1', 'name': 'Main Store POS', 'location': 'Ground Floor'},
    {'id': '2', 'name': 'Express Checkout', 'location': 'First Floor'},
    {'id': '3', 'name': 'VIP Lounge POS', 'location': 'Second Floor'},
    {'id': '4', 'name': 'Drive-through POS', 'location': 'Parking Level'},
  ];

  final List<Map<String, dynamic>> _cashRegisters = [
    {'id': '1', 'name': 'Cash Register 1', 'balance': '1000.00'},
    {'id': '2', 'name': 'Cash Register 2', 'balance': '1500.00'},
    {'id': '3', 'name': 'Cash Register 3', 'balance': '800.00'},
  ];

  final List<Map<String, dynamic>> _users = [
    {'id': '1', 'name': 'Ahmed Al-Rashid', 'role': 'Cashier'},
    {'id': '2', 'name': 'Fatima Hassan', 'role': 'Senior Cashier'},
    {'id': '3', 'name': 'Omar Khalil', 'role': 'Manager'},
  ];

  @override
  void initState() {
    super.initState();
    // Auto-select first options
    if (_posConfigs.isNotEmpty) selectedConfig = _posConfigs.first['id'];
    if (_cashRegisters.isNotEmpty) selectedCashRegister = _cashRegisters.first['id'];
    if (_users.isNotEmpty) selectedUser = _users.first['id'];
  }

  Future<void> _startSession() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final sessionProvider = context.read<SessionProvider>();
      
      // Get selected configuration details
      final selectedPosConfig = _posConfigs.firstWhere((c) => c['id'] == selectedConfig);
      final selectedRegister = _cashRegisters.firstWhere((r) => r['id'] == selectedCashRegister);
      final selectedUserData = _users.firstWhere((u) => u['id'] == selectedUser);
      
      // Start the session
      final success = await sessionProvider.startSession(
        posConfigId: selectedPosConfig['id'],
        posConfigName: selectedPosConfig['name'],
        cashRegisterId: selectedRegister['id'],
        cashRegisterName: selectedRegister['name'],
        userId: selectedUserData['id'],
        userName: selectedUserData['name'],
        userRole: selectedUserData['role'],
        cashRegisterBalanceStart: double.tryParse(selectedRegister['balance']),
      );

      if (success && mounted) {
        // Navigate to POS screen with session info
        Navigator.pushReplacementNamed(context, Routes.pos);
      } else if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to start session: ${sessionProvider.error ?? 'Unknown error'}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error starting session: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.lightTheme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text('POS Session Configuration'),
        backgroundColor: AppTheme.primaryColor,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header Section
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: AppTheme.primaryColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppTheme.primaryColor.withOpacity(0.3)),
                ),
                child: Column(
                  children: [
                    Icon(
                      Icons.point_of_sale,
                      size: 48,
                      color: AppTheme.primaryColor,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Configure Your POS Session',
                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: AppTheme.primaryColor,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Select your POS configuration, cash register, and user before starting the session',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Colors.grey[600],
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 32),

              // POS Configuration Selection
              _buildSectionTitle('POS Configuration'),
              const SizedBox(height: 16),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.grey.shade300),
                ),
                child: DropdownButtonFormField<String>(
                  value: selectedConfig,
                  decoration: const InputDecoration(
                    labelText: 'Select POS Configuration',
                    border: OutlineInputBorder(),
                    contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  ),
                  items: _posConfigs.map((config) {
                    return DropdownMenuItem<String>(
                      value: config['id'],
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            config['name'],
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          Text(
                            config['location'],
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey[600],
                            ),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                  onChanged: (value) => setState(() => selectedConfig = value),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please select a POS configuration';
                    }
                    return null;
                  },
                ),
              ),
              const SizedBox(height: 24),

              // Cash Register Selection
              _buildSectionTitle('Cash Register'),
              const SizedBox(height: 16),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.grey.shade300),
                ),
                child: DropdownButtonFormField<String>(
                  value: selectedCashRegister,
                  decoration: const InputDecoration(
                    labelText: 'Select Cash Register',
                    border: OutlineInputBorder(),
                    contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  ),
                  items: _cashRegisters.map((register) {
                    return DropdownMenuItem<String>(
                      value: register['id'],
                      child: Row(
                        children: [
                          Icon(Icons.account_balance_wallet, color: AppTheme.primaryColor),
                          const SizedBox(width: 12),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                register['name'],
                                style: const TextStyle(fontWeight: FontWeight.bold),
                              ),
                              Text(
                                'Balance: \$${register['balance']}',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey[600],
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                  onChanged: (value) => setState(() => selectedCashRegister = value),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please select a cash register';
                    }
                    return null;
                  },
                ),
              ),
              const SizedBox(height: 24),

              // User Selection
              _buildSectionTitle('User'),
              const SizedBox(height: 16),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.grey.shade300),
                ),
                child: DropdownButtonFormField<String>(
                  value: selectedUser,
                  decoration: const InputDecoration(
                    labelText: 'Select User',
                    border: OutlineInputBorder(),
                    contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  ),
                  items: _users.map((user) {
                    return DropdownMenuItem<String>(
                      value: user['id'],
                      child: Row(
                        children: [
                          CircleAvatar(
                            backgroundColor: AppTheme.primaryColor,
                            child: Text(
                              user['name'].split(' ').map((n) => n[0]).join(''),
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                user['name'],
                                style: const TextStyle(fontWeight: FontWeight.bold),
                              ),
                              Text(
                                user['role'],
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey[600],
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                  onChanged: (value) => setState(() => selectedUser = value),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please select a user';
                    }
                    return null;
                  },
                ),
              ),
              const SizedBox(height: 32),

              // Action Buttons
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: _isLoading ? null : () {
                        Navigator.pop(context);
                      },
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: const Text(
                        'Back to Login',
                        style: TextStyle(fontSize: 16),
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    flex: 2,
                    child: ElevatedButton(
                      onPressed: _isLoading ? null : _startSession,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.primaryColor,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: _isLoading
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                              ),
                            )
                          : const Text(
                              'Start POS Session',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: Theme.of(context).textTheme.titleLarge?.copyWith(
        fontWeight: FontWeight.bold,
        color: AppTheme.primaryColor,
      ),
    );
  }
}
