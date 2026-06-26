import 'water_inventory_model.dart';

class MachineModel {
  final int? id;
  final String name;
  final String location;
  final String? latitude;
  final String? longitude;
  final String status;
  final String? apiKey;
  final DateTime? lastHeartbeat;
  final DateTime? lastRefillAt;
  final WaterInventoryModel? waterInventory;

  MachineModel({
    this.id,
    required this.name,
    required this.location,
    this.latitude,
    this.longitude,
    required this.status,
    this.apiKey,
    this.lastHeartbeat,
    this.lastRefillAt,
    this.waterInventory,
  });

  factory MachineModel.fromJson(Map<String, dynamic> json) {
    return MachineModel(
      id: json['id'],
      name: json['name'] ?? '',
      location: json['location'] ?? '',
      latitude: json['latitude'],
      longitude: json['longitude'],
      status: json['status'] ?? 'OFFLINE',
      apiKey: json['api_key'],
      lastHeartbeat: json['last_heartbeat'] != null 
          ? DateTime.parse(json['last_heartbeat']) 
          : null,
      lastRefillAt: json['last_refill_at'] != null 
          ? DateTime.parse(json['last_refill_at']) 
          : null,
      waterInventory: json['water_inventory'] != null 
          ? WaterInventoryModel.fromJson(json['water_inventory']) 
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'location': location,
      'latitude': latitude,
      'longitude': longitude,
      'status': status,
      'api_key': apiKey,
      'last_heartbeat': lastHeartbeat?.toIso8601String(),
      'last_refill_at': lastRefillAt?.toIso8601String(),
      'water_inventory': waterInventory?.toJson(),
    };
  }
}