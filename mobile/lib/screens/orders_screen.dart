import 'package:flutter/material.dart';

import '../models/order.dart';
import '../services/api_client.dart';
import 'new_order_screen.dart';

class OrdersScreen extends StatefulWidget {
  const OrdersScreen({super.key, this.api});

  final ApiClient? api;

  @override
  State<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends State<OrdersScreen> {
  late final ApiClient _api = widget.api ?? ApiClient();
  late Future<List<Order>> _orders = _api.listOrders();

  void _reload() => setState(() => _orders = _api.listOrders());

  Future<void> _newOrder() async {
    final created = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => NewOrderScreen(api: _api)),
    );
    if (created == true) _reload();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('TukarGo')),
      body: RefreshIndicator(
        onRefresh: () async => _reload(),
        child: FutureBuilder<List<Order>>(
          future: _orders,
          builder: (context, snap) {
            if (snap.connectionState != ConnectionState.done) {
              return const Center(child: CircularProgressIndicator());
            }
            if (snap.hasError) {
              return ListView(children: [
                Padding(
                  padding: const EdgeInsets.all(24),
                  child: Text('No se pudo cargar: ${snap.error}'),
                ),
              ]);
            }
            final orders = snap.data!;
            if (orders.isEmpty) {
              return ListView(children: const [
                Padding(
                  padding: EdgeInsets.all(24),
                  child: Text('Aún no hay pedidos. Crea el primero con +'),
                ),
              ]);
            }
            return ListView.separated(
              itemCount: orders.length,
              separatorBuilder: (_, __) => const Divider(height: 1),
              itemBuilder: (_, i) {
                final o = orders[i];
                return ListTile(
                  leading: const Icon(Icons.local_shipping_outlined),
                  title: Text('${o.pickupAddress} → ${o.dropoffAddress}'),
                  subtitle: Text(o.description.isEmpty
                      ? o.statusLabel
                      : '${o.statusLabel} · ${o.description}'),
                );
              },
            );
          },
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _newOrder,
        icon: const Icon(Icons.add),
        label: const Text('Nuevo pedido'),
      ),
    );
  }
}
