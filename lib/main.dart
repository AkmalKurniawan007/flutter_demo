import 'package:flutter/material.dart';
import 'pertemuan10/login_page.dart';
import 'pertemuan10/dashboard_page.dart';
import 'services/storage_service.dart';

void main() {
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: CheckSessionPage(),
    );
  }
}

class CheckSessionPage extends StatefulWidget {
  @override
  _CheckSessionPageState createState() => _CheckSessionPageState();
}

class _CheckSessionPageState extends State<CheckSessionPage> {
  @override
  void initState() {
    super.initState();
    _check();
  }

  void _check() async {
    // Delay agar splash screen tidak terlalu cepat hilang
    await Future.delayed(Duration(seconds: 2));

    final token = await StorageService().getToken();
    if (token != null) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => DashboardPage()),
      );
    } else {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => LoginPage()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(body: Center(child: CircularProgressIndicator()));
  }
}
