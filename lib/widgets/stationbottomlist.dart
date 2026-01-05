import 'package:ev_charging_station_finder/controllers/ev_station_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class StationBottomList extends StatelessWidget {
  StationBottomList({super.key});

  final ctrl = Get.find<NearbyStationController>();

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.25,
      minChildSize: 0.15,
      maxChildSize: 0.6,
      builder: (context, scrollCtrl) {
        return Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
          ),
          child: Obx(() {
            if (ctrl.filteredStations.isEmpty) {
              return const Center(child: Text('No stations'));
            }

            return ListView.builder(
              controller: scrollCtrl,
              itemCount: ctrl.filteredStations.length,
              itemBuilder: (context, index) {
                final s = ctrl.filteredStations[index];
                return ListTile(
                  leading: const Icon(Icons.ev_station),
                  title: Text(s.name),
                  subtitle: Text(
                    '${s.connector} • ${s.powerKW} kW',
                  ),
                );
              },
            );
          }),
        );
      },
    );
  }
}
