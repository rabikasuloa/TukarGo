class Order {
  final String id;
  final String pickupAddress;
  final String dropoffAddress;
  final String description;
  final String status;
  final DateTime createdAt;

  const Order({
    required this.id,
    required this.pickupAddress,
    required this.dropoffAddress,
    required this.description,
    required this.status,
    required this.createdAt,
  });

  factory Order.fromJson(Map<String, dynamic> j) => Order(
        id: j['id'] as String,
        pickupAddress: j['pickup_address'] as String,
        dropoffAddress: j['dropoff_address'] as String,
        description: (j['description'] ?? '') as String,
        status: j['status'] as String,
        createdAt: DateTime.parse(j['created_at'] as String),
      );

  String get statusLabel => switch (status) {
        'pending' => 'Pendiente',
        'assigned' => 'Asignado',
        'picked_up' => 'Recogido',
        'delivered' => 'Entregado',
        'cancelled' => 'Cancelado',
        _ => status,
      };
}
