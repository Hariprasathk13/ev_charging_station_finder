import 'package:ev_charging_station_finder/controllers/booking_controller.dart';
import 'package:ev_charging_station_finder/controllers/booking_history_controller.dart';
import 'package:ev_charging_station_finder/controllers/ev_station_controller.dart';
import 'package:ev_charging_station_finder/controllers/location_controller.dart';
import 'package:ev_charging_station_finder/controllers/user_vehicle_controller.dart';
import 'package:ev_charging_station_finder/widgets/main_shell.dart';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'controllers/auth_controller.dart';
import 'controllers/vehicle_controller.dart';
import 'screens/login_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
      url: 'https://ppnnqicntmwczjtnxued.supabase.co',
      anonKey:
          'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InBwbm5xaWNudG13Y3pqdG54dWVkIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NjY1MDM2MzksImV4cCI6MjA4MjA3OTYzOX0.kO4jGroQQjYML8E2Qjo-3HawO3q_NgRmIvMxrGBvCMs');

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    Get.put(AuthController());
    Get.put(VehicleMasterController());
    Get.put(NearbyStationController());
    Get.put(UserVehicleController());
    Get.put(LocationController());
    Get.put(BookingController());
    Get.put(BookingHistoryController(), permanent: true);

    return GetMaterialApp(
      debugShowCheckedModeBanner: false,
      home: AuthGate(),
    );
  }
}

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = Get.find<AuthController>();

    return Obx(() {
      return auth.user.value == null ? LoginScreen() : MainShell();
    });
  }
}

class text extends StatelessWidget {
  const text({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
        home: Scaffold(
      body: ElevatedButton(
        onPressed: () async {
          final pos = await Geolocator.getCurrentPosition();
        },
        child: const Text('Test Location'),
      ),
    ));
  }
}
