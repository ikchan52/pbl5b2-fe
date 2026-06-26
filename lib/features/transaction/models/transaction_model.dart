import '../../user/models/user_model.dart';
import '../../machine/models/machine_model.dart';

class TransactionModel {
  final int? id;
  final int? userId;
  final String orderId;
  final String? code;
  final String volume;
  final int price;
  final String status;
  final String method;
  final int? machineId;
  final String? voucherCode;
  final String? dispensedVolume;
  final DateTime? createdAt;
  
  // Relasi opsional yang ditarik dari API
  final UserModel? user;
  final MachineModel? machine;

  TransactionModel({
    this.id,
    this.userId,
    required this.orderId,
    this.code,
    required this.volume,
    required this.price,
    required this.status,
    required this.method,
    this.machineId,
    this.voucherCode,
    this.dispensedVolume,
    this.createdAt,
    this.user,
    this.machine,
  });

  factory TransactionModel.fromJson(Map<String, dynamic> json) {
    return TransactionModel(
      id: json['id'],
      userId: json['user_id'],
      orderId: json['order_id'] ?? '',
      code: json['code'],
      volume: json['volume']?.toString() ?? '0',
      price: json['price'] != null ? int.tryParse(json['price'].toString()) ?? 0 : 0,
      status: json['status'] ?? 'pending',
      method: json['method'] ?? 'Belum Dibayar',
      machineId: json['machine_id'],
      voucherCode: json['voucher_code'],
      dispensedVolume: json['dispensed_volume']?.toString(),
      createdAt: json['created_at'] != null ? DateTime.parse(json['created_at']) : null,
      user: json['user'] != null ? UserModel.fromJson(json['user']) : null,
      machine: json['machine'] != null ? MachineModel.fromJson(json['machine']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'order_id': orderId,
      'code': code,
      'volume': volume,
      'price': price,
      'status': status,
      'method': method,
      'machine_id': machineId,
      'voucher_code': voucherCode,
      'dispensed_volume': dispensedVolume,
      'created_at': createdAt?.toIso8601String(),
      'user': user?.toJson(),
      'machine': machine?.toJson(),
    };
  }
}