import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/data/orders_repository.dart';
import '../core/theme.dart';
import 'screens/home_shell.dart';
import 'screens/login_screen.dart';
import 'state/driver_session.dart';

class MotocarreroApp extends StatelessWidget {
  const MotocarreroApp({super.key, required this.session, required this.orders});

  final DriverSession session;
  final OrdersRepository orders;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<DriverSession>.value(value: session),
        Provider<OrdersRepository>.value(value: orders),
      ],
      child: MaterialApp(
        title: 'TukarGo Motocarro',
        debugShowCheckedModeBanner: false,
        theme: buildTheme(),
        home: Consumer<DriverSession>(
          builder: (context, s, _) =>
              s.driver == null ? const LoginScreen() : const HomeShell(),
        ),
      ),
    );
  }
}
