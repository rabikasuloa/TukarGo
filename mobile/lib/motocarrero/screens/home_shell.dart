import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme.dart';
import '../state/session.dart';
import 'profile_screen.dart';
import 'requests_screen.dart';
import 'trips_screen.dart';

class HomeShell extends StatelessWidget {
  const HomeShell({super.key});

  @override
  Widget build(BuildContext context) {
    final tab = context.watch<MotocarreroTab>();
    return Scaffold(
      body: SafeArea(
        child: IndexedStack(
          index: tab.index,
          children: const [
            RequestsScreen(),
            TripsScreen(),
            ProfileScreen(),
          ],
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: tab.index,
        onDestinationSelected: tab.go,
        backgroundColor: Colors.white,
        indicatorColor: AppColors.greenSoft,
        surfaceTintColor: Colors.transparent,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.assignment_outlined),
            selectedIcon: Icon(Icons.assignment, color: AppColors.green),
            label: 'Solicitudes',
          ),
          NavigationDestination(
            icon: Icon(Icons.local_shipping_outlined),
            selectedIcon: Icon(Icons.local_shipping, color: AppColors.green),
            label: 'Viajes',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person, color: AppColors.green),
            label: 'Perfil',
          ),
        ],
      ),
    );
  }
}
