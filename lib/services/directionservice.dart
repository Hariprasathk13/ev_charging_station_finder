import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:latlong2/latlong.dart';

class DirectionsService {
  static Future<List<LatLng>> fetchRoute(
      LatLng start, LatLng end) async {
    final url = Uri.parse(
      'https://router.project-osrm.org/route/v1/driving/'
      '${start.longitude},${start.latitude};'
      '${end.longitude},${end.latitude}'
      '?overview=full&geometries=geojson',
    );

    final res = await http.get(url);
    if (res.statusCode != 200) {
      throw 'Route fetch failed';
    }

    final data = jsonDecode(res.body);
    final coords = data['routes'][0]['geometry']['coordinates'];

    return coords
        .map<LatLng>((c) => LatLng(c[1], c[0]))
        .toList();
  }
}
