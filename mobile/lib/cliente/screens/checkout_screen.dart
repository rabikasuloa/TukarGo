import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/data/orders_repository.dart';
import '../../core/format.dart';
import '../../core/models/catalog.dart';
import '../../core/models/order.dart';
import '../../core/pricing.dart';
import '../../core/theme.dart';
import '../state/cart.dart';
import '../state/session.dart';
import '../widgets/common.dart';

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final _form = GlobalKey<FormState>();
  late final TextEditingController _address;
  final _km = TextEditingController(text: '20');
  Destination _dest = Pricing.destinations.first;
  int _tip = 0;
  String _pay = 'Efectivo contraentrega';
  bool _sending = false;

  static const _payments = [
    ('Efectivo contraentrega', Icons.payments_outlined),
    ('Nequi', Icons.smartphone),
    ('Daviplata', Icons.phone_android),
    ('Tarjeta', Icons.credit_card),
  ];

  @override
  void initState() {
    super.initState();
    _address = TextEditingController(text: context.read<Session>().user!.address);
  }

  @override
  void dispose() {
    _address.dispose();
    _km.dispose();
    super.dispose();
  }

  FeeBreakdown _quote(Cart cart) => Pricing.quoteStoreOrder(
        subtotal: cart.subtotal,
        weightKg: cart.weightKg,
        storeDistanceKm: cart.store!.distanceKm,
        destination: _dest,
        customKm: int.tryParse(_km.text) ?? 0,
        hasFragile: cart.hasFragile,
        tip: _tip,
      );

  Future<void> _confirm(Cart cart, FeeBreakdown quote, String payment) async {
    if (!_form.currentState!.validate()) return;
    final user = context.read<Session>().user!;
    final repo = context.read<OrdersRepository>();
    final tab = context.read<ShellTab>();
    final messenger = ScaffoldMessenger.of(context);
    final nav = Navigator.of(context);
    final store = cart.store!;
    final kind = store.kind == StoreKind.hardware ? OrderKind.hardware : OrderKind.furniture;

    setState(() => _sending = true);
    try {
      await repo.create(Order(
        id: '',
        userId: user.id,
        customerName: user.name,
        customerPhone: user.phone,
        kind: kind,
        storeName: store.name,
        items: [
          for (final l in cart.lines)
            OrderItem(
              productId: l.key.id,
              name: l.key.name,
              qty: l.value,
              weightKg: l.key.weightKg,
              unitPrice: l.key.price,
            ),
        ],
        pickupAddress: '${store.name}, ${store.address}',
        dropoffAddress: _address.text.trim(),
        weightKg: cart.weightKg,
        description: '',
        paymentMethod: payment,
        tip: quote.tip,
        subtotal: quote.subtotal,
        deliveryFee: quote.delivery,
        handlingFee: quote.handling,
        total: quote.total,
        status: OrderStatus.published,
        createdAt: DateTime.now(),
      ));
      cart.clear();
      tab.go(2);
      nav.popUntil((r) => r.isFirst);
      messenger.showSnackBar(
        const SnackBar(content: Text('Pedido enviado. Estamos buscando un motocarro.')),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _sending = false);
      messenger.showSnackBar(SnackBar(content: Text('No se pudo enviar el pedido: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<Cart>();
    final store = cart.store!;
    final quote = _quote(cart);
    final payment = (quote.requiresPrepay && _pay.startsWith('Efectivo')) ? 'Nequi' : _pay;
    final destLabel = _dest.mode == TripMode.local ? '' : ' en ${_dest.name}';

    return Scaffold(
      appBar: AppBar(title: const Text('Resumen del pedido')),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
          children: [
            const SectionTitle('Ruta'),
            Panel(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(Icons.store_outlined, size: 20, color: AppColors.green),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Recogida', style: AppText.small),
                            Text(store.name, style: AppText.bodyBold),
                            Text(store.address, style: AppText.muted),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  const Text('Destino del viaje', style: AppText.small),
                  const SizedBox(height: 8),
                  for (final d in Pricing.destinations)
                    OptionTile(
                      title: d.name,
                      trailing: d.mode == TripMode.perKm
                          ? 'Por kilómetro'
                          : 'Desde ${cop(d.baseFee)}',
                      selected: d.id == _dest.id,
                      onTap: () => setState(() => _dest = d),
                    ),
                  if (_dest.mode == TripMode.perKm) ...[
                    const SizedBox(height: 4),
                    TextFormField(
                      controller: _km,
                      keyboardType: TextInputType.number,
                      decoration: inputDeco(
                        'Distancia aproximada (km)',
                        helper: '${cop(Pricing.perKm)} por kilómetro',
                      ),
                      onChanged: (_) => setState(() {}),
                      validator: (v) {
                        final n = int.tryParse(v ?? '');
                        return (n == null || n < 1 || n > 300) ? 'Entre 1 y 300 km' : null;
                      },
                    ),
                  ],
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _address,
                    decoration: inputDeco(
                      'Dirección de entrega$destLabel',
                      icon: Icons.place_outlined,
                      helper: _dest.mode == TripMode.local
                          ? null
                          : 'Incluya el barrio y la ciudad',
                    ),
                    validator: (v) =>
                        (v == null || v.trim().isEmpty) ? 'Escriba la dirección' : null,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            const SectionTitle('Detalle'),
            Panel(
              child: Column(
                children: [
                  for (final l in cart.lines)
                    _Line('${l.value} x ${l.key.name}', cop(l.key.price * l.value)),
                  const Divider(height: 24),
                  _Line('Productos', cop(quote.subtotal)),
                  _Line('Domicilio (${kgText(cart.weightKg)})', cop(quote.delivery)),
                  if (quote.handling > 0)
                    _Line('Manejo de productos frágiles', cop(quote.handling)),
                  if (quote.tip > 0) _Line('Propina', cop(quote.tip)),
                  const Divider(height: 24),
                  _Line('Total', cop(quote.total), strong: true),
                ],
              ),
            ),
            const SizedBox(height: 20),
            const SectionTitle('Propina para el motocarrero'),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final t in Pricing.tipOptions)
                  ChoiceChip(
                    label: Text(t == 0 ? 'Sin propina' : '+${cop(t)}'),
                    selected: _tip == t,
                    selectedColor: AppColors.greenSoft,
                    backgroundColor: Colors.white,
                    showCheckmark: false,
                    side: BorderSide(color: _tip == t ? AppColors.green : AppColors.line),
                    onSelected: (_) => setState(() => _tip = t),
                  ),
              ],
            ),
            const SizedBox(height: 20),
            const SectionTitle('Forma de pago'),
            if (quote.requiresPrepay)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Panel(
                  color: AppColors.amberSoft,
                  borderColor: AppColors.amberSoft,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(Icons.lock_outline, size: 20, color: AppColors.amberInk),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Los pedidos de más de ${cop(Pricing.prepayThreshold)} se pagan por '
                          'adelantado, antes de que salga el motocarro.',
                          style: AppText.small.copyWith(color: AppColors.amberInk),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            for (final p in _payments)
              OptionTile(
                title: p.$1,
                icon: p.$2,
                selected: payment == p.$1,
                onTap: (quote.requiresPrepay && p.$1.startsWith('Efectivo'))
                    ? null
                    : () => setState(() => _pay = p.$1),
              ),
            const SizedBox(height: 16),
            PrimaryButton(
              label: _sending ? 'Enviando...' : 'Confirmar pedido',
              onPressed: _sending ? null : () => _confirm(cart, quote, payment),
            ),
          ],
        ),
      ),
    );
  }
}

class _Line extends StatelessWidget {
  const _Line(this.label, this.value, {this.strong = false});

  final String label;
  final String value;
  final bool strong;

  @override
  Widget build(BuildContext context) {
    final style = strong ? AppText.h2 : AppText.body;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: Text(label, style: style)),
          const SizedBox(width: 12),
          Text(
            value,
            style: strong ? style.copyWith(color: AppColors.green) : AppText.bodyBold,
          ),
        ],
      ),
    );
  }
}
