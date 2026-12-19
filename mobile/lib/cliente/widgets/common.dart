import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/models/catalog.dart';
import '../../core/theme.dart';
import '../../core/widgets/common.dart';
import '../state/session.dart';

export '../../core/widgets/common.dart';

/// Foto desde assets, o un recuadro neutro si no hay imagen.
class AssetPhoto extends StatelessWidget {
  const AssetPhoto({
    super.key,
    required this.path,
    required this.kind,
    this.width,
    this.height,
    this.radius = 0,
  });

  final String? path;
  final StoreKind kind;
  final double? width;
  final double? height;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final placeholder = Container(
      width: width,
      height: height,
      color: AppColors.greenSoft,
      alignment: Alignment.center,
      child: Icon(
        kind == StoreKind.hardware
            ? Icons.hardware_outlined
            : Icons.chair_alt_outlined,
        color: AppColors.green,
        size: 28,
      ),
    );
    final p = path;
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: p == null
          ? placeholder
          : Image.asset(
              p,
              width: width,
              height: height,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => placeholder,
            ),
    );
  }
}

/// Hoja inferior para cambiar la dirección habitual de entrega.
Future<void> showAddressSheet(BuildContext context) {
  final session = context.read<Session>();
  final controller = TextEditingController(text: session.user?.address ?? '');
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.white,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (ctx) => Padding(
      padding: EdgeInsets.fromLTRB(
          20, 20, 20, 20 + MediaQuery.of(ctx).viewInsets.bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Dirección de entrega', style: AppText.h2),
          const SizedBox(height: 14),
          TextField(
            controller: controller,
            autofocus: true,
            decoration:
                inputDeco('Dirección', hint: 'Calle 10 # 4-15, El Ciprés'),
          ),
          const SizedBox(height: 14),
          PrimaryButton(
            label: 'Guardar',
            onPressed: () {
              final v = controller.text.trim();
              if (v.isNotEmpty) session.updateAddress(v);
              Navigator.of(ctx).pop();
            },
          ),
        ],
      ),
    ),
  );
}
