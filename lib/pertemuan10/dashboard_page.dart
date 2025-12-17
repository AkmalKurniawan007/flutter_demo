import 'package:flutter/material.dart';
import '../../services/storage_service.dart';
import '../../services/api_service.dart';
import 'login_page.dart';

class DashboardPage extends StatefulWidget {
  @override
  _DashboardPageState createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  Map<String, dynamic>? currentUser;
  String? token;
  List<dynamic> allUsers = [];
  bool _isLoadingUsers = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  void _loadData() async {
    // 1. Ambil data diri sendiri dari storage
    final user = await StorageService().getCurrentUser();
    final tok = await StorageService().getToken();

    setState(() {
      currentUser = user;
      token = tok;
    });

    // 2. Coba ambil semua user dari API
    // Note: Jika API tahuaci tidak mengizinkan ambil user lain, list ini akan kosong.
    final users = await ApiService().getAllUsers();

    setState(() {
      allUsers = users;
      _isLoadingUsers = false;
    });
  }

  void _logout() async {
    await StorageService().logout();
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (context) => LoginPage()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Dashboard"),
        actions: [
          IconButton(icon: Icon(Icons.exit_to_app), onPressed: _logout),
        ],
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // KARTU USER LOGIN
            Card(
              color: Colors.blue[100],
              child: Padding(
                padding: EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Welcome, ${currentUser?['name'] ?? 'User'}",
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text("${currentUser?['email']}"),
                    Divider(),
                    Text(
                      "Token Akses:",
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SelectableText(
                      token ?? "-",
                      style: TextStyle(fontSize: 10, color: Colors.grey[800]),
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(height: 20),

            // LIST USER LAIN
            Text(
              "List Semua User (Dari API)",
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 10),

            _isLoadingUsers
                ? Center(child: CircularProgressIndicator())
                : allUsers.isEmpty
                ? Text("Tidak dapat memuat list user (API Restricted/Empty).")
                : ListView.builder(
                    shrinkWrap: true,
                    physics: NeverScrollableScrollPhysics(),
                    itemCount: allUsers.length,
                    itemBuilder: (context, index) {
                      final u = allUsers[index];
                      return Card(
                        child: ListTile(
                          leading: CircleAvatar(
                            child: Text(u['name']?[0] ?? "?"),
                          ),
                          title: Text(u['name'] ?? "No Name"),
                          subtitle: Text(u['email'] ?? "-"),
                        ),
                      );
                    },
                  ),
          ],
        ),
      ),
    );
  }
}
