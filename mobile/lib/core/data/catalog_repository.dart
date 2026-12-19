import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;

import '../models/catalog.dart';

/// Lee el catálogo desde assets/data/catalog.json (ver docs/CATALOGO.md).
class CatalogRepository {
  Future<Catalog> load() async {
    final raw = await rootBundle.loadString('assets/data/catalog.json');
    return Catalog.fromJson(jsonDecode(raw) as Map<String, dynamic>);
  }
}
