# TukarGo — contexto para agentes de IA

Léelo completo antes de tocar código. Idioma del proyecto: **español** (UI, commits, docs, PRs); identificadores de código en inglés.

## Qué es
Plataforma para pedir servicios de motocarro en Cartago (Valle del Cauca). Dos apps móviles sobre una misma base de Flutter:
- **Cliente** (`lib/main_cliente.dart`): un solo rol, Usuario. Pide materiales de ferretería o mueblería, o un trasteo (peso, qué lleva y descripción), y sigue el estado.
- **Motocarrero** (`lib/main_motocarrero.dart`): recibe solicitudes, acepta y avanza los estados. La desarrolla otra persona del equipo.

Equipo: Kent (API en Rust), Rubel y su equipo de apoyo (núcleo Flutter y app Cliente), Stiven (app Motocarrero, CI, demo). Plan en `docs/PLAN.md`, contrato del API en `docs/ARCHITECTURE.md`, demostración en `docs/DEMO.md`.
Estado: app Cliente completa con datos en memoria; falta conectarla al API.

## Stack (no cambiarlo sin acuerdo del equipo)
- **mobile/**: Flutter (Dart ≥ 3.5), Material 3, paquete `http`. Plataforma objetivo inicial: Android.
- **api/**: Rust compilado a WebAssembly, crate `worker` 0.9, corre en Cloudflare Workers.
- **DB**: Cloudflare D1 (SQLite). Binding `DB`. Migraciones en `api/migrations/` (`NNNN_nombre.sql`, solo hacia adelante, nunca editar una ya aplicada).
- **CI/CD**: GitHub Actions (`.github/workflows/`).

## Estructura
```
api/src/lib.rs              Worker en Rust (pendiente de adaptar al contrato v1)
api/migrations/             Esquema D1
mobile/lib/core/            Compartido por las dos apps: tema, modelos, precios, repositorios
mobile/lib/cliente/         App Cliente: pantallas, widgets y estado (provider)
mobile/lib/motocarrero/     App Motocarrero (por crear)
mobile/assets/data/         catalog.json: tiendas y productos (ver docs/CATALOGO.md)
mobile/assets/img/          Fotos optimizadas del catálogo
mobile/tool/                prepare_android.sh genera android/ (no se versiona)
docs/                       ARCHITECTURE, PLAN, CATALOGO, DEMO
```
`mobile/android` e `ios` NO están versionadas: ejecute `mobile/tool/prepare_android.sh cliente` (o `motocarrero`).
El prototipo web (`index.html`, `app.js`, `styles.css`, `assets/`) quedó como referencia visual; la app real es Flutter.

## Comandos
```bash
# API
cd api && cargo fmt && cargo clippy --target wasm32-unknown-unknown -- -D warnings
cargo check                       # verificación rápida nativa
npx wrangler dev                  # servidor local en :8787
npx wrangler d1 migrations apply tukargo --local

# App
cd mobile && flutter pub get && flutter analyze --no-fatal-infos && flutter test
flutter run                                              # app Cliente con datos en memoria
flutter run -t lib/main_motocarrero.dart                 # app Motocarrero
flutter run --dart-define=API_URL=http://10.0.2.2:8787   # contra wrangler dev desde el emulador
```
Antes de abrir PR deben pasar: `cargo fmt --check`, clippy sin warnings, `flutter analyze` y `flutter test`.

## Reglas
1. **El contrato del API vive en `docs/ARCHITECTURE.md`.** Si cambias una ruta o un campo JSON, actualiza ese doc y el modelo Dart en el mismo PR.
2. JSON del API en `snake_case`; modelos Dart en `camelCase` con `fromJson` explícito.
3. SQL siempre con parámetros (`?1`, `.bind`), nunca concatenar strings.
4. Errores del API: `{"error": "mensaje"}` con código HTTP correcto.
5. No commitear secretos (`.env`, `.dev.vars`, keystores, tokens). Los secretos van en GitHub Secrets / `wrangler secret`.
6. No agregar dependencias pesadas sin avisar; el Worker tiene límite de tamaño del binario wasm.
7. Cambios pequeños y enfocados; un PR = un tema. No reformatear archivos ajenos.
8. Ramas cortas (`feat/...`), PR hacia `main` con CI en verde y merge rápido; no hace falta aprobación obligatoria durante la hackathon. No hacer push directo a `main`.
9. Tests para lógica nueva (Rust: `#[cfg(test)]` en lógica pura; Flutter: `flutter_test`).
10. Si algo del scaffold es ambiguo, pregunta al humano antes de inventar arquitectura.
11. **La app no incluye funciones de IA** (ni chat, ni asistentes, ni estimadores). La IA se usa solo para desarrollar. El precio sugerido se calcula con reglas explícitas en el API.
12. Aspecto profesional, sin rastros de generación automática: sin emojis en UI, código ni docs; sin íconos de destellos; textos en español colombiano natural; precios con formato `$85.000`; barrios y referencias reales de Cartago; comentarios de código escasos y solo cuando aclaran el porqué; nada de textos de ejemplo genéricos ("Lorem", "Item 1").
13. Nunca subir llaves ni contraseñas: el repo será público a las 4:00 p. m.
14. Íconos solo de `Icons.*` de Flutter; sin emojis ni sonidos. Fuente Schibsted Grotesk (incluida en `assets/fonts`), sin descargar nada en ejecución: la demo debe funcionar sin internet.
15. Tarifas en `lib/core/pricing.dart` con pruebas en `test/pricing_test.dart`. Si cambia una tarifa, cambie la prueba.
16. Datos reales de tiendas y productos: solo en `assets/data/catalog.json` (ver `docs/CATALOGO.md`), con fotos propias o con permiso.

## Limitaciones conocidas
- Sin autenticación real: el cliente se identifica solo por su celular y la cuenta vive en el dispositivo.
- El rol Tienda se eliminó; solo hay Usuario y Motocarrero.
- `wrangler.toml` tiene un `database_id` de placeholder.
- CORS abierto (`*`) solo para desarrollo; restringir antes de producción.

## Variables y secretos
| Nombre | Dónde | Uso |
|---|---|---|
| `CLOUDFLARE_API_TOKEN` | GitHub Secret | Deploy del Worker |
| `CLOUDFLARE_ACCOUNT_ID` | GitHub Secret | Deploy del Worker |
| `API_URL` | GitHub Variable | URL del Worker para el build del APK |
