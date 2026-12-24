-- Código de 4 dígitos que el cliente entrega al motocarrero para cerrar el pedido.
ALTER TABLE orders ADD COLUMN delivery_code TEXT NOT NULL DEFAULT '';
