# Flujo de trabajo del equipo (3 personas)

## Áreas sugeridas (una persona responsable por área, todas pueden tocar todo vía PR)
| Área | Carpeta | Responsable |
|---|---|---|
| App móvil | `mobile/` | _persona 1_ |
| API y base de datos | `api/` | _persona 2_ |
| Infra, CI/CD, releases y QA | `.github/`, `docs/` | _persona 3_ |

Al cambiar el contrato del API, avisen a la persona de móvil en el PR.

## Ramas y commits
- `main` siempre desplegable y protegida (PR + 1 aprobación + CI verde).
- Ramas: `feat/<tema>`, `fix/<tema>`, `chore/<tema>`.
- Commits en español, imperativo corto: `Agrega ruta de asignación de pedidos`.
- Rebase sobre `main` antes de pedir revisión.

## Pull requests
- Describe qué y por qué; adjunta captura si hay cambio visual.
- Checklist: formato, lint, tests, `docs/ARCHITECTURE.md` actualizado si cambió el contrato.
- Para uso de IA: cada persona revisa lo que genera su IA; el PR lo firma un humano. Las IAs leen `AGENTS.md`.

## Configuración inicial por persona
1. Instalar Flutter estable, Rust (`rustup target add wasm32-unknown-unknown`) y Node 20+.
2. `cd api && npx wrangler login` (cada quien usa su cuenta o un D1 local con `--local`).
3. `cd mobile && flutter create --org com.tukargo --project-name tukargo --platforms=android,ios .`

## Una sola vez (persona 3)
- Crear la D1 de producción y poner el `database_id` en `api/wrangler.toml`.
- Agregar secrets/variables de GitHub (ver `AGENTS.md`).
- Activar protección de rama en `main`.
