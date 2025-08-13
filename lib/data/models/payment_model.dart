class PaymentModel {
  final int? id;
  final int? orderId;
  final double amount;
  final String paymentMethod;
  final DateTime paymentDate;

  PaymentModel({
    this.id,
    this.orderId,
    required this.amount,
    required this.paymentMethod,
    required this.paymentDate,
  });

  Map<String, dynamic> toJson() => {
        'amount': amount,
        'payment_method': paymentMethod,
        'payment_date': paymentDate.toIso8601String(),
      };

  Map<String, dynamic> toLocalDb() => {
        'id': id,
        'order_id': orderId,
        'amount': amount,
        'payment_method': paymentMethod,
        'payment_date': paymentDate.toIso8601String(),
      };
}
