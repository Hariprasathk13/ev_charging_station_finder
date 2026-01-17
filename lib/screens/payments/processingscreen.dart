import 'dart:async';
import 'package:ev_charging_station_finder/screens/payments/successcreen.dart';
import 'package:flutter/material.dart';

class FakeGPayProcessingScreen extends StatefulWidget {
  final double amount;
  final VoidCallback onSuccess;

  const FakeGPayProcessingScreen({
    super.key,
    required this.amount,
    required this.onSuccess,
  });

  @override
  State<FakeGPayProcessingScreen> createState() =>
      _FakeGPayProcessingScreenState();
}

class _FakeGPayProcessingScreenState
    extends State<FakeGPayProcessingScreen> {
  @override
  void initState() {
    super.initState();

    /// Simulate payment delay
    Timer(const Duration(seconds: 2), () {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => FakeGPaySuccessScreen(
            amount: widget.amount,
            onDone: widget.onSuccess,
          ),
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: const [
            CircularProgressIndicator(color: Colors.blue),
            SizedBox(height: 20),
            Text(
              'Processing payment...',
              style: TextStyle(fontSize: 16),
            ),
          ],
        ),
      ),
    );
  }
}
