import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/order.dart';

/// URL del API; se puede sobreescribir en build:
/// flutter run --dart-define=API_URL=`https://tukargo-api.<tu-subdominio>.workers.dev`
const String apiUrl = String.fromEnvironment(
  'API_URL',
  defaultValue:
      'http://10.0.2.2:8787', // wrangler dev desde el emulador Android
);

class ApiClient {
  ApiClient({http.Client? client, String? baseUrl})
      : _client = client ?? http.Client(),
        _base = baseUrl ?? apiUrl;

  final http.Client _client;
  final String _base;

  Future<List<Order>> listOrders() async {
    final res = await _client.get(Uri.parse('$_base/orders'));
    _check(res);
    return (jsonDecode(res.body) as List)
        .map((e) => Order.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<Order> createOrder({
    required String pickup,
    required String dropoff,
    String description = '',
  }) async {
    final res = await _client.post(
      Uri.parse('$_base/orders'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'pickup_address': pickup,
        'dropoff_address': dropoff,
        'description': description,
      }),
    );
    _check(res);
    return Order.fromJson(jsonDecode(res.body) as Map<String, dynamic>);
  }

  Future<Order> updateStatus(String id, String status) async {
    final res = await _client.patch(
      Uri.parse('$_base/orders/$id/status'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'status': status}),
    );
    _check(res);
    return Order.fromJson(jsonDecode(res.body) as Map<String, dynamic>);
  }

  void _check(http.Response res) {
    if (res.statusCode >= 400) {
      String msg = 'Error ${res.statusCode}';
      try {
        msg = (jsonDecode(res.body) as Map)['error'] as String? ?? msg;
      } catch (_) {}
      throw Exception(msg);
    }
  }
}
