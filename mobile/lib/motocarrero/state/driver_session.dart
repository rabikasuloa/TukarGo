import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/models/order.dart';
import 'driver_rules.dart';

/// Motocarrero con sesión en el dispositivo. El código de verificación es
/// local: todavía no hay proveedor de SMS (ver docs/ARCHITECTURE.md).
class DriverSession extends ChangeNotifier {
  DriverSession(this._prefs) {
    final name = _prefs.getString(_nameKey);
    final plate = _prefs.getString(_plateKey);
    if (name != null && plate != null) {
      _driver = Driver(name: name, plate: plate);
      _phone = _prefs.getString(_phoneKey) ?? '';
      _rank = DriverRank.fromName(_prefs.getString(_rankKey));
      _paid = _prefs.getInt(_paidKey) ?? 0;
    }
  }

  static const _nameKey = 'driver_name';
  static const _plateKey = 'driver_plate';
  static const _phoneKey = 'driver_phone';
  static const _rankKey = 'driver_rank';
  static const _paidKey = 'driver_paid';

  final SharedPreferences _prefs;
  Driver? _driver;
  String _phone = '';
  DriverRank _rank = DriverRank.nuevo;
  int _paid = 0;
  bool _online = true;

  String? _pendingName;
  String? _pendingPlate;
  String? _pendingPhone;
  String? _pendingCode;

  Driver? get driver => _driver;
  String get phone => _phone;
  DriverRank get rank => _rank;
  int get paid => _paid;
  bool get online => _online;

  /// Código enviado, pendiente de confirmar. Solo existe entre los dos pasos.
  String? get pendingCode => _pendingCode;
  String? get pendingPhone => _pendingPhone;

  static String? normalizePlate(String raw) {
    final plate = raw.trim().toUpperCase().replaceAll(' ', '');
    if (!RegExp(r'^[A-Z]{3}-?\d{2,3}[A-Z]?$').hasMatch(plate)) return null;
    return plate.contains('-') ? plate : '${plate.substring(0, 3)}-${plate.substring(3)}';
  }

  /// Paso 1: valida los datos y genera el código. Devuelve un error o null.
  Future<String?> requestCode(String name, String plate, String phone) async {
    if (name.trim().length < 3) return 'Escriba su nombre completo';
    final normalized = normalizePlate(plate);
    if (normalized == null) return 'La placa no es válida (ejemplo: MTC-482)';
    final digits = phone.replaceAll(RegExp(r'\D'), '');
    if (digits.length != 10) return 'Ingrese los 10 dígitos del celular';
    _pendingName = name.trim();
    _pendingPlate = normalized;
    _pendingPhone = digits;
    _pendingCode = (1000 + Random().nextInt(9000)).toString();
    notifyListeners();
    return null;
  }

  Future<void> cancelCode() async {
    _pendingCode = null;
    notifyListeners();
  }

  /// Paso 2: confirma el código y abre la sesión. Devuelve un error o null.
  Future<String?> confirmCode(String code) async {
    if (_pendingCode == null) return 'Solicite un código nuevo';
    if (code.trim() != _pendingCode) return 'Código incorrecto';
    await _start(_pendingName!, _pendingPlate!, _pendingPhone!, DriverRank.nuevo);
    return null;
  }

  Future<void> signInExample() =>
      _start('Jhonatan Ruiz', 'MTC-482', '3158901234', DriverRank.verificado);

  Future<void> _start(String name, String plate, String phone, DriverRank rank) async {
    final sameDriver = _prefs.getString(_plateKey) == plate;
    await _prefs.setString(_nameKey, name);
    await _prefs.setString(_plateKey, plate);
    await _prefs.setString(_phoneKey, phone);
    // Un motocarrero que vuelve a entrar conserva su rango y sus pagos.
    _rank = sameDriver ? DriverRank.fromName(_prefs.getString(_rankKey)) : rank;
    _paid = sameDriver ? (_prefs.getInt(_paidKey) ?? 0) : 0;
    await _prefs.setString(_rankKey, _rank.name);
    await _prefs.setInt(_paidKey, _paid);
    _driver = Driver(name: name, plate: plate);
    _phone = phone;
    _pendingCode = null;
    _online = true;
    notifyListeners();
  }

  void setOnline(bool value) {
    _online = value;
    notifyListeners();
  }

  /// Solo para la demostración: simula el rango del motocarrero.
  Future<void> setRank(DriverRank rank) async {
    _rank = rank;
    await _prefs.setString(_rankKey, rank.name);
    notifyListeners();
  }

  /// Registra un abono al saldo. El pago es simulado en esta versión.
  Future<void> pay(int amount) async {
    _paid += amount;
    await _prefs.setInt(_paidKey, _paid);
    notifyListeners();
  }

  Future<void> signOut() async {
    await _prefs.remove(_nameKey);
    await _prefs.remove(_plateKey);
    await _prefs.remove(_phoneKey);
    _driver = null;
    _pendingCode = null;
    notifyListeners();
  }
}
