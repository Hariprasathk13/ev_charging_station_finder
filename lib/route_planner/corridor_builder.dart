import 'package:latlong2/latlong.dart';
import '../models/charging_station.dart';

class CorridorBuilder {
  static final _dist = Distance();

  static List<ChargingStation> filter(
    List<LatLng> route,
    List<ChargingStation> stations, {
    double km = 10,
  }) {
    return stations.where((s) {
      final p = LatLng(s.lat, s.lng);
      return route.any(
        (r) => _dist(r, p) / 1000 <= km,
      );
    }).toList();
  }
}
