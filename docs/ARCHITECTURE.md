# Arquitectura de TukarGo

```
┌──────────────┐   HTTPS/JSON   ┌────────────────────────┐   SQL   ┌────────┐
│ App Flutter  │ ─────────────▶ │ Worker Rust (wasm)     │ ──────▶ │  D1    │
│ (Android)    │ ◀───────────── │ Cloudflare edge        │ ◀────── │ SQLite │
└──────────────┘                └────────────────────────┘         └────────┘
        ▲                                   ▲
        └──── GitHub Actions: build APK ────┴──── deploy (wrangler) ────
```

## Contrato del API (v0)
Base: `API_URL` (local `http://localhost:8787`). Todo en JSON UTF-8. Errores: `{"error": "..."}`.

### Order
| Campo | Tipo | Notas |
|---|---|---|
| `id` | string (UUID v4) | generado por el servidor |
| `pickup_address` | string | obligatorio |
| `dropoff_address` | string | obligatorio |
| `description` | string | opcional, default `""` |
| `status` | enum | `pending`, `assigned`, `picked_up`, `delivered`, `cancelled` |
| `created_at`, `updated_at` | string ISO-8601 UTC | |

### Rutas
| Método | Ruta | Body | Respuesta |
|---|---|---|---|
| GET | `/health` | — | `{"ok":true}` |
| GET | `/orders` | — | `Order[]` (máx. 100, más recientes primero) |
| POST | `/orders` | `{pickup_address, dropoff_address, description?}` | `201 Order` |
| GET | `/orders/:id` | — | `Order` o `404` |
| PATCH | `/orders/:id/status` | `{status}` | `Order`, `400` si estado inválido, `404` |

## Flujo de estados
`pending → assigned → picked_up → delivered`; `cancelled` desde `pending` o `assigned`. (Hoy el API no valida transiciones; pendiente.)

## Hoja de ruta sugerida
1. Autenticación y roles (cliente / repartidor).
2. Asignación de pedidos a repartidores.
3. Ubicación y seguimiento en vivo (Durable Objects o polling).
4. Notificaciones push.
5. Firma de release y publicación en Play Store.
