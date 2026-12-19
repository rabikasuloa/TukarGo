import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/config.dart';
import '../../core/data/orders_repository.dart';
import '../../core/format.dart';
import '../../core/models/order.dart';
import '../../core/theme.dart';
import '../state/session.dart';
import '../widgets/common.dart';

class OrdersScreen extends StatefulWidget {
  const OrdersScreen({super.key});

  @override
  State<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends State<OrdersScreen> {
  late final OrdersRepository _repo = context.read<OrdersRepository>();
  late final Stream<List<Order>> _stream =
      _repo.watchForUser(context.read<Session>().user!.id);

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
                  Icon(Icons.inventory_2_outlined, size: 40, color: AppColors.muted),
                  SizedBox(height: 12),
                  Text('Aún no tiene pedidos', style: AppText.h2),
                  SizedBox(height: 4),
                  Text(
                    'Pida materiales, muebles o un trasteo desde Inicio.',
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
            const Text('Sus órdenes', style: AppText.h1),
            const SizedBox(height: 14),
            for (final o in orders)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: _OrderCard(order: o, repo: _repo),
              ),
          ],
        );
      },
    );
  }
}

class _OrderCard extends StatelessWidget {
  const _OrderCard({required this.order, required this.repo});

  final Order order;
  final OrdersRepository repo;

  static const _steps = [
    OrderStatus.published,
    OrderStatus.accepted,
    OrderStatus.pickingUp,
    OrderStatus.inTransit,
    OrderStatus.delivered,
  ];

  @override
  Widget build(BuildContext context) {
    final cancelled = order.status == OrderStatus.cancelled;
    final current = _steps.indexOf(order.status);
    final next = order.status.next;
    final driver = order.driver;

    return Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: Text(order.title, style: AppText.h2)),
              const SizedBox(width: 8),
              cancelled
                  ? const Tag('Cancelado', warn: true)
                  : Tag(order.status == OrderStatus.delivered ? 'Entregado' : 'En curso'),
            ],
          ),
          const SizedBox(height: 4),
          Text(order.summary, style: AppText.muted),
          const SizedBox(height: 12),
          _AddressRow(Icons.my_location_outlined, 'Recogida', order.pickupAddress),
          const SizedBox(height: 8),
          _AddressRow(Icons.place_outlined, 'Entrega', order.dropoffAddress),
          if (!cancelled) ...[
            const Divider(height: 28),
            for (var i = 0; i < _steps.length; i++)
              _StepRow(label: _steps[i].label, done: i < current || order.status == OrderStatus.delivered, active: i == current && order.status != OrderStatus.delivered),
          ],
          if (driver != null && !cancelled) ...[
            const Divider(height: 28),
            Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: AppColors.navy,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    initials(driver.name),
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(driver.name, style: AppText.bodyBold),
                      Text('Motocarro ${driver.plate}', style: AppText.small),
                    ],
                  ),
                ),
                Text(cop(order.total), style: AppText.h2),
              ],
            ),
          ] else if (!cancelled) ...[
            const SizedBox(height: 8),
            Text('Total ${cop(order.total)}', style: AppText.bodyBold),
          ],
          if (order.deliveryCode != null &&
              (order.status == OrderStatus.accepted ||
                  order.status == OrderStatus.pickingUp ||
                  order.status == OrderStatus.inTransit)) ...[
            const SizedBox(height: 14),
            _DeliveryCode(code: order.deliveryCode!),
          ],
          if (order.status == OrderStatus.published) ...[
            const SizedBox(height: 8),
            TextButton(
              onPressed: () => repo.setStatus(order.id, OrderStatus.cancelled),
              child: const Text('Cancelar solicitud'),
            ),
          ],
          if (demoControls && !useApi && next != null) ...[
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: () => repo.setStatus(
                order.id,
                next,
                code: order.deliveryCode,
              ),
              icon: const Icon(Icons.fast_forward_outlined, size: 18),
              label: const Text('Avanzar estado (demostración)'),
            ),
          ],
        ],
      ),
    );
  }
}

class _DeliveryCode extends StatelessWidget {
  const _DeliveryCode({required this.code});

  final String code;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.greenSoft,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          const Text('Código de entrega', style: AppText.bodyBold),
          const SizedBox(height: 6),
          Text(
            code.split('').join(' '),
            style: const TextStyle(
              fontSize: 34,
              fontWeight: FontWeight.w800,
              letterSpacing: 4,
              color: AppColors.green,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Dígalo al motocarrero solo cuando tenga su pedido en la mano.',
            textAlign: TextAlign.center,
            style: AppText.small,
          ),
        ],
      ),
    );
  }
}

class _AddressRow extends StatelessWidget {
  const _AddressRow(this.icon, this.label, this.text);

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

class _StepRow extends StatelessWidget {
  const _StepRow({required this.label, required this.done, required this.active});

  final String label;
  final bool done;
  final bool active;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          Icon(
            done
                ? Icons.check_circle
                : active
                    ? Icons.radio_button_checked
                    : Icons.radio_button_unchecked,
            size: 22,
            color: done || active ? AppColors.green : AppColors.line,
          ),
          const SizedBox(width: 12),
          Text(
            label,
            style: TextStyle(
              fontSize: 15,
              fontWeight: active ? FontWeight.w700 : FontWeight.w500,
              color: done || active ? AppColors.ink : AppColors.muted,
            ),
          ),
        ],
      ),
    );
  }
}
