class Booking {
  final String id;

  // 🔹 Station snapshot
  final int stationId;
  final String stationName;
  final double stationLat;
  final double stationLng;
  final String operatorName;
  final String connector;
  final double power;

  // 🔹 Booking info
  final double cost;
  final DateTime date;
  final String startTime;
  final String endTime;
  final double energy;
  final String status;

  Booking({
    required this.id,
    required this.stationId,
    required this.stationName,
    required this.stationLat,
    required this.stationLng,
    required this.operatorName,
    required this.connector,
    required this.power,
    required this.cost,
    required this.date,
    required this.startTime,
    required this.endTime,
    required this.energy,
    required this.status,
  });

  factory Booking.fromMap(Map<String, dynamic> map) {
    return Booking(
      id: map['id'],

      // ✅ Station snapshot
      stationId: map['station_id'],
      stationName: map['station_name'],
      stationLat: (map['station_lat'] as num).toDouble(),
      stationLng: (map['station_lng'] as num).toDouble(),
      operatorName: map['operator_name'],
      connector: map['connector_type'],
      power: (map['power_kw'] as num).toDouble(),

      // ✅ Booking info
      cost: (map['estimated_cost'] as num).toDouble(),
      date: DateTime.parse(map['booking_date']),
      startTime: map['start_time'],
      endTime: map['end_time'],
      energy: (map['energy_kwh'] as num).toDouble(),
      status: map['status'] ?? 'confirmed',
    );
  }

  /// 🔍 Used for UI logic
  bool get isUpcoming {
    final end = DateTime(
      date.year,
      date.month,
      date.day,
      int.parse(endTime.split(':')[0]),
      int.parse(endTime.split(':')[1]),
    );
    return end.isAfter(DateTime.now()) && status == 'confirmed';
  }
}
