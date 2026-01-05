import 'package:ev_charging_station_finder/controllers/booking_history_controller.dart';
import 'package:ev_charging_station_finder/models/booking.dart';
import 'package:ev_charging_station_finder/screens/booking_detail_screen.dart';
import 'package:ev_charging_station_finder/screens/booking_history.dart';
import 'package:ev_charging_station_finder/widgets/station_card.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../models/charging_station.dart';
import '../controllers/location_controller.dart';
import '../controllers/booking_controller.dart';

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
      return double.tryParse(cleaned) ?? 0;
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
  Widget build(BuildContext context) {
    final userLat = locationCtrl.latitude.value;
    final userLng = locationCtrl.longitude.value;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Book Charging'),
      ),
      body: userLat == null || userLng == null
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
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
                  const SizedBox(height: 16),
                  _BookingForm(),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _confirmBooking,
                      child: const Text('Confirm Booking'),
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  /// -------------------- UI PARTS --------------------

  Widget _BookingForm() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Booking Details',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 10),
        DropdownButtonFormField(
          value: bookingType,
          items: const [
            DropdownMenuItem(value: 'time', child: Text('By Time')),
            DropdownMenuItem(value: 'energy', child: Text('By kWh')),
            DropdownMenuItem(value: 'full', child: Text('Full Charge')),
          ],
          onChanged: (v) {
            bookingType = v!;
            calculate();
          },
        ),
        const SizedBox(height: 10),
        if (bookingType != 'full')
          TextField(
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
              labelText: bookingType == 'time' ? 'Minutes' : 'Energy (kWh)',
            ),
            onChanged: (v) {
              inputValue = double.tryParse(v) ?? 0;
              calculate();
            },
          ),
        if (bookingType == 'full')
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Current Battery %'),
              Slider(
                value: currentBattery,
                min: 0,
                max: 100,
                divisions: 10,
                label: '${currentBattery.toInt()}%',
                onChanged: (v) {
                  currentBattery = v;
                  calculate();
                },
              ),
            ],
          ),
        const Divider(height: 30),
        ListTile(
          leading: const Icon(Icons.calendar_today),
          title: Text(
            selectedDate == null
                ? 'Select Date'
                : '${selectedDate!.day}/${selectedDate!.month}/${selectedDate!.year}',
          ),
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
        ListTile(
          leading: const Icon(Icons.schedule),
          title: Text(
            startTime == null
                ? 'Select Start Time'
                : startTime!.format(context),
          ),
          onTap: () async {
            final t = await showTimePicker(
              context: context,
              initialTime: TimeOfDay.now(),
            );
            if (t != null) setState(() => startTime = t);
          },
        ),
        if (endTime != null)
          Padding(
            padding: const EdgeInsets.only(left: 16),
            child: Text(
              'Ends at: ${endTime!.format(context)}',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
        const Divider(height: 20),
        Text('⚡ Energy: ${energy.toStringAsFixed(2)} kWh'),
        Text('⏱ Duration: ${timeMinutes.toStringAsFixed(0)} min'),
        Text('💰 Cost: ₹${cost.toStringAsFixed(2)}'),
      ],
    );
  }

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

    // 3️⃣ Navigate to Booking Detail Screen
    Get.off(
      () => BookingDetailScreen(booking: booking),
    );
  }
}
