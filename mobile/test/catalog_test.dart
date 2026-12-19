import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:tukargo/core/models/catalog.dart';

/// Valida assets/data/catalog.json: si alguien edita el catálogo a mano y
/// se equivoca, esta prueba dice dónde.
void main() {
  final raw = File('assets/data/catalog.json').readAsStringSync();
  final catalog = Catalog.fromJson(jsonDecode(raw) as Map<String, dynamic>);

  test('hay tiendas de ferretería y mueblería con productos', () {
    expect(catalog.byKind(StoreKind.hardware), isNotEmpty);
    expect(catalog.byKind(StoreKind.furniture), isNotEmpty);
    for (final s in catalog.stores) {
      expect(s.products, isNotEmpty, reason: 'La tienda ${s.name} no tiene productos');
    }
  });

  test('ids únicos', () {
    final ids = <String>{};
    for (final s in catalog.stores) {
      expect(ids.add(s.id), isTrue, reason: 'id repetido: ${s.id}');
      for (final p in s.products) {
        expect(ids.add(p.id), isTrue, reason: 'id repetido: ${p.id}');
      }
    }
  });

  test('pesos y precios válidos', () {
    for (final s in catalog.stores) {
      for (final p in s.products) {
        expect(p.weightKg, greaterThan(0), reason: '${p.name}: peso');
        expect(p.weightKg, lessThanOrEqualTo(550), reason: '${p.name}: no cabe en un motocarro');
        expect(p.price, greaterThan(0), reason: '${p.name}: precio');
      }
    }
  });

  test('las imágenes referenciadas existen', () {
    for (final s in catalog.stores) {
      final paths = [s.image, ...s.products.map((p) => p.image)].whereType<String>();
      for (final path in paths) {
        expect(File(path).existsSync(), isTrue, reason: 'Falta la imagen $path');
      }
    }
  });
}
