import 'package:latlong2/latlong.dart';
import '../models/charging_station.dart';
import '../models/vehicle_model.dart';

class RoutePlanner {
  static const bufferKm = 25.0;
  static final _dist = Distance();

  static List<ChargingStation> computeStops({
    required List<LatLng> path,
    required double maxRangeKm,
    required List<ChargingStation> stations,
    required VehicleModel vehicle,
  }) {
    double remaining = maxRangeKm;
    final stops = <ChargingStation>[];

    for (int i = 0; i < path.length - 1; i++) {
      final segKm =
          _dist(path[i], path[i + 1]) / 1000;

      remaining -= segKm;

      if (remaining < bufferKm) {
        final station = _findBestStation(
          path[i],
          stations,
          vehicle,
        );

        if (station == null) {
          throw 'No charging station found on route';
        }

        stops.add(station);
        remaining = maxRangeKm;
      }
    }

    return stops;
  }

  static ChargingStation? _findBestStation(
    LatLng point,
    List<ChargingStation> stations,
    VehicleModel vehicle,
  ) {
    ChargingStation? best;
    double minDist = double.infinity;

    for (final s in stations) {
      if (!s.connector
          .toLowerCase()
          .contains(vehicle.connector.toLowerCase())) {
        continue;
      }

      final d = _dist(
        point,
        LatLng(s.lat, s.lng),
      );

      if (d < minDist) {
        minDist = d;
        best = s;
      }
    }

    return best;
  }
}
