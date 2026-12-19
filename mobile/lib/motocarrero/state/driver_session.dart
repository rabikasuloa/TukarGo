import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/models/order.dart';

/// Motocarrero con sesión en el dispositivo (sin autenticación real todavía).
class DriverSession extends ChangeNotifier {
  DriverSession(this._prefs) {
    final name = _prefs.getString(_nameKey);
    final plate = _prefs.getString(_plateKey);
    if (name != null && plate != null) _driver = Driver(name: name, plate: plate);
  }

  static const _nameKey = 'driver_name';
  static const _plateKey = 'driver_plate';

  final SharedPreferences _prefs;
  Driver? _driver;

  Driver? get driver => _driver;

  /// Devuelve un mensaje de error o null si el ingreso fue válido.
  Future<String?> signIn(String name, String plate) async {
    final cleanName = name.trim();
    final cleanPlate = plate.trim().toUpperCase();
    if (cleanName.length < 3) return 'Escriba su nombre completo';
    if (!RegExp(r'^[A-Z]{3}-?\d{2,3}[A-Z]?$').hasMatch(cleanPlate)) {
      return 'La placa no es válida (ejemplo: MTC-482)';
    }
    final normalized =
        cleanPlate.contains('-') ? cleanPlate : '${cleanPlate.substring(0, 3)}-${cleanPlate.substring(3)}';
    await _prefs.setString(_nameKey, cleanName);
    await _prefs.setString(_plateKey, normalized);
    _driver = Driver(name: cleanName, plate: normalized);
    notifyListeners();
    return null;
  }

  Future<void> signOut() async {
    await _prefs.remove(_nameKey);
    await _prefs.remove(_plateKey);
    _driver = null;
    notifyListeners();
  }
}
