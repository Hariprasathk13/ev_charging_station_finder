import 'package:ev_charging_station_finder/controllers/vehicle_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/auth_controller.dart';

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
      appBar: AppBar(title: const Text('Register')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
                controller: nameCtrl,
                decoration: const InputDecoration(labelText: 'Name')),
            TextField(
                controller: phoneCtrl,
                decoration: const InputDecoration(labelText: 'Phone')),
            TextField(
                controller: emailCtrl,
                decoration: const InputDecoration(labelText: 'Email')),
            TextField(
                controller: passCtrl,
                decoration: const InputDecoration(labelText: 'Password'),
                obscureText: true),

            const SizedBox(height: 20),

            // Wheel Type
            Obx(() => DropdownButtonFormField<String>(
                  value: vmCtrl.wheelType.value,
                  decoration: const InputDecoration(labelText: 'Vehicle Type'),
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

            const SizedBox(height: 10),

            // Brand
            Obx(() => DropdownButtonFormField<String>(
                  value: selectedBrand,
                  decoration: const InputDecoration(labelText: 'Brand'),
                  items: vmCtrl.brands
                      .map((b) => DropdownMenuItem(value: b, child: Text(b)))
                      .toList(),
                  onChanged: (v) async {
                    selectedBrand = v;
                    await vmCtrl.fetchModels(v!);
                    setState(() {});
                  },
                )),

            const SizedBox(height: 10),

            // Model
            Obx(() => DropdownButtonFormField(
                  decoration: const InputDecoration(labelText: 'Model'),
                  items: vmCtrl.models
                      .map((m) =>
                          DropdownMenuItem(value: m, child: Text(m.model)))
                      .toList(),
                  onChanged: (v) {
                    vmCtrl.selectedModel!.value = v!;
                  },
                )),

            const SizedBox(height: 10),

            Obx(() => vmCtrl.selectedModel.value == null
                ? const SizedBox()
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                          'Connector: ${vmCtrl.selectedModel.value!.connector}'),
                      Text(
                          'Battery: ${vmCtrl.selectedModel.value!.battery} kWh'),
                    ],
                  )),

            const SizedBox(height: 20),

            ElevatedButton(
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
              child: const Text('Register'),
            )
          ],
        ),
      ),
    );
  }
}
