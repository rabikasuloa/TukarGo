enum StoreKind { hardware, furniture }

class Product {
  const Product({
    required this.id,
    required this.name,
    required this.description,
    required this.weightKg,
    required this.dimensions,
    required this.specs,
    required this.price,
    required this.fragile,
    this.coverage,
    this.image,
  });

  final String id;
  final String name;
  final String description;
  final double weightKg;
  final String dimensions;
  final String? coverage;
  final String specs;
  final int price;
  final bool fragile;
  final String? image;

  factory Product.fromJson(Map<String, dynamic> j) => Product(
        id: j['id'] as String,
        name: j['name'] as String,
        description: (j['description'] ?? '') as String,
        weightKg: (j['weight_kg'] as num).toDouble(),
        dimensions: (j['dimensions'] ?? '') as String,
        coverage: j['coverage'] as String?,
        specs: (j['specs'] ?? '') as String,
        price: (j['price'] as num).round(),
        fragile: (j['fragile'] ?? false) as bool,
        image: j['image'] as String?,
      );
}

class Store {
  const Store({
    required this.id,
    required this.kind,
    required this.name,
    required this.address,
    required this.distanceKm,
    required this.tagline,
    required this.products,
    this.image,
  });

  final String id;
  final StoreKind kind;
  final String name;
  final String address;
  final double distanceKm;
  final String tagline;
  final String? image;
  final List<Product> products;

  factory Store.fromJson(Map<String, dynamic> j) => Store(
        id: j['id'] as String,
        kind: StoreKind.values.byName(j['kind'] as String),
        name: j['name'] as String,
        address: j['address'] as String,
        distanceKm: (j['distance_km'] as num).toDouble(),
        tagline: (j['tagline'] ?? '') as String,
        image: j['image'] as String?,
        products: ((j['products'] ?? []) as List)
            .map((e) => Product.fromJson(e as Map<String, dynamic>))
            .toList(),
      );

  List<Product> matchingProducts(String query) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return const [];
    return products.where((p) => p.name.toLowerCase().contains(q)).toList();
  }

  bool matches(String query) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return true;
    return name.toLowerCase().contains(q) ||
        tagline.toLowerCase().contains(q) ||
        matchingProducts(q).isNotEmpty;
  }
}

class Catalog {
  const Catalog(this.stores);

  final List<Store> stores;

  factory Catalog.fromJson(Map<String, dynamic> j) => Catalog(
        ((j['stores'] ?? []) as List)
            .map((e) => Store.fromJson(e as Map<String, dynamic>))
            .toList(),
      );

  List<Store> byKind(StoreKind kind) =>
      stores.where((s) => s.kind == kind).toList();
}
