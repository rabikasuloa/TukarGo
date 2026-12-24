import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/data/orders_repository.dart';
import '../state/driver_feed.dart';
import '../state/driver_session.dart';
import 'earnings_screen.dart';
import 'trips_home.dart';
import 'vehicle_screen.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _tab = 0;
  late final DriverFeed _feed = DriverFeed(
    context.read<OrdersRepository>(),
    context.read<DriverSession>().driver!.plate,
  );

  @override
  void dispose() {
    _feed.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<DriverFeed>.value(
      value: _feed,
      child: Scaffold(
        body: SafeArea(
          child: IndexedStack(
            index: _tab,
            children: const [
              TripsHome(),
              EarningsScreen(),
              VehicleScreen(),
            ],
          ),
        ),
        bottomNavigationBar: NavigationBar(
          selectedIndex: _tab,
          onDestinationSelected: (i) => setState(() => _tab = i),
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.route_outlined),
              selectedIcon: Icon(Icons.route),
              label: 'Viajes',
            ),
            NavigationDestination(
              icon: Icon(Icons.payments_outlined),
              selectedIcon: Icon(Icons.payments),
              label: 'Ganancias',
            ),
            NavigationDestination(
              icon: Icon(Icons.two_wheeler_outlined),
              selectedIcon: Icon(Icons.two_wheeler),
              label: 'Motocarro',
            ),
          ],
        ),
      ),
    );
  }
}
