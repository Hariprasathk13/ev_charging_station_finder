import 'dart:math';

import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/vehicle_model.dart';

class VehicleMasterController extends GetxController {
  final supabase = Supabase.instance.client;

  final wheelType = '2W'.obs;
  final brands = <String>[].obs;
  final models = <VehicleModel>[].obs;

  final selectedModel = Rxn<VehicleModel>();

  Future<void> fetchBrands() async {
    final data = await supabase
        .from('vehicle_models')
        .select('brand')
        .eq('wheel_type', wheelType.value);

    brands.value =
        data.map<String>((e) => e['brand'].toString()).toSet().toList();
  }

  Future<void> fetchModels(String brand) async {
    final data = await supabase
        .from('vehicle_models')
        .select()
        .eq('wheel_type', wheelType.value)
        .eq('brand', brand);
    print(data);
    models.assignAll(
      data
          .where((e) => e != null)
          .map<VehicleModel>((e) => VehicleModel.fromJson(e))
          .toList(),
    );
  }
}
