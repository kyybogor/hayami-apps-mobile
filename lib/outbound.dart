import 'package:flutter/material.dart';
import 'package:hayami_apps/login_screen.dart';
import 'package:hayami_apps/main.dart';
import 'package:shared_preferences/shared_preferences.dart';

class Outbound extends StatefulWidget {
  const Outbound({super.key});

  @override
  State<Outbound> createState() => _OutboundState();
}

class _OutboundState extends State<Outbound> {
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
        // automaticallyImplyLeading:
        //     false, // Menyembunyikan tombol kembali default
        // backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: Text("Outbound"),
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
                            Navigator.pushNamed(
                                context, "/outbound_pick_todo_list");
                          },
                          child: Text('Pick Order',
                              style: TextStyle(fontSize: 22)),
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
                            Navigator.pushNamed(
                                context, "/outbound_last_check");
                          },
                          child: Text('Check Order',
                              style: TextStyle(fontSize: 22)),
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
                  ),
                  const SizedBox(height: 16.0),
                  // Row(
                  //   children: [
                  //     Expanded(
                  //       child: ElevatedButton(
                  //         onPressed: () {
                  //           Navigator.pushNamed(
                  //               context, "/test_sqlite");
                  //         },
                  //         child: Text('Test SQLite', style: TextStyle(fontSize: 22)),
                  //         style: ElevatedButton.styleFrom(
                  //             shape: RoundedRectangleBorder(
                  //               borderRadius: BorderRadius
                  //                   .zero, // Membuat tombol berbentuk kotak
                  //             ),
                  //             foregroundColor: Colors.black,
                  //             backgroundColor: Colors.yellow, // Text color
                  //             minimumSize: Size(100, 80)),
                  //       ),
                  //     ),
                  //   ],
                  // ),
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
