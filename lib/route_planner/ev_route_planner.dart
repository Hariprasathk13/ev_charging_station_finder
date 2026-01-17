import 'package:latlong2/latlong.dart';
import '../models/charging_station.dart';

final _d = Distance();

double km(LatLng a, LatLng b) => _d(a, b) / 1000;

class RouteNode {
  final String id;
  final LatLng point;
  RouteNode(this.id, this.point);
}

List<RouteNode> planMinStops({
  required LatLng start,
  required LatLng end,
  required List<ChargingStation> stations,
  required double rangeKm,
}) {
  final nodes = [
    RouteNode('start', start),
    ...stations.map((s) =>
        RouteNode(s.id.toString(), LatLng(s.lat, s.lng))),
    RouteNode('end', end),
  ];

  final queue = <RouteNode>[nodes.first];
  final visited = <String>{nodes.first.id};
  final parent = <String, RouteNode>{};

  while (queue.isNotEmpty) {
    final cur = queue.removeAt(0);

    if (cur.id == 'end') {
      final path = <RouteNode>[];
      RouteNode? n = cur;
      while (n != null) {
        path.insert(0, n);
        n = parent[n.id];
      }
      return path;
    }

    for (final next in nodes) {
      if (visited.contains(next.id)) continue;
      if (km(cur.point, next.point) <= rangeKm) {
        visited.add(next.id);
        parent[next.id] = cur;
        queue.add(next);
      }
    }
  }
  throw 'No feasible route';
}
