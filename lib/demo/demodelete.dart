import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class DemoDelete extends StatefulWidget {
  const DemoDelete({super.key});

  @override
  State<DemoDelete> createState() => _DemoDeleteState();
}

class _DemoDeleteState extends State<DemoDelete> {
  String? hasil;
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Demo Delete")),
      body: Center(
        child: Column(
          children: [
            ElevatedButton(
              onPressed: () async {
                var deleterespone = await http.delete(
                  Uri.parse('https://jsonplaceholder.typicode.com/users/1'),
                );
                if (deleterespone.statusCode == 200) {
                  hasil = "Berhasil Menghapus ID 1";
                } else {
                  hasil = "Gagal Menghapus ID 1 ";
                }
              },
              child: Text("Delete"),
            ),
            SizedBox(height: 20),
            Text("Hasil : $hasil"),
          ],
        ),
      ),
    );
  }
}
