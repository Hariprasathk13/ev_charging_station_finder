import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class UserVehicleController extends GetxController {
  final supabase = Supabase.instance.client;

  final vehicles = [].obs;
  final isLoading = false.obs;
 
@override
  void onInit() {
    super.onInit();
    fetchUserVehicles();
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
 

    vehicles.value = data;
    isLoading.value = false;
  }
}
