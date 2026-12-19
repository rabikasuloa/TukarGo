import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../core/data/orders_repository.dart';
import '../../core/models/order.dart';

/// Reúne las solicitudes disponibles y los viajes del motocarrero para que
/// todas las pestañas lean los mismos datos.
class DriverFeed extends ChangeNotifier {
  DriverFeed(OrdersRepository repo, String plate) {
    _subs.add(repo.watchAvailable().listen((v) {
      available = v;
      notifyListeners();
    }));
    _subs.add(repo.watchForDriver(plate).listen((v) {
      mine = v;
      loaded = true;
      notifyListeners();
    }));
  }

  final List<StreamSubscription<List<Order>>> _subs = [];
  List<Order> available = const [];
  List<Order> mine = const [];
  bool loaded = false;

  List<Order> get active => mine.where((o) => o.status.isActive).toList();
  List<Order> get delivered =>
      mine.where((o) => o.status == OrderStatus.delivered).toList();

  @override
  void dispose() {
    for (final s in _subs) {
      s.cancel();
    }
    super.dispose();
  }
}
