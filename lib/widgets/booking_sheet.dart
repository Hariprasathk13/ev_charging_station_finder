// import 'package:ev_charging_station_finder/screens/book_screen.dart';
// import 'package:flutter/material.dart';
// import 'package:get/get.dart';
// import '../models/charging_station.dart';
// import '../controllers/booking_controller.dart';

// class BookingSheet extends StatefulWidget {
//   final ChargingStation station;
//   final int batteryCapacity; // vehicle battery

//   const BookingSheet({
//     super.key,
//     required this.station,
//     required this.batteryCapacity,
//   });

//   @override
//   State<BookingSheet> createState() => _BookingSheetState();
// }

// class _BookingSheetState extends State<BookingSheet> {
//   final bookingCtrl = Get.put(BookingController());

//   String bookingType = 'time';
//   double inputValue = 0;
//   double currentBattery = 40;

//   double energy = 0;
//   double cost = 0;
//   double timeMinutes = 0;

//   DateTime? selectedDate;
//   TimeOfDay? startTime;

//   static const efficiency = 0.9;

//   void calculate() {
//     final power = widget.station.powerKW;
//     final price = double.parse(widget.station.cost.split("/")[0]);

//     if (bookingType == 'time') {
//       final hours = inputValue / 60;
//       energy = power * hours * efficiency;
//       timeMinutes = inputValue;
//       cost = energy * price;
//     }

//     if (bookingType == 'energy') {
//       energy = inputValue;
//       timeMinutes = (energy / (power * efficiency)) * 60;
//       cost = energy * price;
//     }

//     if (bookingType == 'full') {
//       energy = widget.batteryCapacity * (1 - currentBattery / 100);
//       timeMinutes = (energy / (power * efficiency)) * 60;
//       cost = energy * price;
//     }

//     setState(() {});
//   }

//   TimeOfDay? get endTime {
//     if (startTime == null) return null;
//     final startM = startTime!.hour * 60 + startTime!.minute;
//     final endM = startM + timeMinutes.round();
//     return TimeOfDay(
//       hour: (endM ~/ 60) % 24,
//       minute: endM % 60,
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Padding(
//       padding: EdgeInsets.only(
//         left: 16,
//         right: 16,
//         bottom: MediaQuery.of(context).viewInsets.bottom,
//         top: 16,
//       ),
//       child: SingleChildScrollView(
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Text(
//               'Book Charging Slot',
//               style: Theme.of(context).textTheme.titleLarge,
//             ),
//             const SizedBox(height: 10),

//             /// BOOKING TYPE
//             DropdownButtonFormField(
//               value: bookingType,
//               items: const [
//                 DropdownMenuItem(value: 'time', child: Text('By Time')),
//                 DropdownMenuItem(value: 'energy', child: Text('By kWh')),
//                 DropdownMenuItem(value: 'full', child: Text('Full Charge')),
//               ],
//               onChanged: (v) {
//                 bookingType = v!;
//                 calculate();
//               },
//             ),

//             const SizedBox(height: 10),

//             if (bookingType != 'full')
//               TextField(
//                 keyboardType: TextInputType.number,
//                 decoration: InputDecoration(
//                   labelText: bookingType == 'time' ? 'Minutes' : 'kWh',
//                 ),
//                 onChanged: (v) {
//                   inputValue = double.tryParse(v) ?? 0;
//                   calculate();
//                 },
//               ),

//             if (bookingType == 'full')
//               Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   const Text('Current Battery %'),
//                   Slider(
//                     value: currentBattery,
//                     min: 0,
//                     max: 100,
//                     divisions: 10,
//                     label: '${currentBattery.toInt()}%',
//                     onChanged: (v) {
//                       currentBattery = v;
//                       calculate();
//                     },
//                   ),
//                 ],
//               ),

//             const Divider(height: 30),

//             /// DATE PICKER
//             ListTile(
//               leading: const Icon(Icons.calendar_today),
//               title: Text(
//                 selectedDate == null
//                     ? 'Select Date'
//                     : '${selectedDate!.day}/${selectedDate!.month}/${selectedDate!.year}',
//               ),
//               onTap: () async {
//                 final d = await showDatePicker(
//                   context: context,
//                   firstDate: DateTime.now(),
//                   lastDate: DateTime.now().add(const Duration(days: 30)),
//                   initialDate: DateTime.now(),
//                 );
//                 if (d != null) setState(() => selectedDate = d);
//               },
//             ),

//             /// START TIME
//             ListTile(
//               leading: const Icon(Icons.schedule),
//               title: Text(
//                 startTime == null
//                     ? 'Select Start Time'
//                     : startTime!.format(context),
//               ),
//               onTap: () async {
//                 final t = await showTimePicker(
//                   context: context,
//                   initialTime: TimeOfDay.now(),
//                 );
//                 if (t != null) setState(() => startTime = t);
//               },
//             ),

//             if (endTime != null)
//               Padding(
//                 padding: const EdgeInsets.only(left: 16),
//                 child: Text(
//                   'Ends at: ${endTime!.format(context)}',
//                   style: const TextStyle(fontWeight: FontWeight.bold),
//                 ),
//               ),

//             const Divider(height: 20),

//             Text('⚡ Energy: ${energy.toStringAsFixed(2)} kWh'),
//             Text('⏱ Duration: ${timeMinutes.toStringAsFixed(0)} min'),
//             Text('💰 Cost: ₹${cost.toStringAsFixed(2)}'),

//             const SizedBox(height: 20),

//             SizedBox(
//               width: double.infinity,
//               child: ElevatedButton(
//                 child: const Text('Confirm Booking'),
//                 onPressed: () async {
//                   if (selectedDate == null || startTime == null) {
//                     ScaffoldMessenger.of(context).showSnackBar(
//                       const SnackBar(
//                         content: Text('Please select date & start time'),
//                       ),
//                     );
//                     return;
//                   }

//                   await bookingCtrl.createBooking(
//                     stationId: widget.station.id,
//                     type: bookingType,
//                     energy: energy,
//                     cost: cost,
//                     timeMinutes: timeMinutes,
//                     date: selectedDate!,
//                     start: startTime!,
//                   );
//                   Navigator.pop(context);
//                   Get.to(() => BookingScreen(
//                         station: widget.station,
//                         batteryCapacity: 40, // from user vehicle
//                       ));
//                 },
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }
