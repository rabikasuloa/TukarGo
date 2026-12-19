import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../cliente/widgets/common.dart';
import '../../core/config.dart';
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
  final _phone = TextEditingController();
  final _code = TextEditingController();

  @override
  void dispose() {
    _name.dispose();
    _plate.dispose();
    _phone.dispose();
    _code.dispose();
    super.dispose();
  }

  void _toast(String? message) {
    if (message != null && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
    }
  }

  Future<void> _sendCode() async {
    _toast(await context.read<DriverSession>().requestCode(
          _name.text,
          _plate.text,
          _phone.text,
        ));
  }

  Future<void> _confirm() async {
    _toast(await context.read<DriverSession>().confirmCode(_code.text));
  }

  @override
  Widget build(BuildContext context) {
    final session = context.watch<DriverSession>();
    final pending = session.pendingCode != null;
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 48, 24, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Wordmark(size: 36),
              const SizedBox(height: 8),
              const Tag('Motocarrero'),
              const SizedBox(height: 10),
              const Text(
                'Reciba pedidos de ferretería, mueblería y trasteos cerca de usted.',
                style: AppText.muted,
              ),
              const SizedBox(height: 28),
              if (!pending) ...[
                TextField(
                  controller: _name,
                  textCapitalization: TextCapitalization.words,
                  decoration: inputDeco('Nombre completo', icon: Icons.person_outline),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _plate,
                        textCapitalization: TextCapitalization.characters,
                        decoration: inputDeco('Placa', hint: 'MTC-482'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextField(
                        controller: _phone,
                        keyboardType: TextInputType.phone,
                        decoration: inputDeco('Celular', hint: '315 890 1234'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 22),
                PrimaryButton(label: 'Enviar código al celular', onPressed: _sendCode),
                const SizedBox(height: 8),
                TextButton(
                  onPressed: () => session.signInExample(),
                  child: const Text('Usar cuenta de ejemplo'),
                ),
              ] else ...[
                Panel(
                  color: AppColors.greenSoft,
                  borderColor: AppColors.greenSoft,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Confirmar identidad', style: AppText.bodyBold),
                      const SizedBox(height: 4),
                      Text(
                        'Enviamos un código de 4 dígitos al ${session.pendingPhone}.',
                        style: AppText.small.copyWith(color: AppColors.ink),
                      ),
                    ],
                  ),
                ),
                if (demoControls) ...[
                  const SizedBox(height: 12),
                  Panel(
                    color: AppColors.amberSoft,
                    borderColor: AppColors.amberSoft,
                    child: Row(
                      children: [
                        const Icon(Icons.sms_outlined, color: AppColors.amberInk),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            'Simulación de SMS: su código es ${session.pendingCode}',
                            style: AppText.small.copyWith(
                              color: AppColors.amberInk,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 16),
                TextField(
                  controller: _code,
                  maxLength: 4,
                  keyboardType: TextInputType.number,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 8,
                  ),
                  decoration: inputDeco('Código recibido', hint: '0000')
                      .copyWith(counterText: ''),
                ),
                const SizedBox(height: 16),
                PrimaryButton(label: 'Confirmar e ingresar', onPressed: _confirm),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    TextButton(onPressed: _sendCode, child: const Text('Reenviar código')),
                    TextButton(
                      onPressed: () => session.cancelCode(),
                      child: const Text('Cambiar datos'),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
