import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http; // <--- 1. WAJIB ADA INI
import 'dart:convert'; // <--- 2. WAJIB BUAT BACA JSON
import '../../constants/colors.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _formKey = GlobalKey<FormState>();

  // Controller Input
  final _usernameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  // Variable untuk Gender
  String? _selectedGender;
  final List<String> _genders = ['male', 'female', 'other'];

  bool _isObscure = true;
  bool _isLoading = false; // Untuk loading spinner

  // --- FUNGSI REGISTER KE DATABASE ---
  Future<void> _register() async {
    if (_formKey.currentState!.validate()) {
      setState(() {
        _isLoading = true; // Mulai loading
      });

      // !!! PENTING: ATUR URL DI SINI !!!
      // Jika pakai EMULATOR Android: gunakan 10.0.2.2
      // Jika pakai HP ASLI: ganti dengan IP Laptop (misal 192.168.1.x)
      // Pastikan nama file PHP sesuai dengan yang di folder htdocs/sweepir_api/
      // GANTI MENJADI INI:
      // Copy-paste URL dari browser tadi ke sini:
      String url = "http://localhost/swipeer_api/register.php";

      try {
        final response = await http.post(
          Uri.parse(url),
          body: {
            // Kiri: Nama variable di PHP ($_POST['username'])
            // Kanan: Data dari Text Controller Flutter
            "username": _usernameController.text,
            "email": _emailController.text,
            "password": _passwordController.text,
            "gender": _selectedGender ?? 'other',
          },
        );

        // Cek Respon Server
        if (response.statusCode == 200) {
          var data = jsonDecode(response.body);
          print("Respon Server: $data"); // Cek di Debug Console

          if (data['status'] == 'success' || data['message'] == 'success') {
            // SUKSES
            if (!mounted) return;
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Berhasil Daftar! Silakan Login.')),
            );
            Navigator.pop(context); // Kembali ke Login
          } else {
            // GAGAL DARI SERVER (Misal email sudah ada)
            if (!mounted) return;
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Gagal: ${data['message']}')),
            );
          }
        } else {
          throw Exception('Error Server: ${response.statusCode}');
        }
      } catch (e) {
        // ERROR KONEKSI (XAMPP mati, URL salah, internet mati)
        print("Errornya: $e");
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal Konek Server. Cek XAMPP/IP.')),
        );
      } finally {
        setState(() {
          _isLoading = false; // Stop loading
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.textDark),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Center(
          child: SingleChildScrollView(
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    "Buat Akun Baru",
                    textAlign: TextAlign.center,
                    style: GoogleFonts.poppins(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    "Lengkapi data diri Anda sesuai database",
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.grey[600]),
                  ),
                  const SizedBox(height: 30),

                  // --- 1. USERNAME ---
                  TextFormField(
                    controller: _usernameController,
                    decoration: InputDecoration(
                      labelText: "Username",
                      hintText: "Hanya huruf (a-z)",
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      prefixIcon: const Icon(Icons.person_outline),
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) return 'Wajib diisi';
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),

                  // --- 2. EMAIL ---
                  TextFormField(
                    controller: _emailController,
                    keyboardType: TextInputType.emailAddress,
                    decoration: InputDecoration(
                      labelText: "Email",
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      prefixIcon: const Icon(Icons.email_outlined),
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) return 'Wajib diisi';
                      if (!value.contains('@')) return 'Email tidak valid';
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),

                  // --- 3. PASSWORD ---
                  TextFormField(
                    controller: _passwordController,
                    obscureText: _isObscure,
                    decoration: InputDecoration(
                      labelText: "Password",
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      prefixIcon: const Icon(Icons.lock_outline),
                      suffixIcon: IconButton(
                        icon: Icon(
                          _isObscure ? Icons.visibility : Icons.visibility_off,
                        ),
                        onPressed: () =>
                            setState(() => _isObscure = !_isObscure),
                      ),
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) return 'Wajib diisi';
                      if (value.length < 6) return 'Minimal 6 karakter';
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),

                  // --- 4. GENDER ---
                  DropdownButtonFormField<String>(
                    isExpanded: true, // <--- TAMBAHKAN BARIS INI (PENTING!)
                    initialValue: _selectedGender,
                    decoration: InputDecoration(
                      labelText: "Gender",
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      prefixIcon: const Icon(Icons.wc),
                    ),
                    items: _genders.map((String gender) {
                      return DropdownMenuItem<String>(
                        value: gender,
                        child: Text(gender),
                      );
                    }).toList(),
                    onChanged: (String? newValue) {
                      setState(() {
                        _selectedGender = newValue;
                      });
                    },
                    validator: (value) =>
                        value == null ? 'Pilih gender Anda' : null,
                  ),
                  const SizedBox(height: 30),

                  // --- BUTTON REGISTER ---
                  ElevatedButton(
                    onPressed: _isLoading
                        ? null
                        : _register, // Disable saat loading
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
                            "Daftar Akun",
                            style: TextStyle(color: Colors.white, fontSize: 16),
                          ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
