//! Reglas de negocio puras (sin I/O) para poder probarlas en nativo.

use serde::{Deserialize, Serialize};

pub const MAX_WEIGHT_KG: f64 = 550.0;
pub const KINDS: [&str; 3] = ["hardware", "furniture", "move"];
pub const STATUSES: [&str; 6] = [
    "published",
    "accepted",
    "picking_up",
    "in_transit",
    "delivered",
    "cancelled",
];

#[derive(Serialize, Deserialize, Clone, Debug)]
pub struct OrderItem {
    pub product_id: String,
    pub name: String,
    pub qty: u32,
    pub weight_kg: f64,
    pub unit_price: i64,
}

#[derive(Serialize, Deserialize, Clone, Debug)]
pub struct Driver {
    pub name: String,
    #[serde(default)]
    pub plate: String,
}

#[derive(Deserialize, Debug)]
pub struct NewOrder {
    pub user_id: String,
    #[serde(default)]
    pub customer_name: String,
    #[serde(default)]
    pub customer_phone: String,
    pub kind: String,
    #[serde(default)]
    pub store_name: Option<String>,
    #[serde(default)]
    pub items: Vec<OrderItem>,
    pub pickup_address: String,
    pub dropoff_address: String,
    pub weight_kg: f64,
    #[serde(default)]
    pub description: String,
    #[serde(default)]
    pub payment_method: String,
    #[serde(default)]
    pub tip: i64,
    #[serde(default)]
    pub subtotal: i64,
    #[serde(default)]
    pub delivery_fee: i64,
    #[serde(default)]
    pub handling_fee: i64,
    pub total: i64,
}

pub fn validate_new(o: &NewOrder) -> Result<(), &'static str> {
    if o.user_id.trim().is_empty() || o.user_id.len() > 40 {
        return Err("user_id es obligatorio");
    }
    if !KINDS.contains(&o.kind.as_str()) {
        return Err("kind inválido");
    }
    if o.pickup_address.trim().is_empty() || o.dropoff_address.trim().is_empty() {
        return Err("pickup_address y dropoff_address son obligatorios");
    }
    if !(o.weight_kg > 0.0 && o.weight_kg <= MAX_WEIGHT_KG) {
        return Err("weight_kg debe ser mayor que 0 y de máximo 550");
    }
    if o.description.chars().count() > 1000 {
        return Err("description es demasiado larga");
    }
    if [o.tip, o.subtotal, o.delivery_fee, o.handling_fee, o.total]
        .iter()
        .any(|v| *v < 0)
    {
        return Err("los valores en pesos no pueden ser negativos");
    }
    if o.total != o.subtotal + o.delivery_fee + o.handling_fee + o.tip {
        return Err("total no coincide con la suma de sus partes");
    }
    if o.kind == "move" {
        if o.description.trim().is_empty() {
            return Err("description es obligatoria en un trasteo");
        }
    } else {
        if o.items.is_empty() {
            return Err("items es obligatorio para ferretería y mueblería");
        }
        if o.items.iter().any(|i| i.qty == 0 || i.weight_kg < 0.0) {
            return Err("items con cantidad o peso inválido");
        }
    }
    Ok(())
}

/// Código de 4 dígitos a partir de un número aleatorio.
pub fn delivery_code(n: u16) -> String {
    format!("{:04}", n % 10000)
}

/// Compara sin distinguir espacios alrededor; un código vacío nunca coincide.
pub fn code_matches(expected: &str, given: &str) -> bool {
    let expected = expected.trim();
    !expected.is_empty() && expected == given.trim()
}

pub fn can_transition(from: &str, to: &str) -> bool {
    matches!(
        (from, to),
        ("published", "accepted")
            | ("accepted", "picking_up")
            | ("picking_up", "in_transit")
            | ("in_transit", "delivered")
            | ("published", "cancelled")
    )
}

