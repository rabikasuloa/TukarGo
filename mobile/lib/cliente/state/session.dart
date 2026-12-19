import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/models/app_user.dart';

const List<String> cities = [
  'Cartago',
  'Ansermanuevo',
  'Obando',
  'Pereira',
  'Armenia',
];

String _digits(String s) => s.replaceAll(RegExp(r'\D'), '');

class Session extends ChangeNotifier {
  Session(this._prefs) {
    final raw = _prefs.getString('account');
    if (raw != null) {
      _account = AppUser.fromJson(jsonDecode(raw) as Map<String, dynamic>);
      if (_prefs.getBool('signed_in') ?? false) user = _account;
    }
  }

  final SharedPreferences _prefs;
  AppUser? _account;
  AppUser? user;

  bool get signedIn => user != null;

  /// Devuelve un mensaje de error, o null si ingresó.
  Future<String?> signIn(String phone) async {
    final saved = _account;
    if (saved == null || _digits(saved.phone) != _digits(phone)) {
      return 'No encontramos una cuenta con ese celular. Regístrese primero.';
    }
    user = saved;
    await _prefs.setBool('signed_in', true);
    notifyListeners();
    return null;
  }

  Future<void> register(AppUser u) async {
    _account = u;
    user = u;
    await _prefs.setString('account', jsonEncode(u.toJson()));
    await _prefs.setBool('signed_in', true);
    notifyListeners();
  }

  Future<void> useExampleAccount() => register(const AppUser(
        id: '3124567890',
        name: 'Carlos Pérez',
        phone: '312 456 7890',
        city: 'Cartago',
        address: 'Calle 10 # 4-15, El Ciprés, Cartago',
      ));

  Future<void> updateAddress(String address) async {
    final u = user;
    if (u == null) return;
    user = u.copyWith(address: address);
    _account = user;
    await _prefs.setString('account', jsonEncode(user!.toJson()));
    notifyListeners();
  }

  Future<void> signOut() async {
    user = null;
    await _prefs.setBool('signed_in', false);
    notifyListeners();
  }
}

/// Pestaña activa de la barra inferior (para saltar a Órdenes al pedir).
class ShellTab extends ChangeNotifier {
  int index = 0;

  void go(int i) {
    index = i;
    notifyListeners();
  }
}
