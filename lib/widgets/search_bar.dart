import 'dart:convert';
import 'package:ev_charging_station_finder/screens/routing/routeplanner.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:http/http.dart' as http;
import 'package:latlong2/latlong.dart';

class LocationSearchBar extends StatefulWidget {
  final Function(LatLng) onLocationSelected;

  const LocationSearchBar({super.key, required this.onLocationSelected});

  @override
  State<LocationSearchBar> createState() => _LocationSearchBarState();
}

class _LocationSearchBarState extends State<LocationSearchBar> {
  final controller = TextEditingController();
  List results = [];

  Future<void> search(String query) async {
    if (query.isEmpty) return;

    final url = 'https://nominatim.openstreetmap.org/search'
        '?q=$query&format=json&limit=5';

    final res = await http
        .get(Uri.parse(url), headers: {'User-Agent': 'ev-finder-app'});

    final data = jsonDecode(res.body);

    setState(() => results = data);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Material(
          elevation: 8,
          borderRadius: BorderRadius.circular(16),
          color: const Color(0xFF0F172A),
          child: TextField(
            controller: controller,
            style: const TextStyle(color: Color(0xFFE5E7EB)),
            decoration: const InputDecoration(
              hintText: 'Search location',
              hintStyle: TextStyle(color: Color(0xFF9CA3AF)),
              prefixIcon: Icon(Icons.search, color: Color(0xFF9CA3AF)),
              border: InputBorder.none,
              contentPadding:
                  EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            ),
            onChanged: search,
          ),
        ),
        if (results.isNotEmpty)
          Container(
            margin: const EdgeInsets.only(top: 6),
            decoration: BoxDecoration(
              color: const Color(0xFF0F172A),
              borderRadius: BorderRadius.circular(14),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.4),
                  blurRadius: 10,
                )
              ],
            ),
            child: ListView(
  shrinkWrap: true,
  children: results.map<Widget>((r) {
    final placeName = r['display_name'];

    return Container(
      margin: const EdgeInsets.only(bottom: 4),
      decoration: BoxDecoration(
        color: const Color(0xFF0F172A),
        borderRadius: BorderRadius.circular(12),
      ),
      child: ListTile(
        title: Text(
          placeName,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            color: Color(0xFFE5E7EB),
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
        ),

        /// 👉 PRIMARY ACTION: Explore nearby
        onTap: () {
          final lat = double.parse(r['lat']);
          final lon = double.parse(r['lon']);
          widget.onLocationSelected(LatLng(lat, lon));
          setState(() => results.clear());
        },

        /// 👉 SECONDARY ACTION: Plan trip
        trailing: TextButton.icon(
          style: TextButton.styleFrom(
            foregroundColor: const Color(0xFF22C55E),
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
          ),
          icon: const Icon(Icons.route, size: 16),
          label: const Text(
            'Plan',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
          onPressed: () {
            setState(() => results.clear());

            Get.to(() => RoutePlannerMapScreen(
                  // optional prefill
                  initialTo: placeName,
                ));
          },
        ),
      ),
    );
  }).toList(),
),

          
          )
      ],
    );
  }
}
