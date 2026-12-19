import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/models/app_user.dart';
import '../../core/theme.dart';
import '../state/session.dart';
import '../widgets/common.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _loginKey = GlobalKey<FormState>();
  final _registerKey = GlobalKey<FormState>();
  final _loginPhone = TextEditingController();
  final _name = TextEditingController();
  final _phone = TextEditingController();
  final _address = TextEditingController();
  int _mode = 0;
  String _city = 'Cartago';

  @override
  void dispose() {
    _loginPhone.dispose();
    _name.dispose();
    _phone.dispose();
    _address.dispose();
    super.dispose();
  }

  String? _required(String? v) =>
      (v == null || v.trim().isEmpty) ? 'Campo obligatorio' : null;

  String? _phoneRule(String? v) {
    final digits = (v ?? '').replaceAll(RegExp(r'\D'), '');
    return digits.length == 10 ? null : 'Ingrese los 10 dígitos del celular';
  }

  Future<void> _signIn() async {
    if (!_loginKey.currentState!.validate()) return;
    final error = await context.read<Session>().signIn(_loginPhone.text);
    if (error != null && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error)));
    }
  }

  Future<void> _register() async {
    if (!_registerKey.currentState!.validate()) return;
    final phone = _phone.text.trim();
    await context.read<Session>().register(AppUser(
          id: phone.replaceAll(RegExp(r'\D'), ''),
          name: _name.text.trim(),
          phone: phone,
          city: _city,
          address: '${_address.text.trim()}, $_city',
        ));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 36, 24, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Wordmark(size: 36),
              const SizedBox(height: 10),
              const Text(
                'Materiales, muebles y trasteos en motocarro, en Cartago.',
                style: AppText.muted,
              ),
              const SizedBox(height: 28),
              SizedBox(
                width: double.infinity,
                child: SegmentedButton<int>(
                  showSelectedIcon: false,
                  segments: const [
                    ButtonSegment(value: 0, label: Text('Ingresar')),
                    ButtonSegment(value: 1, label: Text('Registrarme')),
                  ],
                  selected: {_mode},
                  onSelectionChanged: (s) => setState(() => _mode = s.first),
                  style: ButtonStyle(
                    backgroundColor: WidgetStateProperty.resolveWith(
                      (s) => s.contains(WidgetState.selected)
                          ? AppColors.greenSoft
                          : Colors.white,
                    ),
                    foregroundColor: WidgetStateProperty.resolveWith(
                      (s) => s.contains(WidgetState.selected)
                          ? AppColors.green
                          : AppColors.muted,
                    ),
                    minimumSize: const WidgetStatePropertyAll(Size.fromHeight(48)),
                    side: const WidgetStatePropertyAll(BorderSide(color: AppColors.line)),
                  ),
                ),
              ),
              const SizedBox(height: 22),
              if (_mode == 0) _loginForm() else _registerForm(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _loginForm() {
    return Form(
      key: _loginKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextFormField(
            controller: _loginPhone,
            keyboardType: TextInputType.phone,
            decoration: inputDeco('Número de celular', prefixText: '+57  '),
            validator: _phoneRule,
          ),
          const SizedBox(height: 18),
          PrimaryButton(label: 'Ingresar', onPressed: _signIn),
          const SizedBox(height: 6),
          Center(
            child: TextButton(
              onPressed: () => context.read<Session>().useExampleAccount(),
              child: const Text('Usar cuenta de ejemplo'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _registerForm() {
    return Form(
      key: _registerKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextFormField(
            controller: _name,
            textCapitalization: TextCapitalization.words,
            decoration: inputDeco('Nombre completo'),
            validator: _required,
          ),
          const SizedBox(height: 14),
          TextFormField(
            controller: _phone,
            keyboardType: TextInputType.phone,
            decoration: inputDeco('Número de celular', prefixText: '+57  '),
            validator: _phoneRule,
          ),
          const SizedBox(height: 14),
          const Text('Ciudad', style: AppText.small),
          const SizedBox(height: 6),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final c in cities)
                ChoiceChip(
                  label: Text(c),
                  selected: _city == c,
                  selectedColor: AppColors.greenSoft,
                  backgroundColor: Colors.white,
                  side: BorderSide(
                    color: _city == c ? AppColors.green : AppColors.line,
                  ),
                  showCheckmark: false,
                  onSelected: (_) => setState(() => _city = c),
                ),
            ],
          ),
          const SizedBox(height: 14),
          TextFormField(
            controller: _address,
            decoration: inputDeco(
              'Dirección habitual de entrega',
              hint: 'Calle 10 # 4-15, El Ciprés',
            ),
            validator: _required,
          ),
          const SizedBox(height: 18),
          PrimaryButton(label: 'Crear cuenta', onPressed: _register),
        ],
      ),
    );
  }
}
