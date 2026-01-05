import 'package:ev_charging_station_finder/models/charging_station.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

class StationInfoCard extends StatelessWidget {
  final ChargingStation station;

  const StationInfoCard({required this.station});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: const Icon(Icons.ev_station, color: Colors.green),
        title: Text(station.name),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Operator: ${station.operatorName}'),
            Text('Connector: ${station.connector}'),
            Text('Power: ${station.powerKW} kW'),
            Text('Cost: ${station.cost}'),
          ],
        ),
      ),
    );
  }
}
class MiniMap extends StatelessWidget {
  final LatLng user;
  final LatLng station;

  const MiniMap({
    required this.user,
    required this.station,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 180,
      child: FlutterMap(
        options: MapOptions(
          initialCenter: station,
          initialZoom: 13,
        
          
        ),
        children: [
          TileLayer(
            urlTemplate:
                'https://server.arcgisonline.com/ArcGIS/rest/services/'
                'World_Imagery/MapServer/tile/{z}/{y}/{x}',
            userAgentPackageName: 'com.example.evfinder',
          ),
          MarkerLayer(
            markers: [
              Marker(
                point: user,
                width: 30,
                height: 30,
                child: const Icon(
                  Icons.my_location,
                  color: Colors.blue,
                ),
              ),
              Marker(
                point: station,
                width: 35,
                height: 35,
                child: const Icon(
                  Icons.ev_station,
                  color: Colors.green,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
