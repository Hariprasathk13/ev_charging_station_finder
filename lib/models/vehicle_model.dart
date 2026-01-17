import 'package:get/get.dart';

class VehicleModel {
  final String id;
  final String wheelType;
  final String brand;
  final String model;
  final String connector;
  final int battery;

  VehicleModel({
    required this.id,
    required this.wheelType,
    required this.brand,
    required this.model,
    required this.connector,
    required this.battery,
  });

  @override
  String toString() {
    return 'VehicleModel('
        'id: $id, '
        'wheelType: $wheelType, '
        'brand: $brand, '
        'model: $model, '
        'connector: $connector, '
        'battery: $battery'
        ')';
  }

  factory VehicleModel.fromJson(Map<String, dynamic> data) {
    var json;

    // if (data['vehicle_models'])
    json = data['vehicle_models'] ?? data;
    // else
    //   json = data;
    return VehicleModel(
      id: data['id'],
      wheelType: json['wheel_type'],
      brand: json['brand'],
      model: json['model'],
      connector: json['connector_type'],
      battery: json['battery_capacity'],
    );
  }
}
