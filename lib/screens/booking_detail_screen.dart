import 'package:ev_charging_station_finder/screens/explore_stations.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../models/booking.dart';
import '../controllers/booking_controller.dart';

class BookingDetailScreen extends StatelessWidget {
  final Booking booking;

  BookingDetailScreen({super.key, required this.booking});

  final bookingCtrl = Get.find<BookingController>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Booking Details'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _Section(
              title: booking.stationName,
              children: [
                Text('Operator: ${booking.operatorName}'),
                Text('Connector: ${booking.connector}'),
                Text('Power: ${booking.power} kW'),
              ],
            ),
            _Section(
              title: 'Schedule',
              children: [
                Text(
                  '📅 ${booking.date.day}/${booking.date.month}/${booking.date.year}',
                ),
                Text(
                  '⏱ ${booking.startTime} → ${booking.endTime}',
                ),
              ],
            ),
            _Section(
              title: 'Charging',
              children: [
                Text('🔋 Energy: ${booking.energy} kWh'),
                Text('💰 Cost: ₹${booking.cost}'),
              ],
            ),
            _Section(
              title: 'Status',
              children: [
                Chip(
                  label: Text(booking.status.toUpperCase()),
                  backgroundColor: booking.status == 'confirmed'
                      ? Colors.green.shade100
                      : Colors.grey.shade300,
                ),
              ],
            ),
            const Spacer(),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                icon: const Icon(Icons.navigation),
                label: const Text('Navigate to Station'),
                onPressed: () {
                  Get.to(() => ExploreMapScreen(booking: booking));
                },
              ),
            ),
            if (booking.isUpcoming)
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  icon: const Icon(Icons.cancel),
                  label: const Text('Cancel Booking'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red,
                  ),
                  onPressed: () async {
                    final confirm = await _confirmCancel(context);
                    if (!confirm) return;

                    await bookingCtrl.cancelBooking(booking.id);
                    Get.back(result: true);
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }

  Future<bool> _confirmCancel(BuildContext context) async {
    return await showDialog<bool>(
          context: context,
          builder: (_) => AlertDialog(
            title: const Text('Cancel Booking'),
            content: const Text(
              'Are you sure you want to cancel this booking?',
            ),
            actions: [
              TextButton(
                child: const Text('No'),
                onPressed: () => Navigator.pop(context, false),
              ),
              ElevatedButton(
                child: const Text('Yes'),
                onPressed: () => Navigator.pop(context, true),
              ),
            ],
          ),
        ) ??
        false;
  }
}

class _Section extends StatelessWidget {
  final String title;
  final List<Widget> children;

  const _Section({
    required this.title,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            ...children,
          ],
        ),
      ),
    );
  }
}
