import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import '../models/charging_station.dart';

class StationMarker extends Marker {
  StationMarker({
    required ChargingStation station,
    required VoidCallback onTap,
  }) : super(
          point: LatLng(station.lat, station.lng),
          width: 60,
          height: 65,
          alignment: Alignment.topCenter,
          child: GestureDetector(
            onTap: onTap,
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: station.isOperational ? Colors.green : Colors.red,
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: const [
                      BoxShadow(
                        color: Colors.black26,
                        blurRadius: 4,
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.ev_station,
                    color: Colors.white,
                    size: 22,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  station.cost ?? '',
                  style: const TextStyle(
                    fontSize: 10,
                    color: Colors.white,
                    backgroundColor: Colors.black54,
                  ),
                ),
              ],
            ),
          ),
        );
}
