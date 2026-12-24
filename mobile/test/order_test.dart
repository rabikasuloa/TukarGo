import 'package:flutter_test/flutter_test.dart';
import 'package:tukargo/core/models/order.dart';

void main() {
  test('Order sobrevive a toJson y fromJson', () {
    final order = Order(
      id: 'ord-1',
      userId: '3124567890',
      customerName: 'Carlos Pérez',
      customerPhone: '312 456 7890',
      kind: OrderKind.hardware,
      storeName: 'Ferretería El Constructor',
      items: const [
        OrderItem(
          productId: 'p1',
          name: 'Cemento Gris 50 kg',
          qty: 3,
          weightKg: 50,
          unitPrice: 32500,
        ),
      ],
      pickupAddress: 'Cra 5 # 12-40, Centro, Cartago',
      dropoffAddress: 'Calle 10 # 4-15, El Ciprés, Cartago',
      weightKg: 150,
      description: '',
      paymentMethod: 'Nequi',
      tip: 3000,
      subtotal: 97500,
      deliveryFee: 33000,
      handlingFee: 0,
      total: 133500,
      status: OrderStatus.accepted,
      driver: const Driver(name: 'Jhonatan Ruiz', plate: 'MTC-482'),
      createdAt: DateTime.utc(2026, 12, 19, 15, 30),
    );

    final back = Order.fromJson(order.toJson());

    expect(back.id, 'ord-1');
    expect(back.kind, OrderKind.hardware);
    expect(back.items.single.qty, 3);
    expect(back.status, OrderStatus.accepted);
    expect(back.driver?.plate, 'MTC-482');
    expect(back.total, 133500);
    expect(back.createdAt, order.createdAt);
  });

  test('los estados avanzan en orden y terminan en entregado', () {
    var s = OrderStatus.published;
    final seen = <OrderStatus>[s];
    while (s.next != null) {
      s = s.next!;
      seen.add(s);
    }
    expect(seen.last, OrderStatus.delivered);
    expect(seen.length, 5);
    expect(OrderStatus.cancelled.next, isNull);
  });

  test('un estado desconocido del API cae en published', () {
    expect(OrderStatus.fromWire('otro'), OrderStatus.published);
    expect(OrderStatus.fromWire('in_transit'), OrderStatus.inTransit);
  });
}
