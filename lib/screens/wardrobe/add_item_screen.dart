import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:http/http.dart' as http;
import '../../constants/colors.dart';

class AddItemScreen extends StatefulWidget {
  const AddItemScreen({super.key});

  @override
  State<AddItemScreen> createState() => _AddItemScreenState();
}

class _AddItemScreenState extends State<AddItemScreen> {
  File? _selectedImage;
  final _picker = ImagePicker();
  final _nameController = TextEditingController();
  bool _isLoading = false;

  // ID User sementara (Nanti bisa diambil dari Login Session)
  final String userId = "3";

  // --- FUNGSI AMBIL GAMBAR ---
  Future<void> _pickImage(ImageSource source) async {
    final pickedFile = await _picker.pickImage(source: source);

    if (pickedFile != null) {
      setState(() {
        _selectedImage = File(pickedFile.path);
      });
      // Di sini nanti bisa ditambahkan logika panggil API Remove Background
      // _removeBackground(_selectedImage!);
    }
  }

  // --- FUNGSI KIRIM KE DATABASE (VIA API PHP) ---
  Future<void> _uploadItem() async {
    if (_selectedImage == null || _nameController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Harap lengkapi foto dan nama item!")),
      );
      return;
    }

    setState(() => _isLoading = true);

    // Ganti IP ini dengan IP Laptop kamu (jangan pakai localhost untuk emulator)
    // Contoh: 192.168.1.x
    String uploadUrl = "http://192.168.101.77/swipeer_api/upload_wardrobe.php";

    try {
      var request = http.MultipartRequest('POST', Uri.parse(uploadUrl));

      // Kirim Data Text
      request.fields['user_id'] = userId;
      request.fields['item_name'] = _nameController.text;

      // Kirim File Gambar
      request.files.add(
        await http.MultipartFile.fromPath('image', _selectedImage!.path),
      );

      var response = await request.send();

      if (response.statusCode == 200) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Berhasil disimpan ke Lemari!")),
        );
        Navigator.pop(context); // Kembali ke halaman sebelumnya
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Gagal mengupload gambar.")),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Error: $e")));
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text("Tambah Item Baru"),
        backgroundColor: AppColors.background,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // --- 1. AREA FOTO ---
            GestureDetector(
              onTap: () {
                _showPickerOptions(context);
              },
              child: Container(
                height: 300,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: Colors.grey.shade300),
                  image: _selectedImage != null
                      ? DecorationImage(
                          image: FileImage(_selectedImage!),
                          fit: BoxFit.contain,
                        )
                      : null,
                ),
                child: _selectedImage == null
                    ? Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.add_a_photo,
                            size: 50,
                            color: AppColors.accent.withOpacity(0.5),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            "Tap untuk ambil foto",
                            style: TextStyle(color: Colors.grey[600]),
                          ),
                        ],
                      )
                    : null,
              ),
            ),

            const SizedBox(height: 10),
            // Info Background Removal
            if (_selectedImage != null)
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.auto_fix_high, size: 16, color: AppColors.accent),
                  const SizedBox(width: 5),
                  Text(
                    "Auto-Remove Background aktif",
                    style: TextStyle(
                      fontSize: 12,
                      color: AppColors.accent,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ],
              ),

            const SizedBox(height: 30),

            // --- 2. FORM INPUT ---
            TextFormField(
              controller: _nameController,
              decoration: InputDecoration(
                labelText: "Nama Item (Mis: Kemeja Putih)",
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                filled: true,
                fillColor: Colors.white,
              ),
            ),
            const SizedBox(height: 20),

            // --- 3. TOMBOL SIMPAN ---
            ElevatedButton(
              onPressed: _isLoading ? null : _uploadItem,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.accent,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: _isLoading
                  ? const CircularProgressIndicator(color: Colors.white)
                  : const Text(
                      "Simpan ke Lemari",
                      style: TextStyle(color: Colors.white, fontSize: 16),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  // Modal Pop-up pilih Kamera/Galeri
  void _showPickerOptions(BuildContext context) {
    showModalBottomSheet(
      context: context,
      builder: (BuildContext context) {
        return SafeArea(
          child: Wrap(
            children: <Widget>[
              ListTile(
                leading: const Icon(Icons.photo_library),
                title: const Text('Ambil dari Galeri'),
                onTap: () {
                  _pickImage(ImageSource.gallery);
                  Navigator.of(context).pop();
                },
              ),
              ListTile(
                leading: const Icon(Icons.photo_camera),
                title: const Text('Gunakan Kamera'),
                onTap: () {
                  _pickImage(ImageSource.camera);
                  Navigator.of(context).pop();
                },
              ),
            ],
          ),
        );
      },
    );
  }
}
