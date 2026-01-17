import 'package:ev_charging_station_finder/screens/booking/booking_detail_screen.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/booking_history_controller.dart';

class BookingHistoryScreen extends StatelessWidget {
  BookingHistoryScreen({super.key});

  final ctrl = Get.put(BookingHistoryController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF020617),
      appBar: AppBar(
        backgroundColor: const Color(0xFF020617),
        elevation: 0,
        title: const Text(
          'My Bookings',
          style: TextStyle(
            color: Color(0xFFE5E7EB),
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      body: Container(
        // decoration: const BoxDecoration(
        //   color: const Color(0xFF161B22),
        // ),
        child: Obx(() {
          if (ctrl.isLoading.value) {
            return const Center(
              child: CircularProgressIndicator(color: Color(0xFF22C55E)),
            );
          }

          if (ctrl.bookings.isEmpty) {
            return const Center(
              child: Text(
                'No bookings yet',
                style: TextStyle(color: Color(0xFF9CA3AF)),
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
            itemCount: ctrl.bookings.length,
            itemBuilder: (context, index) {
              final b = ctrl.bookings[index];
              final status = b.status.toLowerCase();

              return GestureDetector(
                onTap: () async {
                  final result =
                      await Get.to(() => BookingDetailScreen(booking: b));
                  if (result == true) {
                    ctrl.fetchBookings();
                  }
                },
                child: Container(
                  margin: const EdgeInsets.only(bottom: 16),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xFF161B22), // 👈 green-tinted card
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: const Color(0xFF22C55E).withOpacity(0.12),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      /// 🔹 HEADER
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              b.stationName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Color(0xFFE5E7EB),
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          _StatusChip(status: status),
                        ],
                      ),

                      const SizedBox(height: 6),

                      /// 🔹 OPERATOR
                      Text(
                        b.operatorName,
                        style: const TextStyle(
                          color: Color(0xFF9CA3AF),
                          fontSize: 13,
                        ),
                      ),

                      const SizedBox(height: 14),

                      /// 🔹 META
                      Wrap(
                        spacing: 16,
                        runSpacing: 8,
                        children: [
                          _MetaItem(
                            icon: Icons.calendar_today,
                            text:
                                '${b.date.day}/${b.date.month}/${b.date.year}',
                          ),
                          _MetaItem(
                            icon: Icons.schedule,
                            text: '${b.startTime} → ${b.endTime}',
                          ),
                          _MetaItem(
                            icon: Icons.battery_charging_full,
                            text: '${b.energy.toStringAsFixed(1)} kWh',
                          ),
                          _MetaItem(
                            icon: Icons.currency_rupee,
                            text: '₹${b.cost.toStringAsFixed(2)}',
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        }),
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  final String status;

  const _StatusChip({required this.status});

  @override
  Widget build(BuildContext context) {
    late Color bg;
    late Color fg;

    switch (status) {
      case 'upcoming':
      case 'upcomming':
        bg = const Color(0xFF22C55E).withOpacity(0.18);
        fg = const Color(0xFF22C55E);
        break;
      case 'completed':
        bg = Colors.white.withOpacity(0.08);
        fg = const Color(0xFFCBD5E1);
        break;
      case 'cancelled':
        bg = const Color(0xFFFB7185).withOpacity(0.18);
        fg = const Color(0xFFFB7185);
        break;
      default:
        bg = Colors.white.withOpacity(0.08);
        fg = const Color(0xFF9CA3AF);
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Text(
        status.toUpperCase(),
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: fg,
        ),
      ),
    );
  }
}

class _MetaItem extends StatelessWidget {
  final IconData icon;
  final String text;

  const _MetaItem({
    required this.icon,
    required this.text,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          icon,
          size: 14,
          color: const Color(0xFF22C55E),
        ),
        const SizedBox(width: 6),
        Text(
          text,
          style: const TextStyle(
            color: Color(0xFFCBD5E1),
            fontSize: 12,
          ),
        ),
      ],
    );
  }
}
