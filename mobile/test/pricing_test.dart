import 'package:flutter_test/flutter_test.dart';
import 'package:tukargo/core/pricing.dart';

void main() {
  group('recargo por peso', () {
    test('tramos', () {
      expect(Pricing.weightSurcharge(100), 0);
      expect(Pricing.weightSurcharge(101), 8000);
      expect(Pricing.weightSurcharge(250), 8000);
      expect(Pricing.weightSurcharge(251), 15000);
      expect(Pricing.weightSurcharge(400), 15000);
      expect(Pricing.weightSurcharge(401), 22000);
    });
  });

  group('pedido de tienda', () {
    final cartago = Pricing.destinations.first;

    test('local cerca de la tienda con producto frágil', () {
      final q = Pricing.quoteStoreOrder(
        subtotal: 177500,
        weightKg: 74,
        storeDistanceKm: 1.2,
        destination: cartago,
        hasFragile: true,
      );
      expect(q.delivery, 25000);
      expect(q.handling, 8000);
      expect(q.total, 210500);
      expect(q.requiresPrepay, isFalse);
    });

    test('local suma distancia pasado 1,5 km', () {
      final q = Pricing.quoteStoreOrder(
        subtotal: 0,
        weightKg: 10,
        storeDistanceKm: 3.6,
        destination: cartago,
      );
      expect(q.distance, 7140);
    });

    test('otra ciudad usa su tarifa base', () {
      final pereira = Pricing.destinations.firstWhere((d) => d.id == 'pereira');
      final q = Pricing.quoteStoreOrder(
        subtotal: 0,
        weightKg: 10,
        storeDistanceKm: 5,
        destination: pereira,
      );
      expect(q.delivery, 120000);
    });

    test('otro destino cobra por kilómetro', () {
      final other = Pricing.destinations.firstWhere((d) => d.id == 'other');
      final q = Pricing.quoteStoreOrder(
        subtotal: 0,
        weightKg: 10,
        storeDistanceKm: 5,
        destination: other,
        customKm: 20,
      );
      expect(q.delivery, 25000 + 20 * Pricing.perKm);
    });

    test('pago anticipado solo por encima de 300.000', () {
      FeeBreakdown withSubtotal(int s) => Pricing.quoteStoreOrder(
            subtotal: s,
            weightKg: 10,
            storeDistanceKm: 1,
            destination: cartago,
          );
      expect(withSubtotal(275000).requiresPrepay, isFalse); // total 300.000
      expect(withSubtotal(275001).requiresPrepay, isTrue);
    });
  });

  test('trasteo: referencia por peso', () {
    expect(Pricing.quoteMove(weightKg: 60).total, 25000);
    expect(Pricing.quoteMove(weightKg: 300).total, 40000);
  });
}
