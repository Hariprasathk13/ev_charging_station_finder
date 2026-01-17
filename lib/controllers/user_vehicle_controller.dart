import 'package:ev_charging_station_finder/models/vehicle_model.dart';
import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class UserVehicleController extends GetxController {
  final supabase = Supabase.instance.client;

  final RxList vehicles = [].obs;
  final isLoading = false.obs;
  final isAdding = false.obs;

  @override
  void onInit() {
    super.onInit();
    fetchUserVehicles();
  }

  Future<void> addVehicle({
    required String userId,
    required VehicleModel model,
  }) async {
    isAdding.value = true;

    try {
      // 🔒 Prevent duplicate vehicle
      // final exists = vehicles.any((v) => v.id == model.id);
      // if (exists) {
      //   throw 'Vehicle already added';
      // }

      await supabase.from('vehicles').insert({
        'user_id': userId,
        'vehicle_model_id': model.id,
      });

      vehicles.add(model);
    } catch (e) {
      print(e);
    } finally {
      isAdding.value = false;
    }
  }

  Future<void> fetchUserVehicles() async {
    isLoading.value = true;

    final userId = supabase.auth.currentUser!.id;

    final data = await supabase.from('vehicles').select('''
          id,
          vehicle_models (
            wheel_type,
            brand,
            model,
            connector_type,
            battery_capacity
          )
        ''').eq('user_id', userId);
    try {
      vehicles.assignAll(
        data.map<VehicleModel>(
          (e) => VehicleModel.fromJson(e),
        ),
      );
    } catch (e) {
      print(e);
    }

    isLoading.value = false;
  }

  Future<void> deleteVehicle({
    required String vehicleId,
  }) async {
    try {
      isLoading.value = true;

      final userId = supabase.auth.currentUser?.id;
      if (userId == null) {
        throw 'User not logged in';
      }

      /// Delete only user's own vehicle
      await supabase
          .from('vehicles')
          .delete()
          .eq('id', vehicleId)
          .eq('user_id', userId);

      /// Update local list (important)
      vehicles.removeWhere((v) => v.id == vehicleId);

      Get.snackbar(
        'Vehicle Removed',
        'Vehicle deleted successfully',
      );
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to delete vehicle',
      );
      print(e);
    } finally {
      isLoading.value = false;
    }
  }
}
