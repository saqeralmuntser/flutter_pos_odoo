import 'package:flutter/material.dart';
import '../presentation/screens/auth/login_screen.dart';
import '../presentation/screens/auth/session_screen.dart';
import '../presentation/screens/pos/pos_screen.dart';
import '../presentation/screens/payment/payment_screen.dart';
import '../presentation/screens/payment/receipt_screen.dart';
import '../presentation/screens/customer/customer_list_screen.dart';
import '../presentation/screens/customer/customer_form_screen.dart';
import '../presentation/screens/orders/order_list_screen.dart';
import '../presentation/screens/orders/order_detail_screen.dart';
import '../presentation/screens/settings/settings_screen.dart';

class Routes {
  static const String login = '/login';
  static const String session = '/session';
  static const String pos = '/pos';
  static const String payment = '/payment';
  static const String receipt = '/receipt';
  static const String customerList = '/customers';
  static const String customerForm = '/customer-form';
  static const String orderList = '/orders';
  static const String orderDetail = '/order-detail';
  static const String settingsRoute = '/settings';

  static Route<dynamic> generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case login:
        return MaterialPageRoute(builder: (_) => const LoginScreen());
      case session:
        return MaterialPageRoute(builder: (_) => const SessionScreen());
      case pos:
        return MaterialPageRoute(builder: (_) => const PosScreen());
      case payment:
        return MaterialPageRoute(builder: (_) => const PaymentScreen());
      case receipt:
        final args = settings.arguments as Map<String, dynamic>;
        return MaterialPageRoute(
          builder: (_) => ReceiptScreen(order: args['order']),
        );
      case customerList:
        return MaterialPageRoute(builder: (_) => const CustomerListScreen());
      case customerForm:
        return MaterialPageRoute(builder: (_) => const CustomerFormScreen());
      case orderList:
        return MaterialPageRoute(builder: (_) => const OrderListScreen());
      case orderDetail:
        final args = settings.arguments as Map<String, dynamic>;
        return MaterialPageRoute(
          builder: (_) => OrderDetailScreen(orderId: args['orderId']),
        );
      case settingsRoute:
        return MaterialPageRoute(builder: (_) => const SettingsScreen());
      default:
        return MaterialPageRoute(
          builder: (_) => Scaffold(
            body: Center(child: Text('No route defined for ${settings.name}')),
          ),
        );
    }
  }
}
