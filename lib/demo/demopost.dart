import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class DemoPost extends StatefulWidget {
  const DemoPost({super.key});

  @override
  State<DemoPost> createState() => _DemoPostState();
}

class _DemoPostState extends State<DemoPost> {
  TextEditingController name = TextEditingController();
  TextEditingController email = TextEditingController();
  TextEditingController username = TextEditingController();
  String? hasil;
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Demo Post")),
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
              var postresponse = await http.post(
                Uri.parse("https://jsonplaceholder.typicode.com/users/1/posts"),
                body: {
                  "name": name.text,
                  "username": username.text,
                  "email": email.text,
                },
              );
              setState(() {
                if (postresponse.statusCode == 201) {
                  hasil = postresponse.body;
                } else {
                  hasil = "error";
                }
              });
              print(postresponse.statusCode);
              print(postresponse.body);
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
