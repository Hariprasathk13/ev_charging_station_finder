import 'package:ev_charging_station_finder/models/vehicle_model.dart';
import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class AuthController extends GetxController {
  final supabase = Supabase.instance.client;

  final isLoading = false.obs;
  final user = Rx<User?>(null);

  @override
  void onInit() {
    user.value = supabase.auth.currentUser;
    supabase.auth.onAuthStateChange.listen((data) {
      user.value = data.session?.user;
    });
    super.onInit();
  }

  Future<void> signUp({
    required String email,
    required String password,
    required String name,
    required String phone,
  }) async {
    try {
      isLoading.value = true;

      final res = await supabase.auth.signUp(
        email: email,
        password: password,
      );

      final uid = res.user!.id;

      await supabase.from('profiles').insert({
        'id': uid,
        'name': name,
        'phone': phone,
      });
    } catch (e) {
      print(e);
      Get.snackbar('Error', e.toString());
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> signIn(String email, String password) async {
    await supabase.auth.signInWithPassword(
      email: email,
      password: password,
    );
  }

  Future<void> logout() async {
    await supabase.auth.signOut();
  }

  Future<void> signUpWithVehicle({
    required String email,
    required String password,
    required String name,
    required String phone,
    required VehicleModel vehicle,
  }) async {
    final res = await supabase.auth.signUp(
      email: email,
      password: password,
    );

    final uid = res.user!.id;

    try {
      // Save profile
      await supabase.from('profiles').insert({
        'id': uid,
        'name': name,
        'phone': phone,
      });

      // Save vehicle relation (ONLY ID)
      await supabase.from('vehicles').insert({
        'user_id': uid,
        'vehicle_model_id': vehicle.id,
      });
    } catch (e) {
      print(e);
    }
  }
}
