import 'package:flutter/material.dart';
import 'package:http/http.dart' as http; // Wajib import
import 'dart:convert';
import 'package:intl/intl.dart'; // Wajib import untuk format Rupiah
import 'package:shared_preferences/shared_preferences.dart'; // Wajib import

import '../../constants/colors.dart'; // Pastikan file colors.dart ada

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  // Variabel Data
  List<dynamic> _catalogList = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchCatalog();
  }

  // --- 1. AMBIL DATA DARI DATABASE ---
  Future<void> _fetchCatalog() async {
    try {
      // Ganti localhost dengan 10.0.2.2 jika pakai Emulator Android,
      // atau IP Laptop jika pakai HP Fisik.
      // Karena kamu pakai Chrome Laptop, pakai localhost aman.
      final response = await http.get(
        Uri.parse("http://localhost/swipeer_api/get_catalog.php"),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['status'] == 'success') {
          setState(() {
            _catalogList = data['data'];
            _isLoading = false;
          });
        }
      }
    } catch (e) {
      print("Error ambil data: $e");
      setState(() => _isLoading = false);
    }
  }

  // --- 2. SIMPAN KE LEMARI (VERSI PERBAIKAN) ---
  Future<void> _saveToWardrobe(Map<String, dynamic> item) async {
    // Debug Print: Cek apakah fungsi terpanggil
    print("--------------------------------");
    print("🖱️ KLIK: Mencoba menyimpan ${item['item_name']}");

    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String userId = prefs.getString('user_id') ?? "1";

      String url = "http://localhost/swipeer_api/save_wardrobe.php";

      final response = await http.post(
        Uri.parse(url),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "user_id": userId,
          "catalog_item_id": item['catalog_item_id'],
          "item_name": item['item_name'],
          "image_url": item['image_url'],
        }),
      );

      print("📤 Status Server: ${response.statusCode}");
      print("📩 Balasan Server: ${response.body}");

      final result = jsonDecode(response.body);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(result['message'] ?? "Proses selesai"),
            backgroundColor: result['status'] == 'success'
                ? Colors.green
                : Colors.red,
            duration: const Duration(seconds: 1),
          ),
        );
      }
    } catch (e) {
      print("❌ ERROR: $e");
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Gagal koneksi: $e"),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  // Helper Format Rupiah
  String formatRupiah(var price) {
    try {
      final currencyFormatter = NumberFormat.currency(
        locale: 'id_ID',
        symbol: 'Rp ',
        decimalDigits: 0,
      );
      return currencyFormatter.format(int.parse(price.toString()));
    } catch (e) {
      return "Rp $price";
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _fetchCatalog,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // HEADER
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Row(
                          children: [
                            Icon(Icons.wb_sunny_rounded, color: Colors.orange),
                            SizedBox(width: 8),
                            Text(
                              "Sunny 30°C",
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                        Text(
                          "Jakarta, ID",
                          style: TextStyle(
                            color: Colors.grey[600],
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(Icons.notifications_outlined),
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                // SEARCH BAR
                Row(
                  children: [
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Row(
                          children: [
                            Icon(Icons.search, color: Colors.grey[400]),
                            const SizedBox(width: 10),
                            Text(
                              "Cari outfit sempurna...",
                              style: TextStyle(color: Colors.grey[400]),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.accent,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Icon(Icons.tune, color: Colors.white),
                    ),
                  ],
                ),
                const SizedBox(height: 30),

                // MENU SCAN
                const Text(
                  "Analisis Tubuh & Kulit",
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    _buildScanOption(
                      context,
                      title: "Scan Body",
                      icon: Icons.accessibility_new,
                      color: const Color(0xFFFFE0B2),
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const BodyScanScreen(),
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    _buildScanOption(
                      context,
                      title: "Scan Skin",
                      icon: Icons.face,
                      color: const Color(0xFFD7CCC8),
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const SkinScanScreen(),
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    _buildScanOption(
                      context,
                      title: "Lemari Saya",
                      icon: Icons.door_sliding_outlined,
                      color: Colors.grey[200]!,
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const AddItemScreen(),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 30),

                // REKOMENDASI (GRID)
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      "Rekomendasi Untukmu",
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      "See all",
                      style: TextStyle(
                        color: AppColors.accent,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                _isLoading
                    ? const Center(
                        child: Padding(
                          padding: EdgeInsets.all(20),
                          child: CircularProgressIndicator(),
                        ),
                      )
                    : _catalogList.isEmpty
                    ? const Center(child: Text("Belum ada data katalog."))
                    : GridView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 2,
                              childAspectRatio: 0.70,
                              crossAxisSpacing: 16,
                              mainAxisSpacing: 16,
                            ),
                        itemCount: _catalogList.length,
                        itemBuilder: (context, index) {
                          return _buildOutfitCard(_catalogList[index]);
                        },
                      ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // --- WIDGET TOMBOL SCAN ---
  Widget _buildScanOption(
    BuildContext context, {
    required String title,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 20),
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            children: [
              Icon(icon, size: 30, color: Colors.black54),
              const SizedBox(height: 8),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // --- WIDGET KARTU BAJU (FIXED BUTTON) ---
  Widget _buildOutfitCard(Map<String, dynamic> item) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            blurRadius: 5,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 1. Bagian Gambar & Tombol
          Expanded(
            child: Stack(
              children: [
                // Gambar (Layer Bawah)
                Positioned.fill(
                  child: ClipRRect(
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(20),
                    ),
                    child: Image.network(
                      item['image_url'],
                      fit: BoxFit.cover,
                      errorBuilder: (ctx, err, stack) => const Center(
                        child: Icon(Icons.broken_image, color: Colors.grey),
                      ),
                    ),
                  ),
                ),

                // Tombol Simpan (Layer Paling Atas)
                // Kita pakai Positioned + Material + InkWell supaya sensitifitas kliknya bagus
                Positioned(
                  top: 8,
                  right: 8,
                  child: Material(
                    color: Colors
                        .transparent, // Transparan biar bulatnya ikut Container
                    child: InkWell(
                      onTap: () {
                        // Panggil Fungsi Simpan
                        _saveToWardrobe(item);
                      },
                      borderRadius: BorderRadius.circular(
                        50,
                      ), // Efek riak bulat
                      child: Container(
                        padding: const EdgeInsets.all(
                          8,
                        ), // Area sentuh diperbesar
                        decoration: const BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(color: Colors.black12, blurRadius: 4),
                          ],
                        ),
                        child: const Icon(
                          Icons.bookmark_border,
                          size: 20,
                          color: AppColors.accent,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          // 2. Bagian Teks
          Padding(
            padding: const EdgeInsets.all(10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item['item_name'],
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  formatRupiah(item['price']),
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.accent,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Icon(Icons.star, size: 10, color: Colors.yellow[700]),
                    const SizedBox(width: 2),
                    Text(
                      item['brand'] ?? "Brand",
                      style: const TextStyle(fontSize: 10, color: Colors.grey),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// --- DUMMY CLASS (Supaya tidak error merah) ---
// Nanti bisa kamu ganti dengan import file aslinya kalau sudah siap.

class BodyScanScreen extends StatelessWidget {
  const BodyScanScreen({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Scan Body")),
      body: const Center(child: Text("Halaman Scan Body")),
    );
  }
}

class SkinScanScreen extends StatelessWidget {
  const SkinScanScreen({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Scan Skin")),
      body: const Center(child: Text("Halaman Scan Skin")),
    );
  }
}

class AddItemScreen extends StatelessWidget {
  const AddItemScreen({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Lemari Saya")),
      body: const Center(
        child: Text("Halaman Lemari (Hubungkan ke WardrobeScreen)"),
      ),
    );
  }
}
