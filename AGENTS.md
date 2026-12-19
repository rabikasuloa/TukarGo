# TukarGo — contexto para agentes de IA

Léelo completo antes de tocar código. Idioma del proyecto: **español** (UI, commits, docs, PRs); identificadores de código en inglés.

## Qué es
Plataforma para pedir servicios de motocarro en Cartago (Valle del Cauca). Dos apps móviles sobre una misma base de Flutter:
- **Cliente**: se elige rol al registrarse, *Usuario* o *Tienda*. Pide servicios y sigue su estado.
- **Motocarrero**: recibe solicitudes, acepta y avanza los estados.

Servicios: **Ferretería**, **Mueblería** y **Trasteo** (el trasteo lleva datos extra: inventario, pisos, ascensor, ayudantes, desarme, fecha y hora).

Equipo: Kent, Rubel y Stiven, cada uno trabaja con su IA. Contexto del evento y plan en `docs/PLAN.md`.
Estado: scaffold inicial (pedidos genéricos); se reemplaza por el modelo de solicitudes.

## Stack (no cambiarlo sin acuerdo del equipo)
- **mobile/**: Flutter (Dart ≥ 3.5), Material 3, paquete `http`. Plataforma objetivo inicial: Android.
- **api/**: Rust compilado a WebAssembly, crate `worker` 0.9, corre en Cloudflare Workers.
- **DB**: Cloudflare D1 (SQLite). Binding `DB`. Migraciones en `api/migrations/` (`NNNN_nombre.sql`, solo hacia adelante, nunca editar una ya aplicada).
- **CI/CD**: GitHub Actions (`.github/workflows/`).

## Estructura
```
api/src/lib.rs          Router y handlers (dividir en módulos cuando crezca)
api/migrations/         Esquema D1
api/wrangler.toml       Config del Worker (database_id real pendiente)
mobile/lib/models/      Modelos de datos (fromJson)
mobile/lib/services/    ApiClient y servicios
mobile/lib/screens/     Pantallas
mobile/test/            Tests Flutter
docs/ARCHITECTURE.md    Contrato del API y decisiones
CONTRIBUTING.md         Flujo de trabajo del equipo
```
Las carpetas `mobile/android` e `ios` NO están versionadas: se generan con `flutter create --org com.tukargo --project-name tukargo --platforms=android,ios .`

## Comandos
```bash
# API
cd api && cargo fmt && cargo clippy --target wasm32-unknown-unknown -- -D warnings
cargo check                       # verificación rápida nativa
npx wrangler dev                  # servidor local en :8787
npx wrangler d1 migrations apply tukargo --local

# App
cd mobile && flutter pub get && dart format lib test && flutter analyze && flutter test
flutter run --dart-define=API_URL=http://10.0.2.2:8787   # emulador Android -> wrangler dev
```
Antes de abrir PR deben pasar: `cargo fmt --check`, clippy sin warnings, `flutter analyze`, `flutter test`.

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

## Limitaciones conocidas
- Sin autenticación todavía (planeada: tokens + roles cliente/repartidor/admin).
- `wrangler.toml` tiene un `database_id` de placeholder.
- CORS abierto (`*`) solo para desarrollo; restringir antes de producción.

## Variables y secretos
| Nombre | Dónde | Uso |
|---|---|---|
| `CLOUDFLARE_API_TOKEN` | GitHub Secret | Deploy del Worker |
| `CLOUDFLARE_ACCOUNT_ID` | GitHub Secret | Deploy del Worker |
| `API_URL` | GitHub Variable | URL del Worker para el build del APK |
