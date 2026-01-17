import 'package:ev_charging_station_finder/controllers/ev_station_controller.dart';
import 'package:ev_charging_station_finder/controllers/navcontroller.dart';
import 'package:ev_charging_station_finder/models/booking.dart';
// import 'package:lottie/lottie.dart';

import 'package:ev_charging_station_finder/services/routeservice.dart';
import 'package:ev_charging_station_finder/widgets/search_bar.dart';
import 'package:ev_charging_station_finder/widgets/station_detail_sheet.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_map/flutter_map.dart' as fmap;
import 'package:latlong2/latlong.dart';
import 'package:lottie/lottie.dart';

import '../../controllers/location_controller.dart';
import '../../models/charging_station.dart';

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
  final mapController = fmap.MapController();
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

    final bounds = fmap.LatLngBounds.fromPoints(routePoints);
    mapController.fitCamera(
      fmap.CameraFit.bounds(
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
            fmap.FlutterMap(
              mapController: mapController,
              options: fmap.MapOptions(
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
                // Light
                // Dark
                fmap.TileLayer(
                  urlTemplate:
                      'https://{s}.basemaps.cartocdn.com/light_all/{z}/{x}/{y}{r}.png',
                  subdomains: const ['a', 'b', 'c', 'd'],
                  userAgentPackageName: 'com.example.evfinder',
                ),

                // 🧭 Route polyline
                fmap.PolylineLayer(
                  polylines: [
                    fmap.Polyline(
                      points: routePoints,
                      strokeWidth: 5,
                      color: const Color(0xFF16A34A), // Deep EV green
                    ),
                  ],
                ),

                fmap.MarkerLayer(
                  markers: [
                    // 👤 User
                    fmap.Marker(
                      point: userLocation,
                      width: 44,
                      height: 44,
                      child: Container(
                        decoration: BoxDecoration(
                          color: const Color(0xFF0F172A),
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.45),
                              blurRadius: 8,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: const Icon(
                          Icons.directions_car_filled, // 🚗 Vehicle icon
                          color: Color(0xFF22C55E), // EV green
                          size: 22,
                        ),
                      ),
                    ),

                    // ⚡ Stations
                    ...stationCtrl.stations.map((s) {
                      return fmap.Marker(
                        point: LatLng(s.lat, s.lng),
                        width: 50,
                        height: 50,
                        child: GestureDetector(
                          onTap: () {
                            setState(() => selectedStation = s);
                          },
                          // ⚡ Station marker
                          child: const Icon(
                            Icons.ev_station,
                            color: Color(0xFF22C55E),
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
                  try {
                    stationCtrl.fetchStationsForUser(
                        lat: point.latitude,
                        lng: point.longitude,
                        connector: null);
                  } catch (e) {
                    print(e);
                  }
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
                  height: stationCtrl.isLoading.value ? 150 : 260,
                  child: Obx(() {
                    if (stationCtrl.isLoading.value) {
                      return Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              padding: const EdgeInsets.all(18),
                              decoration: BoxDecoration(
                                color: const Color(0xFF0F172A),
                                borderRadius: BorderRadius.circular(18),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.25),
                                    blurRadius: 18,
                                    offset: const Offset(0, 8),
                                  ),
                                ],
                              ),
                              child: Lottie.asset(
                                'assets/anm2.json',
                                height: 56,
                                width: 56,
                                repeat: true,
                              ),
                            ),
                            const SizedBox(height: 14),
                            const Text(
                              'Fetching nearby charging stations…',
                              style: TextStyle(
                                color: Color(0xFF9CA3AF),
                                fontSize: 13,
                                fontWeight: FontWeight.w500,
                                letterSpacing: 0.2,
                              ),
                            ),
                         
                          ],
                        ),
                      );
                    }

                    if (stationCtrl.stations.isEmpty) {
                      return const Center(child: Text('No stations found'));
                    }

                    return Container(
                      decoration: const BoxDecoration(
                        color: Color(0xFF0F172A),
                        borderRadius: BorderRadius.vertical(
                          top: Radius.circular(20),
                        ),
                      ),
                      child: Column(
                        children: [
                          /// ⬆️ Drag Handle
                          Container(
                            margin: const EdgeInsets.symmetric(vertical: 8),
                            height: 4,
                            width: 40,
                            decoration: BoxDecoration(
                              color: const Color(0xFF64748B),
                              borderRadius: BorderRadius.circular(4),
                            ),
                          ),

                          Expanded(
                            child: ListView.builder(
                              itemCount: stationCtrl.stations.length,
                              itemBuilder: (context, index) {
                                final s = stationCtrl.stations[index];

                                return InkWell(
                                  onTap: () {
                                    setState(() {
                                      selectedStation = s;
                                      mapController.move(
                                        LatLng(s.lat, s.lng),
                                        18,
                                      );
                                    });
                                  },
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 16, vertical: 14),
                                    decoration: BoxDecoration(
                                      border: Border(
                                        bottom: BorderSide(
                                          color: Colors.white.withOpacity(0.05),
                                        ),
                                      ),
                                    ),
                                    child: Row(
                                      children: [
                                        /// ⚡ Icon
                                        Container(
                                          height: 40,
                                          width: 40,
                                          decoration: BoxDecoration(
                                            color: const Color(0xFF22C55E)
                                                .withOpacity(0.15),
                                            borderRadius:
                                                BorderRadius.circular(12),
                                          ),
                                          child: const Icon(
                                            Icons.ev_station,
                                            color: Color(0xFF22C55E),
                                            size: 22,
                                          ),
                                        ),

                                        const SizedBox(width: 12),

                                        /// 📍 Station Info
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                s.name,
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                                style: const TextStyle(
                                                  color: Color(0xFFE5E7EB),
                                                  fontSize: 14,
                                                  fontWeight: FontWeight.w600,
                                                ),
                                              ),
                                              const SizedBox(height: 4),
                                              Text(
                                                '${s.connector} • ${s.powerKW} kW',
                                                style: const TextStyle(
                                                  color: Color(0xFF9CA3AF),
                                                  fontSize: 12,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),

                                        /// ➡️ Chevron
                                        const Icon(
                                          Icons.chevron_right,
                                          color: Color(0xFF64748B),
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                        ],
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
