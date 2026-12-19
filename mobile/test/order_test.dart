import 'package:flutter_test/flutter_test.dart';
import 'package:tukargo/models/order.dart';

void main() {
  test('Order.fromJson parsea la respuesta del API', () {
    final o = Order.fromJson({
      'id': 'abc',
      'pickup_address': 'A',
      'dropoff_address': 'B',
      'description': '',
      'status': 'picked_up',
      'created_at': '2026-12-19T08:00:00.000Z',
    });
    expect(o.statusLabel, 'Recogido');
    expect(o.createdAt.year, 2026);
  });
}
