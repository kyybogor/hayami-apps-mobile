import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:hayami_apps/edit_stock_location.dart';
import 'package:hayami_apps/edit_stock_unlocated.dart';
import 'package:hayami_apps/login_screen.dart';
import 'package:hayami_apps/outbound_todo_list.dart';
import 'package:http/http.dart' as http;
import 'main.dart';
import 'edit_product.dart';
import 'inbound_todo_list.dart';
import 'detail_inbound.dart';
import 'detail_outbound.dart';
import 'package:flutter_barcode_scanner/flutter_barcode_scanner.dart';
import 'package:shared_preferences/shared_preferences.dart';

class MoveStockLocation extends StatefulWidget {
  const MoveStockLocation({super.key});

  @override
  State<MoveStockLocation> createState() => _MoveStockLocationState();
}

class _MoveStockLocationState extends State<MoveStockLocation> {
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

  int _selectedTab = 0;
  int myIndex = 4;

  _changeTab(int index) {
    setState(() {
      _selectedTab = index;
    });
  }

  bool _loading = true;

  FocusNode? _textFieldFocusNode;
  FocusNode _focusNode = FocusNode();

  TextEditingController scan_zebra = TextEditingController();

  var no_outbound = "";
  var tgl_inbound = "";

  // var code = "";

  String code = "";
  String getcode = "";

  Future scanbarcode() async {
    getcode = await FlutterBarcodeScanner.scanBarcode(
        "#009922", "CANCEL", true, ScanMode.DEFAULT);
    setState(() {
      code = getcode;
    });
  }

  void _onTextChanged(String ambil_code) async {
    setState(() {
      code = ambil_code;
      // scan_zebra.text = "";
    });
    _focusNode.unfocus();
  }

  Future getStockLocated() async {
    final uri = Uri.http('hayami.id',
        '/apps/erp/api-hayami-dev/get_stock_located.php', {"code": code});
    final response =
        await http.get(uri, headers: {"Access-Control-Allow-Origin": "*"});

    if (response.statusCode == 200) {
      return json.decode(response.body);
    } else {
      throw Exception('Failed to load data');
    }
  }

  Future getStockUnlocated() async {
    final uri = Uri.http('hayami.id',
        '/apps/erp/api-hayami-dev/get_stock_unlocated.php', {"code": code});
    final response =
        await http.get(uri, headers: {"Access-Control-Allow-Origin": "*"});

    if (response.statusCode == 200) {
      print(response.body);
      return json.decode(response.body);
    } else {
      throw Exception('Failed to load data');
    }
  }

  @override
  void initState() {
    setState(() {});
    getStockLocated();
    getStockUnlocated();
    _loadUserData();
    super.initState();
    // _textFieldFocusNode = FocusNode();
    // WidgetsBinding.instance.addPostFrameCallback((_) {
    //   FocusScope.of(context).requestFocus(_textFieldFocusNode);
    // });
  }

  // List<Widget> widgetList = const [
  //   InboundTodoList(),
  //   OutboundTodoList(),
  //   // Center(
  //   //   child: Text("Inbound List"),
  //   // ),
  //   // Center(
  //   //   child: Text("Stock"),
  //   // ),
  // ];

