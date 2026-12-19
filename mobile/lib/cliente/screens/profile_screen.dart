import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/format.dart';
import '../../core/pricing.dart';
import '../../core/theme.dart';
import '../state/session.dart';
import '../widgets/common.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = context.watch<Session>().user!;
    Widget row(IconData icon, String label, String value) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, size: 20, color: AppColors.muted),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(label, style: AppText.small),
                    Text(value, style: AppText.bodyBold),
                  ],
                ),
              ),
            ],
          ),
        );

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
      children: [
        Row(
          children: [
            Container(
              width: 56,
              height: 56,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: AppColors.navy,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Text(
                initials(user.name),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(user.name, style: AppText.h1.copyWith(fontSize: 20)),
                  Text('${user.city}, Colombia', style: AppText.muted),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),
        Panel(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          child: Column(
            children: [
              row(Icons.phone_outlined, 'Celular', user.phone),
              const Divider(height: 1),
              row(Icons.place_outlined, 'Dirección habitual', user.address),
              const Divider(height: 1),
              row(Icons.payments_outlined, 'Formas de pago', 'Efectivo, Nequi, Daviplata y tarjeta'),
              const Divider(height: 1),
              row(Icons.local_shipping_outlined, 'Capacidad del motocarro', 'Hasta ${Pricing.maxWeightKg} kg'),
            ],
          ),
        ),
        const SizedBox(height: 16),
        OutlinedButton(
          onPressed: () => showAddressSheet(context),
          style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(48)),
          child: const Text('Cambiar dirección'),
        ),
        const SizedBox(height: 10),
        OutlinedButton(
          onPressed: () => context.read<Session>().signOut(),
          style: OutlinedButton.styleFrom(
            minimumSize: const Size.fromHeight(48),
            foregroundColor: AppColors.danger,
          ),
          child: const Text('Cerrar sesión'),
        ),
      ],
    );
  }
}
