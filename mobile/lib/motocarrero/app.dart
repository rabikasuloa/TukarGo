import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/data/orders_repository.dart';
import '../core/theme.dart';
import 'screens/auth_screen.dart';
import 'screens/home_shell.dart';
import 'state/session.dart';

class MotocarreroApp extends StatelessWidget {
  const MotocarreroApp({
    super.key,
    required this.session,
    required this.orders,
  });

  final MotocarreroSession session;
  final OrdersRepository orders;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<MotocarreroSession>.value(value: session),
        Provider<OrdersRepository>.value(value: orders),
        ChangeNotifierProvider<MotocarreroTab>(create: (_) => MotocarreroTab()),
      ],
      child: MaterialApp(
        title: 'TukarGo Motocarro',
        debugShowCheckedModeBanner: false,
        theme: buildTheme(),
        home: Consumer<MotocarreroSession>(
          builder: (_, s, __) =>
              s.signedIn ? const HomeShell() : const AuthScreen(),
        ),
      ),
    );
  }
}
