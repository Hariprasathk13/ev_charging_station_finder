import 'package:ev_charging_station_finder/route_planner/routesampler.dart';
import 'package:ev_charging_station_finder/services/mapservice.dart';
import 'package:latlong2/latlong.dart';
import '../models/charging_station.dart';


class StationsAlongRoute {
  static Future<List<ChargingStation>> fetch(
      List<LatLng> route) async {
    final samples = RouteSampler.sample(route, 50);
    final Map<int, ChargingStation> unique = {};

    for (final p in samples) {
      final stations =
          await OpenChargeMapService.fetchNearby(lat: p.latitude,lng: p.longitude);
      for (final s in stations) {
        unique[s.id] = s;
      }
    }
    return unique.values.toList();
  }
}
