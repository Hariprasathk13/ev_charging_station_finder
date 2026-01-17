import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/charging_station.dart';

class OpenChargeMapService {
  static const _apiKey = 'b0cc768c-83d1-463d-99b3-efc3542049f6';

  static Future<List<ChargingStation>> fetchNearby({
    required double lat,
    required double lng,
    double radiusKm = 25,
  }) async {
    final url = Uri.parse(
      'https://api.openchargemap.io/v3/poi/'
      '?output=json'
      '&latitude=$lat'
      '&longitude=$lng'
      '&distance=$radiusKm'
      '&distanceunit=KM'
      '&maxresults=50'
      '&key=$_apiKey',
    );

    final res = await http.get(url);
    if (res.statusCode != 200) {
      throw 'Failed to fetch stations';
    }

    final List data = jsonDecode(res.body);
    return data.map((e) => ChargingStation.fromJson(e)).toList();
  }
}
