import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/data/orders_repository.dart';
import '../core/models/catalog.dart';
import '../core/theme.dart';
import 'screens/auth_screen.dart';
import 'screens/home_shell.dart';
import 'state/cart.dart';
import 'state/session.dart';

class ClienteApp extends StatelessWidget {
  const ClienteApp({
    super.key,
    required this.session,
    required this.catalog,
    required this.orders,
  });

  final Session session;
  final Catalog catalog;
  final OrdersRepository orders;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<Session>.value(value: session),
        Provider<Catalog>.value(value: catalog),
        Provider<OrdersRepository>.value(value: orders),
        ChangeNotifierProvider<Cart>(create: (_) => Cart()),
        ChangeNotifierProvider<ShellTab>(create: (_) => ShellTab()),
      ],
      child: MaterialApp(
        title: 'TukarGo',
        debugShowCheckedModeBanner: false,
        theme: buildTheme(),
        home: Consumer<Session>(
          builder: (_, s, __) => s.signedIn ? const HomeShell() : const AuthScreen(),
        ),
      ),
    );
  }
}
