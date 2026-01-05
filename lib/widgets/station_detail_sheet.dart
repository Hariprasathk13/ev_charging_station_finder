import 'package:ev_charging_station_finder/controllers/booking_history_controller.dart';
import 'package:ev_charging_station_finder/models/booking.dart';
import 'package:ev_charging_station_finder/screens/book_screen.dart';
import 'package:ev_charging_station_finder/screens/booking_detail_screen.dart';
import 'package:ev_charging_station_finder/widgets/booking_sheet.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../models/charging_station.dart';

class StationRouteSheet extends StatelessWidget {
  final ChargingStation station;
  final VoidCallback onNavigate;
  final Booking? booking;
  final VoidCallback onClose;

  const StationRouteSheet({
    super.key,
    required this.station,
    required this.onNavigate,
    required this.onClose,
    this.booking,
  });

  @override
  Widget build(BuildContext context) {
    final bookingHistoryCtrl = Get.find<BookingHistoryController>();
    final isBooked = booking != null;
    return Container(
      height: 170,
      padding: const EdgeInsets.all(16),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(16),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black26,
            blurRadius: 6,
          )
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            station.name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 6),
          Text('Operator: ${station.operatorName}'),
          Text('Connector: ${station.connector} • ${station.powerKW} kW'),
          Text('Cost: ${station.cost}'),
          const Spacer(),
          if (booking != null) ...[
            const Divider(),
            Text(
              '📅 ${booking!.date.day}/${booking!.date.month}/${booking!.date.year}',
            ),
            Text(
              '⏱ ${booking!.startTime} → ${booking!.endTime}',
            ),
            Text('🔋 ${booking!.energy} kWh'),
            Text('💰 ₹${booking!.cost}'),
          ],
          Row(
            children: [
              ElevatedButton.icon(
                icon: Icon(isBooked ? Icons.check_circle : Icons.schedule),
                label: Text(isBooked ? 'Booked' : 'Book Slot'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: isBooked ? Colors.grey : null,
                ),
                onPressed: isBooked
                    ? () {
                        // optional: open booking detail
                        final booking =
                            bookingHistoryCtrl.getBookingForStation(station.id);

                        if (booking != null) {
                          Get.to(() => BookingDetailScreen(booking: booking));
                        }
                      }
                    : () {
                        Get.to(
                          () => BookingScreen(
                            station: station,
                            batteryCapacity: 40,
                          ),
                        );
                      },
              ),
              Expanded(
                child: ElevatedButton.icon(
                  icon: const Icon(Icons.navigation),
                  label: const Text('Navigate'),
                  onPressed: onNavigate,
                ),
              ),
              const SizedBox(width: 12),
              IconButton(
                icon: const Icon(Icons.close),
                onPressed: onClose,
              ),
            ],
          )
        ],
      ),
    );
  }
}
