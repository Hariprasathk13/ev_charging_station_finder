import 'package:ev_charging_station_finder/controllers/ev_station_controller.dart';
import 'package:ev_charging_station_finder/controllers/location_controller.dart';
import 'package:ev_charging_station_finder/widgets/ev_map_view.dart';
import 'package:ev_charging_station_finder/widgets/station_list.dart';
import 'package:ev_charging_station_finder/widgets/vehicle_card.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:latlong2/latlong.dart';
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

    final vehicle = vehicleCtrl.vehicles.first['vehicle_models'];
    final connector = vehicle['connector_type'];

    stationCtrl.fetchStationsForUser(
      lat: lat,
      lng: lng,
      connector: connector,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Vehicles'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: auth.logout,
          ),
        ],
      ),
      body: Column(
        children: const [
          _VehicleSection(),
          Expanded(child: _MapSection()),
          Expanded(child: _StationListSection()),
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
        return const LinearProgressIndicator();
      }

      if (vehicleCtrl.vehicles.isEmpty) {
        return const Padding(
          padding: EdgeInsets.all(16),
          child: Text('No vehicle added'),
        );
      }

      final vehicle = vehicleCtrl.vehicles.first['vehicle_models'];
      return VehicleCard(vehicle: vehicle);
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
        return const Center(child: CircularProgressIndicator());
      }

      final lat = locationCtrl.latitude.value;
      final lng = locationCtrl.longitude.value;

      if (lat == null || lng == null) {
        return const Center(child: Text('Location unavailable'));
      }

      return EVMapView(
        
          userLocation: LatLng(lat, lng),
          stations: stationCtrl.filteredStations,
          onStationTap: (_, station) {}
          // _showStationBottomSheet(context, station),
          );
    });
  }
}

class _StationListSection extends StatelessWidget {
  const _StationListSection();

  @override
  Widget build(BuildContext context) {
    final stationCtrl = Get.find<NearbyStationController>();

    return Obx(() {
      if (stationCtrl.isLoading.value) {
        return const Center(child: CircularProgressIndicator());
      }

      if (stationCtrl.error.isNotEmpty) {
        return Center(child: Text(stationCtrl.error.value));
      }

      final stations = stationCtrl.filteredStations;

      if (stations.isEmpty) {
        return const Center(child: Text('No stations found'));
      }

      return StationList(stations: stations);
    });
  }
}
