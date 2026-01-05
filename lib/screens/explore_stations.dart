import 'package:ev_charging_station_finder/controllers/ev_station_controller.dart';
import 'package:ev_charging_station_finder/controllers/navcontroller.dart';
import 'package:ev_charging_station_finder/models/booking.dart';
import 'package:ev_charging_station_finder/services/routeservice.dart';
import 'package:ev_charging_station_finder/widgets/search_bar.dart';
import 'package:ev_charging_station_finder/widgets/station_detail_sheet.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../controllers/location_controller.dart';
import '../models/charging_station.dart';

class ExploreMapScreen extends StatefulWidget {
  final ChargingStation? focusStation;
  final Booking? booking;
  const ExploreMapScreen({super.key, this.focusStation, this.booking});

  @override
  State<ExploreMapScreen> createState() => _ExploreMapScreenState();
}

class _ExploreMapScreenState extends State<ExploreMapScreen> {
  final locationCtrl = Get.find<LocationController>();
  final stationCtrl = Get.find<NearbyStationController>();
  final mapController = MapController();
  List<LatLng> routePoints = [];
  LatLng? currentCenter;

  bool hasFetchedInitial = false;

  ChargingStation? selectedStation;
  final navCtrl = Get.find<NavController>();

  Future<void> loadRoute() async {
    final lat = locationCtrl.latitude.value!;
    final lng = locationCtrl.longitude.value!;

    final start = LatLng(lat, lng);
    final end = LatLng(selectedStation!.lat, selectedStation!.lng);

    final route = await RouteService.getRoute(
      start: start,
      end: end,
    );

    setState(() {
      routePoints = route;
    });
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

  @override
  void initState() {
    super.initState();
    selectedStation = navCtrl.focusStation;
    if (widget.booking != null) {
      selectedStation = ChargingStation(
        id: widget.booking!.stationId,
        name: widget.booking!.stationName,
        lat: widget.booking!.stationLat,
        lng: widget.booking!.stationLng,
        operatorName: widget.booking!.operatorName,
        connector: widget.booking!.connector,
        powerKW: widget.booking!.power,
        cost: widget.booking!.cost.toString(),
        isOperational: true,
      );
    }
    if (selectedStation != null) loadRoute();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Obx(() {
        if (locationCtrl.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }

        final lat = locationCtrl.latitude.value;
        final lng = locationCtrl.longitude.value;

        if (lat == null || lng == null) {
          return const Center(child: Text('Location unavailable'));
        }

        final userLocation = LatLng(lat, lng);

        return Stack(
          children: [
            // 🗺 MAP
            FlutterMap(
              mapController: mapController,
              options: MapOptions(
                initialCenter: selectedStation != null
                    ? LatLng(
                        selectedStation!.lat,
                        selectedStation!.lng,
                      )
                    : userLocation,
                initialZoom: 13,
                onTap: (_, __) {
                  setState(() => selectedStation = null);
                },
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
                MarkerLayer(
                  markers: [
                    // 👤 User
                    Marker(
                      point: userLocation,
                      width: 40,
                      height: 40,
                      child: const Icon(
                        Icons.my_location,
                        color: Colors.blue,
                      ),
                    ),

                    // ⚡ Stations
                    ...stationCtrl.stations.map((s) {
                      return Marker(
                        point: LatLng(s.lat, s.lng),
                        width: 50,
                        height: 50,
                        child: GestureDetector(
                          onTap: () {
                            setState(() => selectedStation = s);
                          },
                          child: const Icon(
                            Icons.ev_station,
                            color: Colors.green,
                            size: 32,
                          ),
                        ),
                      );
                    }),
                  ],
                ),
              ],
            ),

            // 🔍 SEARCH BAR
            Positioned(
              top: 40,
              left: 16,
              right: 16,
              child: LocationSearchBar(
                onLocationSelected: (LatLng point) {
                  mapController.move(point, 14);
                  stationCtrl.fetchStationsForUser(
                    lat: point.latitude,
                    lng: point.longitude,
                    connector: null
                  );
                },
              ),
            ),

            // 📌 FIXED BOTTOM SHEET
            if (selectedStation != null)
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: StationRouteSheet(
                  station: selectedStation!,
                  onNavigate: () {
                    loadRoute();
                    _fitRouteBounds();
                    mapController.move(LatLng(lat, lng), 14);

                    // route logic later
                  },
                  onClose: () {
                    setState(() => selectedStation = null);
                  },
                ),
              ),
            if (selectedStation == null)
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: SizedBox(
                  height: 260,
                  child: Obx(() {
                    if (stationCtrl.isLoading.value) {
                      return const Center(child: CircularProgressIndicator());
                    }

                    if (stationCtrl.stations.isEmpty) {
                      return const Center(child: Text('No stations found'));
                    }

                    return Container(
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.vertical(
                          top: Radius.circular(16),
                        ),
                      ),
                      child: ListView.builder(
                        itemCount: stationCtrl.stations.length,
                        itemBuilder: (context, index) {
                          final s = stationCtrl.stations[index];

                          return ListTile(
                            leading: const Icon(Icons.ev_station),
                            title: Text(s.name),
                            subtitle: Text(
                              '${s.connector} • ${s.powerKW} kW',
                            ),
                            onTap: () {
                              setState(() {
                                selectedStation = s;
                                mapController.move(
                                    LatLng(selectedStation!.lat,
                                        selectedStation!.lng),
                                    18);
                              });
                            },
                          );
                        },
                      ),
                    );
                  }),
                ),
              ),
          ],
        );
      }),
    );
  }
}
