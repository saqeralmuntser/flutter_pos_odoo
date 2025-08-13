import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../config/app_config.dart';
import '../errors/exceptions.dart';

class JsonRpcClient {
  static int _requestId = 0;

  static Future<dynamic> call({
    required String service,
    required String method,
    required Map<String, dynamic> args,
    String? sessionId,
  }) async {
    _requestId++;
    final body = {
      'jsonrpc': '2.0',
      'method': 'call',
      'params': {'service': service, 'method': method, 'args': args},
      'id': _requestId,
    };

    try {
      final headers = {'Content-Type': 'application/json'};
      if (sessionId != null) headers['Cookie'] = 'session_id=$sessionId';

      final response = await http.post(
        Uri.parse('${AppConfig.odooUrl}${AppConfig.jsonRpcEndpoint}'),
        headers: headers,
        body: json.encode(body),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['error'] != null) {
          throw ServerException(message: data['error']['message']);
        }
        return data['result'];
      } else {
        throw ServerException(message: 'Server error: ${response.statusCode}');
      }
    } catch (e) {
      if (e is ServerException) rethrow;
      throw ServerException(message: 'Network error: $e');
    }
  }

  static Future<Map<String, dynamic>> authenticate({
    required String database,
    required String username,
    required String password,
  }) async {
    final response = await call(
      service: 'common',
      method: 'authenticate',
      args: {
        'db': database,
        'login': username,
        'password': password,
        'base_location': AppConfig.odooUrl,
      },
    );
    return response as Map<String, dynamic>;
  }
}
