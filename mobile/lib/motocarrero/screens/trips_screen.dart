import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../cliente/widgets/common.dart';
import '../../core/data/orders_repository.dart';
import '../../core/format.dart';
import '../../core/models/order.dart';
import '../../core/theme.dart';
import '../state/driver_session.dart';
import 'available_screen.dart' show InfoRow;

/// Viajes del motocarrero: el activo arriba y el historial debajo.
class TripsScreen extends StatefulWidget {
  const TripsScreen({super.key});

  @override
  State<TripsScreen> createState() => _TripsScreenState();
}

class _TripsScreenState extends State<TripsScreen> {
  late final OrdersRepository _repo = context.read<OrdersRepository>();
  late final Stream<List<Order>> _stream =
      _repo.watchForDriver(context.read<DriverSession>().driver!.plate);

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

  Future<void> _deliver(Order order) async {
    final code = await showDialog<String>(
      context: context,
      builder: (_) => const _CodeDialog(),
    );
    if (code == null) return;
    await _run(() => _repo.setStatus(order.id, OrderStatus.delivered, code: code));
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<Order>>(
      stream: _stream,
      builder: (context, snap) {
        final all = snap.data;
        if (all == null) {
          return const Center(child: CircularProgressIndicator());
        }
        final active = all.where((o) => o.status.isActive).toList();
        final done = all.where((o) => !o.status.isActive).toList();
        if (all.isEmpty) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.all(32),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.local_shipping_outlined, size: 40, color: AppColors.muted),
                  SizedBox(height: 12),
                  Text('Aún no tiene viajes', style: AppText.h2),
                  SizedBox(height: 4),
                  Text(
                    'Acepte una solicitud para empezar.',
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
            if (active.isNotEmpty) ...[
              const Text('Viaje en curso', style: AppText.h1),
              const SizedBox(height: 14),
              for (final o in active)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: _TripCard(
                    order: o,
                    onAdvance: () => _run(
                      () => _repo.setStatus(o.id, o.status.next!),
                    ),
                    onDeliver: () => _deliver(o),
                  ),
                ),
            ],
            if (done.isNotEmpty) ...[
              const SizedBox(height: 8),
              const Text('Historial', style: AppText.h1),
              const SizedBox(height: 14),
              for (final o in done)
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
                              Text(o.dropoffAddress, style: AppText.small),
                            ],
                          ),
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(cop(o.deliveryFee + o.tip), style: AppText.bodyBold),
                            Tag(o.status.label, warn: o.status == OrderStatus.cancelled),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ],
        );
      },
    );
  }
}

class _TripCard extends StatelessWidget {
  const _TripCard({required this.order, required this.onAdvance, required this.onDeliver});

  final Order order;
  final VoidCallback onAdvance;
  final VoidCallback onDeliver;

  @override
  Widget build(BuildContext context) {
    final status = order.status;
    final reveal = status == OrderStatus.inTransit;
    final String action;
    switch (status) {
      case OrderStatus.accepted:
        action = 'Llegué a recoger';
      case OrderStatus.pickingUp:
        action = 'Ya tengo la carga';
      default:
        action = 'Entregar pedido';
    }
    return Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: Text(order.title, style: AppText.h2)),
              Tag(status.label),
            ],
          ),
          const SizedBox(height: 4),
          Text(order.summary, style: AppText.muted),
          const SizedBox(height: 12),
          InfoRow(Icons.my_location_outlined, 'Recoger en', order.pickupAddress),
          const SizedBox(height: 8),
          InfoRow(
            Icons.place_outlined,
            'Entregar en',
            reveal ? order.dropoffAddress : 'Se muestra al recoger la carga',
          ),
          const SizedBox(height: 8),
          InfoRow(
            Icons.person_outline,
            'Cliente',
            '${order.customerName} · ${order.customerPhone}',
          ),
          const SizedBox(height: 8),
          InfoRow(
            Icons.payments_outlined,
            'Pago',
            '${order.paymentMethod} · cobra ${cop(order.deliveryFee + order.tip)}',
          ),
          const SizedBox(height: 16),
          PrimaryButton(
            label: action,
            icon: status == OrderStatus.inTransit ? Icons.pin_outlined : null,
            onPressed: status == OrderStatus.inTransit ? onDeliver : onAdvance,
          ),
        ],
      ),
    );
  }
}

class _CodeDialog extends StatefulWidget {
  const _CodeDialog();

  @override
  State<_CodeDialog> createState() => _CodeDialogState();
}

class _CodeDialogState extends State<_CodeDialog> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Código de entrega'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text('Pídale al cliente el código de 4 dígitos que ve en su app.'),
          const SizedBox(height: 14),
          TextField(
            controller: _controller,
            autofocus: true,
            maxLength: 4,
            keyboardType: TextInputType.number,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w800, letterSpacing: 6),
            decoration: const InputDecoration(counterText: '', hintText: '0000'),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancelar'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, _controller.text.trim()),
          child: const Text('Confirmar'),
        ),
      ],
    );
  }
}
