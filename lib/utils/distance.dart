import 'package:latlong2/latlong.dart';

final _distance = Distance();

double kmBetween(LatLng a, LatLng b) {
  return _distance(a, b) / 1000;
}
