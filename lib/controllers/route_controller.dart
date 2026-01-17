// import 'package:ev_charging_station_finder/controllers/ev_station_controller.dart';
// import 'package:ev_charging_station_finder/services/directionservice.dart';
// import 'package:ev_charging_station_finder/services/geocodingservice.dart';
// import 'package:ev_charging_station_finder/services/route_planner.dart';
// import 'package:get/get.dart';
// import 'package:latlong2/latlong.dart';
// import '../models/charging_station.dart';
// import '../models/vehicle_model.dart';


// class RoutePlannerController extends GetxController {
//   final isLoading = false.obs;
//   final error = ''.obs;

//   final routePath = <LatLng>[].obs;
//   final chargingStops = <ChargingStation>[].obs;
//   final totalDistanceKm = 0.0.obs;

//   Future<void> planRoute({
//     required String sourceCity,
//     required String destCity,
//     required VehicleModel vehicle,
//   }) async {
//     isLoading.value = true;
//     error.value = '';

//     try {
//       final start =
//           await GeocodingService.getCoords(sourceCity);
//       final end =
//           await GeocodingService.getCoords(destCity);

//       final route =
//           await DirectionsService.fetchRoute(start, end);

//       routePath.assignAll(route.path);
//       totalDistanceKm.value = route.distanceKm;

//       final maxRangeKm =
//           (vehicle.battery * 0.8) / 0.16;

//       final stationCtrl =
//           Get.find<NearbyStationController>();

//       final stops = RoutePlanner.computeStops(
//         path: route.path,
//         maxRangeKm: maxRangeKm,
//         stations: stationCtrl.stations,
//         vehicle: vehicle,
//       );

//       chargingStops.assignAll(stops);
//     } catch (e) {
//       error.value = e.toString();
//     } finally {
//       isLoading.value = false;
//     }
//   }
// }
