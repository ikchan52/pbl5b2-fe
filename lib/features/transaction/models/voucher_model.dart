class VoucherModel {
  final String code;
  final int userId;
  final int valueLiter;
  final String status;
  final DateTime? createdAt;

  VoucherModel({
    required this.code,
    required this.userId,
    required this.valueLiter,
    required this.status,
    this.createdAt,
  });

  factory VoucherModel.fromJson(Map<String, dynamic> json) {
    return VoucherModel(
      code: json['code'] ?? '',
      userId: json['user_id'] ?? 0,
      valueLiter: json['value_liter'] != null ? int.tryParse(json['value_liter'].toString()) ?? 0 : 0,
      status: json['status'] ?? 'PENDING',
      createdAt: json['created_at'] != null ? DateTime.parse(json['created_at']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'code': code,
      'user_id': userId,
      'value_liter': valueLiter,
      'status': status,
      'created_at': createdAt?.toIso8601String(),
    };
  }
}