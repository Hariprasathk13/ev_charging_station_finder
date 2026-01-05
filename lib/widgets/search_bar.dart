import 'dart:convert';
import 'package:flutter/material.dart';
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

    final url =
        'https://nominatim.openstreetmap.org/search'
        '?q=$query&format=json&limit=5';

    final res = await http.get(Uri.parse(url), headers: {
      'User-Agent': 'ev-finder-app'
    });

    final data = jsonDecode(res.body);
    setState(() => results = data);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Material(
          elevation: 4,
          borderRadius: BorderRadius.circular(12),
          child: TextField(
            controller: controller,
            decoration: const InputDecoration(
              hintText: 'Search location',
              prefixIcon: Icon(Icons.search),
              border: InputBorder.none,
              contentPadding: EdgeInsets.all(14),
            ),
            onChanged: search,
          ),
        ),
        if (results.isNotEmpty)
          Container(
            color: Colors.white,
            child: ListView(
              shrinkWrap: true,
              children: results.map<Widget>((r) {
                return ListTile(
                  title: Text(r['display_name']),
                  onTap: () {
                    final lat = double.parse(r['lat']);
                    final lon = double.parse(r['lon']);
                    widget.onLocationSelected(LatLng(lat, lon));
                    setState(() => results.clear());
                  },
                );
              }).toList(),
            ),
          )
      ],
    );
  }
}
