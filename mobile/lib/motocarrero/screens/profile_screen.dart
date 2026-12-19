import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/format.dart';
import '../../core/theme.dart';
import '../../core/widgets/common.dart';
import '../state/session.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final session = context.watch<MotocarreroSession>();
    final profile = session.profile;
    if (profile == null) return const SizedBox.shrink();

    Widget row(IconData icon, String label, String value) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, size: 20, color: AppColors.muted),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(label, style: AppText.small),
                    Text(value, style: AppText.bodyBold),
                  ],
                ),
              ),
            ],
          ),
        );

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
      children: [
        Row(
          children: [
            Container(
              width: 56,
              height: 56,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: AppColors.navy,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Text(
                initials(profile.name),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(profile.name, style: AppText.h1.copyWith(fontSize: 20)),
                  Text('Motocarro ${profile.plate}', style: AppText.muted),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),
        Panel(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          child: Column(
            children: [
              row(Icons.phone_outlined, 'Celular', profile.phone),
              const Divider(height: 1),
              row(Icons.badge_outlined, 'Placa', profile.plate),
              const Divider(height: 1),
              row(Icons.scale_outlined, 'Capacidad de carga',
                  'Hasta ${kgText(profile.capacityKg)}'),
              const Divider(height: 1),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Row(
                  children: [
                    const Icon(Icons.schedule_outlined,
                        size: 20, color: AppColors.muted),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Disponibilidad', style: AppText.small),
                          Text(
                            session.available
                                ? 'Disponible para recibir solicitudes'
                                : 'No disponible',
                            style: AppText.bodyBold,
                          ),
                        ],
                      ),
                    ),
                    Switch(
                      value: session.available,
                      onChanged: session.setAvailable,
                      activeTrackColor: AppColors.green,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        OutlinedButton(
          onPressed: () => _showEditSheet(context, profile),
          style:
              OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(48)),
          child: const Text('Editar datos del motocarro'),
        ),
        const SizedBox(height: 10),
        OutlinedButton(
          onPressed: () => session.signOut(),
          style: OutlinedButton.styleFrom(
            minimumSize: const Size.fromHeight(48),
            foregroundColor: AppColors.danger,
          ),
          child: const Text('Cerrar sesión'),
        ),
      ],
    );
  }

  Future<void> _showEditSheet(BuildContext context, DriverProfile profile) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => _EditProfileSheet(profile: profile),
    );
  }
}

class _EditProfileSheet extends StatefulWidget {
  const _EditProfileSheet({required this.profile});

  final DriverProfile profile;

  @override
  State<_EditProfileSheet> createState() => _EditProfileSheetState();
}

class _EditProfileSheetState extends State<_EditProfileSheet> {
  final _form = GlobalKey<FormState>();
  late final TextEditingController _name =
      TextEditingController(text: widget.profile.name);
  late final TextEditingController _plate =
      TextEditingController(text: widget.profile.plate);
  late double _capacity = widget.profile.capacityKg;

  @override
  void dispose() {
    _name.dispose();
    _plate.dispose();
    super.dispose();
  }

  String? _required(String? v) =>
      (v == null || v.trim().isEmpty) ? 'Campo obligatorio' : null;

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    await context
        .read<MotocarreroSession>()
        .updateProfile(widget.profile.copyWith(
          name: _name.text.trim(),
          plate: _plate.text.trim().toUpperCase(),
          capacityKg: _capacity,
        ));
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
          20, 20, 20, 20 + MediaQuery.of(context).viewInsets.bottom),
      child: Form(
        key: _form,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Datos del motocarro', style: AppText.h2),
            const SizedBox(height: 14),
            TextFormField(
              controller: _name,
              textCapitalization: TextCapitalization.words,
              decoration: inputDeco('Nombre completo'),
              validator: _required,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _plate,
              textCapitalization: TextCapitalization.characters,
              decoration: inputDeco('Placa del motocarro'),
              validator: _required,
            ),
            const SizedBox(height: 14),
            const Text('Capacidad de carga', style: AppText.small),
            const SizedBox(height: 6),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final c in motocarroCapacities)
                  ChoiceChip(
                    label: Text('${c.round()} kg'),
                    selected: _capacity == c,
                    selectedColor: AppColors.greenSoft,
                    backgroundColor: Colors.white,
                    side: BorderSide(
                      color: _capacity == c ? AppColors.green : AppColors.line,
                    ),
                    showCheckmark: false,
                    onSelected: (_) => setState(() => _capacity = c),
                  ),
              ],
            ),
            const SizedBox(height: 18),
            PrimaryButton(label: 'Guardar cambios', onPressed: _save),
          ],
        ),
      ),
    );
  }
}
