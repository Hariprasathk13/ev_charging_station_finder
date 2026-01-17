import 'package:ev_charging_station_finder/controllers/booking_history_controller.dart';
import 'package:ev_charging_station_finder/models/booking.dart';
import 'package:ev_charging_station_finder/screens/booking/booking_detail_screen.dart';
import 'package:ev_charging_station_finder/screens/payments/fakepayment.dart';
import 'package:ev_charging_station_finder/screens/payments/redirection.dart';
import 'package:ev_charging_station_finder/widgets/station_card.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:latlong2/latlong.dart';

import '../../models/charging_station.dart';
import '../../controllers/location_controller.dart';
import '../../controllers/booking_controller.dart';

class BookingScreen extends StatefulWidget {
  final ChargingStation station;
  final int batteryCapacity;

  const BookingScreen({
    super.key,
    required this.station,
    required this.batteryCapacity,
  });

  @override
  State<BookingScreen> createState() => _BookingScreenState();
}

class _BookingScreenState extends State<BookingScreen> {
  final locationCtrl = Get.find<LocationController>();
  final bookingCtrl = Get.put(BookingController());

  String bookingType = 'time';
  double inputValue = 0;
  double currentBattery = 40;

  double energy = 0;
  double cost = 0;
  double timeMinutes = 0;

  DateTime? selectedDate;
  TimeOfDay? startTime;

  static const efficiency = 0.9;

  double _parseCost(dynamic value) {
    if (value is num) return value.toDouble();
    if (value is String) {
      final cleaned = value.replaceAll(RegExp(r'[^0-9.]'), '');
      return double.tryParse(cleaned) ?? 0.0;
    }
    return 0;
  }

  void calculate() {
    final power = widget.station.powerKW;
    final price = _parseCost(widget.station.cost);

    if (bookingType == 'time') {
      final hours = inputValue / 60;
      energy = power * hours * efficiency;
      timeMinutes = inputValue;
      cost = energy * price;
    }

    if (bookingType == 'energy') {
      energy = inputValue;
      timeMinutes = (energy / (power * efficiency)) * 60;
      cost = energy * price;
    }

    if (bookingType == 'full') {
      energy = widget.batteryCapacity * (1 - currentBattery / 100);
      timeMinutes = (energy / (power * efficiency)) * 60;
      cost = energy * price;
    }

    setState(() {});
  }

  TimeOfDay? get endTime {
    if (startTime == null) return null;
    final startM = startTime!.hour * 60 + startTime!.minute;
    final endM = startM + timeMinutes.round();
    return TimeOfDay(
      hour: (endM ~/ 60) % 24,
      minute: endM % 60,
    );
  }

