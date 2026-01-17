// import 'package:ev_charging_station_finder/services/directionservice.dart';
// import 'package:ev_charging_station_finder/services/geocodingservice.dart';
// import 'package:get/get.dart';
// import 'package:latlong2/latlong.dart';
// import '../models/charging_station.dart';
// import '../models/vehicle_model.dart';

// import '../route_planner/ev_route_planner.dart';

// class RoutePlannerController extends GetxController {
//   final isLoading = false.obs;
//   final error = ''.obs;

//   final route = <LatLng>[].obs;
//   final stops = <ChargingStation>[].obs;

//   Future<void> plan(
//     String from,
//     String to,
//     VehicleModel vehicle,
//     List<ChargingStation> allStations,
//   ) async {
//     isLoading.value = true;
//     error.value = '';

//     try {
//       final start = await GeocodingService.getCoords(from);
//       final end = await GeocodingService.getCoords(to);

//       final polyline =
//           await DirectionsService.fetchRoute(start, end);
//       route.assignAll(polyline);

//       stops.assignAll(
//         EVRoutePlanner.plan(
//           start: start,
//           end: end,
//           route: polyline,
//           stations: allStations,
//           vehicle: vehicle,
//         ),
//       );
//     } catch (e) {
//       error.value = e.toString();
//     } finally {
//       isLoading.value = false;
//     }
//   }
// }
