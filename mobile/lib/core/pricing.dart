enum TripMode { local, city, perKm }

class Destination {
  const Destination(this.id, this.name, this.baseFee, this.mode);

  final String id;
  final String name;
  final int baseFee;
  final TripMode mode;
}

class FeeBreakdown {
  const FeeBreakdown({
    required this.subtotal,
    required this.base,
    required this.distance,
    required this.weight,
    required this.handling,
    required this.tip,
  });

  final int subtotal;
  final int base;
  final int distance;
  final int weight;
  final int handling;
  final int tip;

  /// Domicilio: tarifa base + distancia extra + recargo por peso.
  int get delivery => base + distance + weight;
  int get total => subtotal + delivery + handling + tip;
  bool get requiresPrepay => total > Pricing.prepayThreshold;
}

/// Reglas de tarifa. Viven aquí (Dart puro, con pruebas) hasta que el API las
/// calcule del lado del servidor.
class Pricing {
  static const int maxWeightKg = 550;
  static const int localBaseFee = 25000;
  static const int perKm = 3400;
  static const double localIncludedKm = 1.5;
  static const int fragileFee = 8000;
  static const int prepayThreshold = 300000;

  static const List<Destination> destinations = [
    Destination('cartago', 'Cartago', 25000, TripMode.local),
    Destination('ansermanuevo', 'Ansermanuevo', 35000, TripMode.city),
    Destination('obando', 'Obando', 90000, TripMode.city),
    Destination('pereira', 'Pereira', 120000, TripMode.city),
    Destination('armenia', 'Armenia', 150000, TripMode.city),
    Destination('other', 'Otro destino', 25000, TripMode.perKm),
  ];

  static const List<int> tipOptions = [0, 3000, 5000, 10000];

  static int weightSurcharge(double kg) {
    if (kg > 400) return 22000;
    if (kg > 250) return 15000;
    if (kg > 100) return 8000;
    return 0;
  }

  /// Pedido de una tienda (ferretería o mueblería).
  static FeeBreakdown quoteStoreOrder({
    required int subtotal,
    required double weightKg,
    required double storeDistanceKm,
    required Destination destination,
    int customKm = 0,
    bool hasFragile = false,
    int tip = 0,
  }) {
    var base = destination.baseFee;
    var distance = 0;
    switch (destination.mode) {
      case TripMode.local:
        if (storeDistanceKm > localIncludedKm) {
          distance = ((storeDistanceKm - localIncludedKm) * perKm).round();
        }
      case TripMode.city:
        break;
      case TripMode.perKm:
        base = localBaseFee;
        distance = (customKm < 0 ? 0 : customKm) * perKm;
    }
    return FeeBreakdown(
      subtotal: subtotal,
      base: base,
      distance: distance,
      weight: weightSurcharge(weightKg),
      handling: hasFragile ? fragileFee : 0,
      tip: tip,
    );
  }

  /// Trasteo o carga sin tienda: referencia por peso dentro de Cartago.
  static FeeBreakdown quoteMove({required double weightKg}) => FeeBreakdown(
        subtotal: 0,
        base: localBaseFee,
        distance: 0,
        weight: weightSurcharge(weightKg),
        handling: 0,
        tip: 0,
      );
}
