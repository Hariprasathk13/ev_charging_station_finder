// import 'package:flutter/material.dart';
// import 'package:get/get.dart';
// import '../controllers/ev_station_controller.dart';

// class NearbyStationsScreen extends StatelessWidget {
//   NearbyStationsScreen({super.key});

//   final controller = Get.put(EVStationController());

//   // Example: Bengaluru
//   final double lat = 12.9716;
//   final double lng = 77.5946;

//   @override
//   Widget build(BuildContext context) {
//     controller.fetchNearbyStations(
//       latitude: lat,
//       longitude: lng,
//     );

//     return Scaffold(
//       appBar: AppBar(
//         title: const Text('Nearby EV Stations'),
//       ),
//       body: Obx(() {
//         if (controller.isLoading.value) {
//           return const Center(
//             child: CircularProgressIndicator(),
//           );
//         }

//         if (controller.error.isNotEmpty) {
//           return Center(
//             child: Text(controller.error.value),
//           );
//         }

//         if (controller.stations.isEmpty) {
//           return const Center(
//             child: Text('No stations found'),
//           );
//         }

//         return ListView.builder(
//           itemCount: controller.stations.length,
//           itemBuilder: (context, index) {
//             final station = controller.stations[index];

//             return Card(
//               margin: const EdgeInsets.all(8),
//               child: ListTile(
//                 leading: Icon(
//                   Icons.ev_station,
//                   color: station.isOperational
//                       ? Colors.green
//                       : Colors.red,
//                 ),
//                 title: Text(station.name),
//                 subtitle: Column(
//                   crossAxisAlignment:
//                       CrossAxisAlignment.start,
//                   children: [
//                     Text('Operator: ${station.operatorName}'),
//                     Text('Connector: ${station.connector}'),
//                     Text('Power: ${station.powerKW} kW'),
//                     Text('Cost: ${station.cost}'),
//                   ],
//                 ),
//               ),
//             );
//           },
//         );
//       }),
//     );
//   }
// }
