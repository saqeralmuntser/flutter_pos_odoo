import 'order_line_model.dart';
import 'payment_model.dart';

class OrderModel {
  final int? id;
  final int? odooId;
  final String name;
  final int? customerId;
  final DateTime dateOrder;
  final double amountTotal;
  final double? amountTax;
  final double? amountPaid;
  final String state;
  final int? sessionId;
  final int? userId;
  final List<OrderLineModel>? lines;
  final List<PaymentModel>? payments;
  final bool synced;
  final bool offline;

  OrderModel({
    this.id,
    this.odooId,
    required this.name,
    this.customerId,
    required this.dateOrder,
    required this.amountTotal,
    this.amountTax,
    this.amountPaid,
    this.state = 'draft',
    this.sessionId,
    this.userId,
    this.lines,
    this.payments,
    this.synced = false,
    this.offline = false,
  });

  Map<String, dynamic> toLocalDb() => {
        'id': id,
        'odoo_id': odooId,
        'name': name,
        'customer_id': customerId,
        'date_order': dateOrder.toIso8601String(),
        'amount_total': amountTotal,
        'amount_tax': amountTax,
        'amount_paid': amountPaid,
        'state': state,
        'session_id': sessionId,
        'user_id': userId,
        'synced': synced ? 1 : 0,
        'offline': offline ? 1 : 0,
      };

  OrderModel copyWith({
    int? id,
    int? odooId,
    String? name,
    int? customerId,
    DateTime? dateOrder,
    double? amountTotal,
    double? amountTax,
    double? amountPaid,
    String? state,
    int? sessionId,
    int? userId,
    List<OrderLineModel>? lines,
    List<PaymentModel>? payments,
    bool? synced,
    bool? offline,
  }) {
    return OrderModel(
      id: id ?? this.id,
      odooId: odooId ?? this.odooId,
      name: name ?? this.name,
      customerId: customerId ?? this.customerId,
      dateOrder: dateOrder ?? this.dateOrder,
      amountTotal: amountTotal ?? this.amountTotal,
      amountTax: amountTax ?? this.amountTax,
      amountPaid: amountPaid ?? this.amountPaid,
      state: state ?? this.state,
      sessionId: sessionId ?? this.sessionId,
      userId: userId ?? this.userId,
      lines: lines ?? this.lines,
      payments: payments ?? this.payments,
      synced: synced ?? this.synced,
      offline: offline ?? this.offline,
    );
  }
}
