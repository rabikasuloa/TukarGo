import 'package:flutter_test/flutter_test.dart';
import 'package:tukargo/motocarrero/motocarrero_app.dart';

void main() {
  testWidgets('La app Motocarrero abre en la bandeja de solicitudes', (
    tester,
  ) async {
    await tester.pumpWidget(const MotocarreroApp());
    expect(find.text('TukarGo Motocarrero'), findsOneWidget);
    expect(find.text('Bandeja de solicitudes'), findsOneWidget);
  });
}
