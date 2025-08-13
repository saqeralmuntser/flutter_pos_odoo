class SessionModel {
  final int id;
  final String name;
  final String? posConfigId;
  final String? posConfigName;
  final String? cashRegisterId;
  final String? cashRegisterName;
  final String? userId;
  final String? userName;
  final String? userRole;
  final DateTime? startAt;
  final DateTime? stopAt;
  final String state; // 'open', 'closed', 'paused'
  final double? cashRegisterBalanceStart;
  final double? cashRegisterBalanceEnd;

  SessionModel({
    required this.id,
    required this.name,
    this.posConfigId,
    this.posConfigName,
    this.cashRegisterId,
    this.cashRegisterName,
    this.userId,
    this.userName,
    this.userRole,
    this.startAt,
    this.stopAt,
    this.state = 'open',
    this.cashRegisterBalanceStart,
    this.cashRegisterBalanceEnd,
  });

  Map<String, dynamic> toLocalDb() => {
        'id': id,
        'name': name,
        'pos_config_id': posConfigId,
        'pos_config_name': posConfigName,
        'cash_register_id': cashRegisterId,
        'cash_register_name': cashRegisterName,
        'user_id': userId,
        'user_name': userName,
        'user_role': userRole,
        'start_at': startAt?.toIso8601String(),
        'stop_at': stopAt?.toIso8601String(),
        'state': state,
        'cash_register_balance_start': cashRegisterBalanceStart,
        'cash_register_balance_end': cashRegisterBalanceEnd,
      };

  factory SessionModel.fromLocalDb(Map<String, dynamic> map) {
    return SessionModel(
      id: map['id'],
      name: map['name'],
      posConfigId: map['pos_config_id'],
      posConfigName: map['pos_config_name'],
      cashRegisterId: map['cash_register_id'],
      cashRegisterName: map['cash_register_name'],
      userId: map['user_id'],
      userName: map['user_name'],
      userRole: map['user_role'],
      startAt: map['start_at'] != null ? DateTime.parse(map['start_at']) : null,
      stopAt: map['stop_at'] != null ? DateTime.parse(map['stop_at']) : null,
      state: map['state'] ?? 'open',
      cashRegisterBalanceStart: map['cash_register_balance_start']?.toDouble(),
      cashRegisterBalanceEnd: map['cash_register_balance_end']?.toDouble(),
    );
  }

  SessionModel copyWith({
    int? id,
    String? name,
    String? posConfigId,
    String? posConfigName,
    String? cashRegisterId,
    String? cashRegisterName,
    String? userId,
    String? userName,
    String? userRole,
    DateTime? startAt,
    DateTime? stopAt,
    String? state,
    double? cashRegisterBalanceStart,
    double? cashRegisterBalanceEnd,
  }) {
    return SessionModel(
      id: id ?? this.id,
      name: name ?? this.name,
      posConfigId: posConfigId ?? this.posConfigId,
      posConfigName: posConfigName ?? this.posConfigName,
      cashRegisterId: cashRegisterId ?? this.cashRegisterId,
      cashRegisterName: cashRegisterName ?? this.cashRegisterName,
      userId: userId ?? this.userId,
      userName: userName ?? this.userName,
      userRole: userRole ?? this.userRole,
      startAt: startAt ?? this.startAt,
      stopAt: stopAt ?? this.stopAt,
      state: state ?? this.state,
      cashRegisterBalanceStart: cashRegisterBalanceStart ?? this.cashRegisterBalanceStart,
      cashRegisterBalanceEnd: cashRegisterBalanceEnd ?? this.cashRegisterBalanceEnd,
    );
  }
}
