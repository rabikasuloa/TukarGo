import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/data/orders_repository.dart';
import '../../core/format.dart';
import '../../core/models/order.dart';
import '../../core/theme.dart';
import '../../core/widgets/common.dart';
import '../rules.dart';
import '../state/session.dart';

class RequestsScreen extends StatefulWidget {
  const RequestsScreen({super.key});

  @override
  State<RequestsScreen> createState() => _RequestsScreenState();
}

class _RequestsScreenState extends State<RequestsScreen> {
  late final OrdersRepository _repo = context.read<OrdersRepository>();
  late final Stream<List<Order>> _stream = _repo.watchPublished();
  final Set<String> _justAccepted = {};
  String? _acceptingId;

  Future<void> _accept(Order order) async {
    final session = context.read<MotocarreroSession>();
    final profile = session.profile;
    if (profile == null) return;
    final messenger = ScaffoldMessenger.of(context);
    final tab = context.read<MotocarreroTab>();

    setState(() => _acceptingId = order.id);
    try {
      await _repo.setStatus(
        order.id,
        OrderStatus.accepted,
        driver: Driver(name: profile.name, plate: profile.plate),
      );
      await session.rememberAccepted(order.id);
      if (!mounted) return;
      setState(() {
        _justAccepted.add(order.id);
        _acceptingId = null;
      });
      tab.go(1);
      messenger.showSnackBar(
        SnackBar(content: Text('Solicitud aceptada: ${order.title}.')),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _acceptingId = null);
      messenger.showSnackBar(
        SnackBar(content: Text('No se pudo aceptar la solicitud: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final session = context.watch<MotocarreroSession>();
    final profile = session.profile;
    if (profile == null) return const SizedBox.shrink();

    return StreamBuilder<List<Order>>(
      stream: _stream,
      builder: (context, snap) {
        final published = snap.data;
        final available = published
            ?.where((o) =>
                o.status == OrderStatus.published &&
                !_justAccepted.contains(o.id))
            .toList();
        final fitting = available
            ?.where((o) => fitsCapacity(o, profile.capacityKg))
            .toList();
        final tooHeavy = (available?.length ?? 0) - (fitting?.length ?? 0);

        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
          children: [
            Row(
              children: [
                const Expanded(child: Text('Solicitudes', style: AppText.h1)),
                Text(
                  '${profile.plate} · ${kgText(profile.capacityKg)}',
                  style: AppText.small,
                ),
              ],
            ),
            const SizedBox(height: 14),
            _AvailabilityPanel(session: session),
            const SizedBox(height: 18),
            if (!session.available)
              const Panel(
                child: Row(
                  children: [
                    Icon(Icons.pause_circle_outline, color: AppColors.muted),
                    SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Está como no disponible. Active el interruptor para recibir solicitudes.',
                        style: AppText.muted,
                      ),
                    ),
                  ],
                ),
              )
            else if (published == null)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 40),
                child: Center(child: CircularProgressIndicator()),
              )
            else ...[
              SectionTitle(
                'Pedidos disponibles',
                trailing: '${fitting!.length} para su motocarro',
              ),
              if (fitting.isEmpty)
                const Panel(
                  child: Column(
                    children: [
                      Icon(Icons.inbox_outlined,
                          size: 40, color: AppColors.muted),
                      SizedBox(height: 10),
                      Text('No hay solicitudes por ahora', style: AppText.h2),
                      SizedBox(height: 4),
                      Text(
                        'Los pedidos nuevos aparecen aquí automáticamente.',
                        textAlign: TextAlign.center,
                        style: AppText.muted,
                      ),
                    ],
                  ),
                )
              else
                for (final o in fitting)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: _RequestCard(
                      order: o,
                      capacityKg: profile.capacityKg,
                      accepting: _acceptingId == o.id,
                      onAccept: () => _accept(o),
                    ),
                  ),
              if (tooHeavy > 0) ...[
                const SizedBox(height: 4),
                Text(
                  tooHeavy == 1
                      ? '1 pedido no aparece porque supera la capacidad de su motocarro.'
                      : '$tooHeavy pedidos no aparecen porque superan la capacidad de su motocarro.',
                  style: AppText.small,
                ),
              ],
            ],
          ],
        );
      },
    );
  }
}