  void _showAlertDialog(String title, String message) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(title),
          content: Text(message),
          actions: <Widget>[
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: Text('OK'),
            ),
          ],
        );
      },
    );
  }

  // void _logout(BuildContext context) {
  //   // Implementasikan logika logout Anda di sini, misalnya membersihkan sesi
  //   // Anda mungkin ingin menghapus token atau status pengguna dari penyimpanan lokal
  //   // Setelah itu, navigasikan pengguna kembali ke layar login

  //   Navigator.pushReplacementNamed(context, '/login');
  // }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        // backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: Text("Move Stock Location"),
        actions: <Widget>[
          IconButton(
            icon: Icon(Icons.logout),
            onPressed: () {
              _logout();
            },
          ),
        ],
      ),
      // bottomNavigationBar: BottomNavigationBar(
      //   type: BottomNavigationBarType.fixed,
      //   onTap: (index) {
      //     setState(() {
      //       myIndex = index;
      //     });
      //     switch (index) {
      //       case 0:
      //         Navigator.pushReplacementNamed(context, "/inbound_todo_list");
      //         break;
      //       case 1:
      //         Navigator.pushReplacementNamed(context, "/outbound_todo_list");
      //         break;
      //       case 2:
      //         Navigator.pushReplacementNamed(
      //             context, "/outbound_pick_todo_list");
      //         break;
      //       case 3:
      //         Navigator.pushReplacementNamed(context, "/outbound_last_check");
      //         break;
      //       case 4:
      //         Navigator.pushReplacementNamed(context, "/stock_location");
      //         break;
      //       // case 2:
      //       //   Navigator.pushNamed(context, "/delivery_status_list");
      //       //   break;
      //       // case 3:
      //       //   Navigator.pushNamed(context, "/expense_list");
      //       //   break;
      //     }
      //   },
      //   currentIndex: myIndex,
      //   selectedItemColor: Colors.blue,
      //   unselectedItemColor: Colors.grey,
      //   items: const <BottomNavigationBarItem>[
      //     BottomNavigationBarItem(
      //       icon: Icon(Icons.list_alt),
      //       label: 'Inbound To Do List',
      //     ),
      //     BottomNavigationBarItem(
      //       icon: Icon(Icons.list_alt),
      //       label: 'Outbond To Do List',
      //     ),
      //     BottomNavigationBarItem(
      //       icon: Icon(Icons.list_alt),
      //       label: 'Outbond Pick To Do List',
      //     ),
      //     BottomNavigationBarItem(
      //       icon: Icon(Icons.list_alt),
      //       label: 'Outbond Last Check',
      //     ),
      //     BottomNavigationBarItem(
      //       icon: Icon(Icons.list_alt),
      //       label: 'Stock Location',
      //     ),
      //     // BottomNavigationBarItem(
      //     //   icon: Icon(Icons.delivery_dining),
      //     //   label: 'Delivery',
      //     // ),
      //     // BottomNavigationBarItem(
      //     //   icon: Icon(Icons.outbond),
      //     //   label: 'Expense',
      //     // ),
      //     // BottomNavigationBarItem(
      //     //   icon: Icon(Icons.grid_3x3_outlined),
      //     //   label: 'Stock',
      //     // ),
      //   ],
      // ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: <Widget>[
                Text(
                  'ID: $_id_user',
                   style: TextStyle(fontSize: 18),
                ),
                // Text(
                //   'Grup: $_grup',
                //   //  style: TextStyle(fontSize: 24),
                // ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Row(
              children: [
                Expanded(
                  child: TextFormField(
                    focusNode: _focusNode,
                    controller: scan_zebra,
                    onChanged: _onTextChanged,
                    decoration: InputDecoration(
                        suffixIcon: scan_zebra.text.isNotEmpty
                            ? IconButton(
                                icon: Icon(Icons.clear),
                                onPressed: () {
                                  // Membersihkan teks di TextFormField
                                  scan_zebra.clear();
                                  Navigator.pushNamed(
                                      context, "/move_stock_location");
                                },
                              )
                            : null,
                        filled: true,
                        fillColor: Colors.yellow,
                        hintText: 'Tap & Scan Disini!',
                        // labelText: "Scan Disini!",
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.all(Radius.circular(10.0)),
                        )),
                  ),
                ),
              ],
            ),
          ),
          // const Text(
          //   "LOCATED",
          //   style: TextStyle(fontSize: 18.0, fontWeight: FontWeight.bold),
          // ),
          Expanded(
            child: Container(
              child: FutureBuilder(
                  future: getStockLocated(),
                  builder: (context, snapshot) {
                    if (snapshot.hasError) print(snapshot.error);
                    return snapshot.hasData
                        ? ListView.builder(
                            itemCount: snapshot.data.length,
                            itemBuilder: (context, index) {
                              List list = snapshot.data;
                              return Container(
                                height: (list[index]['located'] == 'UNLOCATED')
                                    ? 250
                                    : 170,
                                child: GestureDetector(
                                  onTap: () {
                                    // await Navigator.of(context).pushReplacement(
                                    //     MaterialPageRoute(
                                    //         builder: (context) =>
                                    //             EditStockLocation(
                                    //               ListData: {
                                    //                 "sku": list[index]['sku'],
                                    //                 "located": list[index]
                                    //                     ['located'],
                                    //                 "qty": list[index]['qty'],
                                    //               },
                                    //             )));
                                    // setState(() {});
                                  },
                                  child: Card(
                                    // color: Colors.green,
                                    color: Colors.white,
                                    elevation: 4,
                                    margin: EdgeInsets.all(10.0),
                                    child: Row(
                                      children: [
                                        Expanded(
                                          flex: 4,
                                          child: Padding(
                                            padding:
                                                const EdgeInsets.only(left: 10),
                                            child: Column(
                                              mainAxisAlignment:
                                                  MainAxisAlignment.center,
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Text("SKU                 : " +
                                                    list[index]['sku']),
                                                    (code == list[index]['located'])
                                                    ? (list[index]['located'] ==
                                                        'UNLOCATED')
                                                      ? Text(
                                                          "Location         : " +
                                                              list[index]
                                                                  ['located'],
                                                          style: TextStyle(
                                                              fontWeight:
                                                                  FontWeight
                                                                      .bold))
                                                      : Text(
                                                          "Location         : " +
                                                              list[index]
                                                                  ['located'])
                                                    : (list[index]['located'] ==
                                                        'UNLOCATED')
                                                    ? Text(
                                                        "Location         : " +
                                                            list[index]
                                                                ['located'],
                                                        style: TextStyle(
                                                            fontWeight:
                                                                FontWeight
                                                                    .bold))
                                                    : Text(
                                                        "Location ${index + 1}      : " +
                                                            list[index]
                                                                ['located']),

                                                Text("Qty                  : " +
                                                    list[index]['lusin'] +
                                                    " Lusin " +
                                                    list[index]['pcs'] +
                                                    " Pcs "),
                                                ElevatedButton(
                                                  style:
                                                      ElevatedButton.styleFrom(
                                                    backgroundColor:
                                                        Colors.blue,
                                                    shape:
                                                        RoundedRectangleBorder(
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                              12),
                                                    ),
                                                    minimumSize: Size(100, 30),
                                                  ),
                                                  onPressed: () async {
                                                    await Navigator.of(context)
                                                        .push(MaterialPageRoute(
                                                            builder: (context) =>
                                                                EditStockLocation(
                                                                  ListData: {
                                                                    "sku": list[
                                                                            index]
                                                                        ['sku'],
                                                                    "sku_view":
                                                                        list[index]
                                                                            [
                                                                            'sku_view'],
                                                                    "located": list[
                                                                            index]
                                                                        [
                                                                        'located'],
                                                                    "qty": list[
                                                                            index]
                                                                        ['qty'],
                                                                    "lusin": list[
                                                                            index]
                                                                        [
                                                                        'lusin'],
                                                                    "pcs": list[
                                                                            index]
                                                                        ['pcs']
                                                                  },
                                                                )));
                                                    // setState(() {});
                                                  },
                                                  child: Text(
                                                    'Pindahkan',
                                                    style: TextStyle(
                                                        color: Colors.white),
                                                  ),
                                                )
                                              ],
                                            ),
                                          ),
                                        ),
                                        // Expanded(
                                        //   flex: 6,
                                        //   child: Text("Aligned right")
                                        // ),
                                      ],
                                    ),
                                  ),
                                ),
                              );
                              // return ListTile(

                              //   title: Text(list[index]['sku'] + " (" +  list[index]['barcode'] + ")")
                              // );
                            })
                        : Center(
                            child: CircularProgressIndicator(),
                          );
                  }),
            ),
          ),
          // const SizedBox(height: 16.0),
          // const Text(
          //   "UNLOCATED",
          //   style: TextStyle(fontSize: 18.0, fontWeight: FontWeight.bold),
          // ),
          // const SizedBox(height: 100.0),
          // Expanded(
          //   child: FutureBuilder(
          //       future: getStockUnlocated(),
          //       builder: (context, snapshot) {
          //         if (snapshot.hasError) print(snapshot.error);
          //         return snapshot.hasData
          //             ? ListView.builder(
          //                 itemCount: snapshot.data.length,
          //                 itemBuilder: (context, index) {
          //                   List list = snapshot.data;
          //                   return Container(
          //                     height: 150,
          //                     child: Card(
          //                       // color: Colors.green,
          //                       color: Color.fromARGB(255, 255, 143, 143),
          //                       elevation: 4,
          //                       margin: EdgeInsets.all(10.0),
          //                       child: Row(
          //                         children: [
          //                           Expanded(
          //                             flex: 4,
          //                             child: Padding(
          //                               padding:
          //                                   const EdgeInsets.only(left: 10),
          //                               child: Column(
          //                                 mainAxisAlignment:
          //                                     MainAxisAlignment.center,
          //                                 crossAxisAlignment:
          //                                     CrossAxisAlignment.start,
          //                                 children: [
          //                                   Text("SKU                   : " +
          //                                       list[index]['sku']),
          //                                   Text("Qty Unlocated   : " +
          //                                       list[index]['lusin'] +
          //                                       " Lusin " +
          //                                       list[index]['pcs'] +
          //                                       " Pcs "),
          //                                   ElevatedButton(
          //                                     style: ElevatedButton.styleFrom(
          //                                       backgroundColor: Colors.blue,
          //                                       shape: RoundedRectangleBorder(
          //                                         borderRadius:
          //                                             BorderRadius.circular(12),
          //                                       ),
          //                                       minimumSize: Size(100, 30),
          //                                     ),
          //                                     onPressed: () async {
          //                                       await Navigator.of(context)
          //                                           .push(MaterialPageRoute(
          //                                               builder: (context) =>
          //                                                   EditStockUnlocated(
          //                                                     ListData: {
          //                                                       "sku":
          //                                                           list[index]
          //                                                               ['sku'],
          //                                                       "located": "",
          //                                                       "qty":
          //                                                           list[index]
          //                                                               ['qty'],
          //                                                       "lusin": list[
          //                                                               index]
          //                                                           ['lusin'],
          //                                                       "pcs":
          //                                                           list[index]
          //                                                               ['pcs']
          //                                                     },
          //                                                   )));
          //                                       // setState(() {});
          //                                     },
          //                                     child: Text(
          //                                       'Pindahkan',
          //                                       style: TextStyle(
          //                                           color: Colors.white),
          //                                     ),
          //                                   )
          //                                 ],
          //                               ),
          //                             ),
          //                           ),
          //                         ],
          //                       ),
          //                     ),
          //                   );
          //                 })
          //             : Center(
          //                 child: CircularProgressIndicator(),
          //               );
          //       }),
          // ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: scanbarcode,
        icon: Icon(Icons.qr_code_scanner),
        label: Text('Scan'),
        backgroundColor: Colors.yellow,
      ),
      // body:
    );
  }
}
