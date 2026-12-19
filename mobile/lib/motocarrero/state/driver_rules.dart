import 'dart:math';

import '../../core/models/order.dart';

/// Con este saldo pendiente el motocarrero deja de recibir pedidos en efectivo.
const int cashDebtLimit = 140000;

/// Con este saldo la cuenta se pausa hasta que se ponga al día.
const int totalDebtLimit = 250000;

enum DriverRank {
  nuevo('Nuevo', '0 a 15 entregas', 'Domicilios estándar', false, 'Sin efectivo'),
  verificado('Verificado', '16 a 50 entregas', 'Mejores domicilios', true, 'Efectivo activo'),
  veterano('Veterano', 'Más de 50 entregas', 'Domicilios prioritarios', true, 'Prioridad');

  const DriverRank(this.label, this.trips, this.benefit, this.allowCash, this.badge);

  final String label;
  final String trips;
  final String benefit;
  final bool allowCash;
  final String badge;

  static DriverRank byTrips(int delivered) => delivered > 50
      ? DriverRank.veterano
      : delivered > 15
          ? DriverRank.verificado
          : DriverRank.nuevo;

  static DriverRank fromName(String? name) => DriverRank.values.firstWhere(
        (r) => r.name == name,
        orElse: () => DriverRank.nuevo,
      );
}

class DriverStats {
  const DriverStats({
    required this.earningsToday,
    required this.tripsToday,
    required this.tripsTotal,
    required this.debt,
    required this.rank,
  });

  final int earningsToday;
  final int tripsToday;
  final int tripsTotal;
  final int debt;
  final DriverRank rank;

  bool get paused => debt >= totalDebtLimit;
  bool get cashBlocked => !rank.allowCash || debt >= cashDebtLimit;

  /// El rango guardado nunca baja del que le corresponde por entregas.
  static DriverStats compute(
    List<Order> mine, {
    required DriverRank storedRank,
    required int paid,
    required DateTime now,
  }) {
    final delivered = mine.where((o) => o.status == OrderStatus.delivered).toList();
    bool isToday(Order o) {
      final d = o.createdAt.toLocal();
      return d.year == now.year && d.month == now.month && d.day == now.day;
    }

    final today = delivered.where(isToday);
    final owed = delivered.fold<int>(0, (s, o) => s + o.owedToStore);
    final byTrips = DriverRank.byTrips(delivered.length);
    return DriverStats(
      earningsToday: today.fold<int>(0, (s, o) => s + o.driverPay),
      tripsToday: today.length,
      tripsTotal: delivered.length,
      debt: max(0, owed - paid),
      rank: storedRank.index >= byTrips.index ? storedRank : byTrips,
    );
  }

  /// Si el motocarrero puede tomar esta solicitud con su rango y saldo actuales.
  bool canTake(Order o) {
    if (paused) return false;
    if (o.isCash && cashBlocked) return false;
    return true;
  }
}