class _AvailabilityPanel extends StatelessWidget {
  const _AvailabilityPanel({required this.session});

  final MotocarreroSession session;

  @override
  Widget build(BuildContext context) {
    final on = session.available;
    return Panel(
      color: on ? AppColors.greenSoft : AppColors.surface,
      borderColor: on ? AppColors.green : AppColors.line,
      padding: const EdgeInsets.fromLTRB(16, 10, 8, 10),
      child: Row(
        children: [
          Icon(
            on ? Icons.check_circle_outline : Icons.do_not_disturb_on_outlined,
            color: on ? AppColors.green : AppColors.muted,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  on ? 'Disponible' : 'No disponible',
                  style: AppText.bodyBold.copyWith(
                    color: on ? AppColors.green : AppColors.ink,
                  ),
                ),
                Text(
                  on ? 'Recibiendo solicitudes' : 'No recibirá solicitudes',
                  style: AppText.small,
                ),
              ],
            ),
          ),
          Switch(
            value: on,
            onChanged: session.setAvailable,
            activeTrackColor: AppColors.green,
          ),
        ],
      ),
    );
  }
}

class _RequestCard extends StatelessWidget {
  const _RequestCard({
    required this.order,
    required this.capacityKg,
    required this.accepting,
    required this.onAccept,
  });

  final Order order;
  final double capacityKg;
  final bool accepting;
  final VoidCallback onAccept;

  @override
  Widget build(BuildContext context) {
    return Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: Text(order.title, style: AppText.h2)),
              const SizedBox(width: 8),
              Tag(kindLabel(order.kind)),
            ],
          ),
          const SizedBox(height: 4),
          Text(order.summary, style: AppText.muted),
          const SizedBox(height: 12),
          _AddressLine(
              Icons.my_location_outlined, 'Recogida', order.pickupAddress),
          const SizedBox(height: 8),
          _AddressLine(Icons.place_outlined, 'Entrega', order.dropoffAddress),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _InfoChip(
                icon: Icons.scale_outlined,
                text: '${kgText(order.weightKg)} de ${kgText(capacityKg)}',
              ),
              _InfoChip(
                icon: Icons.payments_outlined,
                text: order.paymentMethod.isEmpty
                    ? 'Pago por acordar'
                    : order.paymentMethod,
              ),
            ],
          ),
          const Divider(height: 26),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(order.customerName, style: AppText.bodyBold),
                    Text(order.customerPhone, style: AppText.small),
                  ],
                ),
              ),
              Text(cop(order.total), style: AppText.h2),
            ],
          ),
          const SizedBox(height: 14),
          PrimaryButton(
            label: accepting ? 'Aceptando...' : 'Aceptar solicitud',
            icon: Icons.arrow_forward,
            onPressed: accepting ? null : onAccept,
          ),
        ],
      ),
    );
  }
}

class _AddressLine extends StatelessWidget {
  const _AddressLine(this.icon, this.label, this.text);

  final IconData icon;
  final String label;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 18, color: AppColors.muted),
        const SizedBox(width: 8),
        Expanded(
          child: Text.rich(
            TextSpan(children: [
              TextSpan(
                  text: '$label: ',
                  style: const TextStyle(fontWeight: FontWeight.w700)),
              TextSpan(text: text),
            ]),
            style: AppText.small.copyWith(color: AppColors.ink),
          ),
        ),
      ],
    );
  }
}

class _InfoChip extends StatelessWidget {
  const _InfoChip({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.bg,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.line),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: AppColors.muted),
          const SizedBox(width: 6),
          Text(
            text,
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}
