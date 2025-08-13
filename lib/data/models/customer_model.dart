class CustomerModel {
  final int id;
  final String name;
  final String? email;
  final String? phone;
  final String? street;
  final String? city;
  final String? country;
  final String? vat;
  final String? barcode;
  final bool synced;

  CustomerModel({
    required this.id,
    required this.name,
    this.email,
    this.phone,
    this.street,
    this.city,
    this.country,
    this.vat,
    this.barcode,
    this.synced = false,
  });

  factory CustomerModel.fromJson(Map<String, dynamic> json) {
    return CustomerModel(
      id: json['id'],
      name: json['name'] ?? json['display_name'] ?? '',
      email: json['email'],
      phone: json['phone'] ?? json['mobile'],
      street: json['street'],
      city: json['city'],
      country:
          json['country_id'] is List ? json['country_id'][1] : json['country'],
      vat: json['vat'],
      barcode: json['barcode'],
    );
  }

  Map<String, dynamic> toLocalDb() => {
        'id': id,
        'name': name,
        'email': email,
        'phone': phone,
        'street': street,
        'city': city,
        'country': country,
        'vat': vat,
        'barcode': barcode,
        'synced': synced ? 1 : 0,
      };

  factory CustomerModel.fromLocalDb(Map<String, dynamic> map) {
    return CustomerModel(
      id: map['id'],
      name: map['name'],
      email: map['email'],
      phone: map['phone'],
      street: map['street'],
      city: map['city'],
      country: map['country'],
      vat: map['vat'],
      barcode: map['barcode'],
      synced: map['synced'] == 1,
    );
  }
}
