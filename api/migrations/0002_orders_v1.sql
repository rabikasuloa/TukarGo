-- Contrato v1: reemplaza la tabla de la migración inicial (aún sin datos reales).
DROP TABLE IF EXISTS orders;

CREATE TABLE orders (
  id               TEXT PRIMARY KEY,
  user_id          TEXT NOT NULL,
  customer_name    TEXT NOT NULL DEFAULT '',
  customer_phone   TEXT NOT NULL DEFAULT '',
  kind             TEXT NOT NULL CHECK (kind IN ('hardware','furniture','move')),
  store_name       TEXT,
  items            TEXT NOT NULL DEFAULT '[]',
  pickup_address   TEXT NOT NULL,
  dropoff_address  TEXT NOT NULL,
  weight_kg        REAL NOT NULL,
  description      TEXT NOT NULL DEFAULT '',
  payment_method   TEXT NOT NULL DEFAULT '',
  tip              INTEGER NOT NULL DEFAULT 0,
  subtotal         INTEGER NOT NULL DEFAULT 0,
  delivery_fee     INTEGER NOT NULL DEFAULT 0,
  handling_fee     INTEGER NOT NULL DEFAULT 0,
  total            INTEGER NOT NULL,
  status           TEXT NOT NULL DEFAULT 'published'
                   CHECK (status IN ('published','accepted','picking_up','in_transit','delivered','cancelled')),
  driver_name      TEXT,
  driver_plate     TEXT,
  created_at       TEXT NOT NULL DEFAULT (strftime('%Y-%m-%dT%H:%M:%fZ','now')),
  updated_at       TEXT NOT NULL DEFAULT (strftime('%Y-%m-%dT%H:%M:%fZ','now'))
);

CREATE INDEX idx_orders_user    ON orders(user_id, created_at DESC);
CREATE INDEX idx_orders_status  ON orders(status, created_at DESC);
