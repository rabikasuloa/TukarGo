class AppUser {
  const AppUser({
    required this.id,
    required this.name,
    required this.phone,
    required this.city,
    required this.address,
  });

  final String id;
  final String name;
  final String phone;
  final String city;
  final String address;

  AppUser copyWith({String? address}) => AppUser(
        id: id,
        name: name,
        phone: phone,
        city: city,
        address: address ?? this.address,
      );

  factory AppUser.fromJson(Map<String, dynamic> j) => AppUser(
        id: j['id'] as String,
        name: j['name'] as String,
        phone: j['phone'] as String,
        city: j['city'] as String,
        address: j['address'] as String,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'phone': phone,
        'city': city,
        'address': address,
      };
}
