import 'package:flutter/material.dart';
import '../../constants/colors.dart'; // Garis kuning akan hilang karena kita pakai di bawah

class SkinScanScreen extends StatelessWidget {
  const SkinScanScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Scan Warna Kulit")),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // SEKARANG KITA PAKAI AppColors.accent DISINI:
            const Icon(Icons.face, size: 100, color: AppColors.accent),

            const SizedBox(height: 20),
            const Text("Fitur Deteksi Skin Tone"),
            const SizedBox(height: 20),

            ElevatedButton(
              onPressed: () {},
              style: ElevatedButton.styleFrom(
                // KITA PAKAI AppColors.primary DISINI:
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white, // Warna teks putih
              ),
              child: const Text("Mulai Kamera Wajah"),
            ),
          ],
        ),
      ),
    );
  }
}
