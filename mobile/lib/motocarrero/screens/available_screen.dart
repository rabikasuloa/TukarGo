import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../cliente/widgets/common.dart';
import '../../core/data/orders_repository.dart';
import '../../core/format.dart';
import '../../core/models/order.dart';
import '../../core/theme.dart';
import '../state/driver_session.dart';

/// Bandeja de solicitudes publicadas.
class AvailableScreen extends StatefulWidget {
  const AvailableScreen({super.key, required this.onAccepted});

  final VoidCallback onAccepted;

  @override
  State<AvailableScreen> createState() => _AvailableScreenState();
}

class _AvailableScreenState extends State<AvailableScreen> {
  late final OrdersRepository _repo = context.read<OrdersRepository>();
  late final Stream<List<Order>> _stream = _repo.watchAvailable();
  String? _busy;

  Future<void> _accept(Order order) async {
    final driver = context.read<DriverSession>().driver!;
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _busy = order.id);
    try {
      await _repo.setStatus(order.id, OrderStatus.accepted, driver: driver);
      widget.onAccepted();
    } catch (e) {
      messenger.showSnackBar(SnackBar(
        content: Text(e.toString().replaceFirst('Exception: ', '')),
      ));
    } finally {
      if (mounted) setState(() => _busy = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<Order>>(
      stream: _stream,
      builder: (context, snap) {
        final orders = snap.data;
        if (orders == null) {
          return const Center(child: CircularProgressIndicator());
        }
        if (orders.isEmpty) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.all(32),
              child: Column(
                mainAxisSize: MainAxisSize.min,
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
          );
        }
        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
          children: [
            const Text('Solicitudes disponibles', style: AppText.h1),
            const SizedBox(height: 14),
            for (final o in orders)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: _RequestCard(
                  order: o,
                  busy: _busy == o.id,
                  onAccept: () => _accept(o),
                ),
              ),
          ],
        );
      },
    );
  }
}

class _RequestCard extends StatelessWidget {
  const _RequestCard({required this.order, required this.busy, required this.onAccept});

  final Order order;
  final bool busy;
  final VoidCallback onAccept;

  @override
  Widget build(BuildContext context) {
    final earnings = order.deliveryFee + order.tip;
    return Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: Text(order.title, style: AppText.h2)),
              Tag(kgText(order.weightKg)),
            ],
          ),
          const SizedBox(height: 4),
          Text(order.summary, style: AppText.muted, maxLines: 3, overflow: TextOverflow.ellipsis),
          const SizedBox(height: 12),
          InfoRow(Icons.my_location_outlined, 'Recoger en', order.pickupAddress),
          const SizedBox(height: 8),
          const InfoRow(
            Icons.place_outlined,
            'Entregar en',
            'Se muestra al recoger la carga',
          ),
          const Divider(height: 24),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(cop(earnings), style: AppText.h2),
                    Text('Domicilio y propina · ${order.paymentMethod}', style: AppText.small),
                  ],
                ),
              ),
              FilledButton(
                onPressed: busy ? null : onAccept,
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.green,
                  minimumSize: const Size(110, 48),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: busy
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                      )
                    : const Text('Aceptar'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class InfoRow extends StatelessWidget {
  const InfoRow(this.icon, this.label, this.text, {super.key});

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
              TextSpan(text: '$label: ', style: const TextStyle(fontWeight: FontWeight.w700)),
              TextSpan(text: text),
            ]),
            style: AppText.small.copyWith(color: AppColors.ink),
          ),
        ),
      ],
    );
  }
}
