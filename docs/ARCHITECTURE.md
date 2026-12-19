# Arquitectura de TukarGo

```
┌─────────────────┐                  ┌────────────────────────┐   SQL   ┌────────┐
│ App Cliente     │   HTTPS / JSON   │ Worker Rust (wasm)     │ ──────▶ │  D1    │
│ App Motocarrero │ ───────────────▶ │ Cloudflare             │ ◀────── │ SQLite │
│ (Flutter)       │ ◀─────────────── └────────────────────────┘         └────────┘
└─────────────────┘
```

Una sola base de código Flutter (`mobile/`) con dos puntos de entrada:
`lib/main_cliente.dart` y `lib/main_motocarrero.dart`. Lo común vive en `lib/core/`
(modelos, tema, precios, repositorios) y lo propio de cada app en `lib/cliente/` y
`lib/motocarrero/`.

## Contrato del API v1 (propuesto por el cliente; Kent confirma o ajusta)

Todo en JSON UTF-8, claves en `snake_case`. Errores: `{"error": "mensaje"}` con el
código HTTP que corresponda. Los modelos Dart equivalentes están en
`mobile/lib/core/models/order.dart` y no deben divergir de esta tabla.

### Order

| Campo | Tipo | Notas |
|---|---|---|
| `id` | string | lo asigna el servidor (el cliente envía `""`) |
| `user_id` | string | dígitos del celular del cliente |
| `customer_name`, `customer_phone` | string | para que el motocarrero sepa a quién llamar |
| `kind` | enum | `hardware`, `furniture`, `move` |
| `store_name` | string \| null | null en `move` |
| `items` | `OrderItem[]` | vacío en `move` |
| `pickup_address`, `dropoff_address` | string | |
| `weight_kg` | number | máximo 550 |
| `description` | string | texto libre (en `move` es lo que se lleva) |
| `payment_method` | string | `Efectivo contraentrega`, `Nequi`, `Daviplata`, `Tarjeta` |
| `tip`, `subtotal`, `delivery_fee`, `handling_fee`, `total` | integer | pesos COP, sin decimales |
| `status` | enum | ver abajo |
| `driver` | `{name, plate}` \| null | se llena al aceptar |
| `delivery_code` | string \| null | 4 dígitos que genera el servidor. Solo lo recibe el cliente (`POST /orders` y `GET /orders?user_id=`); a los motocarreros se les omite |
| `created_at` | string ISO-8601 UTC | |

`OrderItem`: `{product_id, name, qty, weight_kg, unit_price}`.

### Estados

`published → accepted → picking_up → in_transit → delivered`, o `cancelled`
(el cliente puede cancelar mientras esté `published`). Dos motocarreros que acepten a la vez: el segundo recibe 409.

### Rutas

| Método | Ruta | Cuerpo | Respuesta |
|---|---|---|---|
| GET | `/health` | | `{"ok":true}` |
| POST | `/orders` | `Order` (sin `id`) | `201 Order` |
| GET | `/orders?user_id=X` | | `Order[]` del cliente, recientes primero |
| GET | `/orders?status=published` | | `Order[]` disponibles para el motocarrero (sin `delivery_code`) |
| GET | `/orders?driver_plate=MTC-482` | | `Order[]` de un motocarro (sin `delivery_code`) |
| GET | `/orders/:id` | | `Order` o `404` |
| PATCH | `/orders/:id/status` | `{status, driver?, code?}` | `Order`. `driver` es obligatorio al pasar a `accepted`; `code` es obligatorio al pasar a `delivered` (403 si no coincide) |

El servidor valida: `weight_kg <= 550`, transiciones de estado en orden y que
`total = subtotal + delivery_fee + handling_fee + tip`.

La app Cliente consulta `GET /orders?user_id=` cada 5 segundos (no hay push ni
websockets en esta versión).

## Datos

El catálogo (tiendas y productos) no está en la base: es `mobile/assets/data/catalog.json`
y viaja dentro de la app. Ver `docs/CATALOGO.md`.

## Pendiente

- Código de verificación del motocarrero: hoy se genera en el dispositivo y se muestra en pantalla (simulación). Falta un proveedor de SMS y rutas de verificación en el API.
- Código de la tienda, código de salida y radio de 50 m del diseño web: faltan en el API y en Flutter.
- Pago del saldo del motocarrero: hoy es simulado y se guarda en el dispositivo.
- Autenticación real (hoy el cliente se identifica solo por su celular).
- Reglas de precio en el servidor (hoy están en `mobile/lib/core/pricing.dart`).
- Asignación de pedidos por cercanía y seguimiento en vivo.
