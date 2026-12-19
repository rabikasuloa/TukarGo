import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../cliente/widgets/common.dart';
import '../../core/config.dart';
import '../../core/format.dart';
import '../../core/theme.dart';
import '../state/driver_feed.dart';
import '../state/driver_rules.dart';
import '../state/driver_session.dart';
import '../widgets/trip_widgets.dart';

/// Rango, saldo pendiente con la tienda e historial de entregas.
class EarningsScreen extends StatelessWidget {
  const EarningsScreen({super.key});

  Future<void> _pay(BuildContext context, int amount) async {
    final session = context.read<DriverSession>();
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Confirmar pago'),
        content: Text(
          'Se registrará un pago de ${cop(amount)} a TukarGo. '
          'En esta versión el pago es simulado y no mueve dinero.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Pagar'),
          ),
        ],
      ),
    );
    if (ok == true) await session.pay(amount);
  }

  @override
  Widget build(BuildContext context) {
    final session = context.watch<DriverSession>();
    final feed = context.watch<DriverFeed>();
    final stats = driverStats(context);
    final history = feed.delivered;
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
      children: [
        const Text('Su rango y su cuenta', style: AppText.h1),
        const SizedBox(height: 14),
        _RankCard(stats: stats, session: session),
        const SizedBox(height: 12),
        _DebtCard(
          stats: stats,
          onPartial: () => _pay(context, stats.debt < 30000 ? stats.debt : 30000),
          onFull: () => _pay(context, stats.debt),
        ),
        const SizedBox(height: 20),
        const Text('Entregas', style: AppText.h2),
        const SizedBox(height: 10),
        if (history.isEmpty)
          const Text('Aún no tiene entregas completadas.', style: AppText.muted),
        for (final o in history)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Panel(
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(o.title, style: AppText.bodyBold),
                        const SizedBox(height: 2),
                        Text(
                          '${o.dropoffAddress} · ${kgText(o.weightKg)}',
                          style: AppText.small,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(cop(o.driverPay), style: AppText.bodyBold),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

class _RankCard extends StatelessWidget {
  const _RankCard({required this.stats, required this.session});

  final DriverStats stats;
  final DriverSession session;

  @override
  Widget build(BuildContext context) {
    final rank = stats.rank;
    Widget stat(String label, String value) => Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: const TextStyle(fontSize: 12, color: Color(0xFFB8C4CE))),
              const SizedBox(height: 3),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
            ],
          ),
        );
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.navy,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Rango actual',
                      style: TextStyle(fontSize: 12, color: Color(0xFFB8C4CE)),
                    ),
                    Text(
                      rank.label,
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
              Tag(rank.badge, warn: !rank.allowCash),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              stat('Entregas', rank.trips),
              stat('Beneficio', rank.benefit),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            '${stats.tripsTotal} entregas completadas',
            style: const TextStyle(fontSize: 12, color: Color(0xFFB8C4CE)),
          ),
          if (demoControls) ...[
            const SizedBox(height: 14),
            const Text(
              'Simular rango (demostración)',
              style: TextStyle(fontSize: 12, color: Color(0xFFB8C4CE)),
            ),
            const SizedBox(height: 6),
            SegmentedButton<DriverRank>(
              showSelectedIcon: false,
              segments: [
                for (final r in DriverRank.values)
                  ButtonSegment(value: r, label: Text(r.label)),
              ],
              selected: {session.rank},
              onSelectionChanged: (s) => session.setRank(s.first),
              style: ButtonStyle(
                backgroundColor: WidgetStateProperty.resolveWith(
                  (s) => s.contains(WidgetState.selected) ? Colors.white : Colors.transparent,
                ),
                foregroundColor: WidgetStateProperty.resolveWith(
                  (s) => s.contains(WidgetState.selected) ? AppColors.navy : Colors.white,
                ),
                side: const WidgetStatePropertyAll(BorderSide(color: Color(0xFF3A5068))),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _DebtCard extends StatelessWidget {
  const _DebtCard({required this.stats, required this.onPartial, required this.onFull});

  final DriverStats stats;
  final VoidCallback onPartial;
  final VoidCallback onFull;

  @override
  Widget build(BuildContext context) {
    final debt = stats.debt;
    final Color color;
    final String pill;
    if (stats.paused) {
      color = AppColors.danger;
      pill = 'Límite';
    } else if (debt >= cashDebtLimit) {
      color = AppColors.amberInk;
      pill = 'Sin efectivo';
    } else {
      color = AppColors.green;
      pill = 'Al día';
    }
    final fill = (debt / totalDebtLimit).clamp(0.0, 1.0);
    const tick = cashDebtLimit / totalDebtLimit;
    return Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Saldo que debo', style: AppText.small),
                    Text(
                      cop(debt),
                      style: TextStyle(fontSize: 26, fontWeight: FontWeight.w800, color: color),
                    ),
                  ],
                ),
              ),
              Tag(pill, warn: debt >= cashDebtLimit),
            ],
          ),
          const SizedBox(height: 4),
          const Text(
            'Es lo que cobró en efectivo por los productos y debe girar a las tiendas.',
            style: AppText.small,
          ),
          const SizedBox(height: 14),
          LayoutBuilder(
            builder: (context, c) => SizedBox(
              height: 14,
              child: Stack(
                children: [
                  Container(
                    decoration: BoxDecoration(
                      color: AppColors.line,
                      borderRadius: BorderRadius.circular(7),
                    ),
                  ),
                  FractionallySizedBox(
                    widthFactor: fill,
                    child: Container(
                      decoration: BoxDecoration(
                        color: color,
                        borderRadius: BorderRadius.circular(7),
                      ),
                    ),
                  ),
                  Positioned(
                    left: c.maxWidth * tick,
                    top: 0,
                    bottom: 0,
                    child: Container(width: 2, color: AppColors.ink),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 6),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(cop(0), style: AppText.small),
              Text('${cop(cashDebtLimit)} sin efectivo', style: AppText.small),
              Text(cop(totalDebtLimit), style: AppText.small),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: debt > 0 ? onPartial : null,
                  style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(46)),
                  child: Text('Abonar ${cop(debt < 30000 ? debt : 30000)}'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: FilledButton(
                  onPressed: debt > 0 ? onFull : null,
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.green,
                    minimumSize: const Size.fromHeight(46),
                  ),
                  child: const Text('Ponerse al día'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
