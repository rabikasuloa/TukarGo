import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/order.dart';

abstract class OrdersRepository {
  /// Pedidos del cliente, más recientes primero. Emite de nuevo cuando cambian.
  Stream<List<Order>> watchForUser(String userId);

  /// Pedidos disponibles para que un motocarrero los acepte.
  Stream<List<Order>> watchPublished();

  /// Pedidos con los ids indicados (viajes aceptados por el motocarrero).
  Stream<List<Order>> watchByIds(List<String> ids);

  /// Crea el pedido y devuelve el registro con su id definitivo.
  Future<Order> create(Order draft);

  /// Cambia el estado y devuelve el pedido actualizado si el repositorio lo conoce.
  Future<Order?> setStatus(String id, OrderStatus status, {Driver? driver});
}

/// Sin API: todo vive en memoria. Sirve para demostrar en un solo celular.
class MemoryOrdersRepository implements OrdersRepository {
  MemoryOrdersRepository({bool seedDemo = false}) {
    if (seedDemo) _seedDemo();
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

  List<Order> _published() => _orders
      .where((o) => o.status == OrderStatus.published)
      .toList()
      .reversed
      .toList();

  @override
  Stream<List<Order>> watchForUser(String userId) async* {
    yield _forUser(userId);
    await for (final _ in _changes.stream) {
      yield _forUser(userId);
    }
  }

  @override
  Stream<List<Order>> watchPublished() async* {
    yield _published();
    await for (final _ in _changes.stream) {
      yield _published();
    }
  }

  @override
  Stream<List<Order>> watchByIds(List<String> ids) async* {
    List<Order> selected() =>
        _orders.where((o) => ids.contains(o.id)).toList().reversed.toList();
    yield selected();
    await for (final _ in _changes.stream) {
      yield selected();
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
  Future<Order?> setStatus(String id, OrderStatus status,
      {Driver? driver}) async {
    final i = _orders.indexWhere((o) => o.id == id);
    if (i < 0) return null;
    final current = _orders[i];
    final assigned = driver ??
        current.driver ??
        (status == OrderStatus.published || status == OrderStatus.cancelled
            ? null
            : _drivers[i % _drivers.length]);
    final updated = current.copyWith(status: status, driver: assigned);
    _orders[i] = updated;
    _changes.add(null);
    return updated;
  }

  void _seedDemo() {
    final now = DateTime.now();
    final demos = [
      Order(
        id: '',
        userId: '3124567890',
        customerName: 'Carlos Pérez',
        customerPhone: '312 456 7890',
        kind: OrderKind.hardware,
        storeName: 'Ferretería El Constructor',
        items: const [
          OrderItem(
            productId: 'f1-1',
            name: 'Cemento Gris 50 kg',
            qty: 2,
            weightKg: 50,
            unitPrice: 32500,
          ),
          OrderItem(
            productId: 'f1-4',
            name: 'Pintura Vinilo Blanco 5 Gal',
            qty: 1,
            weightKg: 24,
            unitPrice: 98000,
          ),
        ],
        pickupAddress: 'Cra 5 # 12-40, Centro, Cartago',
        dropoffAddress: 'Calle 10 # 4-15, El Ciprés, Cartago',
        weightKg: 124,
        description: '',
        paymentMethod: 'Efectivo contraentrega',
        tip: 3000,
        subtotal: 163000,
        deliveryFee: 33000,
        handlingFee: 8000,
        total: 207000,
        status: OrderStatus.published,
        createdAt: now.subtract(const Duration(minutes: 6)),
      ),
      Order(
        id: '',
        userId: '3115550198',
        customerName: 'Mónica Salazar',
        customerPhone: '311 555 0198',
        kind: OrderKind.furniture,
        storeName: 'Diseños & Salas El Parque',
        items: const [
          OrderItem(
            productId: 'm1-2',
            name: 'Base Cama Doble Madera',
            qty: 1,
            weightKg: 85,
            unitPrice: 620000,
          ),
        ],
        pickupAddress: 'Calle 14 # 8-62, El Parque, Cartago',
        dropoffAddress: 'Cra 3 # 22-18, Santa Lucía, Cartago',
        weightKg: 85,
        description: '',
        paymentMethod: 'Nequi',
        tip: 0,
        subtotal: 620000,
        deliveryFee: 36000,
        handlingFee: 8000,
        total: 664000,
        status: OrderStatus.published,
        createdAt: now.subtract(const Duration(minutes: 14)),
      ),
      Order(
        id: '',
        userId: '3167772044',
        customerName: 'Jorge Ramírez',
        customerPhone: '316 777 2044',
        kind: OrderKind.move,
        items: const [],
        pickupAddress: 'Calle 8 # 6-31, El Prado, Cartago',
        dropoffAddress: 'Cra 7 # 19-45, La Playa, Cartago',
        weightKg: 210,
        description:
            'Nevera pequeña, cama sencilla desarmada y 8 cajas de ropa y cocina.',
        paymentMethod: 'Efectivo contraentrega',
        tip: 5000,
        subtotal: 0,
        deliveryFee: 40000,
        handlingFee: 0,
        total: 45000,
        status: OrderStatus.published,
        createdAt: now.subtract(const Duration(minutes: 25)),
      ),
    ];
    for (final o in demos) {
      _orders.add(o.copyWith(id: 'demo-${++_seq}'));
    }
  }
}

/// Contra el Worker de Cloudflare (contrato en docs/ARCHITECTURE.md).
class ApiOrdersRepository implements OrdersRepository {
  ApiOrdersRepository(this.baseUrl, {http.Client? client})
      : _client = client ?? http.Client();

  final String baseUrl;
  final http.Client _client;

  static const _headers = {'Content-Type': 'application/json'};

  Future<List<Order>> _fetchList(String query) async {
    final res = await _client.get(Uri.parse('$baseUrl/orders$query'));
    _check(res);
    return (jsonDecode(res.body) as List)
        .map((e) => Order.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<Order> _fetchOne(String id) async {
    final res = await _client
        .get(Uri.parse('$baseUrl/orders/${Uri.encodeComponent(id)}'));
    _check(res);
    return Order.fromJson(jsonDecode(res.body) as Map<String, dynamic>);
  }

  @override
  Stream<List<Order>> watchForUser(String userId) async* {
    final query = '?user_id=${Uri.encodeQueryComponent(userId)}';
    while (true) {
      try {
        yield await _fetchList(query);
      } catch (_) {
        // Sin conexión: se conserva la lista anterior y se reintenta.
      }
      await Future<void>.delayed(const Duration(seconds: 5));
    }
  }

  @override
  Stream<List<Order>> watchPublished() async* {
    while (true) {
      try {
        yield await _fetchList('?status=published');
      } catch (_) {
        // Sin conexión: se conserva la lista anterior y se reintenta.
      }
      await Future<void>.delayed(const Duration(seconds: 5));
    }
  }

  @override
  Stream<List<Order>> watchByIds(List<String> ids) async* {
    final tracked = List<String>.from(ids);
    final known = <String, Order>{};
    while (true) {
      for (final id in tracked) {
        try {
          known[id] = await _fetchOne(id);
        } catch (_) {
          // Se conserva el último estado conocido de ese pedido.
        }
      }
      yield [
        for (final id in tracked)
          if (known[id] != null) known[id]!,
      ];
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
  Future<Order?> setStatus(String id, OrderStatus status,
      {Driver? driver}) async {
    final res = await _client.patch(
      Uri.parse('$baseUrl/orders/${Uri.encodeComponent(id)}/status'),
      headers: _headers,
      body: jsonEncode({'status': status.wire, 'driver': driver?.toJson()}),
    );
    _check(res);
    if (res.body.trim().isEmpty) return null;
    return Order.fromJson(jsonDecode(res.body) as Map<String, dynamic>);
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
