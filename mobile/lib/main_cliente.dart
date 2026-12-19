import 'package:flutter/material.dart';

import 'screens/orders_screen.dart';

void main() => runApp(const TukarGoApp());

class TukarGoApp extends StatelessWidget {
  const TukarGoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'TukarGo',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorSchemeSeed: const Color(0xFFFF6B00),
        useMaterial3: true,
      ),
      home: const OrdersScreen(),
    );
  }
}
