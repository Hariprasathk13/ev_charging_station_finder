import 'package:ev_charging_station_finder/controllers/vehicle_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/auth_controller.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final auth = Get.find<AuthController>();
  final vmCtrl = Get.put(VehicleMasterController());

  final nameCtrl = TextEditingController();
  final phoneCtrl = TextEditingController();
  final emailCtrl = TextEditingController();
  final passCtrl = TextEditingController();

  String? selectedBrand;

  @override
  void initState() {
    super.initState();
    vmCtrl.fetchBrands();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF020617),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Container(
            constraints: const BoxConstraints(maxWidth: 420),
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: const Color(0xFF0F172A),
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.4),
                  blurRadius: 20,
                  offset: const Offset(0, 10),
                )
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    height: 150,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.white.withOpacity(0.04),
                          blurRadius: 24,
                        ),
                      ],
                    ),
                    child: CircleAvatar(
                      backgroundColor: const Color(0xFF161B22),
                      radius: 150,
                      child: Image.asset(
                        'assets/logo.png',
                        height: 150,
                      ),
                    ),
                  ),
                ),

                SizedBox(
                  height: 15,
                ),
                const Text(
                  'Create Account',
                  style: TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFFE5E7EB),
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Register your vehicle to continue',
                  style: TextStyle(
                    fontSize: 14,
                    color: Color(0xFF9CA3AF),
                  ),
                ),

                const SizedBox(height: 28),

                _InputField(
                    controller: nameCtrl,
                    label: 'Full Name',
                    obscure: false,
                    icon: Icons.person_outline),
                const SizedBox(height: 14),

                _InputField(
                    controller: phoneCtrl,
                    label: 'Phone Number',
                    obscure: false,
                    icon: Icons.phone_outlined),
                const SizedBox(height: 14),

                _InputField(
                    controller: emailCtrl,
                    label: 'Email Address',
                    obscure: false,
                    icon: Icons.email_outlined),
                const SizedBox(height: 14),

                _InputField(
                    controller: passCtrl,
                    label: 'Password',
                    icon: Icons.lock_outline,
                    obscure: true),

                const SizedBox(height: 22),

                /// Vehicle Type
                Obx(() => _DropdownField<String>(
                      label: 'Vehicle Type',
                      value: vmCtrl.wheelType.value,
                      items: const [
                        DropdownMenuItem(value: '2W', child: Text('2 Wheeler')),
                        DropdownMenuItem(value: '4W', child: Text('4 Wheeler')),
                      ],
                      onChanged: (v) async {
                        vmCtrl.wheelType.value = v!;
                        selectedBrand = null;
                        vmCtrl.models.clear();
                        await vmCtrl.fetchBrands();
                        setState(() {});
                      },
                    )),

                const SizedBox(height: 14),

                /// Brand
                Obx(() => _DropdownField<String>(
                      label: 'Brand',
                      value: selectedBrand,
                      items: vmCtrl.brands
                          .map(
                              (b) => DropdownMenuItem(value: b, child: Text(b)))
                          .toList(),
                      onChanged: (v) async {
                        selectedBrand = v;
                        await vmCtrl.fetchModels(v!);
                        setState(() {});
                      },
                    )),

                const SizedBox(height: 14),

                /// Model
                Obx(() => _DropdownField(
                      label: 'Model',
                      value: vmCtrl.selectedModel.value,
                      items: vmCtrl.models
                          .map((m) =>
                              DropdownMenuItem(value: m, child: Text(m.model)))
                          .toList(),
                      onChanged: (v) {
                        vmCtrl.selectedModel!.value = v!;
                      },
                    )),

                const SizedBox(height: 14),

                /// Vehicle Info
                Obx(() => vmCtrl.selectedModel.value == null
                    ? const SizedBox()
                    : Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: const Color(0xFF020617),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Connector: ${vmCtrl.selectedModel.value!.connector}',
                              style: const TextStyle(color: Color(0xFF9CA3AF)),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Battery: ${vmCtrl.selectedModel.value!.battery} kWh',
                              style: const TextStyle(color: Color(0xFF9CA3AF)),
                            ),
                          ],
                        ),
                      )),

                const SizedBox(height: 28),

                /// Register Button
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: () {
                      if (vmCtrl.selectedModel == null) {
                        Get.snackbar('Error', 'Please select vehicle');
                        return;
                      }

                      auth.signUpWithVehicle(
                        email: emailCtrl.text.trim(),
                        password: passCtrl.text.trim(),
                        name: nameCtrl.text.trim(),
                        phone: phoneCtrl.text.trim(),
                        vehicle: vmCtrl.selectedModel.value!,
                      );

                      Get.back();
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF22C55E),
                      foregroundColor: const Color(0xFF022C22),
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: const Text(
                      'Register',
                      style:
                          TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _InputField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final IconData icon;
  final bool obscure;

  const _InputField({
    required this.controller,
    required this.label,
    required this.icon,
    required this.obscure,
  });

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      obscureText: obscure,
      style: const TextStyle(color: Color(0xFFE5E7EB)),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: Color(0xFF9CA3AF)),
        prefixIcon: Icon(icon, color: Color(0xFF64748B)),
        filled: true,
        fillColor: const Color(0xFF020617),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(
            color: Color(0xFF22C55E),
            width: 1.2,
          ),
        ),
      ),
    );
  }
}

class _DropdownField<T> extends StatelessWidget {
  final String label;
  final T? value;
  final List<DropdownMenuItem<T>> items;
  final ValueChanged<T?> onChanged;

  const _DropdownField({
    required this.label,
    required this.value,
    required this.items,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<T>(
      value: value,
      dropdownColor: const Color(0xFF0F172A),
      iconEnabledColor: const Color(0xFF9CA3AF),
      style: const TextStyle(color: Color(0xFFE5E7EB)),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: Color(0xFF9CA3AF)),
        filled: true,
        fillColor: const Color(0xFF020617),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Color(0xFF22C55E), width: 1.2),
        ),
      ),
      items: items,
      onChanged: onChanged,
    );
  }
}
