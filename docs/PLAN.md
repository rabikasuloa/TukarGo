# Plan TukarGo — hackathon, 19 de diciembre de 2026

Construcción de 8:00 a. m. a 4:00 p. m. Semifinal en mesa a las 4:00 p. m. (3 min de demo + 2 de preguntas). Final a las 5:25 p. m. (10 min de pitch + 5 de preguntas).

## Problema (hipótesis a validar con mentores)
En Cartago, contratar un motocarro depende del boca a boca y de llamadas. Quien necesita un flete no sabe quién está libre, cuánto debería costar ni si la carga cabe. El motocarrero pierde viajes porque nadie lo encuentra.

Personas concretas: el dueño de una ferretería del centro que despacha cemento y varilla; una familia que se trastea entre barrios; el motocarrero que espera clientes en su esquina.

Alternativas a nombrar y descartar: grupo de WhatsApp, central telefónica, paraderos físicos.

## Alcance de hoy
- **App Cliente** (rol Usuario o Tienda): registro, crear solicitud, precio sugerido, seguimiento, calificación.
- **App Motocarrero**: disponible/no disponible, bandeja de solicitudes según capacidad, aceptar, avanzar estados, historial.
- Una sola base Flutter con dos puntos de entrada (`main_cliente.dart`, `main_motocarrero.dart`); el CI genera dos APK.
- Sin IA en la app. El precio sugerido sale de reglas: base por servicio + distancia por zona + carga + extras (pisos sin ascensor, ayudantes, desarme).
- Fuera de alcance: pagos en línea, push, seguimiento en vivo (consulta cada 5 s), SMS real (ingreso con celular y código simulado).

## Servicios
| Servicio | Datos propios |
|---|---|
| Ferretería | Materiales con peso aproximado, largo máximo (varilla, tubo), pago contra entrega |
| Mueblería | Piezas grandes, fragilidad, armado |
| Trasteo | Tipo de inmueble, inventario con cantidades, pisos y ascensor en origen y destino, ayudantes, desarme, fotos, fecha y hora |

## Modelo de datos mínimo (D1)
- `usuarios(id, rol, nombre, celular, barrio)`; rol: `usuario`, `tienda`, `motocarrero`.
- `motocarros(id, usuario_id, placa, carroceria, capacidad_kg, largo_m, disponible)`.
- `solicitudes(id, solicitante_id, servicio, origen, destino, detalle_json, precio_sugerido, precio_final, estado, motocarrero_id, programada_para)`.
- Fotos en R2.

Estados: `publicada → aceptada → en_camino_recogida → cargando → en_ruta → entregada`, o `cancelada`.

## Reparto
| Persona | Responsabilidad |
|---|---|
| **Kent** | API en Rust, D1, migraciones, reglas de precio, datos semilla de Cartago, despliegue del Worker. Publica el contrato v1 en los primeros 30 min |
| **Rubel** | Núcleo Flutter compartido (tema, cliente HTTP, modelos, ingreso) y app Cliente: formularios por servicio, seguimiento, calificación |
| **Stiven** | App Motocarrero, CI/CD (APK por flavor, deploy), README, guion de demo y pitch |

## Cronograma (hora de Colombia)
| Hora | Hito |
|---|---|
| 8:30–9:15 | Cerrar problema y categoría. Contrato v1 y esquema. Cada uno con Flutter y Rust funcionando. Retirar del scaffold los pedidos genéricos |
| 9:15–12:00 | Corte vertical: solicitud de ferretería de punta a punta (crear, ver, aceptar, avanzar estados) |
| 12:00–14:00 | Mueblería y trasteo con su formulario. Worker desplegado y primer APK por CI. Datos semilla |
| 14:00–15:15 | Precio sugerido por reglas, calificación e historial. Pulido visual y de textos |
| 15:15–16:00 | Congelar funciones. Dos pruebas completas de la demo. Licencia MIT, README según la rúbrica y repo público |
| 16:00–17:00 | Ensayo de demo de 3 min y de pitch de 10 min |

Pasadas completas de demo a las 12:00 y a las 15:00. Si algo se atrasa, se recorta alcance y se avisa de inmediato.

## Demo
Dos celulares o emuladores (uno por rol) contra el Worker desplegado con datos semilla. Recorrido: una ferretería pide el despacho de cemento, el motocarrero lo acepta y entrega; luego un trasteo con inventario. Mostrar qué aprendimos del problema.

## Reglas del evento a recordar
- Repo privado con `hackcol-bot` como colaborador hasta las 4:00 p. m.; entonces licencia MIT y público.
- Nada de llaves ni contraseñas en el repo.
- Todo el proyecto se construye durante la hackathon.
