import 'package:flutter/material.dart';

import 'core/theme.dart';

/// App Motocarrero: punto de entrada para quien la desarrolle.
/// Use lib/core (modelos, repositorios, tema) y cree sus pantallas en
/// lib/motocarrero/. Ejecutar: flutter run -t lib/main_motocarrero.dart
void main() => runApp(const _MotocarreroApp());

class _MotocarreroApp extends StatelessWidget {
  const _MotocarreroApp();

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'TukarGo Motocarro',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(),
      home: const Scaffold(
        body: Center(child: Text('TukarGo Motocarro', style: AppText.h1)),
      ),
    );
  }
}
