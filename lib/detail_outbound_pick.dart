import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:hayami_apps/edit_product_outbound.dart';
import 'package:hayami_apps/login_screen.dart';
import 'package:http/http.dart' as http;
import 'main.dart';
import 'inbound_todo_list.dart';
import 'edit_product.dart';
import 'package:flutter/scheduler.dart';
import 'package:shared_preferences/shared_preferences.dart';

class DetailOutboundPick extends StatefulWidget {
  final Map ListData;
  const DetailOutboundPick({Key? key, required this.ListData})
      : super(key: key);

  @override
  State<DetailOutboundPick> createState() => _DetailOutboundPickState();
}

class _DetailOutboundPickState extends State<DetailOutboundPick> {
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

  bool _isTapped = false;

  Set<int> _tappedItems = {};

  // Load the tap status from SharedPreferences
  Future<void> _loadTappedStatus() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    setState(() {
      _tappedItems = (prefs.getStringList('tappedItems') ?? [])
          .map((e) => int.parse(e))
          .toSet();
    });
  }

  // Save the tap status to SharedPreferences
  Future<void> _saveTappedStatus() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(
        'tappedItems', _tappedItems.map((e) => e.toString()).toList());
  }

  // Handle item tap
  void _handleTap(int id) {
    print('index : $id');
    setState(() {
      if (_tappedItems.contains(id)) {
        _tappedItems.remove(id);
      } else {
        _tappedItems.add(id);
      }
    });
    _saveTappedStatus();
    _isTapped = true;
  }

  int _selectedTab = 0;
  int myIndex = 2;

  bool _isButtonDisabled = false;
  bool _isButtonDisabled2 = false;

  FocusNode? _textFieldFocusNode;

  TextEditingController scan_zebra = TextEditingController();

  _changeTab(int index) {
    setState(() {
      _selectedTab = index;
    });
  }

  String code = "";

  void _onTextChanged(String ambil_code) async {
    setState(() {
      code = ambil_code;
      scan_zebra.text = "";
    });
  }

  Future<List<dynamic>> getProductOutbound() async {
    final uri = Uri.http(
        'hayami.id',
        '/apps/erp/api-hayami-dev/get_products_outbound.php',
        {"no_outbound": widget.ListData['no_outbound'], "code": code});
    final response =
        await http.get(uri, headers: {"Access-Control-Allow-Origin": "*"});

    if (response.statusCode == 200) {
      return json.decode(response.body);
    } else {
      throw Exception('Failed to load data');
    }
    // return json.decode(response.body);
  }

  final formKey = GlobalKey<FormState>();

  @override
  void initState() {
    setState(() {});
    getProductOutbound();
    _loadUserData();
    _loadTappedStatus();

    super.initState();
    _textFieldFocusNode = FocusNode();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      FocusScope.of(context).requestFocus(_textFieldFocusNode);
    });
  }

  Future _ubahOutbond() async {
    setState(() {
      _isButtonDisabled = true; // Menonaktifkan tombol
    });

    var url = 'https://hayami.id/apps/erp/api-hayami-dev/edit_outbound.php';
    final response = await http.post(Uri.parse(url), body: {
      'no_outbound': widget.ListData['no_outbound'],
      'dibuat_putter': _id_user
    });
    if (response.statusCode == 200) {
      // setState(() {
      _isButtonDisabled = false; // Menonaktifkan tombol
      // });
      return true;
    }

    return false;
    // return json.decode(response.body);
  }

  Future _pickSKU(String sku) async {
    setState(() {
      _isButtonDisabled2 = true;
    });
    var url = 'https://hayami.id/apps/erp/api-hayami-dev/pick_sku_outbound.php';
    final response = await http.post(Uri.parse(url), body: {
      'no_outbound': widget.ListData['no_outbound'],
      'sku': sku,
    });
    if (response.statusCode == 200) {
      print(response.body);
      _isButtonDisabled2 = false;
      setState(() {
        // getProductOutbound();
      });
      // _showAlertDialog('Info', 'Barang berhasil dipick!');
      return true;
    }

    return false;
    // return json.decode(response.body);
  }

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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
          // backgroundColor: Theme.of(context).colorScheme.inversePrimary,
          title: const Text('Detail Outbound Pick Order')),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.only(top: 10.0),
          ),
          Row(
            children: [
              Expanded(
                flex: 4,
                child: Padding(
                  padding: const EdgeInsets.only(left: 10, bottom: 10),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "No. Outbound       : " +
                            widget.ListData['no_outbound'],
                        style: TextStyle(fontSize: 14),
                      ),
                      Text(
                        "Time Outbound    : " + widget.ListData['tgl'],
                        style: TextStyle(fontSize: 14),
                      ),
                      Text(
                        "Picker By               : " +
                            (widget.ListData['picker_by'] == null
                                ? "-"
                                : widget.ListData['picker_by']),
                        style: TextStyle(fontSize: 14),
                      ),
                      Text(
                        "Time Picker           : " +
                            (widget.ListData['time_picker'] == null
                                ? "-"
                                : widget.ListData['time_picker']),
                        style: TextStyle(fontSize: 14),
                      ),
                      // Text(
                      //   "Dibuat Oleh           : ",
                      //   style: TextStyle(fontSize: 18),
                      // ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          Expanded(
            child: FutureBuilder(
                future: getProductOutbound(),
                builder: (context, snapshot) {
                  if (snapshot.hasError) print(snapshot.error);
                  return snapshot.hasData
                      ? ListView.builder(
                          itemCount: snapshot.data?.length ?? 0,
                          itemBuilder: (context, index) {
                            List list = snapshot.data!;
                            return Container(
                              height: 100,
                              child: GestureDetector(
                                onTap: () async {
                                  _handleTap(index);
                                },
                                child: Card(
                                  color: _isTapped
                                      ? Colors.greenAccent
                                      : Colors.white,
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
                                              _isButtonDisabled2
                                                  ? CircularProgressIndicator(
                                                      backgroundColor:
                                                          Colors.black,
                                                      color: Colors
                                                          .white) // Menampilkan indikator proses
                                                  : Text(
                                                      "SKU               : " +
                                                          list[index]['sku']),
                                              Text("Location       : " +
                                                  list[index]['suggestion']),
                                              Text("Qty                : " +
                                                  list[index]['qty'] +
                                                  " Lusin"),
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
          Form(
            key: formKey,
            child: Column(children: [
              Center(
                child: widget.ListData['status_picked'] == 'Y'
                    ? Text("")
                    : ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.blue,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          minimumSize: Size(200, 40),
                        ),
                        onPressed: () {
                          _ubahOutbond();
                          final snackBar = SnackBar(
                            content: Text('Data Outbound berhasil diupdate'),
                            action: SnackBarAction(
                              label: 'Kembali',
                              onPressed: () {
                                // Tindakan untuk kembali ke screen sebelumnya
                                Navigator.pushNamed(
                                    context, "/outbound_pick_todo_list");
                                setState(() {});
                              },
                            ),
                          );

                          // Menampilkan snackbar
                          ScaffoldMessenger.of(context).showSnackBar(snackBar);
                          // if(formKey.currentState!.validate()){
                          //   _ubahInbound().then((value){
                          //     if(value){
                          //       final snackBar = SnackBar(
                          //         content: Text('Data berhasil diupdate'),
                          //         action: SnackBarAction(
                          //           label: 'Kembali',
                          //           onPressed: () {
                          //             // Tindakan untuk kembali ke screen sebelumnya
                          //             Navigator.pop(context);
                          //             setState(() {});
                          //           },
                          //         ),
                          //       );

                          //       // Menampilkan snackbar
                          //       ScaffoldMessenger.of(context).showSnackBar(snackBar);
                          //       // final snackBar = SnackBar(
                          //       //   content: const Text("Data berhasil disimpan"),
                          //       // );
                          //       // ScaffoldMessenger.of(context).showSnackBar(snackBar);
                          //     } else {
                          //       final snackBar = SnackBar(
                          //         content: const Text("Data gagal disimpan"),
                          //       );
                          //       ScaffoldMessenger.of(context).showSnackBar(snackBar);
                          //     }
                          //   });
                          //   // Navigator.pushAndRemoveUntil(
                          //   //   context,
                          //   //   // MaterialPageRoute(builder: ((context) => DetailOutboundPick(no_inbound.text,tgl.text))),
                          //   //   MaterialPageRoute(builder: ((context) => MyHomePage(title:'Inbound To Do List'))),
                          //   //   (route) => false
                          //   // );
                          // }
                        },
                        // child: Text("Save", style: TextStyle(color: Colors.white),),
                        child: _isButtonDisabled
                            ? CircularProgressIndicator(
                                color: Colors
                                    .white) // Menampilkan indikator proses
                            : Text(
                                'Save',
                                style: TextStyle(color: Colors.white),
                              ),
                      ),
              ),
            ]),
          )
          // Row(
          //   children: [
          //     Expanded(
          //       key: formKey,
          //       child: Column(
          //         children: [
          //           ElevatedButton(
          //             style: ElevatedButton.styleFrom(
          //               backgroundColor: Colors.blue,
          //               shape: RoundedRectangleBorder(
          //                 borderRadius: BorderRadius.circular(12),
          //               ),
          //               minimumSize: Size(200, 40),
          //             ),
          //             onPressed: () {
          //               if(formKey.currentState!.validate()){
          //                 _ubahInbound().then((value){
          //                   if(value){
          //                     final snackBar = SnackBar(
          //                       content: const Text("Data berhasil disimpan"),
          //                     );
          //                     ScaffoldMessenger.of(context).showSnackBar(snackBar);
          //                   } else {
          //                     final snackBar = SnackBar(
          //                       content: const Text("Data gagal disimpan"),
          //                     );
          //                     ScaffoldMessenger.of(context).showSnackBar(snackBar);
          //                   }
          //                 });
          //                 Navigator.pushAndRemoveUntil(
          //                   context,
          //                   // MaterialPageRoute(builder: ((context) => DetailOutboundPick(no_inbound.text,tgl.text))),
          //                   MaterialPageRoute(builder: ((context) => MyHomePage(title:'Inbound To Do List'))),
          //                   (route) => true
          //                 );
          //               }
          //             },
          //             child: Text("Save", style: TextStyle(color: Colors.white),),
          //           ),
          //         ]
          //       ),
          //     ),
          //   ],
          // ),
        ],
      ),
    );
  }
}
