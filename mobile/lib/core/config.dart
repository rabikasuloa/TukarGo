/// URL del API (Cloudflare Worker). Si va vacía, la app usa datos en memoria.
/// Ejemplo: flutter run --dart-define=API_URL=https://tukargo-api.<cuenta>.workers.dev
const String apiUrl = String.fromEnvironment('API_URL');

/// Muestra controles de demostración (avanzar el estado de un pedido sin
/// la app del motocarrero). Se apaga con --dart-define=DEMO_CONTROLS=false.
const bool demoControls = bool.fromEnvironment(
  'DEMO_CONTROLS',
  defaultValue: true,
);

bool get useApi => apiUrl.isNotEmpty;
