import 'package:ev_charging_station_finder/controllers/location_controller.dart';
import 'package:ev_charging_station_finder/route_planner/ev_route_planner.dart';
import 'package:ev_charging_station_finder/services/geocodingservice.dart';
import 'package:ev_charging_station_finder/services/routeservice.dart';
import 'package:ev_charging_station_finder/services/station_serch.dart';
import 'package:ev_charging_station_finder/utils/routesummary.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:get/get.dart';
import 'package:latlong2/latlong.dart';
import 'package:flutter_map/flutter_map.dart' as fmap;
import 'package:lottie/lottie.dart';

import '../../models/charging_station.dart';

const bg = Color(0xFF020617);
const surface = Color(0xFF0F172A);
const primary = Color(0xFF22C55E);
const muted = Color(0xFF9CA3AF);

class RoutePlannerMapScreen extends StatefulWidget {
  final String initialTo;
  RoutePlannerMapScreen({super.key, required this.initialTo});

  @override
  State<RoutePlannerMapScreen> createState() => _RoutePlannerMapScreenState();
}

class _RoutePlannerMapScreenState extends State<RoutePlannerMapScreen> {
  final fromCtrl = TextEditingController();
  TextEditingController toCtrl = TextEditingController();

  double routeDistanceKm = 0;
  double estimatedCost = 0;
  int stopsCount = 0;

  bool loading = false;
  String error = '';

  List<LatLng> route = [];
  List<ChargingStation> stations = [];
  List<RouteNode> plannedStops = [];

  final double vehicleRangeKm = 200;

  Future<void> runPlanner() async {
    setState(() {
      loading = true;
      error = '';
    });

    try {
      final start = await GeocodingService.getCoords(fromCtrl.text);
      final end = await GeocodingService.getCoords(toCtrl.text);

      route = await RouteService.getRoute(start: start, end: end);
      stations = await StationsAlongRoute.fetch(route);

      plannedStops = planMinStops(
        start: start,
        end: end,
        stations: stations,
        rangeKm: vehicleRangeKm,
      );

      routeDistanceKm = totalDistanceKm(route);
      stopsCount = chargingStopsCount(plannedStops);
      estimatedCost = estimatedChargingCost(totalDistanceKm: routeDistanceKm);
    } catch (e) {
      error = e.toString();
    } finally {
      setState(() => loading = false);
    }
  }


  @override
  Widget build(BuildContext context) {
    toCtrl.text = widget.initialTo;
    return Scaffold(
      backgroundColor: bg,
      body: Stack(
        children: [
          _RouteMap(route, plannedStops),
          _RouteInputSheet(
            fromCtrl: fromCtrl,
            toCtrl: toCtrl,
            onPlan: loading ? null : runPlanner,
          ),
          if (plannedStops.isNotEmpty)
            _RouteSummaryBar(
              distance: routeDistanceKm,
              stops: stopsCount,
              cost: estimatedCost,
            ),
          if (loading) const _PlanningOverlay(),
          if (error.isNotEmpty)
            Positioned(
              bottom: 40,
              left: 20,
              right: 20,
              child: Text(
                error,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.redAccent),
              ),
            ),
        ],
      ),
    );
  }
}

class _RouteInputSheet extends StatelessWidget {
  final TextEditingController fromCtrl;
  final TextEditingController toCtrl;
  final VoidCallback? onPlan;

  const _RouteInputSheet({
    required this.fromCtrl,
    required this.toCtrl,
    required this.onPlan,
  });

  @override
  Widget build(BuildContext context) {
    return Positioned(
      top: 20,
      left: 16,
      right: 16,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: surface,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.45),
              blurRadius: 18,
            ),
          ],
        ),
        child: Column(
          children: [
            _RouteField(
              controller: fromCtrl,
              icon: Icons.trip_origin,
              hint: 'From',
            ),
            const SizedBox(height: 10),
            _RouteField(
              controller: toCtrl,
              icon: Icons.flag,
              hint: 'To',
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              height: 44,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: primary,
                  foregroundColor: const Color(0xFF022C22),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                onPressed: onPlan,
                child: const Text(
                  'Plan EV Route',
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 15,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RouteField extends StatelessWidget {
  final TextEditingController controller;
  final IconData icon;
  final String hint;

  const _RouteField({
    required this.controller,
    required this.icon,
    required this.hint,
  });

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(color: muted),
        prefixIcon: Icon(icon, color: primary),
        filled: true,
        fillColor: const Color(0xFF020617),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      ),
    );
  }
}

class _RouteSummaryBar extends StatelessWidget {
  final double distance;
  final int stops;
  final double cost;

  const _RouteSummaryBar({
    required this.distance,
    required this.stops,
    required this.cost,
  });

  @override
  Widget build(BuildContext context) {
    return Positioned(
      top: 190,
      left: 16,
      right: 16,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: surface,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _SummaryPill(
                Icons.route, '${distance.toStringAsFixed(1)} km', 'Distance'),
            _SummaryPill(Icons.ev_station, '$stops', 'Stops'),
            _SummaryPill(
                Icons.currency_rupee, '₹${cost.toStringAsFixed(0)}', 'Cost'),
          ],
        ),
      ),
    );
  }
}

class _RouteMap extends StatelessWidget {
  final List<LatLng> route;
  final List<RouteNode> stops;

  const _RouteMap(this.route, this.stops);

  @override
  Widget build(BuildContext context) {
    if (route.isEmpty) {
      return const Center(
        child: Text(
          'Enter locations to plan your EV route',
          style: TextStyle(color: muted),
        ),
      );
    }

    return fmap.FlutterMap(
      options: fmap.MapOptions(
        initialCenter: route.first,
        initialZoom: 6,
      ),
      children: [
        fmap.TileLayer(
          urlTemplate:
              'https://{s}.basemaps.cartocdn.com/light_all/{z}/{x}/{y}{r}.png',
          subdomains: const ['a', 'b', 'c', 'd'],
          userAgentPackageName: 'com.example.evfinder',
        ),
        fmap.PolylineLayer(
          polylines: [
            fmap.Polyline(
              points: route,
              strokeWidth: 5,
              color: primary,
            ),
          ],
        ),
        fmap.MarkerLayer(
          markers: stops
              .map(
                (s) => fmap.Marker(
                  point: s.point,
                  width: 44,
                  height: 44,
                  child: const Icon(
                    Icons.ev_station,
                    color: primary,
                    size: 30,
                  ),
                ),
              )
              .toList(),
        ),
      ],
    );
  }
}

class _PlanningOverlay extends StatelessWidget {
  const _PlanningOverlay();

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.black.withOpacity(0.45),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Lottie.asset('assets/anm2.json', height: 80),
            const SizedBox(height: 14),
            const Text(
              'Planning optimal charging route…',
              style: TextStyle(
                color: Colors.white,
                fontSize: 14,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SummaryPill extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;

  const _SummaryPill(this.icon, this.value, this.label);

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(icon, color: primary),
        const SizedBox(height: 6),
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w600,
          ),
        ),
        Text(
          label,
          style: const TextStyle(color: muted, fontSize: 11),
        ),
      ],
    );
  }
}
