import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class DemoPut extends StatefulWidget {
  const DemoPut({super.key});

  @override
  State<DemoPut> createState() => _DemoPutState();
}

class _DemoPutState extends State<DemoPut> {
  TextEditingController name = TextEditingController();
  TextEditingController email = TextEditingController();
  TextEditingController username = TextEditingController();
  String? hasil;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Demo Put")),
      body: ListView(
        padding: EdgeInsets.all(100),
        children: [
          TextField(
            controller: name,
            decoration: InputDecoration(
              border: OutlineInputBorder(),
              label: Text("Name"),
            ),
          ),
          SizedBox(height: 10),
          TextField(
            controller: username,
            decoration: InputDecoration(
              border: OutlineInputBorder(),
              label: Text("Username"),
            ),
          ),
          SizedBox(height: 10),
          TextField(
            controller: email,
            decoration: InputDecoration(
              border: OutlineInputBorder(),
              label: Text("Email"),
            ),
          ),
          SizedBox(height: 10),
          ElevatedButton(
            onPressed: () async {
              var putresponse = await http.put(
                Uri.parse("https://jsonplaceholder.typicode.com/users/1"),
                body: {
                  "name": name.text,
                  "username": username.text,
                  "email": email.text,
                },
              );
              setState(() {
                if (putresponse.statusCode == 200) {
                  hasil = putresponse.body;
                } else {
                  hasil = "error";
                }
              });
              print(putresponse.statusCode);
              print(putresponse.body);
            },
            child: Text("Kirim"),
          ),
          SizedBox(height: 20),
          Text("$hasil"),
        ],
      ),
    );
  }
}
