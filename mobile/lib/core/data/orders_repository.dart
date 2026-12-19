import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/order.dart';

abstract class OrdersRepository {
  /// Pedidos del cliente, más recientes primero. Emite de nuevo cuando cambian.
  Stream<List<Order>> watchForUser(String userId);

  /// Crea el pedido y devuelve el registro con su id definitivo.
  Future<Order> create(Order draft);

  /// Cambia el estado. Lo usa la app Motocarrero; en la app Cliente solo
  /// cancelar y los controles de demostración.
  Future<void> setStatus(String id, OrderStatus status, {Driver? driver});
}

/// Sin API: todo vive en memoria. Sirve para demostrar en un solo celular.
class MemoryOrdersRepository implements OrdersRepository {
  final List<Order> _orders = [];
  final StreamController<void> _changes = StreamController<void>.broadcast();
  int _seq = 0;

  static const _drivers = [
    Driver(name: 'Jhonatan Ruiz', plate: 'MTC-482'),
    Driver(name: 'Carlos Méndez', plate: 'MTC-319'),
    Driver(name: 'Andrés Gómez', plate: 'MTC-510'),
  ];

  List<Order> _forUser(String userId) =>
      _orders.where((o) => o.userId == userId).toList().reversed.toList();

  @override
  Stream<List<Order>> watchForUser(String userId) async* {
    yield _forUser(userId);
    await for (final _ in _changes.stream) {
      yield _forUser(userId);
    }
  }

  @override
  Future<Order> create(Order draft) async {
    final saved = draft.copyWith(id: 'ord-${++_seq}');
    _orders.add(saved);
    _changes.add(null);
    return saved;
  }

  @override
  Future<void> setStatus(String id, OrderStatus status, {Driver? driver}) async {
    final i = _orders.indexWhere((o) => o.id == id);
    if (i < 0) return;
    final current = _orders[i];
    final assigned = driver ??
        current.driver ??
        (status == OrderStatus.published || status == OrderStatus.cancelled
            ? null
            : _drivers[i % _drivers.length]);
    _orders[i] = current.copyWith(status: status, driver: assigned);
    _changes.add(null);
  }
}

/// Contra el Worker de Cloudflare (contrato en docs/ARCHITECTURE.md).
class ApiOrdersRepository implements OrdersRepository {
  ApiOrdersRepository(this.baseUrl, {http.Client? client})
      : _client = client ?? http.Client();

  final String baseUrl;
  final http.Client _client;

  static const _headers = {'Content-Type': 'application/json'};

  Future<List<Order>> _fetch(String userId) async {
    final res = await _client.get(
      Uri.parse('$baseUrl/orders?user_id=${Uri.encodeQueryComponent(userId)}'),
    );
    _check(res);
    return (jsonDecode(res.body) as List)
        .map((e) => Order.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  @override
  Stream<List<Order>> watchForUser(String userId) async* {
    while (true) {
      try {
        yield await _fetch(userId);
      } catch (_) {
        // Sin conexión: se conserva la lista anterior y se reintenta.
      }
      await Future<void>.delayed(const Duration(seconds: 5));
    }
  }

  @override
  Future<Order> create(Order draft) async {
    final res = await _client.post(
      Uri.parse('$baseUrl/orders'),
      headers: _headers,
      body: jsonEncode(draft.toJson()),
    );
    _check(res);
    return Order.fromJson(jsonDecode(res.body) as Map<String, dynamic>);
  }

  @override
  Future<void> setStatus(String id, OrderStatus status, {Driver? driver}) async {
    final res = await _client.patch(
      Uri.parse('$baseUrl/orders/$id/status'),
      headers: _headers,
      body: jsonEncode({'status': status.wire, 'driver': driver?.toJson()}),
    );
    _check(res);
  }

  void _check(http.Response res) {
    if (res.statusCode >= 400) {
      var msg = 'Error ${res.statusCode}';
      try {
        msg = (jsonDecode(res.body) as Map)['error'] as String? ?? msg;
      } catch (_) {}
      throw Exception(msg);
    }
  }
}
