use serde::{Deserialize, Serialize};
use worker::*;

mod rules;
use rules::{Driver, NewOrder, OrderItem, STATUSES};

const SELECT_ORDER: &str = "SELECT id, user_id, customer_name, customer_phone, kind, store_name, \
    items, pickup_address, dropoff_address, weight_kg, description, payment_method, tip, subtotal, \
    delivery_fee, handling_fee, total, status, driver_name, driver_plate, delivery_code, created_at FROM orders";

/// Fila tal como sale de D1: items va como JSON en texto y el conductor en dos columnas.
#[derive(Deserialize)]
struct OrderRow {
    id: String,
    user_id: String,
    customer_name: String,
    customer_phone: String,
    kind: String,
    store_name: Option<String>,
    items: String,
    pickup_address: String,
    dropoff_address: String,
    weight_kg: f64,
    description: String,
    payment_method: String,
    tip: f64,
    subtotal: f64,
    delivery_fee: f64,
    handling_fee: f64,
    total: f64,
    status: String,
    driver_name: Option<String>,
    driver_plate: Option<String>,
    delivery_code: String,
    created_at: String,
}

/// Pedido en el formato del contrato v1.
#[derive(Serialize)]
struct Order {
    id: String,
    user_id: String,
    customer_name: String,
    customer_phone: String,
    kind: String,
    store_name: Option<String>,
    items: Vec<OrderItem>,
    pickup_address: String,
    dropoff_address: String,
    weight_kg: f64,
    description: String,
    payment_method: String,
    tip: i64,
    subtotal: i64,
    delivery_fee: i64,
    handling_fee: i64,
    total: i64,
    status: String,
    driver: Option<Driver>,
    /// Solo se envía al cliente dueño del pedido; el motocarrero debe recibirlo de él.
    delivery_code: Option<String>,
    created_at: String,
}

impl Order {
    fn without_code(mut self) -> Self {
        self.delivery_code = None;
        self
    }
}

impl From<OrderRow> for Order {
    fn from(r: OrderRow) -> Self {
        Order {
            id: r.id,
            user_id: r.user_id,
            customer_name: r.customer_name,
            customer_phone: r.customer_phone,
            kind: r.kind,
            store_name: r.store_name,
            items: serde_json::from_str(&r.items).unwrap_or_default(),
            pickup_address: r.pickup_address,
            dropoff_address: r.dropoff_address,
            weight_kg: r.weight_kg,
            description: r.description,
            payment_method: r.payment_method,
            tip: r.tip as i64,
            subtotal: r.subtotal as i64,
            delivery_fee: r.delivery_fee as i64,
            handling_fee: r.handling_fee as i64,
            total: r.total as i64,
            status: r.status,
            driver: r.driver_name.map(|name| Driver {
                name,
                plate: r.driver_plate.unwrap_or_default(),
            }),
            delivery_code: Some(r.delivery_code).filter(|c| !c.is_empty()),
            created_at: r.created_at,
        }
    }
}

#[derive(Deserialize)]
struct StatusUpdate {
    status: String,
    #[serde(default)]
    driver: Option<Driver>,
    #[serde(default)]
    code: Option<String>,
}

fn json_error(msg: &str, status: u16) -> Result<Response> {
    Response::from_json(&serde_json::json!({ "error": msg })).map(|r| r.with_status(status))
}

fn cors(mut res: Response) -> Result<Response> {
    let h = res.headers_mut();
    h.set("Access-Control-Allow-Origin", "*")?;
    h.set("Access-Control-Allow-Methods", "GET,POST,PATCH,OPTIONS")?;
    h.set("Access-Control-Allow-Headers", "Content-Type")?;
    Ok(res)
}

#[event(fetch)]
async fn fetch(req: Request, env: Env, _ctx: Context) -> Result<Response> {
    console_error_panic_hook::set_once();

    if req.method() == Method::Options {
        return cors(Response::empty()?.with_status(204));
    }

    let res = Router::new()
        .get("/health", |_, _| {
            Response::from_json(&serde_json::json!({ "ok": true }))
        })
        .get_async("/orders", list_orders)
        .post_async("/orders", create_order)
        .get_async("/orders/:id", get_order)
        .patch_async("/orders/:id/status", update_status)
        .run(req, env)
        .await?;
    cors(res)
}

