# Escenario de demostración: tres apps, un pedido

Una sola historia recorre las tres apps. Los nombres de tiendas y barrios son de muestra:
sustitúyanlos por los negocios y barrios reales que consigan (ver `docs/CATALOGO.md`).

## Personajes
| App | Quién | Datos |
|---|---|---|
| Cliente | Carlos Pérez, remodela un baño | Celular 3105550101, Calle 12 # 5-30, Alfonso López |
| Tienda (PortalEmpresas, web) | Ferretería El Constructor | Cra 5 # 12-40, Centro. Catálogo: cemento, varilla, pintura |
| Motocarrero | Jhonatan Ruiz | Placa MTC-482 |

## El pedido
Carlos pide: 4 cemento gris 50 kg, 2 varilla corrugada 3/8" y 1 pintura vinilo 5 galones.

| Concepto | Valor |
|---|---|
| Productos | $323.000 |
| Peso | 238 kg de 550 (medidor al 43 %) |
| Domicilio (base $25.000 + recargo por peso $8.000) | $33.000 |
| Producto delicado (pintura) | $8.000 |
| Propina | $5.000 |
| **Total** | **$369.000** (pago anticipado con Nequi, supera $300.000) |

Por qué sirve para la demostración: muestra el límite de capacidad, el cobro por
producto delicado y la regla de pago anticipado, todo con números que se explican solos.

## Datos precargados (`api/seed/demo.sql`)
- Historial de Carlos: un trasteo entregado hace tres días (nevera, cama y 10 cajas).
- Bandeja del motocarrero con tres solicitudes de otros clientes: tejas y arena,
  un trasteo pequeño y un colchón. Así la app no aparece vacía.
- Cargar: `cd api && npx wrangler d1 execute tukargo --remote --file=seed/demo.sql`.
  Para reiniciar antes de presentar se vuelve a ejecutar el mismo archivo.

## Guion de 3 minutos
Un solo narrador habla. Los otros dos tocan su celular cuando el narrador dice la señal.

| Tiempo | Pasa | Pantalla | Señal |
|---|---|---|---|
| 0:00 a 0:25 | El problema: Carlos necesita 238 kg de materiales y hoy depende de llamadas | diapositiva | "Carlos tiene un problema" |
| 0:25 a 0:45 | La ferretería ya tiene su catálogo publicado | Tienda | "La ferretería publica lo que vende" |
| 0:45 a 1:25 | Carlos elige productos, ve el medidor de capacidad y paga anticipado | Cliente | "Carlos arma su pedido" |
| 1:25 a 1:45 | El portal de la tienda muestra el pedido y su código de salida | Tienda | "La tienda lo recibe" |
| 1:45 a 2:25 | Jhonatan acepta, llega a la tienda, ingresa el código de la tienda y el de salida; recién ahí ve la dirección de entrega | Motocarrero y Cliente | "Un motocarrero lo toma" |
| 2:25 a 2:45 | Llega a menos de 50 m del cliente y entrega con el código de 4 dígitos que tiene Carlos; el pedido se cierra en las tres | Las tres | "Se entrega con código" |
| 2:45 a 3:00 | Cierre: seguridad, pagos y siguiente paso | diapositiva | |

## Códigos que ya trae el diseño
1. **Código de la tienda** (cambia cada día): prueba que el motocarrero llegó al negocio.
2. **Código de salida** (uno por pedido): lo da la tienda al entregar la carga y desbloquea la dirección de entrega.
3. **Código del cliente** (4 dígitos): solo se cierra la entrega si el motocarrero lo recibe.
4. **Radio de 50 m:** los códigos solo se pueden ingresar cerca del punto.

Este diseño es la respuesta a "cómo evitan que se roben la carga": el motocarrero no conoce el destino hasta
que retira la carga y el pedido no termina sin el código del cliente.

## Cómo mostrarlo
- **Tres celulares reflejados en un portátil**, uno por app, en tres ventanas lado a lado en el
  mismo orden del guion: Tienda, Cliente, Motocarrero. Con `scrcpy` se refleja cada celular por USB.
- **Una cuenta ya iniciada en cada app**, sin pasar por registro durante el pitch.
- **Respaldo grabado:** un video de pantalla de 60 segundos del recorrido completo, listo en el
  portátil, por si falla la conexión o el API.
- Si el API no está desplegado, las tres apps no se sincronizan; en ese caso se usa el video y se
  muestra en vivo solo la app Cliente.

## Preguntas probables
- ¿Cómo evitan que se roben la carga? Código de entrega, fotos al recoger y entregar,
  motocarreros verificados y pago dentro de la app.
- ¿Es legal? Se está validando con un abogado el marco del transporte de carga.
- ¿Cómo ganan dinero? Una comisión sobre el domicilio, a definir.
