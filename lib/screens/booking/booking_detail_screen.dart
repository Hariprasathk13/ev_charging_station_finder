import 'package:ev_charging_station_finder/screens/routing/explore_stations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:get/get.dart';
import 'package:latlong2/latlong.dart';
import '../../models/booking.dart';
import '../../controllers/booking_controller.dart';

class BookingDetailScreen extends StatelessWidget {
  final Booking booking;

  BookingDetailScreen({super.key, required this.booking});

  final bookingCtrl = Get.find<BookingController>();

  @override
  Widget build(BuildContext context) {
    final stationLatLng = LatLng(booking.stationLat, booking.stationLng);

    return Scaffold(
      backgroundColor: const Color(0xFF020617),
      body: Column(
        children: [
          /// 🗺 MAP (HERO)
          SizedBox(
            height: 260,
            child: Stack(
              children: [
                FlutterMap(
                  options: MapOptions(
                    initialCenter: stationLatLng,
                    initialZoom: 15,
                  ),
                  children: [
                    TileLayer(
                      urlTemplate:
                          'https://{s}.basemaps.cartocdn.com/light_all/{z}/{x}/{y}{r}.png',
                      subdomains: const ['a', 'b', 'c', 'd'],
                    ),
                    MarkerLayer(
                      markers: [
                        Marker(
                          point: stationLatLng,
                          width: 44,
                          height: 44,
                          child: const Icon(
                            Icons.ev_station,
                            color: Color(0xFF22C55E),
                            size: 36,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),

                /// Back
                Positioned(
                  top: 40,
                  left: 16,
                  child: _MapIconButton(
                    icon: Icons.arrow_back,
                    onTap: Get.back,
                  ),
                ),
              ],
            ),
          ),

          /// 📄 CONTENT (FLAT)
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  /// Station
                  Text(
                    booking.stationName,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFFE5E7EB),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    booking.operatorName,
                    style: const TextStyle(color: Color(0xFF9CA3AF)),
                  ),

                  const SizedBox(height: 12),

                  /// Status (inline, not boxed)
                  _StatusPill(status: booking.status),

                  const SizedBox(height: 20),
                  _Divider(),

                  /// Schedule
                  _InfoRow(
                    icon: Icons.calendar_today,
                    label: 'Date',
                    value:
                        '${booking.date.day}/${booking.date.month}/${booking.date.year}',
                  ),
                  _InfoRow(
                    icon: Icons.schedule,
                    label: 'Time',
                    value: '${booking.startTime} → ${booking.endTime}',
                  ),

                  const SizedBox(height: 16),
                  _Divider(),

                  /// Charging
                  _InfoRow(
                    icon: Icons.power,
                    label: 'Connector',
                    value: booking.connector,
                  ),
                  _InfoRow(
                    icon: Icons.flash_on,
                    label: 'Power',
                    value: '${booking.power} kW',
                  ),
                  _InfoRow(
                    icon: Icons.battery_charging_full,
                    label: 'Energy',
                    value: '${booking.energy} kWh',
                  ),
                  _InfoRow(
                    icon: Icons.currency_rupee,
                    label: 'Cost',
                    value: '₹${booking.cost}',
                  ),
                ],
              ),
            ),
          ),

          /// 🔘 ACTIONS (FIXED)
          Container(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
            decoration: const BoxDecoration(
              color: Color(0xFF020617),
              boxShadow: [
                BoxShadow(
                  color: Colors.black54,
                  blurRadius: 14,
                )
              ],
            ),
            child: Column(
              children: [
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton.icon(
                    icon: const Icon(Icons.navigation),
                    label: const Text('Navigate to Station'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF22C55E),
                      foregroundColor: const Color(0xFF022C22),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    onPressed: () {
                      Get.to(() => ExploreMapScreen(booking: booking));
                    },
                  ),
                ),
                if (booking.isUpcoming) ...[
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    height: 46,
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: const Color(0xFFFB7185),
                        side: const BorderSide(color: Color(0xFFFB7185)),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      onPressed: () async {
                        final confirm = await _confirmCancel(context);
                        if (!confirm) return;

                        await bookingCtrl.cancelBooking(booking.id);
                        Get.back(result: true);
                      },
                      child: const Text('Cancel Booking'),
                    ),
                  ),
                ]
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<bool> _confirmCancel(BuildContext context) async {
    return await showDialog<bool>(
          context: context,
          barrierDismissible: false,
          builder: (_) => Dialog(
            backgroundColor: const Color(0xFF0F172A),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  /// 🔴 Icon
                  Container(
                    height: 44,
                    width: 44,
                    decoration: BoxDecoration(
                      color: const Color(0xFFFB7185).withOpacity(0.15),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.warning_amber_rounded,
                      color: Color(0xFFFB7185),
                      size: 26,
                    ),
                  ),

                  const SizedBox(height: 14),

                  /// 📝 Title
                  const Text(
                    'Cancel Booking?',
                    style: TextStyle(
                      color: Color(0xFFE5E7EB),
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                  ),

                  const SizedBox(height: 8),

                  /// 📄 Description
                  const Text(
                    'Are you sure you want to cancel this booking? '
                    'This action cannot be undone.',
                    style: TextStyle(
                      color: Color(0xFF9CA3AF),
                      fontSize: 14,
                    ),
                  ),

                  const SizedBox(height: 20),

                  /// 🔘 Actions
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          style: OutlinedButton.styleFrom(
                            foregroundColor: const Color(0xFF9CA3AF),
                            side: const BorderSide(
                              color: Color(0xFF334155),
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          onPressed: () => Navigator.pop(context, false),
                          child: const Text('Keep Booking'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFFB7185),
                            foregroundColor: const Color(0xFF020617),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          onPressed: () => Navigator.pop(context, true),
                          child: const Text(
                            'Cancel Booking',
                            style: TextStyle(fontSize: 12),
                          ),
                        ),
                      ),
                    ],
                  )
                ],
              ),
            ),
          ),
        ) ??
        false;
  }
}

class _StatusPill extends StatelessWidget {
  final String status;

  const _StatusPill({required this.status});

  @override
  Widget build(BuildContext context) {
    final isConfirmed = status == 'confirmed';

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: isConfirmed
            ? const Color(0xFF22C55E).withOpacity(0.15)
            : Colors.white.withOpacity(0.08),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        status.toUpperCase(),
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color:
              isConfirmed ? const Color(0xFF22C55E) : const Color(0xFF9CA3AF),
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Icon(icon, size: 18, color: const Color(0xFF64748B)),
          const SizedBox(width: 10),
          SizedBox(
            width: 80,
            child: Text(
              label,
              style: const TextStyle(
                color: Color(0xFF9CA3AF),
                fontSize: 13,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                color: Color(0xFFE5E7EB),
                fontSize: 13,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Divider extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 12),
      height: 1,
      color: Colors.white.withOpacity(0.06),
    );
  }
}

class _MapIconButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _MapIconButton({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: const Color(0xFF0F172A),
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.4),
              blurRadius: 8,
            ),
          ],
        ),
        child: Icon(icon, color: const Color(0xFFE5E7EB)),
      ),
    );
  }
}
