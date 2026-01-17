import 'package:flutter/material.dart';

class FakeGPaySuccessScreen extends StatelessWidget {
  final double amount;
  final VoidCallback onDone;

  const FakeGPaySuccessScreen({
    super.key,
    required this.amount,
    required this.onDone,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            /// ✅ Success Icon
            Container(
              height: 96,
              width: 96,
              decoration: BoxDecoration(
                color: const Color(0xFF22C55E).withOpacity(0.12),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.check_rounded,
                color: Color(0xFF16A34A),
                size: 52,
              ),
            ),

            const SizedBox(height: 24),

            /// 📝 Title
            const Text(
              'Payment successful',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w600,
              ),
            ),

            const SizedBox(height: 8),

            /// 💰 Amount
            Text(
              '₹${amount.toStringAsFixed(0)} paid',
              style: const TextStyle(
                fontSize: 16,
                color: Colors.black54,
              ),
            ),

            const SizedBox(height: 6),

            /// 🔒 Reassurance
            const Text(
              'Your transaction was completed securely',
              style: TextStyle(
                fontSize: 13,
                color: Colors.black38,
              ),
            ),

            const SizedBox(height: 40),

            /// 🔘 Done Button
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 40),
              child: SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF2563EB), // premium blue
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(28),
                    ),
                  ),
                  onPressed: () {
                    onDone();
                    Navigator.popUntil(context, (r) => r.isFirst);
                  },
                  child: const Text(
                    'Done',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
