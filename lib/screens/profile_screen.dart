import 'package:ev_charging_station_finder/widgets/profile_header.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../controllers/auth_controller.dart';
import '../controllers/user_vehicle_controller.dart';

class ProfileScreen extends StatelessWidget {
  ProfileScreen({super.key});

  final authCtrl = Get.find<AuthController>();
  final vehicleCtrl = Get.find<UserVehicleController>();
  final supabase = Supabase.instance.client;

  @override
  Widget build(BuildContext context) {
    final user = supabase.auth.currentUser;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: authCtrl.logout,
          ),
        ],
      ),
      body: user == null
          ? const Center(child: Text('No user logged in'))
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ProfileHeader(
                    email: user.email ?? '',
                  ),

                  const SizedBox(height: 20),

                  const Text(
                    'My Vehicles',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 10),

                  Obx(() {
                    if (vehicleCtrl.isLoading.value) {
                      return const Center(
                        child: CircularProgressIndicator(),
                      );
                    }

                    if (vehicleCtrl.vehicles.isEmpty) {
                      return const Text('No vehicles added');
                    }

                    return Column(
                      children: vehicleCtrl.vehicles.map((v) {
                        final vm = v['vehicle_models'];

                        return Card(
                          margin: const EdgeInsets.symmetric(vertical: 6),
                          child: ListTile(
                            leading: Icon(
                              vm['wheel_type'] == '4W'
                                  ? Icons.directions_car
                                  : Icons.two_wheeler,
                              color: Colors.green,
                            ),
                            title: Text(
                              '${vm['brand']} ${vm['model']}',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            subtitle: Column(
                              crossAxisAlignment:
                                  CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Type: ${vm['wheel_type']}',
                                ),
                                Text(
                                  'Connector: ${vm['connector_type']}',
                                ),
                                Text(
                                  'Battery: ${vm['battery_capacity']} kWh',
                                ),
                              ],
                            ),
                          ),
                        );
                      }).toList(),
                    );
                  }),
                ],
              ),
            ),
    );
  }
}
