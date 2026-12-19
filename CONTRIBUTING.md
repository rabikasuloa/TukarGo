# Flujo de trabajo del equipo (3 personas)

## Áreas sugeridas (una persona responsable por área, todas pueden tocar todo vía PR)
| Área | Carpeta | Responsable |
|---|---|---|
| Núcleo Flutter y app Cliente | `mobile/lib/core`, `mobile/lib/cliente` | Rubel |
| API y base de datos | `api/` | Kent |
| App Motocarrero, CI/CD, demo y presentación | `mobile/lib/motocarrero`, `.github/`, `docs/` | Stiven |

Al cambiar el contrato del API, Kent avisa a Rubel y Stiven en el PR. Kent publica el contrato v1 en `docs/ARCHITECTURE.md` en los primeros 30 minutos para no bloquear a nadie.

## Ramas y commits
- `main` siempre desplegable. Durante la hackathon: PR con CI en verde y merge rápido, sin aprobación obligatoria.
- Ramas: `feat/<tema>`, `fix/<tema>`, `chore/<tema>`.
- Commits en español, imperativo corto: `Agrega ruta de asignación de pedidos`.
- Rebase sobre `main` antes de pedir revisión.

## Pull requests
- Describe qué y por qué; adjunta captura si hay cambio visual.
- Checklist: formato, lint, tests, `docs/ARCHITECTURE.md` actualizado si cambió el contrato.
- Cada persona revisa lo que genera su IA; el PR lo firma un humano. Las IAs leen `AGENTS.md`.

## Configuración inicial por persona
1. Instalar Flutter estable, Rust (`rustup target add wasm32-unknown-unknown`) y Node 20+.
2. `cd api && npx wrangler login` (cada quien usa su cuenta o un D1 local con `--local`).
3. `cd mobile && flutter create --org com.tukargo --project-name tukargo --platforms=android,ios .`

## Una sola vez (Stiven)
- Crear la D1 de producción y poner el `database_id` en `api/wrangler.toml`.
- Agregar secrets/variables de GitHub (ver `AGENTS.md`).
- Activar protección de rama en `main` (solo CI en verde).
- A las 4:00 p. m.: agregar licencia MIT y pasar el repositorio a público.
