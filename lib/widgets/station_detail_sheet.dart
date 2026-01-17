import 'package:ev_charging_station_finder/controllers/booking_history_controller.dart';
import 'package:ev_charging_station_finder/models/booking.dart';
import 'package:ev_charging_station_finder/screens/booking/book_screen.dart';
import 'package:ev_charging_station_finder/screens/booking/booking_detail_screen.dart';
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
      height: 230, // ⬆️ Increased height
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
      decoration: const BoxDecoration(
        color: Color(0xFF0F172A),
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
        boxShadow: [
          BoxShadow(
            color: Colors.black54,
            blurRadius: 14,
          )
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          /// ⬆️ Drag Handle (UX improvement)
          Center(
            child: Container(
              height: 4,
              width: 42,
              margin: const EdgeInsets.only(bottom: 12),
              decoration: BoxDecoration(
                color: const Color(0xFF64748B),
                borderRadius: BorderRadius.circular(4),
              ),
            ),
          ),

          /// 🔹 Header
          Row(
            children: [
              Expanded(
                child: Text(
                  station.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFFE5E7EB),
                  ),
                ),
              ),
              IconButton(
                icon: const Icon(Icons.close, color: Color(0xFF9CA3AF)),
                onPressed: onClose,
              )
            ],
          ),

          const SizedBox(height: 8),

          /// 🔹 Station Info
          Text(
            station.operatorName,
            style: const TextStyle(color: Color(0xFF9CA3AF), fontSize: 13),
          ),
          const SizedBox(height: 4),
          Text(
            '${station.connector} • ${station.powerKW} kW',
            style: const TextStyle(color: Color(0xFF9CA3AF), fontSize: 13),
          ),
          const SizedBox(height: 4),
          Text(
            'Cost: ${station.cost}',
            style: const TextStyle(color: Color(0xFF9CA3AF), fontSize: 13),
          ),

          const Spacer(),

          /// 🔹 Action Buttons (More space & comfort)
          Row(
            children: [
              Expanded(
                child: SizedBox(
                  height: 46,
                  child: ElevatedButton.icon(
                    icon: Icon(
                      isBooked ? Icons.check_circle : Icons.schedule,
                    ),
                    label: Text(isBooked ? 'Booked' : 'Book Slot'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor:
                          isBooked ? Colors.grey : const Color(0xFF22C55E),
                      foregroundColor: const Color(0xFF022C22),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    onPressed: isBooked
                        ? () {
                            final booking = bookingHistoryCtrl
                                .getBookingForStation(station.id);
                            if (booking != null) {
                              Get.to(
                                  () => BookingDetailScreen(booking: booking));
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
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: SizedBox(
                  height: 46,
                  child: OutlinedButton.icon(
                    icon: const Icon(Icons.navigation),
                    label: const Text('Navigate'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: const Color(0xFF22C55E),
                      side: const BorderSide(color: Color(0xFF22C55E)),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    onPressed: onNavigate,
                  ),
                ),
              ),
            ],
          )
        ],
      ),
    );
  }
}