async fn fetch_order(db: &D1Database, id: &str) -> Result<Option<Order>> {
    let sql = format!("{SELECT_ORDER} WHERE id = ?1");
    let row = db
        .prepare(sql)
        .bind_refs(&[D1Type::Text(id)])?
        .first::<OrderRow>(None)
        .await?;
    Ok(row.map(Order::from))
}

/// GET /orders?user_id=X&status=a,b  (al menos un filtro)
async fn list_orders(req: Request, ctx: RouteContext<()>) -> Result<Response> {
    let mut user_id: Option<String> = None;
    let mut driver_plate: Option<String> = None;
    let mut statuses: Vec<String> = Vec::new();
    for (k, v) in req.url()?.query_pairs() {
        match k.as_ref() {
            "user_id" if !v.is_empty() => user_id = Some(v.into_owned()),
            "driver_plate" if !v.is_empty() => driver_plate = Some(v.into_owned()),
            "status" => {
                for s in v.split(',').map(str::trim).filter(|s| !s.is_empty()) {
                    if !STATUSES.contains(&s) {
                        return json_error("estado inválido", 400);
                    }
                    statuses.push(s.to_string());
                }
            }
            _ => {}
        }
    }
    if user_id.is_none() && driver_plate.is_none() && statuses.is_empty() {
        return json_error("indique user_id, driver_plate o status", 400);
    }

    let mut sql = format!("{SELECT_ORDER} WHERE 1 = 1");
    let mut args: Vec<D1Type> = Vec::new();
    if let Some(u) = user_id.as_deref() {
        args.push(D1Type::Text(u));
        sql.push_str(&format!(" AND user_id = ?{}", args.len()));
    }
    if let Some(d) = driver_plate.as_deref() {
        args.push(D1Type::Text(d));
        sql.push_str(&format!(" AND driver_plate = ?{}", args.len()));
    }
    if !statuses.is_empty() {
        let marks: Vec<String> = statuses
            .iter()
            .map(|s| {
                args.push(D1Type::Text(s));
                format!("?{}", args.len())
            })
            .collect();
        sql.push_str(&format!(" AND status IN ({})", marks.join(",")));
    }
    sql.push_str(" ORDER BY created_at DESC LIMIT 100");

    let db = ctx.env.d1("DB")?;
    let rows = db
        .prepare(sql)
        .bind_refs(&args)?
        .all()
        .await?
        .results::<OrderRow>()?;
    // El código de entrega solo lo ve el cliente al listar sus propios pedidos.
    let orders: Vec<Order> = rows
        .into_iter()
        .map(Order::from)
        .map(|o| {
            if user_id.is_some() {
                o
            } else {
                o.without_code()
            }
        })
        .collect();
    Response::from_json(&orders)
}

async fn get_order(_req: Request, ctx: RouteContext<()>) -> Result<Response> {
    let id = ctx.param("id").cloned().unwrap_or_default();
    let db = ctx.env.d1("DB")?;
    match fetch_order(&db, &id).await? {
        Some(o) => Response::from_json(&o.without_code()),
        None => json_error("pedido no encontrado", 404),
    }
}

