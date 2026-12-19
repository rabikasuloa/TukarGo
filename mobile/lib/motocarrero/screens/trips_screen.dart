import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/data/orders_repository.dart';
import '../../core/format.dart';
import '../../core/models/order.dart';
import '../../core/theme.dart';
import '../../core/widgets/common.dart';
import '../rules.dart';
import '../state/session.dart';
import 'trip_detail_screen.dart';

class TripsScreen extends StatefulWidget {
  const TripsScreen({super.key});

  @override
  State<TripsScreen> createState() => _TripsScreenState();
}

class _TripsScreenState extends State<TripsScreen> {
  late final OrdersRepository _repo = context.read<OrdersRepository>();
  List<String> _trackedIds = const [];
  Stream<List<Order>> _stream = const Stream.empty();
  final Map<String, Order> _overrides = {};
  String? _advancingId;

  void _syncStream(List<String> ids) {
    if (ids.length == _trackedIds.length &&
        List.generate(ids.length, (i) => ids[i] == _trackedIds[i])
            .every((e) => e)) {
      return;
    }
    _trackedIds = List<String>.from(ids);
    _stream =
        ids.isEmpty ? Stream.value(const <Order>[]) : _repo.watchByIds(ids);
  }

  Future<void> _advance(Order order) async {
    final next = order.status.next;
    final label = nextActionLabel(order.status);
    if (next == null || label == null) return;
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _advancingId = order.id);
    try {
      final updated = await _repo.setStatus(order.id, next);
      if (!mounted) return;
      setState(() {
        _overrides[order.id] = updated ?? order.copyWith(status: next);
        _advancingId = null;
      });
      messenger
          .showSnackBar(SnackBar(content: Text('$label: ${order.title}.')));
    } catch (e) {
      if (!mounted) return;
      setState(() => _advancingId = null);
      messenger.showSnackBar(
          SnackBar(content: Text('No se pudo actualizar el viaje: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final session = context.watch<MotocarreroSession>();
    _syncStream(session.acceptedIds);

    return StreamBuilder<List<Order>>(
      stream: _stream,
      builder: (context, snap) {
        if (session.acceptedIds.isEmpty) {
          return const _EmptyTrips();
        }
        final orders = snap.data;
        if (orders == null) {
          return const Center(child: CircularProgressIndicator());
        }
        final merged = [
          for (final o in orders) _overrides[o.id] ?? o,
        ];
        final active = merged
            .where((o) =>
                o.status != OrderStatus.delivered &&
                o.status != OrderStatus.cancelled)
            .toList();
        final history = merged
            .where((o) =>
                o.status == OrderStatus.delivered ||
                o.status == OrderStatus.cancelled)
            .toList();

        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
          children: [
            const Text('Viajes', style: AppText.h1),
            const SizedBox(height: 14),
            if (active.isEmpty && history.isEmpty)
              const Panel(
                child: Text(
                  'Los viajes que acepte aparecerán aquí.',
                  style: AppText.muted,
                ),
              ),
            if (active.isNotEmpty) ...[
              SectionTitle('En curso', trailing: '${active.length}'),
              for (final o in active)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: _TripCard(
                    order: o,
                    advancing: _advancingId == o.id,
                    onAdvance: () => _advance(o),
                    onOpen: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => TripDetailScreen(order: o),
                      ),
                    ),
                  ),
                ),
            ],
            if (history.isNotEmpty) ...[
              const SizedBox(height: 6),
              SectionTitle('Historial', trailing: '${history.length}'),
              for (final o in history)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: _TripCard(
                    order: o,
                    advancing: false,
                    onAdvance: null,
                    onOpen: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => TripDetailScreen(order: o),
                      ),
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

class _EmptyTrips extends StatelessWidget {
  const _EmptyTrips();

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
      children: const [
        Text('Viajes', style: AppText.h1),
        SizedBox(height: 30),
        Icon(Icons.local_shipping_outlined, size: 42, color: AppColors.muted),
        SizedBox(height: 10),
        Text('Aún no ha aceptado viajes',
            textAlign: TextAlign.center, style: AppText.h2),
        SizedBox(height: 4),
        Text(
          'Cuando acepte una solicitud podrá avanzar su estado desde aquí.',
          textAlign: TextAlign.center,
          style: AppText.muted,
        ),
      ],
    );
  }
}

class _TripCard extends StatelessWidget {
  const _TripCard({
    required this.order,
    required this.advancing,
    required this.onAdvance,
    required this.onOpen,
  });

  final Order order;
  final bool advancing;
  final VoidCallback? onAdvance;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final label = nextActionLabel(order.status);
    final cancelled = order.status == OrderStatus.cancelled;
    final delivered = order.status == OrderStatus.delivered;

    return Panel(
      padding: const EdgeInsets.all(0),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onOpen,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: Text(order.title, style: AppText.h2)),
                  const SizedBox(width: 8),
                  Tag(
                    order.status.label,
                    warn: cancelled,
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(order.summary, style: AppText.muted),
              const SizedBox(height: 10),
              Text(
                '${kindLabel(order.kind)} · ${kgText(order.weightKg)}',
                style: AppText.small,
              ),
              const SizedBox(height: 10),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.place_outlined,
                      size: 18, color: AppColors.muted),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(order.dropoffAddress,
                        style: AppText.small.copyWith(color: AppColors.ink)),
                  ),
                ],
              ),
              const Divider(height: 26),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      delivered ? 'Entregado' : cop(order.total),
                      style: delivered ? AppText.muted : AppText.bodyBold,
                    ),
                  ),
                  TextButton(
                    onPressed: onOpen,
                    child: const Text('Ver detalle'),
                  ),
                ],
              ),
              if (label != null && !cancelled) ...[
                const SizedBox(height: 4),
                PrimaryButton(
                  label: advancing ? 'Actualizando...' : label,
                  icon: Icons.arrow_forward,
                  onPressed: advancing ? null : onAdvance,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
