import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/order.dart';
import 'demo_data.dart';

abstract class OrdersRepository {
  /// Pedidos del cliente, más recientes primero. Emite de nuevo cuando cambian.
  Stream<List<Order>> watchForUser(String userId);

  /// Crea el pedido y devuelve el registro con su id definitivo.
  Future<Order> create(Order draft);

  /// Solicitudes publicadas que ningún motocarrero ha tomado. App Motocarrero.
  Stream<List<Order>> watchAvailable();

  /// Viajes de un motocarro, identificado por su placa. App Motocarrero.
  Stream<List<Order>> watchForDriver(String plate);

  /// Cambia el estado. Al aceptar se envía el conductor; al entregar, el código
  /// de 4 dígitos que le da el cliente.
  Future<void> setStatus(
    String id,
    OrderStatus status, {
    Driver? driver,
    String? code,
  });
}

/// Sin API: todo vive en memoria. Sirve para demostrar en un solo celular.
class MemoryOrdersRepository implements OrdersRepository {
  MemoryOrdersRepository({List<Order> seed = const []}) {
    _orders.addAll(seed);
  }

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

  List<Order> _available() =>
      _orders.where((o) => o.status == OrderStatus.published).toList().reversed.toList();

  List<Order> _forDriver(String plate) => _orders
      .where((o) => o.driver?.plate == plate)
      .toList()
      .reversed
      .toList();

  @override
  Stream<List<Order>> watchAvailable() async* {
    yield _available();
    await for (final _ in _changes.stream) {
      yield _available();
    }
  }

  @override
  Stream<List<Order>> watchForDriver(String plate) async* {
    yield _forDriver(plate);
    await for (final _ in _changes.stream) {
      yield _forDriver(plate);
    }
  }

  @override
  Future<Order> create(Order draft) async {
    final saved = draft.copyWith(id: 'ord-${++_seq}', deliveryCode: demoDeliveryCode);
    _orders.add(saved);
    _changes.add(null);
    return saved;
  }

  @override
  Future<void> setStatus(
    String id,
    OrderStatus status, {
    Driver? driver,
    String? code,
  }) async {
    final i = _orders.indexWhere((o) => o.id == id);
    if (i < 0) return;
    final current = _orders[i];
    if (status == OrderStatus.delivered && code?.trim() != current.deliveryCode) {
      throw Exception('Código de entrega incorrecto');
    }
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

  static const _pollEvery = Duration(seconds: 3);

  Future<List<Order>> _fetch(String query) async {
    final res = await _client.get(Uri.parse('$baseUrl/orders?$query'));
    _check(res);
    return (jsonDecode(res.body) as List)
        .map((e) => Order.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Stream<List<Order>> _poll(String query) async* {
    while (true) {
      try {
        yield await _fetch(query);
      } catch (_) {
        // Sin conexión: se conserva la lista anterior y se reintenta.
      }
      await Future<void>.delayed(_pollEvery);
    }
  }

  @override
  Stream<List<Order>> watchForUser(String userId) =>
      _poll('user_id=${Uri.encodeQueryComponent(userId)}');

  @override
  Stream<List<Order>> watchAvailable() => _poll('status=published');

  @override
  Stream<List<Order>> watchForDriver(String plate) =>
      _poll('driver_plate=${Uri.encodeQueryComponent(plate)}');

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
  Future<void> setStatus(
    String id,
    OrderStatus status, {
    Driver? driver,
    String? code,
  }) async {
    final res = await _client.patch(
      Uri.parse('$baseUrl/orders/$id/status'),
      headers: _headers,
      body: jsonEncode({
        'status': status.wire,
        'driver': driver?.toJson(),
        'code': code,
      }),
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
