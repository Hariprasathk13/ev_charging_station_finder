import 'package:ev_charging_station_finder/controllers/auth_controller.dart';
import 'package:ev_charging_station_finder/controllers/user_vehicle_controller.dart';
import 'package:ev_charging_station_finder/controllers/vehicle_controller.dart';
import 'package:ev_charging_station_finder/models/vehicle_model.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class AddVehicleScreen extends StatefulWidget {
  const AddVehicleScreen({super.key});

  @override
  State<AddVehicleScreen> createState() => _AddVehicleScreenState();
}

class _AddVehicleScreenState extends State<AddVehicleScreen> {
  final vmCtrl = Get.put(VehicleMasterController());
  final userVehicleCtrl = Get.find<UserVehicleController>();
  final auth = Get.find<AuthController>();

  String? selectedBrand;

  @override
  void initState() {
    super.initState();
    vmCtrl.fetchBrands();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0E1117),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0E1117),
        elevation: 0,
        title: const Text(
          'Add Vehicle',
          style: TextStyle(
            color: Color(0xFFE6EDF3),
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            /// 🧭 Intro
            const Text(
              'Vehicle details',
              style: TextStyle(
                color: Color(0xFFE6EDF3),
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'Select your vehicle to get compatible charging stations',
              style: TextStyle(
                color: Color(0xFF9CA3AF),
                fontSize: 13,
              ),
            ),

            const SizedBox(height: 24),

            /// 🚲 VEHICLE TYPE
            /// 🚲 VEHICLE TYPE
            _Section(
              title: 'Vehicle type',
              child: _vehicleTypeChips(),
            ),

            const SizedBox(height: 16),

            /// 🏷 BRAND
            _Section(
              title: 'Brand',
              child: Obx(() => DropdownButtonFormField<String>(
                    value: vmCtrl.brands.contains(selectedBrand)
                        ? selectedBrand
                        : null, // 👈 KEY FIX
                    dropdownColor: const Color(0xFF161B22),
                    style: TextStyle(color: Color(0xFFE6EDF3)),
                    decoration: _inputDecoration('Select brand'),
                    items: vmCtrl.brands
                        .map(
                          (b) => DropdownMenuItem(
                            value: b,
                            child: Text(b),
                          ),
                        )
                        .toList(),
                    onChanged: (v) async {
                      selectedBrand = v;
                      vmCtrl.selectedModel.value = null;
                      await vmCtrl.fetchModels(v!);
                    },
                  )),
            ),

            const SizedBox(height: 16),

            /// 🚘 MODEL
            _Section(
                title: 'Model',
                child: Obx(() => DropdownButtonFormField<String>(
                      value: vmCtrl.models.any(
                              (m) => m.id == vmCtrl.selectedModel.value?.id)
                          ? vmCtrl.selectedModel.value!.id
                          : null,
                      style: const TextStyle(color: Color(0xFFE6EDF3)),
                      dropdownColor: const Color(0xFF161B22),
                      decoration: _inputDecoration('Select model'),
                      items: vmCtrl.models
                          .map(
                            (m) => DropdownMenuItem<String>(
                              value: m.id, // ✅ UNIQUE
                              child: Text(
                                m.model,
                                style:
                                    const TextStyle(color: Color(0xFFE6EDF3)),
                              ),
                            ),
                          )
                          .toList(),
                      onChanged: (id) {
                        vmCtrl.selectedModel.value =
                            vmCtrl.models.firstWhere((m) => m.id == id);
                      },
                    ))),

            const SizedBox(height: 20),

            /// ℹ️ VEHICLE INFO (AUTO)
            Obx(() {
              final m = vmCtrl.selectedModel.value;
              if (m == null) return const SizedBox();

              return Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: const Color(0xFF161B22),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: Colors.white.withOpacity(0.04),
                  ),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.info_outline,
                      color: Color(0xFF9CA3AF),
                      size: 20,
                    ),
                    const SizedBox(width: 12),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Connector: ${m.connector}',
                          style: const TextStyle(
                            color: Color(0xFFE6EDF3),
                            fontSize: 13,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Battery: ${m.battery} kWh',
                          style: const TextStyle(
                            color: Color(0xFF9CA3AF),
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              );
            }),

            const SizedBox(height: 28),

            /// ✅ ADD BUTTON
            Obx(() => SizedBox(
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
                    onPressed: vmCtrl.selectedModel.value == null ||
                            userVehicleCtrl.isAdding.value
                        ? null
                        : () async {
                            await userVehicleCtrl.addVehicle(
                              userId: auth.user.value!.id,
                              model: vmCtrl.selectedModel.value!,
                            );
                            Get.back();
                          },
                    child: userVehicleCtrl.isAdding.value
                        ? const SizedBox(
                            height: 22,
                            width: 22,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Text(
                            'Add Vehicle',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                  ),
                )),
          ],
        ),
      ),
    );
  }

  Widget _vehicleTypeChips() {
    return Obx(() {
      final selected = vmCtrl.wheelType.value;

      return Row(
        children: [
          _VehicleTypeChip(
            label: '2 Wheeler',
            icon: Icons.two_wheeler,
            selected: selected == '2W',
            onTap: () async {
              if (selected == '2W') return;

              vmCtrl.wheelType.value = '2W';
              selectedBrand = null;
              vmCtrl.selectedModel.value = null;
              vmCtrl.models.clear();
              await vmCtrl.fetchBrands();
            },
          ),
          const SizedBox(width: 12),
          _VehicleTypeChip(
            label: '4 Wheeler',
            icon: Icons.directions_car,
            selected: selected == '4W',
            onTap: () async {
              if (selected == '4W') return;

              vmCtrl.wheelType.value = '4W';
              selectedBrand = null;
              vmCtrl.selectedModel.value = null;
              vmCtrl.models.clear();
              await vmCtrl.fetchBrands();
            },
          ),
        ],
      );
    });
  }
}

class _VehicleTypeChip extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  const _VehicleTypeChip({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(vertical: 14),
          decoration: BoxDecoration(
            color: selected
                ? const Color(0xFF22C55E).withOpacity(0.15)
                : const Color(0xFF161B22),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: selected
                  ? const Color(0xFF22C55E)
                  : Colors.white.withOpacity(0.06),
            ),
          ),
          child: Column(
            children: [
              Icon(
                icon,
                color: selected
                    ? const Color(0xFF22C55E)
                    : const Color(0xFF9CA3AF),
              ),
              const SizedBox(height: 6),
              Text(
                label,
                style: TextStyle(
                  color: selected
                      ? const Color(0xFF22C55E)
                      : const Color(0xFF9CA3AF),
                  fontSize: 13,
                  fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Section extends StatelessWidget {
  final String title;
  final Widget child;

  const _Section({required this.title, required this.child});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            color: Color(0xFF9CA3AF),
            fontSize: 12,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 6),
        child,
      ],
    );
  }
}

InputDecoration _inputDecoration(String hint) {
  return InputDecoration(
    hintText: hint,
    filled: true,
    fillColor: const Color(0xFF161B22),
    hintStyle: const TextStyle(color: Color(0xFF6B7280)),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(16),
      borderSide: BorderSide.none,
    ),
    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
  );
}
