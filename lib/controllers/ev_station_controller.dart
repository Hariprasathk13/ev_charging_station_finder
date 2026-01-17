import 'dart:convert';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import '../models/charging_station.dart';

class NearbyStationController extends GetxController {
  final stations = <ChargingStation>[].obs;
  final isLoading = false.obs;
  final error = ''.obs;

  bool _hasFetched = false;

  static const _apiKey = 'b0cc768c-83d1-463d-99b3-efc3542049f6';

  static const _baseUrl = 'https://api.openchargemap.io/v3/poi/';

  /// Fetch stations ONCE for user
  Future<void> fetchStationsForUser({
    required double lat,
    required double lng,
    required String? connector,
  }) async {
    // if (_hasFetched) return;

    try {
      isLoading.value = true;
      error.value = '';
      stations.clear(); // 👈 add this

      final url = Uri.parse(
        '$_baseUrl?output=json'
        '&latitude=$lat'
        '&longitude=$lng'
        '&distance=10'
        '&distanceunit=KM'
        '&countrycode=IN'
        '&maxresults=10'
        '&key=$_apiKey',
      );
      await Future.delayed(Duration(seconds: 2));
      final response = await http.get(url);

      if (response.statusCode != 200) {
        throw Exception('Failed to fetch stations');
      }

      final List data = jsonDecode(response.body);

      final allStations =
          await data.map((e) => ChargingStation.fromJson(e)).toList();

      // if (connector != null) {
      //   // Client-side connector filter
      //   stations.value = await allStations.where((s) {
      //     return s.connector.toLowerCase().contains(connector!.toLowerCase());
      //   }).toList();
      // } else
      stations.value = allStations;
    } catch (e) {
      error.value = e.toString();
      print(e);
      _hasFetched = false;
    } finally {
      isLoading.value = false;
    }
  }

  void reset() {
    stations.clear();
    _hasFetched = false;
  }

  // 🔍 Filters
  final searchQuery = ''.obs;
  final fastOnly = false.obs;
  final ccsOnly = false.obs;

  List<ChargingStation> get filteredStations {
    return stations.where((s) {
      if (searchQuery.isNotEmpty &&
          !s.name.toLowerCase().contains(searchQuery.value.toLowerCase())) {
        return false;
      }
      if (fastOnly.value && s.powerKW < 40) return false;
      if (ccsOnly.value && !s.connector.toLowerCase().contains('ccs')) {
        return false;
      }
      return true;
    }).toList();
  }
}
