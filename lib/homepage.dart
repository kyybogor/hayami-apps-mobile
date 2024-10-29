import 'package:flutter/material.dart';
import 'package:hayami_apps/inbound_list.dart';
import 'package:hayami_apps/login_screen.dart';
import 'package:hayami_apps/main.dart';
import 'package:shared_preferences/shared_preferences.dart';

class Home extends StatefulWidget {
  // const Home({super.key, required this.user, required this.grup});
  const Home({super.key});

  // final String user, grup;
  // const Home(user,{super.key});

  @override
  State<Home> createState() => _HomeState();
}

// void _logout(BuildContext context) {
//   // Implementasikan logika logout Anda di sini, misalnya membersihkan sesi
//   // Anda mungkin ingin menghapus token atau status pengguna dari penyimpanan lokal
//   // Setelah itu, navigasikan pengguna kembali ke layar login

//   Navigator.pushReplacementNamed(context, '/login');
// }

class _HomeState extends State<Home> {
  String? _id_user, _grup, _id_supir;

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
        title: Text("Home"),
        actions: <Widget>[
          IconButton(
            icon: Icon(Icons.logout),
            onPressed: () {
              _logout();
            },
          ),
        ],
      ),
      // body: Padding(
      //   padding: const EdgeInsets.all(10.0),
      //   child: Column(
      //     mainAxisAlignment: MainAxisAlignment.center,
      //     children: [
      //       Row(
      //         mainAxisAlignment: MainAxisAlignment.end,
      //         children: <Widget>[
      //           Text(
      //             'ID: $_id_user',
      //             style: TextStyle(fontSize: 18),
      //           ),
      //           // Text(
      //           //   'Grup: $_grup',
      //           //   //  style: TextStyle(fontSize: 24),
      //           // ),
      //         ],
      //       ),
      //       const SizedBox(height: 16.0),
      //       (_grup == 'gudang' || _grup == "super")
      //           ? Row(
      //               children: [
      //                 Expanded(
      //                   child: ElevatedButton(
      //                     onPressed: () {
      //                       Navigator.pushNamed(
      //                           context, "/inbound_todo_list");
      //                     },
      //                     child: Row(
      //                       mainAxisAlignment: MainAxisAlignment.center,
      //                       children: [
      //                         Icon(Icons.input), // Ikon yang ditambahkan
      //                         SizedBox(
      //                             width: 10), // Jarak antara ikon dan teks
      //                         Text(
      //                           'Inbound',
      //                           style: TextStyle(fontSize: 22),
      //                         ),
      //                       ],
      //                     ),
      //                     style: ElevatedButton.styleFrom(
      //                         shape: RoundedRectangleBorder(
      //                           borderRadius: BorderRadius
      //                               .zero, // Membuat tombol berbentuk kotak
      //                         ),
      //                         foregroundColor: Colors.black,
      //                         backgroundColor: Colors.yellow, // Text color
      //                         minimumSize: Size(100, 80)),
      //                   ),
      //                 ),
      //                 SizedBox(width: 9),
      //                 Expanded(
      //                   child: ElevatedButton(
      //                     onPressed: () {
      //                       Navigator.pushNamed(context, "/outbound");
      //                     },
      //                     child: Row(
      //                       mainAxisAlignment: MainAxisAlignment.center,
      //                       children: [
      //                         Icon(Icons.outbond), // Ikon yang ditambahkan
      //                         SizedBox(
      //                             width: 10), // Jarak antara ikon dan teks
      //                         Text('Outbound',
      //                             style: TextStyle(fontSize: 22)),
      //                       ],
      //                     ),
      //                     style: ElevatedButton.styleFrom(
      //                         shape: RoundedRectangleBorder(
      //                           borderRadius: BorderRadius
      //                               .zero, // Membuat tombol berbentuk kotak
      //                         ),
      //                         foregroundColor: Colors.black,
      //                         backgroundColor: Colors.yellow,
      //                         minimumSize: Size(100, 80)),
      //                   ),
      //                 ),
      //               ],
      //             )
      //           : Text(""),

      //       SizedBox(height: 16),
      //       (_grup == 'gudang' || _grup == "super")
      //           ? Row(
      //               children: [
      //                 Expanded(
      //                   child: ElevatedButton(
      //                     onPressed: () {
      //                       Navigator.pushNamed(context, "/stock");
      //                     },
      //                     child: Row(
      //                       mainAxisAlignment: MainAxisAlignment.center,
      //                       children: [
      //                         Text('Stock', style: TextStyle(fontSize: 22)),
      //                       ],
      //                     ),
      //                     style: ElevatedButton.styleFrom(
      //                         shape: RoundedRectangleBorder(
      //                           borderRadius: BorderRadius
      //                               .zero, // Membuat tombol berbentuk kotak
      //                         ),
      //                         foregroundColor: Colors.black,
      //                         backgroundColor: Colors.yellow,
      //                         minimumSize: Size(100, 80)),
      //                   ),
      //                 ),
      //                 SizedBox(width: 16),
      //                 Expanded(child: Text("")),
      //               ],
      //             )
      //           : Text(""),
      //       // Row(
      //       //   children: [
      //       //     Expanded(
      //       //       child: ElevatedButton(
      //       //         onPressed: () {
      //       //           Navigator.pushNamed(context, "/stock");
      //       //         },
      //       //         child: Text('Stock'),
      //       //         style: ElevatedButton.styleFrom(
      //       //           foregroundColor: Colors.black,
      //       //           backgroundColor: Colors.yellow,
      //       //         ),
      //       //       ),
      //       //     ),
      //       //     SizedBox(width: 16),
      //       //     Expanded(
      //       //       child: ElevatedButton(
      //       //         onPressed: () {
      //       //           Navigator.pushNamed(context, "/delivery_status_list");
      //       //         },
      //       //         child: Text('Delivery'),
      //       //         style: ElevatedButton.styleFrom(
      //       //           foregroundColor: Colors.black,
      //       //           backgroundColor: Colors.yellow,
      //       //         ),
      //       //       ),
      //       //     ),
      //       //   ],
      //       // ),

      //       const SizedBox(height: 16.0),
      //       (_grup == 'supir' || _grup == "super")
      //           ? Row(
      //               children: [
      //                 Expanded(
      //                   child: ElevatedButton(
      //                     onPressed: () {
      //                       Navigator.pushNamed(
      //                           context, "/delivery_status_list");
      //                     },
      //                     child: Text('Delivery',
      //                         style: TextStyle(fontSize: 22)),
      //                     style: ElevatedButton.styleFrom(
      //                         shape: RoundedRectangleBorder(
      //                           borderRadius: BorderRadius
      //                               .zero, // Membuat tombol berbentuk kotak
      //                         ),
      //                         foregroundColor: Colors.black,
      //                         backgroundColor: Colors.yellow, // Text color
      //                         minimumSize: Size(100, 80)),
      //                   ),
      //                 ),
      //                 SizedBox(width: 16),
      //                 Expanded(
      //                   child: ElevatedButton(
      //                     onPressed: () {
      //                       Navigator.pushNamed(context, "/expense_menu");
      //                     },
      //                     child:
      //                         Text('Expense', style: TextStyle(fontSize: 22)),
      //                     style: ElevatedButton.styleFrom(
      //                         shape: RoundedRectangleBorder(
      //                           borderRadius: BorderRadius
      //                               .zero, // Membuat tombol berbentuk kotak
      //                         ),
      //                         foregroundColor: Colors.black,
      //                         backgroundColor: Colors.yellow,
      //                         minimumSize: Size(100, 80)),
      //                   ),
      //                 ),
      //               ],
      //             )
      //           : Text(""),

      //       // SizedBox(height: 16),
      //       // (_grup == 'supir' || _grup == "super")
      //       //     ? Row(
      //       //         children: [
      //       //           Expanded(
      //       //             child: ElevatedButton(
      //       //               onPressed: () {
      //       //                 Navigator.pushNamed(
      //       //                     context, "/delivery_status_list");
      //       //               },
      //       //               child: Text('Delivery'),
      //       //               style: ElevatedButton.styleFrom(
      //       //                 foregroundColor: Colors.black,
      //       //                 backgroundColor: Colors.yellow,
      //       //                 minimumSize: Size(100, 80)
      //       //               ),
      //       //             ),
      //       //           ),
      //       //           // SizedBox(width: 16),
      //       //           Expanded(
      //       //             child: ElevatedButton(
      //       //               onPressed: () {
      //       //                 Navigator.pushNamed(context, "/expense_list");
      //       //               },
      //       //               child: Text('Expense'),
      //       //               style: ElevatedButton.styleFrom(
      //       //                 foregroundColor: Colors.black,
      //       //                 backgroundColor: Colors.yellow,
      //       //                 minimumSize: Size(100, 80)
      //       //               ),
      //       //             ),
      //       //           ),
      //       //           SizedBox(width: 16),
      //       //           Expanded(child: Text("")),
      //       //         ],
      //       //       )
      //       //     : Text(""),
      //     ],
      //   ),
      // )
      body: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Stack(
          children: [
            Container(
              child: Center(
                  child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  (_grup == 'gudang' || _grup == "super")
                      ? Row(
                          children: [
                            Expanded(
                              child: ElevatedButton(
                                onPressed: () {
                                  Navigator.pushNamed(
                                      context, "/inbound_todo_list");
                                },
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    // Icon(Icons.input), // Ikon yang ditambahkan
                                    // SizedBox(
                                    //     width: 10), // Jarak antara ikon dan teks
                                    Text(
                                      'Inbound',
                                      style: TextStyle(fontSize: 22),
                                    ),
                                  ],
                                ),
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
                                  Navigator.pushNamed(context, "/outbound");
                                },
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    // Icon(Icons.outbond), // Ikon yang ditambahkan
                                    // SizedBox(
                                    //     width: 10), // Jarak antara ikon dan teks
                                    Text('Outbound',
                                        style: TextStyle(fontSize: 22)),
                                  ],
                                ),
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
                      : Text(""),
                  SizedBox(height: 16),
                  (_grup == 'gudang' || _grup == "super")
                      ? Row(
                          children: [
                            Expanded(
                              child: ElevatedButton(
                                onPressed: () {
                                  Navigator.pushNamed(context, "/stock");
                                },
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text('Stock', style: TextStyle(fontSize: 22)),
                                  ],
                                ),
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
                                  Navigator.pushNamed(context, "/po_direct");
                                },
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text('PO Direct', style: TextStyle(fontSize: 22)),
                                  ],
                                ),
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
                      : Text(""),
                  const SizedBox(height: 16.0),
                  (_grup == 'supir' || _grup == "super")
                      ? Row(
                          children: [
                            Expanded(
                              child: ElevatedButton(
                                onPressed: () {
                                  Navigator.pushNamed(
                                      context, "/delivery_status_list");
                                },
                                child: Text('Delivery',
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
                                  Navigator.pushNamed(context, "/expense_menu");
                                },
                                child: Text('Expense',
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
                        )
                      : Text(""),
                ],
              )),
            ),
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
