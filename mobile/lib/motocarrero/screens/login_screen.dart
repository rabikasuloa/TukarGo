import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../cliente/widgets/common.dart';
import '../../core/theme.dart';
import '../state/driver_session.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _name = TextEditingController();
  final _plate = TextEditingController();

  @override
  void dispose() {
    _name.dispose();
    _plate.dispose();
    super.dispose();
  }

  Future<void> _enter(String name, String plate) async {
    final error = await context.read<DriverSession>().signIn(name, plate);
    if (error != null && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error)));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 48, 24, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Wordmark(size: 36),
              const SizedBox(height: 6),
              const Tag('Motocarrero'),
              const SizedBox(height: 10),
              const Text(
                'Reciba pedidos de ferretería, mueblería y trasteos cerca de usted.',
                style: AppText.muted,
              ),
              const SizedBox(height: 32),
              TextField(
                controller: _name,
                textCapitalization: TextCapitalization.words,
                decoration: inputDeco('Nombre completo', icon: Icons.person_outline),
              ),
              const SizedBox(height: 14),
              TextField(
                controller: _plate,
                textCapitalization: TextCapitalization.characters,
                decoration: inputDeco(
                  'Placa del motocarro',
                  hint: 'MTC-482',
                  icon: Icons.local_shipping_outlined,
                ),
              ),
              const SizedBox(height: 22),
              PrimaryButton(
                label: 'Ingresar',
                onPressed: () => _enter(_name.text, _plate.text),
              ),
              const SizedBox(height: 8),
              TextButton(
                onPressed: () => _enter('Jhonatan Ruiz', 'MTC-482'),
                child: const Text('Usar cuenta de ejemplo'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
