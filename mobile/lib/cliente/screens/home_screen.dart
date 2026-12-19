import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/models/catalog.dart';
import '../../core/theme.dart';
import '../state/cart.dart';
import '../state/session.dart';
import '../widgets/common.dart';
import '../widgets/store_card.dart';
import 'store_screen.dart';
import 'trasteo_form.dart';

enum HomeMode { hardware, furniture, move }

void openStore(BuildContext context, Store store) {
  context.read<Cart>().open(store);
  Navigator.of(context).push(
    MaterialPageRoute<void>(builder: (_) => StoreScreen(store: store)),
  );
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  HomeMode _mode = HomeMode.hardware;

  @override
  Widget build(BuildContext context) {
    final user = context.watch<Session>().user!;
    final catalog = context.read<Catalog>();
    final stores = switch (_mode) {
      HomeMode.hardware => catalog.byKind(StoreKind.hardware),
      HomeMode.furniture => catalog.byKind(StoreKind.furniture),
      HomeMode.move => const <Store>[],
    };
    final title = _mode == HomeMode.hardware
        ? 'Ferreterías en Cartago'
        : 'Mueblerías en Cartago';

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      children: [
        InkWell(
          borderRadius: BorderRadius.circular(8),
          onTap: () => showAddressSheet(context),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Row(
              children: [
                const Icon(Icons.place_outlined, color: AppColors.green),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Entregar en', style: AppText.small),
                      Text(
                        user.address,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppText.bodyBold,
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.expand_more, color: AppColors.muted),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            _ModeTile(
              icon: Icons.hardware_outlined,
              label: 'Ferretería',
              selected: _mode == HomeMode.hardware,
              onTap: () => setState(() => _mode = HomeMode.hardware),
            ),
            const SizedBox(width: 10),
            _ModeTile(
              icon: Icons.chair_alt_outlined,
              label: 'Mueblería',
              selected: _mode == HomeMode.furniture,
              onTap: () => setState(() => _mode = HomeMode.furniture),
            ),
            const SizedBox(width: 10),
            _ModeTile(
              icon: Icons.inventory_2_outlined,
              label: 'Trasteo',
              selected: _mode == HomeMode.move,
              onTap: () => setState(() => _mode = HomeMode.move),
            ),
          ],
        ),
        const SizedBox(height: 22),
        if (_mode == HomeMode.move)
          const TrasteoForm()
        else ...[
          SectionTitle(title, trailing: '${stores.length} disponibles'),
          for (final s in stores)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: StoreCard(store: s, onTap: () => openStore(context, s)),
            ),
        ],
      ],
    );
  }
}

class _ModeTile extends StatelessWidget {
  const _ModeTile({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Material(
        color: selected ? AppColors.greenSoft : Colors.white,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: onTap,
          child: Container(
            height: 84,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: selected ? AppColors.green : AppColors.line,
                width: selected ? 2 : 1,
              ),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, size: 26, color: selected ? AppColors.green : AppColors.ink),
                const SizedBox(height: 6),
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: selected ? AppColors.green : AppColors.ink,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
