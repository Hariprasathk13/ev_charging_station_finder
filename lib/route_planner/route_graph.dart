import 'package:latlong2/latlong.dart';
import '../models/charging_station.dart';

class RouteNode {
  final String id;
  final LatLng point;
  final ChargingStation? station;

  RouteNode(this.id, this.point, [this.station]);
}
