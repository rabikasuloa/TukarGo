import '../core/models/order.dart';

/// Un motocarro solo recibe pedidos que quepan en su capacidad.
bool fitsCapacity(Order order, double capacityKg) =>
    order.weightKg <= capacityKg;

String kindLabel(OrderKind kind) => switch (kind) {
      OrderKind.hardware => 'Ferretería',
      OrderKind.furniture => 'Mueblería',
      OrderKind.move => 'Trasteo',
    };

/// Texto del botón principal para avanzar un viaje aceptado.
String? nextActionLabel(OrderStatus status) => switch (status) {
      OrderStatus.accepted => 'Iniciar recogida',
      OrderStatus.pickingUp => 'Salir a entregar',
      OrderStatus.inTransit => 'Marcar como entregada',
      _ => null,
    };
