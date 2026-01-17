import 'package:ev_charging_station_finder/models/routenode.dart';
import 'package:ev_charging_station_finder/route_planner/ev_route_planner.dart';
import 'package:latlong2/latlong.dart';

final _d = Distance();

double totalDistanceKm(List<LatLng> route) {
  double sum = 0;
  for (int i = 0; i < route.length - 1; i++) {
    sum += _d(route[i], route[i + 1]) / 1000;
  }
  return sum;
}

int chargingStopsCount(List<RouteNode> plannedStops) {
  // exclude start & end
  return plannedStops.length > 2 ? plannedStops.length - 2 : 0;
}

double estimatedChargingCost({
  required double totalDistanceKm,
  double consumptionKwhPerKm = 0.16,
  double costPerKwh = 15,
}) {
  final energyNeeded = totalDistanceKm * consumptionKwhPerKm;
  return energyNeeded * costPerKwh;
}
