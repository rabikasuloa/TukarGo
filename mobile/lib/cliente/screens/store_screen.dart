import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/format.dart';
import '../../core/models/catalog.dart';
import '../../core/pricing.dart';
import '../../core/theme.dart';
import '../state/cart.dart';
import '../widgets/common.dart';
import 'checkout_screen.dart';

class StoreScreen extends StatelessWidget {
  const StoreScreen({super.key, required this.store});

  final Store store;

  void _add(BuildContext context, Cart cart, Product p) {
    if (!cart.add(p)) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(
          content: Text(
            'Con este producto superaría los ${Pricing.maxWeightKg} kg que carga un motocarro '
            '(lleva ${kgText(cart.weightKg)}).',
          ),
        ));
    }
  }

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<Cart>();
    return Scaffold(
      appBar: AppBar(title: Text(store.name, maxLines: 1, overflow: TextOverflow.ellipsis)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
        children: [
          AspectRatio(
            aspectRatio: 16 / 8,
            child: AssetPhoto(path: store.image, kind: store.kind, radius: 12),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              const Icon(Icons.place_outlined, size: 18, color: AppColors.muted),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  '${store.address}  ·  ${kmText(store.distanceKm)}',
                  style: AppText.muted,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          _CapacityMeter(weightKg: cart.weightKg),
          const SizedBox(height: 20),
          SectionTitle('Productos', trailing: '${store.products.length} disponibles'),
          for (final p in store.products)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: _ProductRow(
                product: p,
                kind: store.kind,
                qty: cart.qtyOf(p),
                onAdd: () => _add(context, cart, p),
                onRemove: () => cart.remove(p),
                onInfo: () => _showProductSheet(context, p, store.kind),
              ),
            ),
        ],
      ),
      bottomNavigationBar: cart.count == 0
          ? null
          : SafeArea(
              child: Container(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  border: Border(top: BorderSide(color: AppColors.line)),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${cart.count} ${cart.count == 1 ? 'producto' : 'productos'}  ·  ${kgText(cart.weightKg)}',
                            style: AppText.small,
                          ),
                          Text(cop(cart.subtotal), style: AppText.h2),
                        ],
                      ),
                    ),
                    SizedBox(
                      width: 160,
                      child: PrimaryButton(
                        label: 'Ver resumen',
                        onPressed: () => Navigator.of(context).push(
                          MaterialPageRoute<void>(builder: (_) => const CheckoutScreen()),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}

class _CapacityMeter extends StatelessWidget {
  const _CapacityMeter({required this.weightKg});

  final double weightKg;

  @override
  Widget build(BuildContext context) {
    final ratio = (weightKg / Pricing.maxWeightKg).clamp(0.0, 1.0);
    return Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.local_shipping_outlined, size: 20, color: AppColors.green),
              const SizedBox(width: 8),
              const Expanded(child: Text('Capacidad del motocarro', style: AppText.bodyBold)),
              Text('${kgText(weightKg)} de ${Pricing.maxWeightKg} kg', style: AppText.small),
            ],
          ),
          const SizedBox(height: 10),
          LinearProgressIndicator(
            value: ratio,
            minHeight: 8,
            borderRadius: BorderRadius.circular(4),
            backgroundColor: AppColors.line,
            color: ratio > 0.9 ? AppColors.amberInk : AppColors.green,
          ),
        ],
      ),
    );
  }
}

class _ProductRow extends StatelessWidget {
  const _ProductRow({
    required this.product,
    required this.kind,
    required this.qty,
    required this.onAdd,
    required this.onRemove,
    required this.onInfo,
  });

  final Product product;
  final StoreKind kind;
  final int qty;
  final VoidCallback onAdd;
  final VoidCallback onRemove;
  final VoidCallback onInfo;

  @override
  Widget build(BuildContext context) {
    return Panel(
      padding: const EdgeInsets.all(12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GestureDetector(
            onTap: onInfo,
            child: AssetPhoto(
              path: product.image,
              kind: kind,
              width: 68,
              height: 68,
              radius: 8,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(product.name, style: AppText.bodyBold),
                const SizedBox(height: 2),
                Text(
                  '${kgText(product.weightKg)}  ·  ${product.dimensions}',
                  style: AppText.small,
                ),
                if (product.fragile) ...[
                  const SizedBox(height: 4),
                  Tag('Frágil, +${cop(Pricing.fragileFee)} de manejo', warn: true),
                ],
                const SizedBox(height: 4),
                Text(cop(product.price), style: AppText.h2),
                TextButton(
                  onPressed: onInfo,
                  style: TextButton.styleFrom(
                    padding: EdgeInsets.zero,
                    minimumSize: const Size(0, 36),
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    alignment: Alignment.centerLeft,
                  ),
                  child: const Text('Ficha técnica'),
                ),
              ],
            ),
          ),
          Column(
            children: [
              IconButton.filled(
                onPressed: onAdd,
                tooltip: 'Agregar ${product.name}',
                icon: const Icon(Icons.add),
                style: IconButton.styleFrom(
                  backgroundColor: AppColors.green,
                  foregroundColor: Colors.white,
                  minimumSize: const Size(44, 44),
                ),
              ),
              SizedBox(
                height: 28,
                child: Center(child: Text('$qty', style: AppText.bodyBold)),
              ),
              IconButton.outlined(
                onPressed: qty == 0 ? null : onRemove,
                tooltip: 'Quitar ${product.name}',
                icon: const Icon(Icons.remove),
                style: IconButton.styleFrom(
                  minimumSize: const Size(44, 44),
                  side: const BorderSide(color: AppColors.line),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

void _showProductSheet(BuildContext context, Product p, StoreKind kind) {
  Widget fact(String label, String value) => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(width: 110, child: Text(label, style: AppText.small)),
            Expanded(child: Text(value, style: AppText.body)),
          ],
        ),
      );

  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.white,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (_) => SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (p.image != null)
              AspectRatio(
                aspectRatio: 16 / 9,
                child: AssetPhoto(path: p.image, kind: kind, radius: 12),
              ),
            if (p.image != null) const SizedBox(height: 14),
            Text(p.name, style: AppText.h1.copyWith(fontSize: 20)),
            const SizedBox(height: 6),
            Text(p.description, style: AppText.muted),
            const SizedBox(height: 16),
            fact('Precio', cop(p.price)),
            fact('Peso', kgText(p.weightKg)),
            fact('Medidas', p.dimensions),
            if (p.coverage != null) fact('Rendimiento', p.coverage!),
            fact('Ficha técnica', p.specs),
          ],
        ),
      ),
    ),
  );
}
