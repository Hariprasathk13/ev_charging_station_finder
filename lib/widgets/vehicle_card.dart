import 'package:ev_charging_station_finder/models/vehicle_model.dart';
import 'package:flutter/material.dart';

class VehicleCard extends StatelessWidget {
  final VehicleModel vehicle;

  const VehicleCard({super.key, required this.vehicle});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.all(8),
      child: ListTile(
        leading: Icon(
          vehicle.wheelType == '4W' ? Icons.directions_car : Icons.two_wheeler,
          color: Colors.green,
        ),
        title: Text(
          '${vehicle.brand} ${vehicle.model}',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text(
          'Connector: ${vehicle.connector}',
        ),
      ),
    );
  }
}
