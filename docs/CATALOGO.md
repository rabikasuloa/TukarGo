# Cómo llenar el catálogo con información real

Todo lo que ve el cliente en Ferretería y Mueblería sale de un solo archivo:
`mobile/assets/data/catalog.json`. No hace falta tocar código.

## Agregar una tienda

Copie un bloque de `stores` y cambie los datos:

```json
{
  "id": "f4",
  "kind": "hardware",
  "name": "Nombre de la tienda",
  "address": "Cra 5 # 12-40, Centro, Cartago",
  "distance_km": 1.2,
  "tagline": "Cemento, varillas y tubería",
  "image": "assets/img/mi-tienda.jpg",
  "products": []
}
```

- `kind`: `hardware` (ferretería) o `furniture` (mueblería).
- `distance_km`: distancia desde el centro de Cartago o el barrio de la demo; entra en la tarifa.
- `image`: opcional. Con `null` se muestra un recuadro neutro.

## Agregar un producto

```json
{
  "id": "f4-1",
  "name": "Cemento gris 50 kg",
  "description": "Para morteros, pisos y mampostería.",
  "weight_kg": 50,
  "dimensions": "60 x 40 x 15 cm",
  "coverage": "1,5 m² (pañete de 2 cm)",
  "specs": "Resistencia 28 MPa",
  "price": 32500,
  "fragile": false,
  "image": "assets/img/cemento.jpg"
}
```

- `price` en pesos, sin puntos. `weight_kg` es por unidad; el límite del motocarro es 550 kg.
- `fragile: true` suma el cobro de manejo.
- `coverage` e `image` pueden ir en `null`.

## Fotos

1. Use fotos propias o con permiso (el repositorio será público).
2. Reduzca a unos 640 px de ancho y menos de 100 KB.
3. Guárdelas en `mobile/assets/img/` y escriba `assets/img/nombre.jpg` en el JSON.

## Validar

`flutter test` revisa el catálogo: ids repetidos, pesos o precios inválidos e imágenes
que no existen. Si falla, el mensaje dice cuál producto o archivo es.

Los datos de ejemplo actuales (tiendas, direcciones, precios) son de muestra: reemplácelos
por comercios y precios reales de Cartago antes de la demostración.
