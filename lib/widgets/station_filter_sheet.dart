import 'package:ev_charging_station_finder/controllers/ev_station_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class FilterSheet extends StatelessWidget {
  final ctrl = Get.find<NearbyStationController>();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(
            'Filters',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 10),

          Obx(() => SwitchListTile(
                title: const Text('Fast Chargers (>40kW)'),
                value: ctrl.fastOnly.value,
                onChanged: (v) => ctrl.fastOnly.value = v,
              )),

          Obx(() => SwitchListTile(
                title: const Text('CCS2 only'),
                value: ctrl.ccsOnly.value,
                onChanged: (v) => ctrl.ccsOnly.value = v,
              )),
        ],
      ),
    );
  }
}
