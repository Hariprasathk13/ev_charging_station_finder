import 'package:flutter/material.dart';

class PaymentRedirectScreen extends StatefulWidget {
  final double amount;
  final VoidCallback onContinue;

  const PaymentRedirectScreen({
    super.key,
    required this.amount,
    required this.onContinue,
  });

  @override
  State<PaymentRedirectScreen> createState() => _PaymentRedirectScreenState();
}

class _PaymentRedirectScreenState extends State<PaymentRedirectScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat();

    /// Simulate redirect delay
    Future.delayed(const Duration(seconds: 2), () {
      widget.onContinue();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              /// 🔄 Animated loader
              RotationTransition(
                turns: Tween(begin: 0.0, end: 1.0).animate(_controller),
                child: Container(
                  height: 64,
                  width: 64,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: const Color(0xFF2563EB),
                      width: 3,
                    ),
                  ),
                  child: const Center(
                    child: Icon(
                      Icons.lock_outline,
                      color: Color(0xFF2563EB),
                      size: 28,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 32),

              /// 📝 Primary text
              const Text(
                'Taking you to payment gateway',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
              ),

              const SizedBox(height: 8),

              /// 🧠 Secondary reassurance
              const Text(
                'Please wait while we securely redirect you',
                style: TextStyle(
                  color: Colors.black54,
                  fontSize: 14,
                ),
              ),

              const SizedBox(height: 24),

              /// 💰 Amount (Trust cue)
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.04),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Text(
                  'Amount: ₹${widget.amount.toStringAsFixed(0)}',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
