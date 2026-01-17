import 'package:ev_charging_station_finder/controllers/ev_station_controller.dart';
import 'package:ev_charging_station_finder/controllers/location_controller.dart';
import 'package:ev_charging_station_finder/widgets/ev_map_view.dart';
import 'package:ev_charging_station_finder/widgets/station_list.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:latlong2/latlong.dart';
import 'package:lottie/lottie.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../controllers/auth_controller.dart';
import '../controllers/user_vehicle_controller.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final auth = Get.find<AuthController>();
  final stationCtrl = Get.find<NearbyStationController>();
  final vehicleCtrl = Get.find<UserVehicleController>();
  final locationCtrl = Get.find<LocationController>();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _fetchStationsOnce();
    });
    everAll(
      [
        locationCtrl.latitude,
        locationCtrl.longitude,
        vehicleCtrl.vehicles,
      ],
      (_) => _fetchStationsOnce(),
    );
  }

  void _fetchStationsOnce() {
    final lat = locationCtrl.latitude.value;
    final lng = locationCtrl.longitude.value;

    if (lat == null || lng == null) return;
    if (vehicleCtrl.vehicles.isEmpty) return;

    final vehicle = vehicleCtrl.vehicles[0];
    stationCtrl.fetchStationsForUser(
      lat: lat,
      lng: lng,
      connector: vehicle.connector,
    );
  }

  final user = Supabase.instance.client.auth.currentUser;

  @override
  Widget build(BuildContext context) {
    final email = user?.email ?? '';
    final name = email.split('@').first;
    return Scaffold(
      backgroundColor: const Color(0xFF020617),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: const Color(0xFF020617),
        titleSpacing: 0,
        title: Row(
          children: [
            const SizedBox(width: 12),

            /// 🚗 App Logo
            Image.asset(
              'assets/logo.png', // your EVCompass logo
              height: 28,
            ),

            const SizedBox(width: 10),

            /// 🧭 App Name + Welcome
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'EVCompass',
                  style: TextStyle(
                    color: Color(0xFFE5E7EB),
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.4,
                  ),
                ),
                Text(
                  'Welcome $name',
                  style: const TextStyle(
                    color: Color(0xFF9CA3AF),
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
      body: Column(
        children: const [
          _VehicleSection(),
          Expanded(flex: 3, child: _MapSection()),
          Expanded(flex: 2, child: _StationListSection()),
        ],
      ),
    );
  }
}

class _VehicleSection extends StatelessWidget {
  const _VehicleSection();

  @override
  Widget build(BuildContext context) {
    final vehicleCtrl = Get.find<UserVehicleController>();

    return Obx(() {
      if (vehicleCtrl.isLoading.value) {
        return const LinearProgressIndicator(
          minHeight: 2,
          color: Color(0xFF22C55E),
        );
      }

      if (vehicleCtrl.vehicles.isEmpty) {
        return const Padding(
          padding: EdgeInsets.all(16),
          child: Text(
            'No vehicle added',
            style: TextStyle(color: Color(0xFF9CA3AF)),
          ),
        );
      }

      final vehicle = vehicleCtrl.vehicles[0];

      return Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0xFF0F172A),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            children: [
              Container(
                height: 44,
                width: 44,
                decoration: BoxDecoration(
                  color: const Color(0xFF22C55E).withOpacity(0.15),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.directions_car_outlined,
                  color: Color(0xFF22C55E),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${vehicle.brand} ${vehicle.model}',
                      style: const TextStyle(
                        color: Color(0xFFE5E7EB),
                        fontWeight: FontWeight.w600,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${vehicle.connector} • ${vehicle.battery} kWh',
                      style: const TextStyle(
                        color: Color(0xFF9CA3AF),
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    });
  }
}

class _MapSection extends StatelessWidget {
  const _MapSection();

  @override
  Widget build(BuildContext context) {
    final stationCtrl = Get.find<NearbyStationController>();
    final locationCtrl = Get.find<LocationController>();

    return Obx(() {
      if (locationCtrl.isLoading.value) {
        return const Center(
          child: CircularProgressIndicator(
            color: Color(0xFF22C55E),
          ),
        );
      }

      final lat = locationCtrl.latitude.value;
      final lng = locationCtrl.longitude.value;

      if (lat == null || lng == null) {
        return const Center(
          child: Text(
            'Location unavailable',
            style: TextStyle(color: Color(0xFF9CA3AF)),
          ),
        );
      }

      return Stack(
        children: [
          /// 🌍 MAP (Primary)
          Container(
            height: 400,
            child: ClipRRect(
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(22),
              ),
              child: EVMapView(
                userLocation: LatLng(lat, lng),
                stations: stationCtrl.filteredStations,
                onStationTap: (_, station) {
                  // keep as-is
                },
              ),
            ),
          ),

          /// 🌫️ Top Gradient Overlay (Improves contrast)
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: Container(
              height: 200,
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Color(0xCC020617),
                    Color(0x00020617),
                  ],
                ),
              ),
            ),
          ),

          /// 📍 Floating Recenter Button
          Positioned(
            bottom: 20,
            right: 16,
            child: _MapFab(
              icon: Icons.my_location,
              onTap: () {
                // locationCtrl.;
              },
            ),
          ),

          /// ⚡ Station Count Chip
          Positioned(
            top: 16,
            left: 16,
            child: Obx(() {
              final count = stationCtrl.filteredStations.length;
              return Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: const Color(0xFF0F172A).withOpacity(0.95),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  '$count stations nearby',
                  style: const TextStyle(
                    color: Color(0xFFE5E7EB),
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              );
            }),
          ),
        ],
      );
    });
  }
}

class _MapFab extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _MapFab({
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 46,
        width: 46,
        decoration: BoxDecoration(
          color: const Color(0xFF0F172A),
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.4),
              blurRadius: 10,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: const Icon(
          Icons.my_location,
          color: Color(0xFF22C55E),
          size: 22,
        ),
      ),
    );
  }
}

class _StationListSection extends StatelessWidget {
  const _StationListSection();

  @override
  Widget build(BuildContext context) {
    final stationCtrl = Get.find<NearbyStationController>();

    return Obx(() {
      if (stationCtrl.isLoading.value) {
        return Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Lottie.asset(
              'assets/anm2.json',
              height: 80,
              width: 120,
              repeat: true,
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
        );
      }

      if (stationCtrl.error.isNotEmpty) {
        return Center(
          child: Text(
            stationCtrl.error.value,
            style: const TextStyle(color: Color(0xFFFB7185)),
          ),
        );
      }

      final stations = stationCtrl.filteredStations;

      if (stations.isEmpty) {
        return const Center(
          child: Text(
            'No stations ',
            style: TextStyle(color: Color(0xFF9CA3AF)),
          ),
        );
      }

      return Container(
        padding: const EdgeInsets.only(top: 8),
        decoration: const BoxDecoration(
          color: Color(0xFF020617),
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: StationList(stations: stations),
      );
    });
  }
}
