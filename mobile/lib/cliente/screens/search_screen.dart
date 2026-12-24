import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/models/catalog.dart';
import '../../core/theme.dart';
import '../widgets/common.dart';
import '../widgets/store_card.dart';
import 'home_screen.dart' show openStore;

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _controller = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final catalog = context.read<Catalog>();
    final results = catalog.stores.where((s) => s.matches(_query)).toList();

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
      children: [
        const Text('Buscar', style: AppText.h1),
        const SizedBox(height: 14),
        TextField(
          controller: _controller,
          onChanged: (v) => setState(() => _query = v),
          decoration: inputDeco(
            'Cemento, varilla, sofá...',
            icon: Icons.search,
          ),
        ),
        const SizedBox(height: 16),
        if (results.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 32),
            child: Center(child: Text('Sin resultados', style: AppText.muted)),
          ),
        for (final s in results)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: StoreCard(
              store: s,
              onTap: () => openStore(context, s),
              note: s.matchingProducts(_query).isEmpty
                  ? null
                  : 'Incluye: ${s.matchingProducts(_query).map((p) => p.name).join(', ')}',
            ),
          ),
      ],
    );
  }
}
