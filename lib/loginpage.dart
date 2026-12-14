//loginpage.dart

import 'dart:convert';
import 'package:http/http.dart' as http;

Future loginUser(String id_user, String password) async {
  final response = await http.post(
    Uri.parse('https://hayami.id/apps/erp/api-hayami/login.php'),
    body: {
      'id_user': id_user,
      'password': password,
    },
  );
  print(response.body);

  if (response.statusCode == 200) {
    print("output_json : " + response.body);
    return jsonDecode(response.body);
    // final data = jsonDecode(response.body);
    // if (data['pesan'].toString() == 'Sukses') {
    //   print(data.toString());
    //   return data.toString();
    //   // return jsonDecode(response.body)
    // } else {
    //   return 'Error';
    // }
  } else {
    throw Exception('Failed to connect to server');
  }
}