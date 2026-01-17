import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import '../models/charging_station.dart';
import 'station_marker.dart';

class EVMapView extends StatelessWidget {
  final LatLng userLocation;
  final List<ChargingStation> stations;
  final Function(BuildContext, ChargingStation) onStationTap;

  const EVMapView({
    super.key,
    required this.userLocation,
    required this.stations,
    required this.onStationTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(borderRadius: BorderRadius.circular(26)),
      height: 10,
      child: FlutterMap(
        options: MapOptions(
          initialCenter: userLocation,
          initialZoom: 12,
        ),
        children: [
          ColorFiltered(
            colorFilter: const ColorFilter.mode(
              Color(0x22020617),
              BlendMode.darken,
            ),
            child: TileLayer(
              urlTemplate:
                  'https://{s}.basemaps.cartocdn.com/rastertiles/voyager/{z}/{x}/{y}{r}.png',
              subdomains: const ['a', 'b', 'c', 'd'],
              userAgentPackageName: 'com.example.evfinder',
            ),
          ),
          MarkerLayer(
            markers: [
              // 👤 User location
              Marker(
                point: userLocation,
                width: 50,
                height: 50,
                child: Container(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.blue.withOpacity(0.25),
                  ),
                  child: const Center(
                    child:
                        Icon(Icons.my_location, color: Colors.blue, size: 26),
                  ),
                ),
              ),

              // ⚡ Stations
              ...stations.map(
                (s) => StationMarker(
                  station: s,
                  onTap: () => onStationTap(context, s),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
