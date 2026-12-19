import 'package:flutter/material.dart';

import '../../core/format.dart';
import '../../core/models/catalog.dart';
import '../../core/theme.dart';
import 'common.dart';

class StoreCard extends StatelessWidget {
  const StoreCard({super.key, required this.store, required this.onTap, this.note});

  final Store store;
  final VoidCallback onTap;
  final String? note;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.line),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AspectRatio(
                aspectRatio: 16 / 7,
                child: SizedBox(
                  width: double.infinity,
                  child: ClipRRect(
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(11)),
                    child: AssetPhoto(path: store.image, kind: store.kind),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(store.name, style: AppText.h2),
                    const SizedBox(height: 4),
                    Text(
                      '${kmText(store.distanceKm)} de usted  ·  ${store.products.length} productos',
                      style: AppText.small,
                    ),
                    const SizedBox(height: 6),
                    Text(store.tagline, style: AppText.muted),
                    if (note != null) ...[
                      const SizedBox(height: 6),
                      Text(note!, style: AppText.small.copyWith(color: AppColors.green)),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
