import 'package:get/get.dart';
import '../models/charging_station.dart';

class NavController extends GetxController {
  final currentIndex = 0.obs;

  ChargingStation? focusStation;

  void switchToExplore({ChargingStation? station}) {
    focusStation = station;
    currentIndex.value = 1; // Explore tab index
  }

  void switchToHome() {
    focusStation = null;
    currentIndex.value = 0;
  }
}
