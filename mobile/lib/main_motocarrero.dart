import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/config.dart';
import 'core/data/orders_repository.dart';
import 'motocarrero/app.dart';
import 'motocarrero/state/session.dart';

/// App Motocarrero. Ejecutar: flutter run -t lib/main_motocarrero.dart
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  final OrdersRepository orders = useApi
      ? ApiOrdersRepository(apiUrl)
      : MemoryOrdersRepository(seedDemo: true);
  runApp(MotocarreroApp(
    session: MotocarreroSession(prefs),
    orders: orders,
  ));
}
