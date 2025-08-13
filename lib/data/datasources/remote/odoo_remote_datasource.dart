import '../../models/product_model.dart';
import '../../models/category_model.dart';
import '../../models/customer_model.dart';
import '../../models/session_model.dart';

class OdooRemoteDataSource {
  Future<List<ProductModel>> fetchProducts() async {
    // TODO: implement actual Odoo RPC calls
    return [];
  }

  Future<List<CategoryModel>> fetchCategories() async {
    return [];
  }

  Future<List<CustomerModel>> fetchCustomers() async {
    return [];
  }

  Future<List<SessionModel>> fetchSessions() async {
    return [];
  }

  Future<int> createOrder({
    required Map<String, dynamic> orderData,
    required List<Map<String, Object?>> lines,
    required List<Map<String, Object?>> payments,
  }) async {
    // Return fake Odoo ID
    return DateTime.now().millisecondsSinceEpoch;
  }
}
