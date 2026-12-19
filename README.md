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
api/      Worker en Rust + migraciones D1
mobile/   Flutter: app Cliente y app Motocarrero sobre un núcleo común (lib/core)
docs/     Plan, arquitectura y contrato del API, catálogo y demostración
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
# App (datos en memoria, sin API)
cd mobile
flutter pub get
flutter run                                  # app Cliente
flutter run -t lib/main_motocarrero.dart     # app Motocarrero
tool/prepare_android.sh cliente              # genera android/ la primera vez

# API
cd api
npx wrangler d1 create tukargo               # copia el database_id a wrangler.toml
npx wrangler d1 migrations apply tukargo --local
npx wrangler dev                             # http://localhost:8787
flutter run --dart-define=API_URL=http://10.0.2.2:8787   # (desde mobile/) contra el API local
```

El catálogo de tiendas y productos se edita en `mobile/assets/data/catalog.json` (ver `docs/CATALOGO.md`).
El plan de demostración está en `docs/DEMO.md`.

## CI/CD

- **CI** (`ci.yml`): fmt, clippy y build wasm del API; analyze y test de Flutter.
- **Deploy API** (`deploy-api.yml`): migraciones D1 + `wrangler deploy` al hacer push a `main` con cambios en `api/`.
  Requiere los secrets `CLOUDFLARE_API_TOKEN` y `CLOUDFLARE_ACCOUNT_ID`.
- **Build Android** (`android-build.yml`): un APK por app (cliente y motocarrero) como artefacto, manual o al crear un tag `v*`.
  Opcional: variables de repo `API_URL` (URL del Worker) y `DEMO_CONTROLS` (`false` oculta los controles de demostración).

## Pendiente

- Autenticación (clientes / repartidores) y roles.
- Seguimiento en vivo (Durable Objects + ubicación).
- Firma de release para Play Store.
