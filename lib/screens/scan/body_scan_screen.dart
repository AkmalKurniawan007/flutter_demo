import 'package:flutter/material.dart';
import '../../constants/colors.dart';

class BodyScanScreen extends StatelessWidget {
  const BodyScanScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Scan Bentuk Tubuh")),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.accessibility_new, size: 100, color: AppColors.accent),
            const SizedBox(height: 20),
            const Text("Fitur Deteksi Bentuk Tubuh"),
            const SizedBox(height: 20),
            ElevatedButton(onPressed: () {}, child: const Text("Mulai Kamera")),
          ],
        ),
      ),
    );
  }
}