async fn create_order(mut req: Request, ctx: RouteContext<()>) -> Result<Response> {
    let body: NewOrder = match req.json().await {
        Ok(b) => b,
        Err(_) => return json_error("JSON inválido", 400),
    };
    if let Err(msg) = rules::validate_new(&body) {
        return json_error(msg, 400);
    }
    let id = uuid_v4();
    let code = rules::delivery_code(random_u16());
    let items = serde_json::to_string(&body.items).unwrap_or_else(|_| "[]".into());
    let db = ctx.env.d1("DB")?;
    db.prepare(
        "INSERT INTO orders (id, user_id, customer_name, customer_phone, kind, store_name, items, \
         pickup_address, dropoff_address, weight_kg, description, payment_method, tip, subtotal, \
         delivery_fee, handling_fee, total, delivery_code) \
         VALUES (?1,?2,?3,?4,?5,?6,?7,?8,?9,?10,?11,?12,?13,?14,?15,?16,?17,?18)",
    )
    .bind_refs(&[
        D1Type::Text(&id),
        D1Type::Text(body.user_id.trim()),
        D1Type::Text(&body.customer_name),
        D1Type::Text(&body.customer_phone),
        D1Type::Text(&body.kind),
        match body.store_name.as_deref() {
            Some(s) => D1Type::Text(s),
            None => D1Type::Null,
        },
        D1Type::Text(&items),
        D1Type::Text(&body.pickup_address),
        D1Type::Text(&body.dropoff_address),
        D1Type::Real(body.weight_kg),
        D1Type::Text(&body.description),
        D1Type::Text(&body.payment_method),
        D1Type::Integer(body.tip as i32),
        D1Type::Integer(body.subtotal as i32),
        D1Type::Integer(body.delivery_fee as i32),
        D1Type::Integer(body.handling_fee as i32),
        D1Type::Integer(body.total as i32),
        D1Type::Text(&code),
    ])?
    .run()
    .await?;
    match fetch_order(&db, &id).await? {
        Some(o) => Response::from_json(&o).map(|r| r.with_status(201)),
        None => json_error("no se pudo crear el pedido", 500),
    }
}

async fn update_status(mut req: Request, ctx: RouteContext<()>) -> Result<Response> {
    let id = ctx.param("id").cloned().unwrap_or_default();
    let body: StatusUpdate = match req.json().await {
        Ok(b) => b,
        Err(_) => return json_error("JSON inválido", 400),
    };
    let db = ctx.env.d1("DB")?;
    let Some(current) = fetch_order(&db, &id).await? else {
        return json_error("pedido no encontrado", 404);
    };
    if let Err((code, msg)) =
        rules::check_status_update(&current.status, &body.status, body.driver.is_some())
    {
        return json_error(msg, code);
    }
    if body.status == "delivered"
        && !rules::code_matches(
            current.delivery_code.as_deref().unwrap_or(""),
            body.code.as_deref().unwrap_or(""),
        )
    {
        return json_error("código de entrega incorrecto", 403);
    }

    // Condicionar al estado leído evita que dos motocarreros acepten el mismo pedido.
    let (name, plate) = match (&body.driver, body.status.as_str()) {
        (Some(d), "accepted") => (D1Type::Text(&d.name), D1Type::Text(&d.plate)),
        _ => (D1Type::Null, D1Type::Null),
    };
    let result = db
        .prepare(
            "UPDATE orders SET status = ?1, \
             driver_name = COALESCE(?2, driver_name), driver_plate = COALESCE(?3, driver_plate), \
             updated_at = strftime('%Y-%m-%dT%H:%M:%fZ','now') \
             WHERE id = ?4 AND status = ?5",
        )
        .bind_refs(&[
            D1Type::Text(&body.status),
            name,
            plate,
            D1Type::Text(&id),
            D1Type::Text(&current.status),
        ])?
        .run()
        .await?;
    let changed = result.meta()?.and_then(|m| m.changes).unwrap_or(0);
    if changed == 0 {
        return json_error("el pedido cambió de estado, intente de nuevo", 409);
    }
    match fetch_order(&db, &id).await? {
        Some(o) => Response::from_json(&o.without_code()),
        None => json_error("pedido no encontrado", 404),
    }
}

fn random_u16() -> u16 {
    let mut b = [0u8; 2];
    let _ = getrandom::getrandom(&mut b);
    u16::from_le_bytes(b)
}

/// UUID v4 usando el RNG criptográfico de la plataforma.
fn uuid_v4() -> String {
    let mut b = [0u8; 16];
    let _ = getrandom::getrandom(&mut b);
    b[6] = (b[6] & 0x0f) | 0x40;
    b[8] = (b[8] & 0x3f) | 0x80;
    format!(
        "{:02x}{:02x}{:02x}{:02x}-{:02x}{:02x}-{:02x}{:02x}-{:02x}{:02x}-{:02x}{:02x}{:02x}{:02x}{:02x}{:02x}",
        b[0],b[1],b[2],b[3],b[4],b[5],b[6],b[7],b[8],b[9],b[10],b[11],b[12],b[13],b[14],b[15]
    )
}
