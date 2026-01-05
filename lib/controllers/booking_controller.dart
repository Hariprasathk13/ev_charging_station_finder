import 'package:ev_charging_station_finder/controllers/booking_history_controller.dart';
import 'package:ev_charging_station_finder/models/charging_station.dart';
import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter/material.dart';

class BookingController extends GetxController {
  final supabase = Supabase.instance.client;

  Future<Map<String, dynamic>> createBooking({
    required ChargingStation station,
    required String type,
    required double energy,
    required double cost,
    required double timeMinutes,
    required DateTime date,
    required TimeOfDay start,
  }) async {
    final startDt = DateTime(
      date.year,
      date.month,
      date.day,
      start.hour,
      start.minute,
    );

    final endDt = startDt.add(Duration(minutes: timeMinutes.round()));
final ctrl = Get.find<BookingHistoryController>();

    final response = await supabase
        .from('bookings')
        .insert({
          'user_id': supabase.auth.currentUser!.id,
          // station snapshot
          'station_id': station.id,
          'station_name': station.name,
          'station_lat': station.lat,
          'station_lng': station.lng,
          'operator_name': station.operatorName,
          'connector_type': station.connector,
          'power_kw': station.powerKW,
          'cost_per_kwh': double.parse(station.cost.split('/')[0] ?? '0.0'),
          // booking info
          'booking_type': type,
          'energy_kwh': energy,
          'estimated_cost': cost,
          'estimated_time_minutes': timeMinutes.round(),
          'booking_date': date.toIso8601String().split('T').first,
          'start_time': startDt.toIso8601String().split('T')[1],
          'end_time': endDt.toIso8601String().split('T')[1],
          'status': 'confirmed',
        })
        .select()
        .single(); // 👈 IMPORTANT
  
    return response;
  }

  Future<void> cancelBooking(String bookingId) async {
    await supabase
        .from('bookings')
        .update({'status': 'cancelled'}).eq('id', bookingId);
  }
}
