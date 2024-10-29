import 'package:flutter/material.dart';
import 'package:hayami_apps/inbound_list.dart';
import 'package:hayami_apps/login_screen.dart';
import 'package:hayami_apps/main.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ExpenseTypeAdd extends StatefulWidget {
  // const ExpenseTypeAdd({super.key, required this.user, required this.grup});
  const ExpenseTypeAdd({super.key});

  // final String user, grup;
  // const ExpenseTypeAdd(user,{super.key});

  @override
  State<ExpenseTypeAdd> createState() => _ExpenseTypeAddState();
}

// void _logout(BuildContext context) {
//   // Implementasikan logika logout Anda di sini, misalnya membersihkan sesi
//   // Anda mungkin ingin menghapus token atau status pengguna dari penyimpanan lokal
//   // Setelah itu, navigasikan pengguna kembali ke layar login

//   Navigator.pushReplacementNamed(context, '/login');
// }

class _ExpenseTypeAddState extends State<ExpenseTypeAdd> {
  String? _id_user, _grup;

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    setState(() {
      _id_user = prefs.getString('id_user');
      _grup = prefs.getString('grup');
    });
  }

  Future<void> _logout() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => LoginScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        // backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: Text("Add Expense"),
        actions: <Widget>[
          IconButton(
            icon: Icon(Icons.logout),
            onPressed: () {
              _logout();
            },
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Stack(
          children: [
            Container(
                child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () {
                            Navigator.pushNamed(context, "/Bensin");
                          },
                          child: Text('Bensin', style: TextStyle(fontSize: 16)),
                          style: ElevatedButton.styleFrom(
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius
                                    .zero, // Membuat tombol berbentuk kotak
                              ),
                              foregroundColor: Colors.black,
                              backgroundColor: Colors.yellow, // Text color
                              minimumSize: Size(100, 80)),
                        ),
                      ),
                      SizedBox(width: 16),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () {
                            Navigator.pushNamed(context, "/Toll");
                          },
                          child: Text('Toll', style: TextStyle(fontSize: 16)),
                          style: ElevatedButton.styleFrom(
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius
                                    .zero, // Membuat tombol berbentuk kotak
                              ),
                              foregroundColor: Colors.black,
                              backgroundColor: Colors.yellow,
                              minimumSize: Size(100, 80)),
                        ),
                      ),
                      SizedBox(width: 16),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () {
                            Navigator.pushNamed(context, "/Service");
                          },
                          child:
                              Text('Service', style: TextStyle(fontSize: 16)),
                          style: ElevatedButton.styleFrom(
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius
                                    .zero, // Membuat tombol berbentuk kotak
                              ),
                              foregroundColor: Colors.black,
                              backgroundColor: Colors.yellow,
                              minimumSize: Size(100, 80)),
                        ),
                      ),
                    ],
                  )
                ],
              ),
            )),
            Positioned(
              top: 5,
              right: 5,
              child: Container(
                padding: EdgeInsets.all(10),
                child: Text(
                  'ID: $_id_user',
                  style: TextStyle(fontSize: 18),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
