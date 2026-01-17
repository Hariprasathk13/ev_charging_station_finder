import 'package:ev_charging_station_finder/models/charging_station.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

class StationInfoCard extends StatelessWidget {
  final ChargingStation station;

  const StationInfoCard({required this.station});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF0F172A),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          /// 🔹 Header
          Row(
            children: [
              Container(
                height: 44,
                width: 44,
                decoration: BoxDecoration(
                  color: const Color(0xFF22C55E).withOpacity(0.18),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(
                  Icons.ev_station,
                  color: Color(0xFF22C55E),
                  size: 24,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  station.name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Color(0xFFE5E7EB),
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 10),

          /// 🔹 Operator
          Text(
            station.operatorName,
            style: const TextStyle(
              color: Color(0xFF9CA3AF),
              fontSize: 13,
            ),
          ),

          const SizedBox(height: 14),

          /// 🔹 Specs (Inline, no boxes)
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _Spec(label: 'Connector', value: station.connector),
              _Spec(label: 'Power', value: '${station.powerKW} kW'),
              _Spec(label: 'Cost', value: station.cost),
            ],
          ),
        ],
      ),
    );
  }
}

class _Spec extends StatelessWidget {
  final String label;
  final String value;

  const _Spec({
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: Color(0xFF64748B),
            fontSize: 11,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: const TextStyle(
            color: Color(0xFFE5E7EB),
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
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
    return Container(
      height: 190,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            // color: Colors.black.withOpacity(0.35),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: FlutterMap(
        options: MapOptions(
            initialCenter: station,
            initialZoom: 13,
            interactionOptions:
                InteractionOptions(flags: InteractiveFlag.none)),
        children: [
          /// 🗺 CLEAN, PROFESSIONAL MAP (NO SATELLITE)
          TileLayer(
            urlTemplate:
                'https://{s}.basemaps.cartocdn.com/light_all/{z}/{x}/{y}{r}.png',
            subdomains: const ['a', 'b', 'c', 'd'],
            userAgentPackageName: 'com.example.evfinder',
          ),

          /// ➖ ROUTE PREVIEW (SUBTLE)
          PolylineLayer(
            polylines: [
              Polyline(
                points: [user, station],
                strokeWidth: 4,
                color: const Color(0xFF16A34A), // deep EV green
              ),
            ],
          ),

          /// 📍 MARKERS
          MarkerLayer(
            markers: [
              /// 🚗 User vehicle
              Marker(
                point: user,
                width: 36,
                height: 36,
                child: Container(
                  decoration: BoxDecoration(
                    color: const Color(0xFF0F172A),
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.4),
                        blurRadius: 6,
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.directions_car_filled,
                    color: Color(0xFFE5E7EB),
                    size: 18,
                  ),
                ),
              ),

              /// ⚡ Station
              Marker(
                point: station,
                width: 42,
                height: 42,
                child: Container(
                  decoration: BoxDecoration(
                    color: const Color(0xFF22C55E).withOpacity(0.18),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.ev_station,
                    color: Color(0xFF22C55E),
                    size: 26,
                  ),
                ),
              ),
            ],
          ),

          /// 🌫 TOP GRADIENT (READABILITY)
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: Container(
              height: 40,
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Color(0xAA020617),
                    Color(0x00020617),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
