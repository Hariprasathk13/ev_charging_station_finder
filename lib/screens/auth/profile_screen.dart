import 'package:ev_charging_station_finder/screens/auth/addvehiclescreen.dart';
import 'package:ev_charging_station_finder/widgets/profile_header.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../controllers/auth_controller.dart';
import '../../controllers/user_vehicle_controller.dart';

class ProfileScreen extends StatelessWidget {
  ProfileScreen({super.key});

  final authCtrl = Get.find<AuthController>();
  final vehicleCtrl = Get.find<UserVehicleController>();
  final supabase = Supabase.instance.client;

  @override
  Widget build(BuildContext context) {
    final user = supabase.auth.currentUser;

    return Scaffold(
      backgroundColor: const Color(0xFF0E1117),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0E1117),
        elevation: 0,
        title: const Text(
          'Profile',
          style: TextStyle(
            color: Color(0xFFE6EDF3),
            fontWeight: FontWeight.w600,
          ),
        ),
        actions: [
          IconButton(
            tooltip: 'Logout',
            icon: const Icon(Icons.logout, color: Color(0xFF9CA3AF)),
            onPressed: authCtrl.logout,
          ),
        ],
      ),
      body: user == null
          ? const Center(
              child: Text(
                'No user logged in',
                style: TextStyle(color: Color(0xFF9CA3AF)),
              ),
            )
          : SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  /// 👤 PROFILE HEADER
                  ProfileHeader(
                    email: user.email ?? '',
                  ),

                  const SizedBox(height: 28),

                  /// 🚗 VEHICLES TITLE
                  const Text(
                    'My Vehicles',
                    style: TextStyle(
                      color: Color(0xFFE6EDF3),
                      fontSize: 17,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 12),

                  /// 🚙 VEHICLE LIST
                  Obx(() {
                    if (vehicleCtrl.isLoading.value) {
                      return const Padding(
                        padding: EdgeInsets.all(20),
                        child: Center(
                          child: CircularProgressIndicator(
                            color: Color(0xFF22C55E),
                          ),
                        ),
                      );
                    }

                    if (vehicleCtrl.vehicles.isEmpty) {
                      return const Padding(
                        padding: EdgeInsets.only(top: 8),
                        child: Text(
                          'No vehicles added yet',
                          style: TextStyle(color: Color(0xFF9CA3AF)),
                        ),
                      );
                    }

                    return Column(
                      children: vehicleCtrl.vehicles.map((vm) {
                        return _VehicleItem(
                          vm: vm,
                          onDelete: () {
                            vehicleCtrl.deleteVehicle(vehicleId: vm.id);
                          },
                        );
                      }).toList(),
                    );
                  }),

                  const SizedBox(height: 20),

                  /// ➕ ADD VEHICLE
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: OutlinedButton.icon(
                      icon: const Icon(Icons.add),
                      label: const Text('Add Vehicle'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: const Color(0xFF22C55E),
                        side: const BorderSide(
                          color: Color(0xFF22C55E),
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      onPressed: () {
                        Get.to(() => const AddVehicleScreen());
                      },
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}

class _VehicleItem extends StatelessWidget {
  final dynamic vm;
  final VoidCallback onDelete;

  const _VehicleItem({
    required this.vm,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final isCar = vm.wheelType == '4W';

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF161B22),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: Colors.white.withOpacity(0.04),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          /// ICON
          Container(
            height: 44,
            width: 44,
            decoration: BoxDecoration(
              color: const Color(0xFF22C55E).withOpacity(0.15),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(
              isCar ? Icons.directions_car : Icons.two_wheeler,
              color: const Color(0xFF22C55E),
            ),
          ),

          const SizedBox(width: 14),

          /// INFO
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${vm.brand} ${vm.model}',
                  style: const TextStyle(
                    color: Color(0xFFE6EDF3),
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Type: ${vm.wheelType}',
                  style: const TextStyle(
                    color: Color(0xFF9CA3AF),
                    fontSize: 12,
                  ),
                ),
                Text(
                  'Connector: ${vm.connector}',
                  style: const TextStyle(
                    color: Color(0xFF9CA3AF),
                    fontSize: 12,
                  ),
                ),
                Text(
                  'Battery: ${vm.battery} kWh',
                  style: const TextStyle(
                    color: Color(0xFF9CA3AF),
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),

          /// DELETE
          IconButton(
            tooltip: 'Remove vehicle',
            icon: const Icon(Icons.delete_outline),
            color: const Color(0xFF9CA3AF),
            onPressed: onDelete,
          ),
        ],
      ),
    );
  }
}
