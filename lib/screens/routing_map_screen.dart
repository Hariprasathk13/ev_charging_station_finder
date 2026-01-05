import 'package:ev_charging_station_finder/services/routeservice.dart';
import 'package:ev_charging_station_finder/widgets/station_detail_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:get/get.dart';
import '../models/charging_station.dart';
import '../controllers/location_controller.dart';

class RoutingMapScreen extends StatefulWidget {
  final ChargingStation station;

  const RoutingMapScreen({super.key, required this.station});

  @override
  State<RoutingMapScreen> createState() => _RoutingMapScreenState();
}

class _RoutingMapScreenState extends State<RoutingMapScreen> {
  final MapController mapController = MapController();

  final locationCtrl = Get.find<LocationController>();
  List<LatLng> routePoints = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadRoute();
  }

  Future<void> _loadRoute() async {
    final lat = locationCtrl.latitude.value!;
    final lng = locationCtrl.longitude.value!;

    final start = LatLng(lat, lng);
    final end = LatLng(widget.station.lat, widget.station.lng);

    final route = await RouteService.getRoute(
      start: start,
      end: end,
    );

    setState(() {
      routePoints = route;
      isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final start = LatLng(
      locationCtrl.latitude.value!,
      locationCtrl.longitude.value!,
    );
    final end = LatLng(widget.station.lat, widget.station.lng);

    return Scaffold(
      appBar: AppBar(
        title: Text('Route to ${widget.station.name}'),
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : Stack(
              children: [
                // 🗺 MAP
                FlutterMap(
                  options: MapOptions(
                    initialCenter: start,
                    initialZoom: 13,
                  ),
                  children: [
                    TileLayer(
                      urlTemplate:
                          'https://server.arcgisonline.com/ArcGIS/rest/services/'
                          'World_Imagery/MapServer/tile/{z}/{y}/{x}',
                      userAgentPackageName: 'com.example.evfinder',
                    ),

                    // 🧭 Route polyline
                    PolylineLayer(
                      polylines: [
                        Polyline(
                          points: routePoints,
                          strokeWidth: 5,
                          color: Colors.blueAccent,
                        ),
                      ],
                    ),

                    // 📍 Markers
                    MarkerLayer(
                      markers: [
                        Marker(
                          point: start,
                          width: 40,
                          height: 40,
                          child: const Icon(
                            Icons.my_location,
                            color: Colors.blue,
                          ),
                        ),
                        Marker(
                          point: end,
                          width: 45,
                          height: 45,
                          child: Container(
                            decoration: const BoxDecoration(
                              color: Colors.green,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.directions_car,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),

                // 📌 FIXED BOTTOM SHEET
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  child: StationRouteSheet(
                    station: widget.station,
                    onNavigate: _fitRouteBounds,
                    onClose: () => Navigator.pop(context),
                  ),
                ),
              ],
            ),
    );
  }

  void _fitRouteBounds() {
    if (routePoints.isEmpty) return;

    final bounds = LatLngBounds.fromPoints(routePoints);
    mapController.fitCamera(
      CameraFit.bounds(
        bounds: bounds,
        padding: const EdgeInsets.fromLTRB(40, 40, 40, 200),
      ),
    );
  }
}
