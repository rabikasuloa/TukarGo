import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/data/orders_repository.dart';
import '../../core/format.dart';
import '../../core/models/order.dart';
import '../../core/pricing.dart';
import '../../core/theme.dart';
import '../state/session.dart';
import '../widgets/common.dart';

class TrasteoForm extends StatefulWidget {
  const TrasteoForm({super.key});

  @override
  State<TrasteoForm> createState() => _TrasteoFormState();
}

class _TrasteoFormState extends State<TrasteoForm> {
  final _form = GlobalKey<FormState>();
  final _pickup = TextEditingController();
  final _dropoff = TextEditingController();
  final _weight = TextEditingController();
  final _desc = TextEditingController();
  bool _sending = false;

  @override
  void dispose() {
    _pickup.dispose();
    _dropoff.dispose();
    _weight.dispose();
    _desc.dispose();
    super.dispose();
  }

  double? get _kg => double.tryParse(_weight.text.replaceAll(',', '.'));

  String? _required(String? v) =>
      (v == null || v.trim().isEmpty) ? 'Campo obligatorio' : null;

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    final user = context.read<Session>().user!;
    final repo = context.read<OrdersRepository>();
    final tab = context.read<ShellTab>();
    final messenger = ScaffoldMessenger.of(context);
    final quote = Pricing.quoteMove(weightKg: _kg!);

    setState(() => _sending = true);
    try {
      await repo.create(Order(
        id: '',
        userId: user.id,
        customerName: user.name,
        customerPhone: user.phone,
        kind: OrderKind.move,
        items: const [],
        pickupAddress: _pickup.text.trim(),
        dropoffAddress: _dropoff.text.trim(),
        weightKg: _kg!,
        description: _desc.text.trim(),
        paymentMethod: 'Efectivo contraentrega',
        tip: 0,
        subtotal: 0,
        deliveryFee: quote.delivery,
        handlingFee: 0,
        total: quote.total,
        status: OrderStatus.published,
        createdAt: DateTime.now(),
      ));
      if (!mounted) return;
      _form.currentState!.reset();
      _pickup.clear();
      _dropoff.clear();
      _weight.clear();
      _desc.clear();
      setState(() => _sending = false);
      tab.go(2);
      messenger.showSnackBar(
        const SnackBar(content: Text('Solicitud enviada. Estamos buscando un motocarro.')),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _sending = false);
      messenger.showSnackBar(SnackBar(content: Text('No se pudo enviar: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final kg = _kg;
    final suggested = (kg != null && kg > 0 && kg <= Pricing.maxWeightKg)
        ? cop(Pricing.quoteMove(weightKg: kg).total)
        : null;

    return Form(
      key: _form,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('¿Qué vamos a llevar?', style: AppText.h1),
          const SizedBox(height: 6),
          const Text(
            'Cuéntenos de dónde a dónde y qué lleva. Un motocarro disponible tomará el servicio.',
            style: AppText.muted,
          ),
          const SizedBox(height: 18),
          TextFormField(
            controller: _pickup,
            decoration: inputDeco(
              'Dirección de recogida',
              icon: Icons.my_location_outlined,
              hint: 'Calle 10 # 5-24, Centro',
            ),
            validator: _required,
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _dropoff,
            decoration: inputDeco(
              'Dirección de entrega',
              icon: Icons.place_outlined,
              hint: 'Carrera 4 # 18-10, Zaragoza',
            ),
            validator: _required,
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _weight,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: inputDeco(
              'Peso aproximado (kg)',
              icon: Icons.scale_outlined,
              helper: 'Máximo ${Pricing.maxWeightKg} kg por motocarro',
            ),
            onChanged: (_) => setState(() {}),
            validator: (v) {
              final n = double.tryParse((v ?? '').replaceAll(',', '.'));
              if (n == null || n <= 0) return 'Escriba el peso en kilos';
              if (n > Pricing.maxWeightKg) return 'El máximo es ${Pricing.maxWeightKg} kg';
              return null;
            },
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _desc,
            minLines: 2,
            maxLines: 4,
            textCapitalization: TextCapitalization.sentences,
            decoration: inputDeco(
              'Qué va a llevar',
              hint: 'Nevera pequeña, 4 cajas y un escritorio',
            ),
            validator: _required,
          ),
          const SizedBox(height: 16),
          Panel(
            child: Row(
              children: [
                const Icon(Icons.sell_outlined, size: 20, color: AppColors.green),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Precio de referencia', style: AppText.small),
                      Text(suggested ?? 'Indique el peso', style: AppText.h2),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'El valor final lo acuerda con el motocarrero según la distancia y la carga.',
            style: AppText.small,
          ),
          const SizedBox(height: 16),
          PrimaryButton(
            label: _sending ? 'Enviando...' : 'Solicitar motocarro',
            icon: Icons.arrow_forward,
            onPressed: _sending ? null : _submit,
          ),
        ],
      ),
    );
  }
}