/// Devuelve el código HTTP y el mensaje si el cambio de estado no procede.
pub fn check_status_update(
    from: &str,
    to: &str,
    has_driver: bool,
) -> Result<(), (u16, &'static str)> {
    if !STATUSES.contains(&to) {
        return Err((400, "estado inválido"));
    }
    if !can_transition(from, to) {
        return Err((409, "transición de estado no permitida"));
    }
    if to == "accepted" && !has_driver {
        return Err((400, "driver es obligatorio al aceptar"));
    }
    Ok(())
}

#[cfg(test)]
mod tests {
    use super::*;

    fn base() -> NewOrder {
        NewOrder {
            user_id: "3105550101".into(),
            customer_name: "Carlos Pérez".into(),
            customer_phone: "3105550101".into(),
            kind: "hardware".into(),
            store_name: Some("Ferretería Central".into()),
            items: vec![OrderItem {
                product_id: "f1-1".into(),
                name: "Cemento gris 50 kg".into(),
                qty: 2,
                weight_kg: 50.0,
                unit_price: 32500,
            }],
            pickup_address: "Cra 5 # 12-40".into(),
            dropoff_address: "Calle 10 # 4-20".into(),
            weight_kg: 100.0,
            description: String::new(),
            payment_method: "Efectivo contraentrega".into(),
            tip: 3000,
            subtotal: 65000,
            delivery_fee: 28500,
            handling_fee: 0,
            total: 96500,
            ..empty()
        }
    }

    fn empty() -> NewOrder {
        NewOrder {
            user_id: String::new(),
            customer_name: String::new(),
            customer_phone: String::new(),
            kind: String::new(),
            store_name: None,
            items: vec![],
            pickup_address: String::new(),
            dropoff_address: String::new(),
            weight_kg: 0.0,
            description: String::new(),
            payment_method: String::new(),
            tip: 0,
            subtotal: 0,
            delivery_fee: 0,
            handling_fee: 0,
            total: 0,
        }
    }

    #[test]
    fn valid_order_passes() {
        assert!(validate_new(&base()).is_ok());
    }

    #[test]
    fn rejects_overweight() {
        let mut o = base();
        o.weight_kg = 550.5;
        assert!(validate_new(&o).is_err());
        o.weight_kg = 550.0;
        assert!(validate_new(&o).is_ok());
    }

    #[test]
    fn rejects_wrong_total() {
        let mut o = base();
        o.total += 1;
        assert!(validate_new(&o).is_err());
    }

    #[test]
    fn store_order_needs_items_and_move_needs_description() {
        let mut o = base();
        o.items.clear();
        assert!(validate_new(&o).is_err());

        let mut m = base();
        m.kind = "move".into();
        m.items.clear();
        assert!(validate_new(&m).is_err());
        m.description = "Nevera, cama doble y 12 cajas".into();
        assert!(validate_new(&m).is_ok());
    }

    #[test]
    fn rejects_unknown_kind() {
        let mut o = base();
        o.kind = "otro".into();
        assert!(validate_new(&o).is_err());
    }

    #[test]
    fn transitions_follow_the_flow() {
        assert!(can_transition("published", "accepted"));
        assert!(can_transition("in_transit", "delivered"));
        assert!(can_transition("published", "cancelled"));
        assert!(!can_transition("accepted", "cancelled"));
        assert!(!can_transition("published", "delivered"));
        assert!(!can_transition("delivered", "published"));
    }

    #[test]
    fn accepting_requires_driver() {
        assert_eq!(
            check_status_update("published", "accepted", false),
            Err((400, "driver es obligatorio al aceptar"))
        );
        assert!(check_status_update("published", "accepted", true).is_ok());
        assert_eq!(
            check_status_update("published", "volando", true)
                .unwrap_err()
                .0,
            400
        );
        assert_eq!(
            check_status_update("delivered", "accepted", true)
                .unwrap_err()
                .0,
            409
        );
    }

    #[test]
    fn delivery_code_has_four_digits() {
        assert_eq!(delivery_code(7), "0007");
        assert_eq!(delivery_code(65535), "5535");
        assert_eq!(delivery_code(1234).len(), 4);
    }

    #[test]
    fn code_must_match_and_not_be_empty() {
        assert!(code_matches("4829", " 4829 "));
        assert!(!code_matches("4829", "4820"));
        assert!(!code_matches("", ""));
    }
}
