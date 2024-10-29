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
import 'package:flutter_barcode_scanner/flutter_barcode_scanner.dart';
import 'package:shared_preferences/shared_preferences.dart';

class DetailOutboundLastCheck extends StatefulWidget {
  final Map ListData;
  const DetailOutboundLastCheck({Key? key, required this.ListData})
      : super(key: key);

  @override
  State<DetailOutboundLastCheck> createState() =>
      _DetailOutboundLastCheckState();
}

class _DetailOutboundLastCheckState extends State<DetailOutboundLastCheck> {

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
  int myIndex = 2;

  bool _isButtonDisabled = false;
  bool _isButtonDisabled2 = false;

  FocusNode _focusNode = FocusNode();

  FocusNode? _textFieldFocusNode;

  TextEditingController scan_zebra = TextEditingController();

  _changeTab(int index) {
    setState(() {
      _selectedTab = index;
    });
  }

  final formKey = GlobalKey<FormState>();

  @override
  void initState() {
    setState(() {});
    getProductOutbound();
    _loadUserData();
    // _checkQty();
    super.initState();
    // _textFieldFocusNode = FocusNode();
    // WidgetsBinding.instance.addPostFrameCallback((_) {
    //   FocusScope.of(context).requestFocus(_textFieldFocusNode);
    // });
  }

  Future _checkingSelesai() async {
    setState(() {
      _isButtonDisabled = true; // Menonaktifkan tombol
    });

    var url = 'https://hayami.id/apps/erp/api-hayami-dev/checking_outbound.php';
    final response = await http.post(Uri.parse(url), body: {
      'no_outbound': widget.ListData['no_outbound'],
      'checking_by': _id_user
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

  String code = "";
  String getcode = "";

  String barcode_barang = "";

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
      scan_zebra.text = "";
      _checkQty();
    });
    _focusNode.unfocus();
  }

  Future _checkQty() async {
    setState(() {
      _isButtonDisabled2 = true; // Menonaktifkan tombol
    });

    var url = 'https://hayami.id/apps/erp/api-hayami-dev/check_qty_outbound.php';
    final response = await http.post(Uri.parse(url), body: {
      'no_outbound': widget.ListData['no_outbound'],
      'code': code,
    });
    if (response.statusCode == 200) {
      print(response.body);

      final data = jsonDecode(response.body);
      if (data['pesan'].toString() == 'checking_selesai') {
        _showAlertDialog('Info', 'Qty sudah sesuai!');
      }
      if (data['pesan'].toString() == 'qty_check_over') {
        _showAlertDialog('Info', 'Qty melebihi!');
      }

      setState(() {
        getProductOutbound();
        // _isButtonDisabled = false; // Menonaktifkan tombol
      });
      _isButtonDisabled2 = false;
      return true;
    }

    return false;
    // return json.decode(response.body);
  }

  Future<List<dynamic>> getProductOutbound() async {
    final uri = Uri.http(
        'hayami.id',
        '/apps/erp/api-hayami-dev/get_products_outbound.php',
        {"no_outbound": widget.ListData['no_outbound']});
    final response =
        await http.get(uri, headers: {"Access-Control-Allow-Origin": "*"});

    if (response.statusCode == 200) {
      return json.decode(response.body);
    } else {
      throw Exception('Failed to load data');
    }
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
          title: const Text('Detail Outbound Check Order')),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.only(top: 10.0),
          ),
          // Text(
          //   "No. Inbound          : " + widget.no_inbound,
          //   style: TextStyle(fontSize: 18),
          // ),
          // Text(
          //   "Tanggal Inbound  : " + widget.tgl_inbound,
          //   style: TextStyle(fontSize: 18),
          // ),
          // Text(
          //   "Dibuat Oleh           : ",
          //   style: TextStyle(fontSize: 18),
          // ),
          // const SizedBox(height: 10.0),
          // SearchBar(),
          // const SizedBox(height: 10.0),
          // Align(
          //   alignment: Alignment.centerLeft,
          //   child: Text(
          //     "No. Inbound : ",
          //     style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          //   ),
          // ),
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
                        "No. Outbound     : " + widget.ListData['no_outbound'],
                        style: TextStyle(fontSize: 14),
                      ),
                      Text(
                        "Time Outbound   : " + widget.ListData['tgl'],
                        style: TextStyle(fontSize: 14),
                      ),
                      Text(
                        "Checker By          : " +
                            (widget.ListData['checking_by'] == null
                                ? "-"
                                : widget.ListData['checking_by']),
                        style: TextStyle(fontSize: 14),
                      ),
                      Text(
                        "Time Checker      : " +
                            (widget.ListData['checking_date'] == null
                                ? "-"
                                : widget.ListData['checking_date']),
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
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Row(
              children: [
                Expanded(
                  child: TextFormField(
                    focusNode: _focusNode,
                    controller: scan_zebra,
                    onChanged: _onTextChanged,
                    decoration: const InputDecoration(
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
                              height: 140,
                              child: GestureDetector(
                                onTap: () {
                                  // list[index]['barcode_barang'] != '' ||
                                  //         list[index]['barcode_rak'] != ''
                                  //     ? _showAlertDialog('Info',
                                  //         'Barang dan Rak sudah selesai di scan!')
                                  //     : await Navigator.push(
                                  //         context,
                                  //         MaterialPageRoute(
                                  //             builder: (context) =>
                                  //                 EditProductOutbound(
                                  //                     ListData: {
                                  //                       'no_outbound':
                                  //                           list[index]
                                  //                               ['id_do1'],
                                  //                       'tgl': list[index]
                                  //                           ['tgl'],
                                  //                       'sku': list[index]
                                  //                           ['sku'],
                                  //                       'suggestion':
                                  //                           list[index]
                                  //                               ['suggestion'],
                                  //                       'barcode_barang': list[
                                  //                               index]
                                  //                           ['barcode_barang'],
                                  //                       'barcode_rak':
                                  //                           list[index]
                                  //                               ['barcode_rak'],
                                  //                     })));
                                  // setState(() {});
                                },
                                child: Card(
                                  // color: Colors.white,
                                  color: list[index]['qty'] ==
                                          list[index]['qty_check']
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
                                                  : Text("SKU              : " +
                                                      list[index]['sku']),
                                              Text("Location      : " +
                                                  list[index]['suggestion']),
                                              Text("Qty               : " +
                                                  list[index]['qty'] +
                                                  " Lusin"),
                                              Text("Qty Check   : " +
                                                  list[index]['qty_check'] +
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
                child: widget.ListData['status'] == 'Y'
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
                          _checkingSelesai();
                          final snackBar = SnackBar(
                            content:
                                Text('Data Outbound berhasil dicek!'),
                            action: SnackBarAction(
                              label: 'Kembali',
                              onPressed: () {
                                // Tindakan untuk kembali ke screen sebelumnya
                                Navigator.pushNamed(
                                    context, "/outbound_last_check");
                                // Navigator.pop(context);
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
                          //   //   // MaterialPageRoute(builder: ((context) => DetailOutboundLastCheck(no_inbound.text,tgl.text))),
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
          //                   // MaterialPageRoute(builder: ((context) => DetailOutboundLastCheck(no_inbound.text,tgl.text))),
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
      floatingActionButton: FloatingActionButton.extended(
              onPressed: scanbarcode,
              icon: Icon(Icons.qr_code_scanner),
              label: Text(''),
              backgroundColor: Colors.yellow,
            ),
    );
  }
}
