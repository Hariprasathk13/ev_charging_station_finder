import 'package:get/get.dart';
import 'package:geolocator/geolocator.dart';
import '../services/location_service.dart';

class LocationController extends GetxController {
  final isLoading = true.obs;
  final error = ''.obs;

  final latitude = RxnDouble();
  final longitude = RxnDouble();

  @override
  void onInit() {
    super.onInit();
    fetchUserLocation();
  }

  Future<void> fetchUserLocation() async {
    try {
      isLoading.value = true;
      error.value = '';

      final Position pos =
          await LocationService.getCurrentLocation();

      latitude.value = pos.latitude;
      longitude.value = pos.longitude;
    } catch (e) {
      error.value = e.toString();
    } finally {
      isLoading.value = false;
    }
  }
}
