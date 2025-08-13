class OrderLineModel {
  final int? id;
  final int? orderId;
  final int productId;
  final String productName;
  final double qty;
  final double priceUnit;
  final double discount;
  final double priceSubtotal;
  final double priceSubtotalIncl;

  OrderLineModel({
    this.id,
    this.orderId,
    required this.productId,
    required this.productName,
    required this.qty,
    required this.priceUnit,
    this.discount = 0,
    required this.priceSubtotal,
    required this.priceSubtotalIncl,
  });

  Map<String, dynamic> toJson() => {
        'product_id': productId,
        'qty': qty,
        'price_unit': priceUnit,
        'discount': discount,
        'price_subtotal': priceSubtotal,
        'price_subtotal_incl': priceSubtotalIncl,
      };

  Map<String, dynamic> toLocalDb() => {
        'id': id,
        'order_id': orderId,
        'product_id': productId,
        'qty': qty,
        'price_unit': priceUnit,
        'discount': discount,
        'price_subtotal': priceSubtotal,
        'price_subtotal_incl': priceSubtotalIncl,
      };

  OrderLineModel copyWith({
    int? id,
    int? orderId,
    int? productId,
    String? productName,
    double? qty,
    double? priceUnit,
    double? discount,
    double? priceSubtotal,
    double? priceSubtotalIncl,
  }) {
    return OrderLineModel(
      id: id ?? this.id,
      orderId: orderId ?? this.orderId,
      productId: productId ?? this.productId,
      productName: productName ?? this.productName,
      qty: qty ?? this.qty,
      priceUnit: priceUnit ?? this.priceUnit,
      discount: discount ?? this.discount,
      priceSubtotal: priceSubtotal ?? this.priceSubtotal,
      priceSubtotalIncl: priceSubtotalIncl ?? this.priceSubtotalIncl,
    );
  }
}
