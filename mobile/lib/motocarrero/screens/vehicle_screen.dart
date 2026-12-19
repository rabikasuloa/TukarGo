import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../cliente/widgets/common.dart';
import '../../core/theme.dart';
import '../state/driver_session.dart';

class VehicleScreen extends StatelessWidget {
  const VehicleScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final session = context.watch<DriverSession>();
    final driver = session.driver!;
    Widget row(String label, String value) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Row(
            children: [
              Expanded(child: Text(label, style: AppText.muted)),
              Flexible(
                child: Text(value, style: AppText.bodyBold, textAlign: TextAlign.end),
              ),
            ],
          ),
        );
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
      children: [
        const Text('Mi motocarro', style: AppText.h1),
        const SizedBox(height: 14),
        Panel(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          child: Column(
            children: [
              row('Conductor', driver.name),
              const Divider(height: 1),
              row('Placa', driver.plate),
              const Divider(height: 1),
              row('Celular', session.phone),
              const Divider(height: 1),
              row('Capacidad máxima', '550 kg'),
              const Divider(height: 1),
              row('Zona principal', 'Cartago y norte del Valle'),
            ],
          ),
        ),
        const SizedBox(height: 20),
        OutlinedButton.icon(
          onPressed: () => session.signOut(),
          icon: const Icon(Icons.logout, size: 18),
          label: const Text('Desconectarme'),
          style: OutlinedButton.styleFrom(
            foregroundColor: AppColors.danger,
            side: const BorderSide(color: AppColors.danger),
            minimumSize: const Size.fromHeight(50),
          ),
        ),
      ],
    );
  }
}
