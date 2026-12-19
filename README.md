# TukarGo

App de delivery y logística.

| Capa | Tecnología |
|------|-----------|
| App móvil | Flutter (`mobile/`) |
| API | Rust → WebAssembly en Cloudflare Workers (`api/`) |
| Base de datos | Cloudflare D1 (SQLite) |
| CI/CD | GitHub Actions |

## Estructura

```
api/      Worker en Rust (rutas /orders, /health) + migraciones D1
mobile/   App Flutter (lista y creación de pedidos)
.github/  CI, build de APK y deploy del Worker
```

## API

| Método | Ruta | Descripción |
|--------|------|-------------|
| GET | `/health` | Estado |
| GET | `/orders` | Últimos 100 pedidos |
| POST | `/orders` | Crea pedido `{pickup_address, dropoff_address, description?}` |
| GET | `/orders/:id` | Detalle |
| PATCH | `/orders/:id/status` | `{status}`: pending, assigned, picked_up, delivered, cancelled |

## Desarrollo local

```bash
# API
cd api
npx wrangler d1 create tukargo            # copia el database_id a wrangler.toml
npx wrangler d1 migrations apply tukargo --local
npx wrangler dev                          # http://localhost:8787

# App (genera las carpetas de plataforma la primera vez)
cd mobile
flutter create --org com.tukargo --project-name tukargo --platforms=android,ios .
flutter run -t lib/main_cliente.dart --dart-define=API_URL=http://10.0.2.2:8787      # app Cliente
flutter run -t lib/main_motocarrero.dart --dart-define=API_URL=http://10.0.2.2:8787   # app Motocarrero
```

## CI/CD

- **CI** (`ci.yml`): fmt, clippy y build wasm del API; analyze y test de Flutter (versión 3.44.9 fijada en los workflows).
- **Deploy API** (`deploy-api.yml`): migraciones D1 + `wrangler deploy` al hacer push a `main` con cambios en `api/`.
  Requiere los secrets `CLOUDFLARE_API_TOKEN` y `CLOUDFLARE_ACCOUNT_ID`.
- **Build Android** (`android-build.yml`): un APK release por app (`tukargo-cliente-apk` y
  `tukargo-motocarrero-apk`), manual o al crear un tag `v*`.
  Opcional: variable de repo `API_URL` con la URL del Worker.

## Pendiente

- Autenticación (clientes / repartidores) y roles.
- Seguimiento en vivo (Durable Objects + ubicación).
- Firma de release para Play Store.
