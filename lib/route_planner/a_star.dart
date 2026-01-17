// import 'dart:collection';
// import 'package:latlong2/latlong.dart';
// import 'route_graph.dart';

// class AStar {
//   static final _dist = Distance();

//   static List<RouteNode> search(
//     RouteNode start,
//     RouteNode goal,
//     List<RouteNode> nodes,
//     double maxRangeKm,
//   ) {
//     final open = PriorityQueue<RouteNode>(
//       (a, b) => f[a]!.compareTo(f[b]!),
//     );

//     final g = <RouteNode, double>{start: 0};
//     final f = <RouteNode, double>{
//       start: h(start, goal),
//     };
//     final came = <RouteNode, RouteNode>{};

//     open.add(start);

//     while (open.isNotEmpty) {
//       final current = open.removeFirst();
//       if (current == goal) return _path(came, current);

//       for (final n in nodes) {
//         if (n == current) continue;

//         final d = _dist(current.point, n.point) / 1000;
//         if (d > maxRangeKm) continue;

//         final tentative = g[current]! + d;
//         if (tentative < (g[n] ?? double.infinity)) {
//           came[n] = current;
//           g[n] = tentative;
//           f[n] = tentative + h(n, goal);
//           open.add(n);
//         }
//       }
//     }
//     throw 'No feasible route';
//   }

//   static double h(RouteNode a, RouteNode b) =>
//       Distance()(a.point, b.point) / 1000;

//   static List<RouteNode> _path(
//       Map<RouteNode, RouteNode> came, RouteNode c) {
//     final p = [c];
//     while (came.containsKey(c)) {
//       c = came[c]!;
//       p.insert(0, c);
//     }
//     return p;
//   }
// }
