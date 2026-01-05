import 'package:ev_charging_station_finder/screens/booking_detail_screen.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/booking_history_controller.dart';

class BookingHistoryScreen extends StatelessWidget {
  BookingHistoryScreen({super.key});

  final ctrl = Get.put(BookingHistoryController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Bookings'),
      ),
      body: Obx(() {
        if (ctrl.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }

        if (ctrl.bookings.isEmpty) {
          return const Center(child: Text('No bookings yet'));
        }

        return ListView.builder(
          itemCount: ctrl.bookings.length,
          itemBuilder: (context, index) {
            final b = ctrl.bookings[index];
            print(ctrl.bookings.toString());
            final now = DateTime.now();
            final bookingEnd = DateTime(
              b.date.year,
              b.date.month,
              b.date.day,
              int.parse(b.endTime.split(':')[0]),
              int.parse(b.endTime.split(':')[1]),
            );

            // final isUpcoming = bookingEnd.isAfter(now);
            final status = b.status;

            return Card(
              margin: const EdgeInsets.all(8),
              child: ListTile(
                onTap: () async {
                  final result = await Get.to(
                    () => BookingDetailScreen(booking: b),
                  );

                  if (result == true) {
                    ctrl.fetchBookings(); // refresh list
                  }
                },
                leading: Icon(
                  Icons.ev_station,
                  color: status == 'upcomming' ? Colors.green : Colors.grey,
                ),
                title: Text(b.stationName),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '📅 ${b.date.day}/${b.date.month}/${b.date.year}',
                    ),
                    Text(
                      '⏱ ${b.startTime} → ${b.endTime}',
                    ),
                    Text('🔋 ${b.energy.toStringAsFixed(1)} kWh'),
                    Text('💰 ₹${b.cost.toStringAsFixed(2)}'),
                  ],
                ),
                trailing: Chip(
                  label: Text(status),
                  backgroundColor: status == 'upcoming'
                      ? Colors.green.shade100
                      : Colors.grey.shade300,
                ),
              ),
            );
          },
        );
      }),
    );
  }
}
