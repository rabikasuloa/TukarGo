import 'package:flutter/material.dart';

import '../services/api_client.dart';

class NewOrderScreen extends StatefulWidget {
  const NewOrderScreen({super.key, required this.api});

  final ApiClient api;

  @override
  State<NewOrderScreen> createState() => _NewOrderScreenState();
}

class _NewOrderScreenState extends State<NewOrderScreen> {
  final _form = GlobalKey<FormState>();
  final _pickup = TextEditingController();
  final _dropoff = TextEditingController();
  final _desc = TextEditingController();
  bool _saving = false;

  @override
  void dispose() {
    _pickup.dispose();
    _dropoff.dispose();
    _desc.dispose();
    super.dispose();
  }

  String? _required(String? v) =>
      (v == null || v.trim().isEmpty) ? 'Campo obligatorio' : null;

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _saving = true);
    try {
      await widget.api.createOrder(
        pickup: _pickup.text.trim(),
        dropoff: _dropoff.text.trim(),
        description: _desc.text.trim(),
      );
      if (mounted) Navigator.of(context).pop(true);
    } catch (e) {
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Error: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Nuevo pedido')),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _pickup,
              decoration:
                  const InputDecoration(labelText: 'Dirección de recogida'),
              validator: _required,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _dropoff,
              decoration:
                  const InputDecoration(labelText: 'Dirección de entrega'),
              validator: _required,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _desc,
              decoration:
                  const InputDecoration(labelText: 'Descripción (opcional)'),
              maxLines: 2,
            ),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: _saving ? null : _submit,
              child: Text(_saving ? 'Enviando…' : 'Crear pedido'),
            ),
          ],
        ),
      ),
    );
  }
}
