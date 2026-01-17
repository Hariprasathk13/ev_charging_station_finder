import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:latlong2/latlong.dart';

class GeocodingService {
  static Future<LatLng> getCoords(String city) async {
    final url = Uri.parse(
      'https://nominatim.openstreetmap.org/search'
      '?q=$city&format=json&limit=1',
    );

    final res = await http.get(url, headers: {
      'User-Agent': 'EV-App',
    });

    if (res.statusCode != 200) {
      throw 'Geocoding failed';
    }

    final data = jsonDecode(res.body);
    if (data.isEmpty) throw 'City not found';

    return LatLng(
      double.parse(data[0]['lat']),
      double.parse(data[0]['lon']),
    );
  }
}
