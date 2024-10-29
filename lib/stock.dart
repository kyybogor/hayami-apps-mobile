import 'package:flutter/material.dart';
import 'package:hayami_apps/login_screen.dart';
import 'package:hayami_apps/main.dart';
import 'package:shared_preferences/shared_preferences.dart';

class Stock extends StatefulWidget {
  const Stock({super.key});

  @override
  State<Stock> createState() => _StockState();
}

class _StockState extends State<Stock> {
  String? _id_user, _grup;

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
  void initState() {
    _loadUserData();
    // TODO: implement initState
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        // backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: Text("Stock"),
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
                                context, "/check_stock_location");
                          },
                          child: Text('Check', style: TextStyle(fontSize: 22)),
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
                                context, "/move_stock_location");
                          },
                          child: Text('Move', style: TextStyle(fontSize: 22)),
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
