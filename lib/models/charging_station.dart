class ChargingStation {
  final int id;
  final String name;
  final String operatorName;
  final double lat;
  final double lng;
  final String connector;
  final double powerKW;
  final String cost;
  final bool isOperational;

  ChargingStation({
    required this.id,
    required this.name,
    required this.operatorName,
    required this.lat,
    required this.lng,
    required this.connector,
    required this.powerKW,
    required this.cost,
    required this.isOperational,
  });

  factory ChargingStation.fromJson(Map<String, dynamic> json) {
    final connections = json['Connections'] as List?;
    final conn = connections != null && connections.isNotEmpty
        ? connections.first
        : null;

    return ChargingStation(
      id: json['ID'],
      name: json['AddressInfo']?['Title'] ?? 'Unknown',
      operatorName: json['OperatorInfo']?['Title'] ?? 'Unknown',
      lat: json['AddressInfo']['Latitude'],
      lng: json['AddressInfo']['Longitude'],
      connector: conn?['ConnectionType']?['Title'] ?? 'Unknown',
      powerKW: (conn?['PowerKW'] ?? 0).toDouble(),
      cost: json['UsageCost'] ?? 'Not specified',
      isOperational:
          json['StatusType']?['IsOperational'] ?? false,
    );
  }
}
