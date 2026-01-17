import 'package:latlong2/latlong.dart';

class RouteSampler {
  static final _d = Distance();

  static List<LatLng> sample(
      List<LatLng> route, double intervalKm) {
    final samples = <LatLng>[route.first];
    double acc = 0;

    for (int i = 0; i < route.length - 1; i++) {
      acc += _d(route[i], route[i + 1]) / 1000;
      if (acc >= intervalKm) {
        samples.add(route[i + 1]);
        acc = 0;
      }
    }

    samples.add(route.last);
    return samples;
  }
}
