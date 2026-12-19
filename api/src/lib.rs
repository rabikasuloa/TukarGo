use serde::{Deserialize, Serialize};
use worker::*;

const STATUSES: [&str; 5] = ["pending", "assigned", "picked_up", "delivered", "cancelled"];

#[derive(Serialize, Deserialize)]
struct Order {
    id: String,
    pickup_address: String,
    dropoff_address: String,
    description: String,
    status: String,
    created_at: String,
    updated_at: String,
}

#[derive(Deserialize)]
struct NewOrder {
    pickup_address: String,
    dropoff_address: String,
    #[serde(default)]
    description: String,
}

#[derive(Deserialize)]
struct StatusUpdate {
    status: String,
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

async fn list_orders(_req: Request, ctx: RouteContext<()>) -> Result<Response> {
    let db = ctx.env.d1("DB")?;
    let rows = db
        .prepare("SELECT * FROM orders ORDER BY created_at DESC LIMIT 100")
        .all()
        .await?
        .results::<Order>()?;
    Response::from_json(&rows)
}

async fn get_order(_req: Request, ctx: RouteContext<()>) -> Result<Response> {
    let id = ctx.param("id").cloned().unwrap_or_default();
    let db = ctx.env.d1("DB")?;
    let row = db
        .prepare("SELECT * FROM orders WHERE id = ?1")
        .bind(&[id.into()])?
        .first::<Order>(None)
        .await?;
    match row {
        Some(o) => Response::from_json(&o),
        None => json_error("pedido no encontrado", 404),
    }
}

async fn create_order(mut req: Request, ctx: RouteContext<()>) -> Result<Response> {
    let body: NewOrder = match req.json().await {
        Ok(b) => b,
        Err(_) => return json_error("JSON inválido", 400),
    };
    if body.pickup_address.trim().is_empty() || body.dropoff_address.trim().is_empty() {
        return json_error("pickup_address y dropoff_address son obligatorios", 400);
    }
    let id = uuid_v4();
    let db = ctx.env.d1("DB")?;
    db.prepare(
        "INSERT INTO orders (id, pickup_address, dropoff_address, description) VALUES (?1, ?2, ?3, ?4)",
    )
    .bind(&[
        id.clone().into(),
        body.pickup_address.into(),
        body.dropoff_address.into(),
        body.description.into(),
    ])?
    .run()
    .await?;
    let order = db
        .prepare("SELECT * FROM orders WHERE id = ?1")
        .bind(&[id.into()])?
        .first::<Order>(None)
        .await?;
    Response::from_json(&order).map(|r| r.with_status(201))
}

async fn update_status(mut req: Request, ctx: RouteContext<()>) -> Result<Response> {
    let id = ctx.param("id").cloned().unwrap_or_default();
    let body: StatusUpdate = match req.json().await {
        Ok(b) => b,
        Err(_) => return json_error("JSON inválido", 400),
    };
    if !STATUSES.contains(&body.status.as_str()) {
        return json_error("estado inválido", 400);
    }
    let db = ctx.env.d1("DB")?;
    let result = db
        .prepare(
            "UPDATE orders SET status = ?1, updated_at = strftime('%Y-%m-%dT%H:%M:%fZ','now') WHERE id = ?2",
        )
        .bind(&[body.status.into(), id.clone().into()])?
        .run()
        .await?;
    let changed = result.meta()?.and_then(|m| m.changes).unwrap_or(0);
    if changed == 0 {
        return json_error("pedido no encontrado", 404);
    }
    get_order(req, ctx).await
}

/// UUID v4 usando el RNG criptográfico de la plataforma (crypto.randomUUID).
fn uuid_v4() -> String {
    let mut b = [0u8; 16];
    let _ = getrandom_fill(&mut b);
    b[6] = (b[6] & 0x0f) | 0x40;
    b[8] = (b[8] & 0x3f) | 0x80;
    format!(
        "{:02x}{:02x}{:02x}{:02x}-{:02x}{:02x}-{:02x}{:02x}-{:02x}{:02x}-{:02x}{:02x}{:02x}{:02x}{:02x}{:02x}",
        b[0],b[1],b[2],b[3],b[4],b[5],b[6],b[7],b[8],b[9],b[10],b[11],b[12],b[13],b[14],b[15]
    )
}

fn getrandom_fill(buf: &mut [u8]) -> std::result::Result<(), getrandom::Error> {
    getrandom::getrandom(buf)
}
