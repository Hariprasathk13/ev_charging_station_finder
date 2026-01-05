// import 'package:flutter/material.dart';

// class CustomMarker extends StatelessWidget {
//   final lat, lng;

//   CustomMarker(int id);

//   @override
//   Widget build(BuildContext context) {
//     return Marker(
//       point: LatLng(wid, s.lng),
//       width: 60,
//       height: 60,
//       child: GestureDetector(
//         onTap: () {
//           _showStationBottomSheet(context, s);
//         },
//         child: Column(
//           children: [
//             Container(
//               padding: const EdgeInsets.all(6),
//               decoration: BoxDecoration(
//                 color: s.isOperational ? Colors.green : Colors.red,
//                 borderRadius: BorderRadius.circular(12),
//                 boxShadow: const [
//                   BoxShadow(
//                     color: Colors.black26,
//                     blurRadius: 4,
//                     offset: Offset(0, 2),
//                   ),
//                 ],
//               ),
//               child: const Icon(
//                 Icons.ev_station,
//                 color: Colors.white,
//                 size: 22,
//               ),
//             ),
//             const SizedBox(height: 2),
//             Text(
//               '${s.powerKW.toInt()} kW',
//               style: const TextStyle(
//                 fontSize: 10,
//                 fontWeight: FontWeight.bold,
//                 color: Colors.white,
//                 backgroundColor: Colors.black54,
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }
