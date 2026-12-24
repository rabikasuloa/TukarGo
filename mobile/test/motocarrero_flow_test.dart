import 'package:flutter_test/flutter_test.dart';
import 'package:tukargo/core/data/demo_data.dart';
import 'package:tukargo/core/data/orders_repository.dart';
import 'package:tukargo/core/models/order.dart';

Order _draft() => Order(
      id: '',
      userId: '3105550101',
      customerName: 'Carlos Pérez',
      customerPhone: '3105550101',
      kind: OrderKind.move,
      items: const [],
      pickupAddress: 'Calle 12 # 5-30',
      dropoffAddress: 'Carrera 3 # 20-15',
      weightKg: 120,
      description: 'Nevera y cama',
      paymentMethod: 'Efectivo contraentrega',
      tip: 0,
      subtotal: 0,
      deliveryFee: 33000,
      handlingFee: 0,
      total: 33000,
      status: OrderStatus.published,
      createdAt: DateTime.utc(2026, 12, 19),
    );

void main() {
  _demoTests();
  const driver = Driver(name: 'Jhonatan Ruiz', plate: 'MTC-482');

  test('el pedido publicado aparece en la bandeja y sale al aceptarlo', () async {
    final repo = MemoryOrdersRepository();
    final order = await repo.create(_draft());
    expect((await repo.watchAvailable().first).map((o) => o.id), [order.id]);

    await repo.setStatus(order.id, OrderStatus.accepted, driver: driver);
    expect(await repo.watchAvailable().first, isEmpty);
    expect((await repo.watchForDriver('MTC-482').first).single.status, OrderStatus.accepted);
  });

  test('solo se entrega con el código del cliente', () async {
    final repo = MemoryOrdersRepository();
    final order = await repo.create(_draft());
    expect(order.deliveryCode, hasLength(4));
    await repo.setStatus(order.id, OrderStatus.accepted, driver: driver);
    await repo.setStatus(order.id, OrderStatus.pickingUp);
    await repo.setStatus(order.id, OrderStatus.inTransit);

    expect(
      () => repo.setStatus(order.id, OrderStatus.delivered, code: '0000x'),
      throwsException,
    );
    await repo.setStatus(order.id, OrderStatus.delivered, code: order.deliveryCode);
    final saved = (await repo.watchForUser('3105550101').first).single;
    expect(saved.status, OrderStatus.delivered);
  });
}

void _demoTests() {
  test('sin API la bandeja del motocarrero trae solicitudes de ejemplo', () async {
    final repo = MemoryOrdersRepository(seed: demoRequests());
    final available = await repo.watchAvailable().first;
    expect(available, hasLength(4));
    expect(available.every((o) => o.status == OrderStatus.published), isTrue);
  });

  test('en modo demostración el código es el mismo en los dos celulares', () async {
    final repo = MemoryOrdersRepository();
    final created = await repo.create(_draft());
    expect(created.deliveryCode, demoDeliveryCode);
    expect(demoRequests().first.deliveryCode, demoDeliveryCode);
  });
}
