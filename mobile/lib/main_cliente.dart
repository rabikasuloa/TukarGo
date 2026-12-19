import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'cliente/app.dart';
import 'cliente/state/session.dart';
import 'core/config.dart';
import 'core/data/catalog_repository.dart';
import 'core/data/orders_repository.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  final catalog = await CatalogRepository().load();
  final OrdersRepository orders =
      useApi ? ApiOrdersRepository(apiUrl) : MemoryOrdersRepository();
  runApp(ClienteApp(
    session: Session(prefs),
    catalog: catalog,
    orders: orders,
  ));
}
