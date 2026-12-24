# TukarGo

Pedir un motocarro en Cartago para llevar materiales de ferretería, muebles o un trasteo, con precio claro y entrega segura.

Hackathon TutAIna, Cartago (Valle del Cauca), 19 de diciembre de 2026.

## El problema
Quien remodela una casa en Cartago, o se trastea de barrio, hoy contrata el motocarro por llamada o por recomendación. No sabe cuánto va a costar hasta que negocia, no sabe si el vehículo aguanta el peso, y entrega su carga a alguien que no puede verificar. El motocarrero, por su parte, no tiene una forma ordenada de recibir pedidos ni de cobrar.

## La solución
Dos apps móviles y un portal web:

- **App Cliente:** elige una ferretería o mueblería (o describe un trasteo con peso y qué lleva), ve en un medidor cuánto va del límite de 550 kg del motocarro, recibe el precio calculado por reglas y sigue el pedido. El cliente tiene un código de 4 dígitos que solo él conoce.
- **App Motocarrero:** ve las solicitudes cercanas, acepta, avanza el viaje y cierra la entrega pidiendo el código al cliente. Maneja su rango, sus ganancias y el saldo en efectivo que debe girar a las tiendas, con límites que pausan el efectivo.
- **Portal de empresas (diseño web):** la ferretería publica su catálogo y despacha pedidos.

La confianza es parte del producto: el motocarrero ve la dirección de entrega solo al recoger la carga, y el pedido no se cierra sin el código del cliente.

## Por qué aplica a Cartago
Cartago es una ciudad intermedia donde el motocarro ya es el vehículo cotidiano de carga liviana. Los comercios son ferreterías, depósitos y mueblerías del centro y de las avenidas principales, y los trayectos son cortos: la tarifa base cubre el casco urbano y cobra distancia solo pasado 1,5 km.

## Cómo probarlo
1. Instale los dos APK que genera el workflow **Build Android** (pestaña Actions, artefactos `tukargo-cliente-apk` y `tukargo-motocarrero-apk`).
2. En cada app use **Usar cuenta de ejemplo**.
3. En Cliente pida los materiales de una ferretería. En Motocarrero acepte la solicitud, avance hasta **Entregar pedido** y escriba el código que muestra la app Cliente.

Sin API, las apps usan datos en memoria (modo demostración): el código de entrega es siempre `4829` y la bandeja del motocarrero trae solicitudes de ejemplo. Con `API_URL` apuntando al Worker desplegado, las dos apps comparten los pedidos reales. El guion completo está en `docs/DEMO.md` y `docs/ESCENARIO_DEMO.md`.

Partes simuladas en esta versión: el código por SMS del motocarrero, el pago del saldo y el pago con Nequi.

## Cómo usamos la IA
Solo para construir: generación de código y revisión (Flutter, Rust, SQL y CI). La app no incluye funciones de IA; el precio sale de reglas explícitas en `mobile/lib/core/pricing.dart`, con pruebas.

## Qué aprendimos
- El límite de 550 kg define el servicio: sin un medidor de capacidad el cliente no sabe si su pedido cabe.
- Lo difícil no es mover la carga sino confiar en quien la lleva. De ahí los códigos de entrega y la dirección que se revela al recoger.
- El efectivo obliga a llevar una cuenta entre motocarrero y tienda, y a poner límites para que el saldo no crezca sin control.

## Tecnología

| Capa | Tecnología |
|------|-----------|
| Apps móviles | Flutter (`mobile/`) |
| API | Rust compilado a WebAssembly en Cloudflare Workers (`api/`) |
| Base de datos | Cloudflare D1 (SQLite) |
| CI/CD | GitHub Actions |

## Estructura

```
api/      Worker en Rust + migraciones D1
mobile/   Flutter: app Cliente y app Motocarrero sobre un núcleo común (lib/core)
prototipos/  Maquetas HTML de diseño, solo como referencia
docs/     Plan, arquitectura y contrato del API, catálogo y demostración
.github/  CI, build de APK y deploy del Worker
```

El contrato del API está en `docs/ARCHITECTURE.md`.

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

- Autenticación real y verificación por SMS.
- Portal de empresas conectado al API y apps de Flutter para tiendas.
- Código de la tienda, código de salida y radio de 50 m en el flujo de entrega.
- Seguimiento en vivo con mapa y ubicación.
- Pagos con Nequi y validación del marco legal del transporte de carga.
- Firma de release para Play Store.

## Licencia

MIT. Ver `LICENSE`.
