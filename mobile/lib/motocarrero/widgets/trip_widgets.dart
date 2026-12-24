import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../cliente/widgets/common.dart';
import '../../core/format.dart';
import '../../core/models/order.dart';
import '../../core/theme.dart';
import '../state/driver_feed.dart';
import '../state/driver_rules.dart';
import '../state/driver_session.dart';

/// Rango, saldo y ganancias calculados con los viajes y los pagos actuales.
DriverStats driverStats(BuildContext context) {
  final feed = context.watch<DriverFeed>();
  final session = context.watch<DriverSession>();
  return DriverStats.compute(
    feed.mine,
    storedRank: session.rank,
    paid: session.paid,
    now: DateTime.now(),
  );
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

/// Lo que se cobra y lo que se gira a la tienda, según la forma de pago.
class PaymentLines extends StatelessWidget {
  const PaymentLines(this.order, {super.key});

  final Order order;

  @override
  Widget build(BuildContext context) {
    if (!order.isCash) {
      return InfoRow(
        Icons.verified_outlined,
        'Pago',
        '${order.paymentMethod}. No cobra al cliente.',
      );
    }
    return Column(
      children: [
        InfoRow(
          Icons.payments_outlined,
          'Cobre al cliente',
          '${cop(order.cashToCollect)} en efectivo',
        ),
        if (order.owedToStore > 0) ...[
          const SizedBox(height: 8),
          InfoRow(
            Icons.storefront_outlined,
            'Saldo para la tienda',
            cop(order.owedToStore),
          ),
        ],
      ],
    );
  }
}

class RequestCard extends StatelessWidget {
  const RequestCard({
    super.key,
    required this.order,
    required this.enabled,
    required this.busy,
    required this.onAccept,
  });

  final Order order;
  final bool enabled;
  final bool busy;
  final VoidCallback onAccept;

  @override
  Widget build(BuildContext context) {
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
          const SizedBox(height: 8),
          PaymentLines(order),
          const Divider(height: 24),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(cop(order.driverPay), style: AppText.h2),
                    const Text('Su ganancia', style: AppText.small),
                  ],
                ),
              ),
              FilledButton(
                onPressed: enabled && !busy ? onAccept : null,
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.green,
                  minimumSize: const Size(112, 48),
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

class TripCard extends StatelessWidget {
  const TripCard({
    super.key,
    required this.order,
    required this.onAdvance,
    required this.onDeliver,
  });

  final Order order;
  final VoidCallback onAdvance;
  final VoidCallback onDeliver;

  static const _stages = [
    OrderStatus.accepted,
    OrderStatus.pickingUp,
    OrderStatus.inTransit,
  ];

  @override
  Widget build(BuildContext context) {
    final status = order.status;
    final stage = _stages.indexOf(status);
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
      borderColor: AppColors.green,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: Text(order.title, style: AppText.h2)),
              Tag(status.label),
            ],
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: (stage + 1) / (_stages.length + 1),
              minHeight: 6,
              backgroundColor: AppColors.line,
              color: AppColors.green,
            ),
          ),
          const SizedBox(height: 10),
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
          PaymentLines(order),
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

class CodeDialog extends StatefulWidget {
  const CodeDialog({super.key});

  @override
  State<CodeDialog> createState() => _CodeDialogState();
}

class _CodeDialogState extends State<CodeDialog> {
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
