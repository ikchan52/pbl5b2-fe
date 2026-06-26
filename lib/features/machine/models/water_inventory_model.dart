class WaterInventoryModel {
  final int? id;
  final int machineId;
  final double currentVolume;
  final double maxCapacity;
  final DateTime? updatedAt;

  WaterInventoryModel({
    this.id,
    required this.machineId,
    required this.currentVolume,
    required this.maxCapacity,
    this.updatedAt,
  });

  factory WaterInventoryModel.fromJson(Map<String, dynamic> json) {
    return WaterInventoryModel(
      id: json['id'],
      machineId: json['machine_id'] ?? 0,
      currentVolume: json['current_volume'] != null ? double.tryParse(json['current_volume'].toString()) ?? 0.0 : 0.0,
      maxCapacity: json['max_capacity'] != null ? double.tryParse(json['max_capacity'].toString()) ?? 0.0 : 0.0,
      updatedAt: json['updated_at'] != null ? DateTime.parse(json['updated_at']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'machine_id': machineId,
      'current_volume': currentVolume,
      'max_capacity': maxCapacity,
      'updated_at': updatedAt?.toIso8601String(),
    };
  }
}