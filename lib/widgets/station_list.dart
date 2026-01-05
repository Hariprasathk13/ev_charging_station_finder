import 'package:ev_charging_station_finder/controllers/navcontroller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../models/charging_station.dart';

class StationList extends StatelessWidget {
  final List<ChargingStation> stations;
  final navCtrl = Get.find<NavController>();

  StationList({super.key, required this.stations});

  @override
  Widget build(BuildContext context) {
    if (stations.isEmpty) {
      return const Center(child: Text('No stations found'));
    }

    return SizedBox(
      height: 250, // 👈 REQUIRED for horizontal ListView
      child: ListView.builder(
        scrollDirection: Axis.horizontal, // ✅ HORIZONTAL
        itemCount: stations.length,
        padding: const EdgeInsets.symmetric(horizontal: 8),
        itemBuilder: (context, index) {
          final s = stations[index];

          return SizedBox(
            width: 330, // 👈 CARD WIDTH
            child: Card(
              margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
              elevation: 4,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // 🔹 Header
                    Row(
                      children: [
                        Icon(
                          Icons.ev_station,
                          color: s.isOperational ? Colors.green : Colors.red,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            s.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 8),

                    // 🔹 Details
                    Text(
                      'Operator: ${s.operatorName}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text('Connector: ${s.connector}'),
                    Text('Power: ${s.powerKW} kW'),
                    Text('Cost: ${s.cost}'),

                    const Spacer(),

                    // 🔹 Action
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        icon: const Icon(Icons.directions),
                        label: const Text('Start Route'),
                        onPressed: () {
                          navCtrl.switchToExplore(station: s);
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
