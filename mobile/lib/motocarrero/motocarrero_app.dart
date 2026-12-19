import 'package:flutter/material.dart';

import 'screens/inicio_screen.dart';

class MotocarreroApp extends StatelessWidget {
  const MotocarreroApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'TukarGo Motocarrero',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorSchemeSeed: const Color(0xFFFF6B00),
        useMaterial3: true,
      ),
      home: const InicioScreen(),
    );
  }
}
