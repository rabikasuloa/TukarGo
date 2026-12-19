import 'package:flutter_test/flutter_test.dart';
import 'package:tukargo/core/models/order.dart';
import 'package:tukargo/motocarrero/state/driver_rules.dart';

Order _order({
  required String id,
  required String payment,
  required int subtotal,
  required int delivery,
  OrderStatus status = OrderStatus.delivered,
  DateTime? createdAt,
}) =>
    Order(
      id: id,
      userId: '3105550101',
      customerName: 'Carlos Pérez',
      customerPhone: '3105550101',
      kind: OrderKind.hardware,
      items: const [],
      pickupAddress: 'Cra 5 # 12-40',
      dropoffAddress: 'Calle 12 # 5-30',
      weightKg: 100,
      description: '',
      paymentMethod: payment,
      tip: 0,
      subtotal: subtotal,
      deliveryFee: delivery,
      handlingFee: 0,
      total: subtotal + delivery,
      status: status,
      createdAt: createdAt ?? DateTime.now(),
    );

void main() {
  final now = DateTime.now();

  test('en efectivo el motocarrero cobra todo y debe girar los productos', () {
    final o = _order(id: 'a', payment: 'Efectivo contraentrega', subtotal: 135300, delivery: 35000);
    expect(o.cashToCollect, 170300);
    expect(o.owedToStore, 135300);
    expect(o.driverPay, 35000);
  });

  test('con pago anticipado no cobra ni debe nada', () {
    final o = _order(id: 'b', payment: 'Nequi', subtotal: 100000, delivery: 30000);
    expect(o.cashToCollect, 0);
    expect(o.owedToStore, 0);
    expect(o.driverPay, 30000);
  });

  test('el saldo suma el efectivo entregado y baja con los pagos', () {
    final mine = [
      _order(id: 'a', payment: 'Efectivo contraentrega', subtotal: 100000, delivery: 30000),
      _order(id: 'b', payment: 'Efectivo contraentrega', subtotal: 50000, delivery: 25000),
      _order(id: 'c', payment: 'Nequi', subtotal: 80000, delivery: 25000),
      _order(
        id: 'd',
        payment: 'Efectivo contraentrega',
        subtotal: 999999,
        delivery: 25000,
        status: OrderStatus.inTransit,
      ),
    ];
    final s = DriverStats.compute(mine, storedRank: DriverRank.verificado, paid: 0, now: now);
    expect(s.debt, 150000);
    expect(s.tripsToday, 3);
    expect(s.earningsToday, 30000 + 25000 + 25000);
    expect(
      DriverStats.compute(mine, storedRank: DriverRank.verificado, paid: 60000, now: now).debt,
      90000,
    );
    expect(
      DriverStats.compute(mine, storedRank: DriverRank.verificado, paid: 999999, now: now).debt,
      0,
    );
  });

  test('un rango nuevo no recibe efectivo y con saldo alto tampoco', () {
    final cash = _order(
      id: 'x',
      payment: 'Efectivo contraentrega',
      subtotal: 1000,
      delivery: 25000,
      status: OrderStatus.published,
    );
    final prepaid = _order(
      id: 'y',
      payment: 'Nequi',
      subtotal: 1000,
      delivery: 25000,
      status: OrderStatus.published,
    );
    final fresh = DriverStats.compute([], storedRank: DriverRank.nuevo, paid: 0, now: now);
    expect(fresh.canTake(cash), isFalse);
    expect(fresh.canTake(prepaid), isTrue);

    final verified = DriverStats.compute([], storedRank: DriverRank.verificado, paid: 0, now: now);
    expect(verified.canTake(cash), isTrue);

    final indebted = DriverStats.compute(
      [_order(id: 'z', payment: 'Efectivo contraentrega', subtotal: 140000, delivery: 25000)],
      storedRank: DriverRank.verificado,
      paid: 0,
      now: now,
    );
    expect(indebted.canTake(cash), isFalse);
    expect(indebted.canTake(prepaid), isTrue);

    final paused = DriverStats.compute(
      [_order(id: 'w', payment: 'Efectivo contraentrega', subtotal: 250000, delivery: 25000)],
      storedRank: DriverRank.veterano,
      paid: 0,
      now: now,
    );
    expect(paused.paused, isTrue);
    expect(paused.canTake(prepaid), isFalse);
  });

  test('el rango sube con las entregas pero no baja del guardado', () {
    expect(DriverRank.byTrips(15), DriverRank.nuevo);
    expect(DriverRank.byTrips(16), DriverRank.verificado);
    expect(DriverRank.byTrips(51), DriverRank.veterano);
    final s = DriverStats.compute([], storedRank: DriverRank.veterano, paid: 0, now: now);
    expect(s.rank, DriverRank.veterano);
  });
}