  @override
  @override
  Widget build(BuildContext context) {
    final userLat = locationCtrl.latitude.value;
    final userLng = locationCtrl.longitude.value;

    return Scaffold(
      backgroundColor: const Color(0xFF020617),
      appBar: AppBar(
        backgroundColor: const Color(0xFF020617),
        elevation: 0,
        title: const Text(
          'Book Charging',
          style: TextStyle(
            color: Color(0xFFE5E7EB),
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      body: userLat == null || userLng == null
          ? const Center(
              child: CircularProgressIndicator(color: Color(0xFF22C55E)),
            )
          : Column(
              children: [
                /// 🔹 SCROLLABLE CONTENT
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 120),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        StationInfoCard(station: widget.station),
                        const SizedBox(height: 12),
                        MiniMap(
                          user: LatLng(userLat, userLng),
                          station: LatLng(
                            widget.station.lat,
                            widget.station.lng,
                          ),
                        ),
                        const SizedBox(height: 24),
                        _BookingTypeSelector(),
                        const SizedBox(height: 20),
                        _BookingInput(),
                        const SizedBox(height: 24),
                        _ScheduleSection(),
                      ],
                    ),
                  ),
                ),

                /// 🔹 STICKY COST SUMMARY + CTA
                _BookingSummaryBar(),
              ],
            ),
    );
  }

  Widget _BookingTypeSelector() {
    return Container(
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: const Color(0xFF0F172A),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          _TypeChip('time', 'Time'),
          _TypeChip('energy', 'kWh'),
          _TypeChip('full', 'Full'),
        ],
      ),
    );
  }

  Widget _TypeChip(String value, String label) {
    final active = bookingType == value;

    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() {
            bookingType = value;
            calculate();
          });
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: active ? const Color(0xFF22C55E) : Colors.transparent,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Center(
            child: Text(
              label,
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color:
                    active ? const Color(0xFF022C22) : const Color(0xFF9CA3AF),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _BookingInput() {
    if (bookingType == 'full') {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Current Battery',
            style: TextStyle(color: Color(0xFF9CA3AF)),
          ),
          Slider(
            value: currentBattery,
            min: 0,
            max: 100,
            divisions: 20,
            label: '${currentBattery.toInt()}%',
            activeColor: const Color(0xFF22C55E),
            onChanged: (v) {
              setState(() {
                currentBattery = v;
                calculate();
              });
            },
          ),
        ],
      );
    }

    final max = bookingType == 'time' ? 240.0 : 80.0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          bookingType == 'time' ? 'Charging Time (minutes)' : 'Energy (kWh)',
          style: const TextStyle(color: Color(0xFF9CA3AF)),
        ),
        Slider(
          value: inputValue.clamp(0, max),
          min: 0,
          max: max,
          divisions: 20,
          label: bookingType == 'time'
              ? '${inputValue.toInt()} min'
              : '${inputValue.toStringAsFixed(1)} kWh',
          activeColor: const Color(0xFF22C55E),
          onChanged: (v) {
            setState(() {
              inputValue = v;
              calculate();
            });
          },
        ),
      ],
    );
  }

  Widget _ScheduleSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Schedule',
          style: TextStyle(
            color: Color(0xFFE5E7EB),
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            _ScheduleChip(
              icon: Icons.calendar_today,
              label: selectedDate == null
                  ? 'Select Date'
                  : '${selectedDate!.day}/${selectedDate!.month}',
              onTap: () async {
                final d = await showDatePicker(
                  context: context,
                  initialDate: DateTime.now(),
                  firstDate: DateTime.now(),
                  lastDate: DateTime.now().add(const Duration(days: 30)),
                );
                if (d != null) setState(() => selectedDate = d);
              },
            ),
            const SizedBox(width: 12),
            _ScheduleChip(
              icon: Icons.schedule,
              label:
                  startTime == null ? 'Start Time' : startTime!.format(context),
              onTap: () async {
                final t = await showTimePicker(
                  context: context,
                  initialTime: TimeOfDay.now(),
                );
                if (t != null) setState(() => startTime = t);
              },
            ),
          ],
        ),
        if (endTime != null)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(
              'Ends at ${endTime!.format(context)}',
              style: const TextStyle(
                color: Color(0xFF9CA3AF),
                fontSize: 13,
              ),
            ),
          ),
      ],
    );
  }

  Widget _ScheduleChip({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 14),
          decoration: BoxDecoration(
            color: const Color(0xFF0F172A),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 18, color: const Color(0xFF22C55E)),
              const SizedBox(width: 8),
              Text(
                label,
                style: const TextStyle(color: Color(0xFFE5E7EB)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _BookingSummaryBar() {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 20),
      decoration: const BoxDecoration(
        color: Color(0xFF020617),
        boxShadow: [
          BoxShadow(
            color: Colors.black87,
            blurRadius: 16,
          )
        ],
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _SummaryItem('Energy', '${energy.toStringAsFixed(1)} kWh'),
              _SummaryItem('Time', '${timeMinutes.toStringAsFixed(0)} min'),
              _SummaryItem(
                'Cost',
                '₹${cost.toStringAsFixed(2)}',
                highlight: true,
              ),
            ],
          ),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            height: 50,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF22C55E),
                foregroundColor: const Color(0xFF022C22),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(18),
                ),
              ),
              onPressed: _confirmBooking,
              child: const Text(
                'Confirm Booking',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _SummaryItem(String label, String value, {bool highlight = false}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: const TextStyle(
              color: Color(0xFF9CA3AF),
              fontSize: 12,
            )),
        Text(
          value,
          style: TextStyle(
            color:
                highlight ? const Color(0xFF22C55E) : const Color(0xFFE5E7EB),
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  /// -------------------- UI PARTS --------------------

  void _confirmBooking() async {
    if (selectedDate == null || startTime == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select date and start time'),
        ),
      );
      return;
    }

    // 1️⃣ Create booking and get inserted row
    final bookingMap = await bookingCtrl.createBooking(
      station: widget.station,
      type: bookingType,
      energy: energy,
      cost: cost,
      timeMinutes: timeMinutes,
      date: selectedDate!,
      start: startTime!,
    );
    if (Get.isRegistered<BookingHistoryController>()) {
      Get.find<BookingHistoryController>().fetchBookings();
    }

    // final booking = Booking.fromMap(bookingMap);
    // 2️⃣ Convert to Booking model
    final booking = Booking.fromMap(bookingMap);

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => PaymentRedirectScreen(
          amount: cost,
          onContinue: () {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (_) => FakeGPayScreen(
                  amount: cost,
                  onSuccess: () {
                    // mark booking as confirmed
                    // print('Payment success');
                    Get.off(
                      () => BookingDetailScreen(booking: booking),
                    );
                  },
                ),
              ),
            );
          },
        ),
      ),
    );

    // Navigator.push(
    //   context,
    //   MaterialPageRoute(
    //     builder: (_) => FakeGPayScreen(
    //       amount: cost,
    //       onSuccess: () {
    //         // mark booking as confirmed
    //         // print('Payment success');
    //         Get.off(
    //           () => BookingDetailScreen(booking: booking),
    //         );
    //       },
    //     ),
    //   ),

    // );

    // 3️⃣ Navigate to Booking Detail Screen
  }
}
