import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/auth_controller.dart';
import 'register_screen.dart';

class LoginScreen extends StatelessWidget {
  LoginScreen({super.key});

  final emailCtrl = TextEditingController();
  final passCtrl = TextEditingController();
  final auth = Get.find<AuthController>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Login')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: emailCtrl,
              decoration: const InputDecoration(labelText: 'Email'),
            ),
            TextField(
              controller: passCtrl,
              decoration: const InputDecoration(labelText: 'Password'),
              obscureText: true,
            ),
            const SizedBox(height: 20),

            Obx(() => ElevatedButton(
              onPressed: auth.isLoading.value
                  ? null
                  : () {
                      auth.signIn(
                        emailCtrl.text.trim(),
                        passCtrl.text.trim(),
                      );
                    },
              child: auth.isLoading.value
                  ? const CircularProgressIndicator()
                  : const Text('Login'),
            )),

            TextButton(
              onPressed: () => Get.to(RegisterScreen()),
              child: const Text('Create account'),
            )
          ],
        ),
      ),
    );
  }
}
