import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tukargo/core/data/orders_repository.dart';
import 'package:tukargo/core/models/order.dart';
import 'package:tukargo/motocarrero/app.dart';
import 'package:tukargo/motocarrero/rules.dart';
import 'package:tukargo/motocarrero/state/session.dart';

Order _order({
  String id = 'ord-1',
  double weightKg = 100,
  OrderStatus status = OrderStatus.published,
  Driver? driver,
}) =>
    Order(
      id: id,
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
      ],
      pickupAddress: 'Cra 5 # 12-40, Centro, Cartago',
      dropoffAddress: 'Calle 10 # 4-15, El Ciprés, Cartago',
      weightKg: weightKg,
      description: '',
      paymentMethod: 'Efectivo contraentrega',
      tip: 0,
      subtotal: 65000,
      deliveryFee: 25000,
      handlingFee: 0,
      total: 90000,
      status: status,
      driver: driver,
      createdAt: DateTime.utc(2026, 12, 19, 15, 30),
    );

void main() {
  group('reglas del motocarrero', () {
    test('solo recibe pedidos que quepan en su capacidad', () {
      expect(fitsCapacity(_order(weightKg: 550), 550), isTrue);
      expect(fitsCapacity(_order(weightKg: 551), 550), isFalse);
      expect(fitsCapacity(_order(weightKg: 100), 80), isFalse);
      expect(fitsCapacity(_order(weightKg: 100), 350), isTrue);
    });

    test('el botón principal sigue el orden de los estados', () {
      expect(nextActionLabel(OrderStatus.accepted), 'Iniciar recogida');
      expect(nextActionLabel(OrderStatus.pickingUp), 'Salir a entregar');
      expect(nextActionLabel(OrderStatus.inTransit), 'Marcar como entregada');
      expect(nextActionLabel(OrderStatus.published), isNull);
      expect(nextActionLabel(OrderStatus.delivered), isNull);
      expect(nextActionLabel(OrderStatus.cancelled), isNull);
    });

    test('etiquetas de servicio', () {
      expect(kindLabel(OrderKind.hardware), 'Ferretería');
      expect(kindLabel(OrderKind.furniture), 'Mueblería');
      expect(kindLabel(OrderKind.move), 'Trasteo');
    });
  });

  group('repositorio en memoria', () {
    test('publica solicitudes de ejemplo y permite aceptarlas', () async {
      final repo = MemoryOrdersRepository(seedDemo: true);
      final published = await repo.watchPublished().first;
      expect(published, hasLength(3));
      expect(published.every((o) => o.status == OrderStatus.published), isTrue);

      final first = published.first;
      const driver = Driver(name: 'Jhonatan Ruiz', plate: 'MTC-482');
      final accepted = await repo.setStatus(
        first.id,
        OrderStatus.accepted,
        driver: driver,
      );
      expect(accepted?.status, OrderStatus.accepted);
      expect(accepted?.driver?.plate, 'MTC-482');

      final remaining = await repo.watchPublished().first;
      expect(remaining.any((o) => o.id == first.id), isFalse);

      final tracked = await repo.watchByIds([first.id]).first;
      expect(tracked.single.status, OrderStatus.accepted);
      expect(tracked.single.driver?.name, 'Jhonatan Ruiz');
    });

    test('avanza los estados en orden', () async {
      final repo = MemoryOrdersRepository(seedDemo: true);
      final order = (await repo.watchPublished().first).first;
      await repo.setStatus(order.id, OrderStatus.accepted,
          driver: const Driver(name: 'Jhonatan Ruiz', plate: 'MTC-482'));

      for (final next in [
        OrderStatus.pickingUp,
        OrderStatus.inTransit,
        OrderStatus.delivered,
      ]) {
        final updated = await repo.setStatus(order.id, next);
        expect(updated?.status, next);
      }

      final published = await repo.watchPublished().first;
      expect(published.any((o) => o.id == order.id), isFalse);
      final tracked = await repo.watchByIds([order.id]).first;
      expect(tracked.single.status, OrderStatus.delivered);
    });

    test('no asigna conductor a un pedido que no existe', () async {
      final repo = MemoryOrdersRepository(seedDemo: true);
      expect(await repo.setStatus('no-existe', OrderStatus.accepted), isNull);
    });
  });

  group('sesión del motocarrero', () {
    setUp(() => SharedPreferences.setMockInitialValues({}));

    test('registra, cierra sesión e ingresa con el celular', () async {
      final prefs = await SharedPreferences.getInstance();
      final session = MotocarreroSession(prefs);
      expect(session.signedIn, isFalse);

      await session.register(const DriverProfile(
        name: 'Jhonatan Ruiz',
        phone: '315 482 1930',
        plate: 'MTC-482',
        capacityKg: 550,
      ));
      expect(session.signedIn, isTrue);
      expect(session.available, isTrue);

      await session.setAvailable(false);
      expect(session.available, isFalse);

      await session.rememberAccepted('ord-1');
      await session.rememberAccepted('ord-1');
      expect(session.acceptedIds, ['ord-1']);

      await session.signOut();
      expect(session.signedIn, isFalse);
      expect(await session.signIn('3000000000'), isNotNull);
      expect(await session.signIn('315 482 1930'), isNull);
      expect(session.signedIn, isTrue);
    });
  });

  testWidgets('la app muestra la bandeja con solicitudes de ejemplo',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    await tester.pumpWidget(MotocarreroApp(
      session: MotocarreroSession(prefs),
      orders: MemoryOrdersRepository(seedDemo: true),
    ));

    await tester.tap(find.text('Usar cuenta de ejemplo'));
    await tester.pumpAndSettle();

    expect(find.text('Pedidos disponibles'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Ferretería El Constructor'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Ferretería El Constructor'), findsOneWidget);
    expect(find.text('Aceptar solicitud'), findsWidgets);
  });
}
