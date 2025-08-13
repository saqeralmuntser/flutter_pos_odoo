class ProductModel {
  final int id;
  final String name;
  final String? barcode;
  final double price;
  final double? cost;
  final int? categoryId;
  final String? imageUrl;
  final double? availableQuantity;
  final String? uom;
  final List<int>? taxIds;
  final bool active;
  final bool synced;
  final DateTime? lastSync;

  ProductModel({
    required this.id,
    required this.name,
    this.barcode,
    required this.price,
    this.cost,
    this.categoryId,
    this.imageUrl,
    this.availableQuantity,
    this.uom,
    this.taxIds,
    this.active = true,
    this.synced = false,
    this.lastSync,
  });

  factory ProductModel.fromJson(Map<String, dynamic> json) {
    return ProductModel(
      id: json['id'],
      name: json['name'],
      barcode: json['barcode'],
      price: (json['list_price'] ?? json['price'])?.toDouble() ?? 0.0,
      cost: json['standard_price']?.toDouble(),
      categoryId:
          json['categ_id'] is List ? json['categ_id'][0] : json['categ_id'],
      imageUrl: json['image_url'],
      availableQuantity: json['qty_available']?.toDouble(),
      uom: json['uom_id'] is List ? json['uom_id'][1] : json['uom_id'],
      taxIds: json['taxes_id'] != null ? List<int>.from(json['taxes_id']) : null,
      active: json['active'] ?? true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'barcode': barcode,
      'list_price': price,
      'standard_price': cost,
      'categ_id': categoryId,
      'image_url': imageUrl,
      'qty_available': availableQuantity,
      'uom_id': uom,
      'taxes_id': taxIds,
      'active': active,
    };
  }

  Map<String, dynamic> toLocalDb() {
    return {
      'id': id,
      'name': name,
      'barcode': barcode,
      'price': price,
      'cost': cost,
      'category_id': categoryId,
      'image_url': imageUrl,
      'available_quantity': availableQuantity,
      'uom': uom,
      'tax_ids': taxIds?.join(','),
      'active': active ? 1 : 0,
      'synced': synced ? 1 : 0,
      'last_sync': lastSync?.toIso8601String(),
    };
  }

  factory ProductModel.fromLocalDb(Map<String, dynamic> map) {
    return ProductModel(
      id: map['id'],
      name: map['name'],
      barcode: map['barcode'],
      price: (map['price'] as num).toDouble(),
      cost: map['cost'],
      categoryId: map['category_id'],
      imageUrl: map['image_url'],
      availableQuantity: map['available_quantity'],
      uom: map['uom'],
      taxIds: map['tax_ids'] != null
          ? map['tax_ids'].split(',').map<int>((e) => int.parse(e)).toList()
          : null,
      active: map['active'] == 1,
      synced: map['synced'] == 1,
      lastSync: map['last_sync'] != null ? DateTime.parse(map['last_sync']) : null,
    );
  }
}
