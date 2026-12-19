-- Datos de demostración (celulares 310555xxxx son ficticios).
-- Aplicar:  npx wrangler d1 execute tukargo --remote --file=seed/demo.sql
-- Reiniciar: DELETE FROM orders WHERE user_id LIKE '310555%';
DELETE FROM orders WHERE user_id LIKE '310555%';

-- Historial de Carlos Pérez: un trasteo entregado hace tres días.
INSERT INTO orders (id, user_id, customer_name, customer_phone, kind, store_name, items,
  pickup_address, dropoff_address, weight_kg, description, payment_method,
  tip, subtotal, delivery_fee, handling_fee, total, status, driver_name, driver_plate,
  created_at, updated_at)
VALUES ('demo-0001', '3105550101', 'Carlos Pérez', '3105550101', 'move', NULL, '[]',
  'Calle 12 # 5-30, Alfonso López', 'Carrera 3 # 20-15, Centro', 180,
  'Nevera, cama doble y 10 cajas de cocina', 'Efectivo contraentrega',
  3000, 0, 33000, 0, 36000, 'delivered', 'Jhonatan Ruiz', 'MTC-482',
  strftime('%Y-%m-%dT%H:%M:%fZ','now','-3 days'), strftime('%Y-%m-%dT%H:%M:%fZ','now','-3 days','+1 hour'));

-- Bandeja del motocarrero: solicitudes publicadas de otros clientes.
INSERT INTO orders (id, user_id, customer_name, customer_phone, kind, store_name, items,
  pickup_address, dropoff_address, weight_kg, description, payment_method,
  tip, subtotal, delivery_fee, handling_fee, total, status, created_at, updated_at)
VALUES
('demo-0002', '3105550102', 'María Gómez', '3105550102', 'hardware', 'Depósito y Ferretería La 14',
  '[{"product_id":"p9","name":"Teja Zinc Ondulada 3.05m","qty":6,"weight_kg":12,"unit_price":42000},{"product_id":"p8","name":"Arena de Río Lavada","qty":2,"weight_kg":40,"unit_price":9500}]',
  'Calle 14 # 8-22, Cartago', 'Carrera 8 # 31-10, Zaragoza', 152, '', 'Nequi',
  0, 271000, 37420, 0, 308420, 'published',
  strftime('%Y-%m-%dT%H:%M:%fZ','now','-12 minutes'), strftime('%Y-%m-%dT%H:%M:%fZ','now','-12 minutes')),
('demo-0003', '3105550103', 'José Ríos', '3105550103', 'move', NULL, '[]',
  'Carrera 6 # 9-14, Centro', 'Calle 25 # 4-40, Santa Ana', 120,
  'Lavadora, mesa de comedor con 4 sillas y un televisor', 'Efectivo contraentrega',
  5000, 0, 33000, 0, 38000, 'published',
  strftime('%Y-%m-%dT%H:%M:%fZ','now','-6 minutes'), strftime('%Y-%m-%dT%H:%M:%fZ','now','-6 minutes')),
('demo-0004', '3105550104', 'Luz Marina Ospina', '3105550104', 'furniture', 'Muebles del Valle',
  '[{"product_id":"pm3","name":"Colchón Semidoble Ortopédico","qty":1,"weight_kg":30,"unit_price":520000}]',
  'Av. Bolívar # 15-10, Cartago', 'Calle 16 # 2-25, Centro', 30, '', 'Nequi',
  0, 520000, 25340, 0, 545340, 'published',
  strftime('%Y-%m-%dT%H:%M:%fZ','now','-2 minutes'), strftime('%Y-%m-%dT%H:%M:%fZ','now','-2 minutes'));

-- Código de entrega fijo para la demostración (el mismo de docs/ESCENARIO_DEMO.md).
UPDATE orders SET delivery_code = '4829' WHERE user_id LIKE '310555%';
