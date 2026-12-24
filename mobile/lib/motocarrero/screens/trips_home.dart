import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../cliente/widgets/common.dart';
import '../../core/data/orders_repository.dart';
import '../../core/format.dart';
import '../../core/models/order.dart';
import '../../core/theme.dart';
import '../state/driver_feed.dart';
import '../state/driver_rules.dart';
import '../state/driver_session.dart';
import '../widgets/trip_widgets.dart';

/// Pestaña principal: ganancias del día, viaje en curso y solicitudes.
class TripsHome extends StatefulWidget {
  const TripsHome({super.key});

  @override
  State<TripsHome> createState() => _TripsHomeState();
}

class _TripsHomeState extends State<TripsHome> {
  String? _busy;

  Future<void> _run(Future<void> Function() action) async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      await action();
    } catch (e) {
      messenger.showSnackBar(SnackBar(
        content: Text(e.toString().replaceFirst('Exception: ', '')),
      ));
    }
  }

  Future<void> _accept(Order order) async {
    final repo = context.read<OrdersRepository>();
    final driver = context.read<DriverSession>().driver!;
    setState(() => _busy = order.id);
    await _run(() => repo.setStatus(order.id, OrderStatus.accepted, driver: driver));
    if (mounted) setState(() => _busy = null);
  }

  Future<void> _deliver(Order order) async {
    final repo = context.read<OrdersRepository>();
    final code = await showDialog<String>(
      context: context,
      builder: (_) => const CodeDialog(),
    );
    if (code == null) return;
    await _run(() => repo.setStatus(order.id, OrderStatus.delivered, code: code));
  }

  @override
  Widget build(BuildContext context) {
    final session = context.watch<DriverSession>();
    final feed = context.watch<DriverFeed>();
    final stats = driverStats(context);
    final repo = context.read<OrdersRepository>();
    final driver = session.driver!;
    final active = feed.active;
    final visible = feed.available.where(stats.canTake).toList();
    final hidden = feed.available.length - visible.length;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
      children: [
        _Header(
          name: driver.name,
          plate: driver.plate,
          online: session.online,
          onToggle: () => session.setOnline(!session.online),
        ),
        const SizedBox(height: 14),
        _EarningsStrip(stats: stats),
        const SizedBox(height: 16),
        if (active.isNotEmpty) ...[
          const Text('Viaje en curso', style: AppText.h1),
          const SizedBox(height: 12),
          for (final o in active)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: TripCard(
                order: o,
                onAdvance: () => _run(() => repo.setStatus(o.id, o.status.next!)),
                onDeliver: () => _deliver(o),
              ),
            ),
        ] else ...[
          if (!session.online)
            const _Notice(
              icon: Icons.power_settings_new,
              title: 'Está desconectado',
              text: 'Conéctese para ver las solicitudes de Cartago.',
            )
          else if (stats.paused)
            const _Notice(
              icon: Icons.pause_circle_outline,
              title: 'Cuenta pausada',
              text: 'Su saldo llegó al límite de \$250.000. Póngase al día en Ganancias.',
            )
          else ...[
            Row(
              children: [
                const Expanded(child: Text('Solicitudes cercanas', style: AppText.h1)),
                Tag('${visible.length}'),
              ],
            ),
            const SizedBox(height: 12),
            if (hidden > 0)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: _Notice(
                  icon: Icons.payments_outlined,
                  title: stats.rank.allowCash
                      ? 'Efectivo pausado por su saldo'
                      : 'Efectivo no disponible para su rango',
                  text: hidden == 1
                      ? 'Hay 1 solicitud pagada en efectivo que no puede tomar.'
                      : 'Hay $hidden solicitudes pagadas en efectivo que no puede tomar.',
                ),
              ),
            if (visible.isEmpty && hidden == 0)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 36),
                child: Column(
                  children: [
                    Icon(Icons.inbox_outlined, size: 40, color: AppColors.muted),
                    SizedBox(height: 12),
                    Text('No hay solicitudes por ahora', style: AppText.h2),
                    SizedBox(height: 4),
                    Text(
                      'Cuando un cliente publique un pedido aparecerá aquí.',
                      textAlign: TextAlign.center,
                      style: AppText.muted,
                    ),
                  ],
                ),
              ),
            for (final o in visible)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: RequestCard(
                  order: o,
                  enabled: true,
                  busy: _busy == o.id,
                  onAccept: () => _accept(o),
                ),
              ),
          ],
        ],
      ],
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({
    required this.name,
    required this.plate,
    required this.online,
    required this.onToggle,
  });

  final String name;
  final String plate;
  final bool online;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 48,
          height: 48,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: AppColors.navy,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            initials(name),
            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(name, style: AppText.bodyBold),
              Text('Motocarro $plate · 550 kg', style: AppText.small),
            ],
          ),
        ),
        InkWell(
          onTap: onToggle,
          borderRadius: BorderRadius.circular(20),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
            decoration: BoxDecoration(
              color: online ? AppColors.greenSoft : AppColors.bg,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: online ? AppColors.green : AppColors.line),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: online ? AppColors.green : AppColors.muted,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  online ? 'En línea' : 'Desconectado',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: online ? AppColors.green : AppColors.muted,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _EarningsStrip extends StatelessWidget {
  const _EarningsStrip({required this.stats});

  final DriverStats stats;

  @override
  Widget build(BuildContext context) {
    final debtColor = stats.paused
        ? AppColors.danger
        : stats.debt >= 140000
            ? AppColors.amberInk
            : AppColors.green;
    Widget cell(String label, String value, {Color color = AppColors.ink}) => Expanded(
          child: Column(
            children: [
              Text(label, style: AppText.small),
              const SizedBox(height: 4),
              Text(
                value,
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: color),
              ),
            ],
          ),
        );
    const divider = SizedBox(height: 32, child: VerticalDivider(width: 1, color: AppColors.line));
    return Panel(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
      child: Row(
        children: [
          cell('Ganancias hoy', cop(stats.earningsToday)),
          divider,
          cell('Saldo que debo', cop(stats.debt), color: debtColor),
          divider,
          cell('Viajes', '${stats.tripsToday}'),
        ],
      ),
    );
  }
}

class _Notice extends StatelessWidget {
  const _Notice({required this.icon, required this.title, required this.text});

  final IconData icon;
  final String title;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Panel(
      color: AppColors.amberSoft,
      borderColor: AppColors.amberSoft,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: AppColors.amberInk),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: AppText.bodyBold.copyWith(color: AppColors.amberInk)),
                const SizedBox(height: 2),
                Text(text, style: AppText.small.copyWith(color: AppColors.amberInk)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
