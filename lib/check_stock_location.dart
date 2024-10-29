import 'dart:convert';
import 'dart:typed_data';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:hayami_apps/edit_stock_location.dart';
import 'package:hayami_apps/outbound_todo_list.dart';
import 'package:http/http.dart' as http;
import 'main.dart';
import 'edit_product.dart';
import 'inbound_todo_list.dart';
import 'detail_inbound.dart';
import 'detail_outbound.dart';
import 'package:flutter_barcode_scanner/flutter_barcode_scanner.dart';
import 'package:printing/printing.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

class CheckStockLocation extends StatefulWidget {
  const CheckStockLocation({super.key});

  @override
  State<CheckStockLocation> createState() => _CheckStockLocationState();
}

class _CheckStockLocationState extends State<CheckStockLocation> {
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
      print("code : " + code);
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

  void _logout(BuildContext context) {
    // Implementasikan logika logout Anda di sini, misalnya membersihkan sesi
    // Anda mungkin ingin menghapus token atau status pengguna dari penyimpanan lokal
    // Setelah itu, navigasikan pengguna kembali ke layar login

    Navigator.pushReplacementNamed(context, '/login');
  }

  Future<void> _printScreen() async {
    final uri = Uri.http('hayami.id',
        '/apps/erp/api-hayami-dev/get_stock_located.php', {"code": code});
    final response =
        await http.get(uri, headers: {"Access-Control-Allow-Origin": "*"});

    if (response.statusCode == 200) {
      final List<dynamic> data = json.decode(response.body);

      await Printing.layoutPdf(
        onLayout: (PdfPageFormat format) async {
          final pdf = pw.Document();

          pdf.addPage(
            pw.Page(
              build: (context) {
                return pw.ListView.builder(
                  itemCount: data.length,
                  itemBuilder: (context, index) {
                    return pw.Container(
                      margin: const pw.EdgeInsets.all(10),
                      child: pw.Text(
                        'SKU: ${data[index]['sku']}\n\Location: ${data[index]['located']}\n\Qty: ${data[index]['lusin']} Lusin ${data[index]['pcs']} Pcs',
                        style: pw.TextStyle(fontSize: 12),
                      ),
                    );
                  },
                );
              },
            ),
          );

          return pdf.save();
        },
      );

      // return json.decode(response.body);
    } else {
      throw Exception('Failed to load data');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        // backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: Text("Check Stock Location"),
        actions: <Widget>[
          IconButton(
            icon: Icon(Icons.logout),
            onPressed: () {
              _logout(context);
            },
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    children: [
                      TextFormField(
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
                                          context, "/check_stock_location");
                                    },
                                  )
                                : null,
                            filled: true,
                            fillColor: Colors.yellow,
                            hintText: 'Tap & Scan Disini!',
                            // labelText: "Scan Disini!",
                            border: OutlineInputBorder(
                              borderRadius:
                                  BorderRadius.all(Radius.circular(10.0)),
                            )),
                      ),
                      ElevatedButton(
                        onPressed: () {
                          _printScreen();
                        },
                        child: Text('Print'),
                        style: ElevatedButton.styleFrom(
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius
                                .circular(50), // Membuat tombol berbentuk kotak
                          ),
                          foregroundColor: Colors.white,
                          backgroundColor: Colors.blue, // Text color
                          minimumSize: Size(30, 30)),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          // const Text(
          //   "LOCATED",
          //   style: TextStyle(fontSize: 18.0, fontWeight: FontWeight.bold),
          // ),
          Flexible(
            // fit: FlexFit.tight,
            child: FutureBuilder(
                future: getStockLocated(),
                builder: (context, snapshot) {
                  if (snapshot.hasError) print(snapshot.error);
                  return snapshot.hasData
                      ? Column(
                          children: [
                            Expanded(
                              child: ListView.builder(
                                  // physics: NeverScrollableScrollPhysics(),
                                  itemCount: snapshot.data.length,
                                  itemBuilder: (context, index) {
                                    List list = snapshot.data;
                                    return Card(
                                      // color: Colors.green,
                                      color: Colors.white,
                                      elevation: 4,
                                      margin: EdgeInsets.all(10.0),
                                      child: Row(
                                        children: [
                                          Expanded(
                                            flex: 4,
                                            child: Padding(
                                              padding: const EdgeInsets.only(
                                                  left: 10),
                                              child: Column(
                                                mainAxisAlignment:
                                                    MainAxisAlignment.center,
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  Text(
                                                      "SKU                  : " +
                                                          list[index]['sku']),
                                                  (list[index]['located'] ==
                                                          'UNLOCATED')
                                                      ? Text(
                                                          "Location           : " +
                                                              list[index]
                                                                  ['located'],
                                                          style: TextStyle(
                                                              fontWeight:
                                                                  FontWeight
                                                                      .bold))
                                                      : Text(
                                                          "Location ${index + 1}       : " +
                                                              list[index]
                                                                  ['located']),
                                                  Text(
                                                      "Qty                    : " +
                                                          list[index]['lusin'] +
                                                          " Lusin " +
                                                          list[index]['pcs'] +
                                                          " Pcs"),
                                                ],
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    );
                                  }),
                            ),
                          ],
                        )
                      : Center(
                          child: CircularProgressIndicator(),
                        );
                }),
          ),
          // ),
          // const SizedBox(height: 16.0),
          // const Text(
          //   "UNLOCATED",
          //   style: TextStyle(fontSize: 18.0, fontWeight: FontWeight.bold),
          // ),
          //  Flexible(
          //    child: FutureBuilder(
          //         future: getStockUnlocated(),
          //         builder: (context, snapshot) {
          //           if (snapshot.hasError) print(snapshot.error);
          //           return snapshot.hasData
          //               ? ListView.builder(
          //                   itemCount: snapshot.data.length,
          //                   itemBuilder: (context, index) {
          //                     List list = snapshot.data;
          //                     return Card(
          //                       color: Color.fromARGB(255, 255, 143, 143),
          //                       // color: Colors.white,
          //                       elevation: 4,
          //                       margin: EdgeInsets.all(10.0),
          //                       child: Row(
          //                         children: [
          //                           Expanded(
          //                             flex: 4,
          //                             child: Padding(
          //                               padding: const EdgeInsets.only(left: 10),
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
          //                                 ],
          //                               ),
          //                             ),
          //                           ),
          //                         ],
          //                       ),
          //                     );
          //                   })
          //               : Center(
          //                   child: CircularProgressIndicator(),
          //                 );
          //         }),
          //  ),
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
