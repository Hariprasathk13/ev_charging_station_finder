import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/booking.dart';

class BookingHistoryController extends GetxController {
  final supabase = Supabase.instance.client;

  final bookings = <Booking>[].obs;
  final isLoading = true.obs;

  @override
  void onInit() {
    super.onInit();
    fetchBookings();
  }

  bool isStationBooked(int stationId) {
    return bookings.any(
        (b) => b.id == stationId && b.status == 'confirmed' && b.isUpcoming);
  }

  Booking? getBookingForStation(int stationId) {
    return bookings.firstWhereOrNull(
        (b) => b.id == stationId && b.status == 'confirmed' && b.isUpcoming);
  }

  Future<void> fetchBookings() async {
    isLoading.value = true;

    final userId = supabase.auth.currentUser!.id;

    final data = await supabase
        .from('bookings')
        .select()
        .eq('user_id', userId)
        .order('booking_date', ascending: false);

    bookings.value = data.map<Booking>((e) => Booking.fromMap(e)).toList();

    isLoading.value = false;
  }
}
