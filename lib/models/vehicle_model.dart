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

  factory VehicleModel.fromJson(Map<String, dynamic> json) {
    return VehicleModel(
      id: json['id'],
      wheelType: json['wheel_type'],
      brand: json['brand'],
      model: json['model'],
      connector: json['connector_type'],
      battery: json['battery_capacity'],
    );
  }
}
