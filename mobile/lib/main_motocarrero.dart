import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/config.dart';
import 'core/data/demo_data.dart';
import 'core/data/orders_repository.dart';
import 'motocarrero/app.dart';
import 'motocarrero/state/driver_session.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  final OrdersRepository orders =
      useApi
          ? ApiOrdersRepository(apiUrl)
          : MemoryOrdersRepository(seed: demoRequests());
  runApp(MotocarreroApp(session: DriverSession(prefs), orders: orders));
}
