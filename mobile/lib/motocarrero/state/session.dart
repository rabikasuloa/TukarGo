import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

const List<double> motocarroCapacities = [350, 450, 550];

String _digits(String s) => s.replaceAll(RegExp(r'\D'), '');

class DriverProfile {
  const DriverProfile({
    required this.name,
    required this.phone,
    required this.plate,
    required this.capacityKg,
  });

  final String name;
  final String phone;
  final String plate;
  final double capacityKg;

  DriverProfile copyWith({
    String? name,
    String? phone,
    String? plate,
    double? capacityKg,
  }) =>
      DriverProfile(
        name: name ?? this.name,
        phone: phone ?? this.phone,
        plate: plate ?? this.plate,
        capacityKg: capacityKg ?? this.capacityKg,
      );

  factory DriverProfile.fromJson(Map<String, dynamic> j) => DriverProfile(
        name: j['name'] as String,
        phone: j['phone'] as String,
        plate: j['plate'] as String,
        capacityKg: (j['capacity_kg'] as num).toDouble(),
      );

  Map<String, dynamic> toJson() => {
        'name': name,
        'phone': phone,
        'plate': plate,
        'capacity_kg': capacityKg,
      };
}

class MotocarreroSession extends ChangeNotifier {
  MotocarreroSession(this._prefs) {
    final raw = _prefs.getString('driver_account');
    if (raw != null) {
      _account =
          DriverProfile.fromJson(jsonDecode(raw) as Map<String, dynamic>);
      if (_prefs.getBool('driver_signed_in') ?? false) profile = _account;
    }
    available = _prefs.getBool('driver_available') ?? true;
    _acceptedIds = List<String>.from(
        _prefs.getStringList('driver_accepted_ids') ?? const []);
  }

  final SharedPreferences _prefs;
  DriverProfile? _account;
  DriverProfile? profile;
  bool available = true;
  List<String> _acceptedIds = [];

  bool get signedIn => profile != null;

  List<String> get acceptedIds => List.unmodifiable(_acceptedIds);

  /// Devuelve un mensaje de error, o null si ingresó.
  Future<String?> signIn(String phone) async {
    final saved = _account;
    if (saved == null || _digits(saved.phone) != _digits(phone)) {
      return 'No encontramos una cuenta con ese celular. Regístrese primero.';
    }
    profile = saved;
    await _prefs.setBool('driver_signed_in', true);
    notifyListeners();
    return null;
  }

  Future<void> register(DriverProfile p) async {
    _account = p;
    profile = p;
    await _prefs.setString('driver_account', jsonEncode(p.toJson()));
    await _prefs.setBool('driver_signed_in', true);
    notifyListeners();
  }

  Future<void> updateProfile(DriverProfile p) async {
    _account = p;
    profile = p;
    await _prefs.setString('driver_account', jsonEncode(p.toJson()));
    notifyListeners();
  }

  Future<void> useExampleAccount() => register(const DriverProfile(
        name: 'Jhonatan Ruiz',
        phone: '315 482 1930',
        plate: 'MTC-482',
        capacityKg: 550,
      ));

  Future<void> setAvailable(bool value) async {
    available = value;
    await _prefs.setBool('driver_available', value);
    notifyListeners();
  }

  Future<void> rememberAccepted(String orderId) async {
    if (_acceptedIds.contains(orderId)) return;
    _acceptedIds = [..._acceptedIds, orderId];
    await _prefs.setStringList('driver_accepted_ids', _acceptedIds);
    notifyListeners();
  }

  Future<void> signOut() async {
    profile = null;
    await _prefs.setBool('driver_signed_in', false);
    notifyListeners();
  }
}

/// Pestaña activa de la barra inferior.
class MotocarreroTab extends ChangeNotifier {
  int index = 0;

  void go(int i) {
    index = i;
    notifyListeners();
  }
}
