import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../core/data/orders_repository.dart';
import '../../core/format.dart';
import '../../core/models/order.dart';
import '../../core/theme.dart';
import '../../core/widgets/common.dart';
import '../rules.dart';

class TripDetailScreen extends StatefulWidget {
  const TripDetailScreen({super.key, required this.order});

  final Order order;

  @override
  State<TripDetailScreen> createState() => _TripDetailScreenState();
}

class _TripDetailScreenState extends State<TripDetailScreen> {
  late Order _order = widget.order;
  bool _updating = false;

  static const _steps = [
    OrderStatus.accepted,
    OrderStatus.pickingUp,
    OrderStatus.inTransit,
    OrderStatus.delivered,
  ];

  static const _stepLabels = [
    'Aceptado',
    'Recogiendo',
    'En camino',
    'Entregado'
  ];

  Future<void> _advance() async {
    final next = _order.status.next;
    final label = nextActionLabel(_order.status);
    if (next == null || label == null) return;
    final repo = context.read<OrdersRepository>();
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _updating = true);
    try {
      final updated = await repo.setStatus(_order.id, next);
      if (!mounted) return;
      setState(() {
        _order = updated ?? _order.copyWith(status: next);
        _updating = false;
      });
      messenger
          .showSnackBar(SnackBar(content: Text('$label: ${_order.title}.')));
    } catch (e) {
      if (!mounted) return;
      setState(() => _updating = false);
      messenger.showSnackBar(
          SnackBar(content: Text('No se pudo actualizar el viaje: $e')));
    }
  }

  Future<void> _copyPhone() async {
    await Clipboard.setData(ClipboardData(text: _order.customerPhone));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Celular copiado.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final order = _order;
    final label = nextActionLabel(order.status);
    final cancelled = order.status == OrderStatus.cancelled;
    final currentStep = _steps.indexOf(order.status);

    return Scaffold(
      appBar: AppBar(title: Text(order.title)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
        children: [
          Panel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                        child: Text(order.title,
                            style: AppText.h1.copyWith(fontSize: 20))),
                    const SizedBox(width: 8),
                    Tag(order.status.label, warn: cancelled),
                  ],
                ),
                const SizedBox(height: 6),
                Text(kindLabel(order.kind), style: AppText.muted),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Panel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Ruta', style: AppText.h2),
                const SizedBox(height: 12),
                _PlaceRow(Icons.my_location_outlined, 'Recogida',
                    order.pickupAddress),
                const SizedBox(height: 12),
                _PlaceRow(
                    Icons.place_outlined, 'Entrega', order.dropoffAddress),
                const Divider(height: 26),
                Row(
                  children: [
                    const Icon(Icons.scale_outlined,
                        size: 18, color: AppColors.muted),
                    const SizedBox(width: 8),
                    Text('Peso de la carga: ${kgText(order.weightKg)}',
                        style: AppText.body),
                  ],
                ),
              ],
            ),
          ),
          if (order.items.isNotEmpty) ...[
            const SizedBox(height: 12),
            Panel(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Productos', style: AppText.h2),
                  const SizedBox(height: 8),
                  for (final item in order.items)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Text(
                              '${item.qty} x ${item.name}',
                              style: AppText.body,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(cop(item.qty * item.unitPrice),
                              style: AppText.small),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ],
          if (order.description.trim().isNotEmpty) ...[
            const SizedBox(height: 12),
            Panel(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    order.kind == OrderKind.move ? 'Qué lleva' : 'Indicaciones',
                    style: AppText.h2,
                  ),
                  const SizedBox(height: 6),
                  Text(order.description, style: AppText.body),
                ],
              ),
            ),
          ],
          const SizedBox(height: 12),
          Panel(
            child: Row(
              children: [
                const Icon(Icons.person_outline, color: AppColors.muted),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(order.customerName, style: AppText.bodyBold),
                      Text(order.customerPhone, style: AppText.small),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'Copiar celular',
                  onPressed: order.customerPhone.isEmpty ? null : _copyPhone,
                  icon: const Icon(Icons.copy_outlined),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Panel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Pago', style: AppText.h2),
                const SizedBox(height: 10),
                if (order.subtotal > 0)
                  _AmountRow('Productos', cop(order.subtotal)),
                _AmountRow('Flete', cop(order.deliveryFee)),
                if (order.handlingFee > 0)
                  _AmountRow('Manejo', cop(order.handlingFee)),
                if (order.tip > 0) _AmountRow('Propina', cop(order.tip)),
                const Divider(height: 22),
                Row(
                  children: [
                    Expanded(child: Text('Total', style: AppText.bodyBold)),
                    Text(cop(order.total), style: AppText.h2),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  order.paymentMethod.isEmpty
                      ? 'Forma de pago por acordar con el cliente.'
                      : 'Forma de pago: ${order.paymentMethod}',
                  style: AppText.small,
                ),
              ],
            ),
          ),
          if (!cancelled) ...[
            const SizedBox(height: 12),
            Panel(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Progreso', style: AppText.h2),
                  const SizedBox(height: 8),
                  for (var i = 0; i < _steps.length; i++)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 5),
                      child: Row(
                        children: [
                          Icon(
                            i < currentStep ||
                                    order.status == OrderStatus.delivered
                                ? Icons.check_circle
                                : i == currentStep
                                    ? Icons.radio_button_checked
                                    : Icons.radio_button_unchecked,
                            size: 22,
                            color: i <= currentStep ||
                                    order.status == OrderStatus.delivered
                                ? AppColors.green
                                : AppColors.line,
                          ),
                          const SizedBox(width: 12),
                          Text(
                            _stepLabels[i],
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: i == currentStep
                                  ? FontWeight.w700
                                  : FontWeight.w500,
                              color: i <= currentStep ||
                                      order.status == OrderStatus.delivered
                                  ? AppColors.ink
                                  : AppColors.muted,
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ],
          if (label != null && !cancelled) ...[
            const SizedBox(height: 18),
            PrimaryButton(
              label: _updating ? 'Actualizando...' : label,
              icon: Icons.arrow_forward,
              onPressed: _updating ? null : _advance,
            ),
          ],
        ],
      ),
    );
  }
}

class _PlaceRow extends StatelessWidget {
  const _PlaceRow(this.icon, this.label, this.text);

  final IconData icon;
  final String label;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 20, color: AppColors.green),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: AppText.small),
              Text(text, style: AppText.bodyBold),
            ],
          ),
        ),
      ],
    );
  }
}

class _AmountRow extends StatelessWidget {
  const _AmountRow(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Expanded(child: Text(label, style: AppText.muted)),
          Text(value, style: AppText.body),
        ],
      ),
    );
  }
}
