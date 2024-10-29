// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:flutter/widgets.dart';
// import 'package:http/http.dart' as http;
// import 'main.dart';
// import 'inbound_todo_list.dart';
// import 'detail_inbound.dart';

// class EditProduct extends StatefulWidget {
//   final Map ListData;
//   const EditProduct({super.key, required this.ListData});

//   @override
//   State<EditProduct> createState() => _EditProductState();
// }

// class _EditProductState extends State<EditProduct> {

//   final formKey = GlobalKey<FormState>();
//   TextEditingController no_inbound = TextEditingController();
//   TextEditingController tgl = TextEditingController();
//   TextEditingController sku = TextEditingController();
//   TextEditingController suggestion = TextEditingController();
//   TextEditingController barcode_barang = TextEditingController();
//   TextEditingController barcode_rak = TextEditingController();

//   Future _ubah() async{
//     var url = 'https://hayami.id/apps/erp/api-hayami-dev/edit_product.php';
//     final response =
//           await http.post(Uri.parse(url),
//           body:{
//             'no_inbound': no_inbound.text,
//             'tgl': tgl.text,
//             'sku': sku.text,
//             'suggestion': suggestion.text,
//             'barcode_barang': barcode_barang.text,
//             'barcode_rak': barcode_rak.text,
//           });
//     if (response.statusCode == 200){
//       return true;
//     }
//     return false;
//   }

//   @override
//   Widget build(BuildContext context) {

//     no_inbound.text = widget.ListData['no_inbound'];
//     tgl.text = widget.ListData['tgl'];
//     sku.text = widget.ListData['sku'];
//     suggestion.text = widget.ListData['suggestion'];
//     barcode_barang.text = widget.ListData['barcode_barang'];
//     barcode_rak.text = widget.ListData['barcode_rak'];

//     return Scaffold(
//       appBar: AppBar(
//         title: Text("Edit SKU"),
//         // backgroundColor: Theme.of(context).colorScheme.inversePrimary,
//         // backgroundColor: Colors.blue,
//       ),
//       bottomNavigationBar: BottomNavigationBar(
//         type: BottomNavigationBarType.fixed,
//         onTap: (index) {
//           // setState(() {
//           //   myIndex = index;
//           // });
//           switch(index){
//             case 0:
//               Navigator.pushNamed(context, "/inbound_todo_list");
//               // Navigator.of(context).push(MaterialPageRoute(builder: (context) => InboundTodoList()));
//               break;
//             case 1:
//               Navigator.pushNamed(context, "/inbound_list");
//               break;
//             case 2:
//               Navigator.pushNamed(context, "/stock");
//               break;
//           }
//         },
//         selectedItemColor: Colors.blue,
//         unselectedItemColor: Colors.grey,
//         items: const <BottomNavigationBarItem>[
//           BottomNavigationBarItem(
//             icon: Icon(Icons.list_alt),
//             label: 'Inbound To Do List',
//           ),
//           BottomNavigationBarItem(
//             icon: Icon(Icons.list),
//             label: 'Inbound List',
//           ),
//           BottomNavigationBarItem(
//             icon: Icon(Icons.grid_3x3_outlined),
//             label: 'Stock',
//           ),
//         ],
//       ),
//       body: Form(
//         key: formKey,
//         child: Container(
//           padding: EdgeInsets.all(20),
//           child: Column(
//             children: [
//               TextFormField(
//                 controller: sku,
//                 decoration: InputDecoration(
//                   labelText: 'SKU',
//                   hintText: 'SKU',
//                   border: OutlineInputBorder(
//                     borderRadius: BorderRadius.circular(12),
//                   )),
//                 validator: (value) {
//                   if (value!.isEmpty) {
//                     return 'SKU tidak boleh kosong!';
//                   }
//                 },
//                 readOnly: true,
//                 maxLines: null,
//               ),
//               SizedBox(height: 10),
//               TextFormField(
//                 controller: suggestion,
//                 decoration: InputDecoration(
//                   labelText: 'Suggestion',
//                   hintText: 'Suggestion',
//                   border: OutlineInputBorder(
//                     borderRadius: BorderRadius.circular(12),
//                   )),
//                 validator: (value) {
//                   if (value!.isEmpty) {
//                     return 'Suggestion tidak boleh kosong!';
//                   }
//                 },
//                 readOnly: true,
//               ),
//               SizedBox(height: 10),
//               TextFormField(
//                 controller: barcode_barang,
//                 decoration: InputDecoration(
//                   labelText: 'Barcode Product',
//                   hintText: 'Barcode Product',
//                   border: OutlineInputBorder(
//                     borderRadius: BorderRadius.circular(12),
//                   )),
//                 validator: (value) {
//                   if (value!.isEmpty) {
//                     return 'Barcode Product tidak boleh kosong!';
//                   }
//                 },
//               ),
//               SizedBox(height: 10),
//               TextFormField(
//                 controller: barcode_rak,
//                 decoration: InputDecoration(
//                   labelText: 'Barcode Rak',
//                   hintText: 'Barcode Rak',
//                   border: OutlineInputBorder(
//                     borderRadius: BorderRadius.circular(12),
//                   )),
//                 validator: (value) {
//                   if (value!.isEmpty) {
//                     return 'Barcode Rak tidak boleh kosong!';
//                   }
//                 },
//               ),
//               SizedBox(height: 10),
//               ElevatedButton(
//                 style: ElevatedButton.styleFrom(
//                   backgroundColor: Colors.blue,
//                   shape: RoundedRectangleBorder(
//                     borderRadius: BorderRadius.circular(12),
//                   ),
//                   minimumSize: Size(400, 40),
//                 ),
//                 onPressed: () {
//                   if(formKey.currentState!.validate()){
//                     _ubah().then((value){
//                       if(value){
//                         final snackBar = SnackBar(
//                           content: const Text("Data berhasil diupdate"),
//                         );
//                         ScaffoldMessenger.of(context).showSnackBar(snackBar);
//                       } else {
//                         final snackBar = SnackBar(
//                           content: const Text("Data gagal diupdate"),
//                         );
//                         ScaffoldMessenger.of(context).showSnackBar(snackBar);
//                       }
//                     });
//                     // Navigator.pop(context);
//                     // Navigator.pop(
//                     //   context,
//                     //   MaterialPageRoute(builder: ((context) => DetailInbound(no_inbound.text,tgl.text))),
//                     //   // MaterialPageRoute(builder: ((context) => MyHomePage(title:'Inbound To Do List'))),
//                     // );
//                     Navigator.pushAndRemoveUntil(
//                       context,
//                       MaterialPageRoute(builder: ((context) => DetailInbound(no_inbound.text,tgl.text))),
//                       // MaterialPageRoute(builder: ((context) => MyHomePage(title:'Inbound To Do List'))),
//                       (route) => false
//                     );
//                     // Navigator.pushAndRemoveUntil(
//                     //   context,
//                     //   MaterialPageRoute(builder: (_) => DetailInbound(no_inbound.text,tgl.text)),
//                     //   (route) => false
//                     // ).then((_){
//                     //   setState(() {

//                     //   });
//                     // });
//                   }
//                 },
//                 child: Text("Update", style: TextStyle(color: Colors.white),),
//               ),
//               // ElevatedButton(
//               //   onPressed: (){scanBarcodeStream()},
//               //   child: const Text("Scan barcode barang"),
//               // ),
//           ],),
//         ),
//       ),
//     );
//   }
// }

import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:http/http.dart' as http;
import 'main.dart';
import 'inbound_todo_list.dart';
import 'detail_inbound.dart';
import 'package:flutter_barcode_scanner/flutter_barcode_scanner.dart';

class EditProductOutbound extends StatefulWidget {
  final Map ListData;
  const EditProductOutbound({Key? key, required this.ListData})
      : super(key: key);

  @override
  State<EditProductOutbound> createState() => _EditProductOutboundState();
}

class _EditProductOutboundState extends State<EditProductOutbound> {
  final formkey = GlobalKey<FormState>();

  FocusNode? _textFieldFocusNode;

  bool _isButtonDisabled = false;

  @override
  void initState() {
    super.initState();
    _textFieldFocusNode = FocusNode();
    // Memfokuskan TextFormField saat inisialisasi
    WidgetsBinding.instance.addPostFrameCallback((_) {
      FocusScope.of(context).requestFocus(_textFieldFocusNode);
    });
  }

  String _selectedSuggestion = '5A';

  TextEditingController no_outbound = TextEditingController();
  TextEditingController tgl = TextEditingController();
  TextEditingController sku = TextEditingController();
  TextEditingController suggestion = TextEditingController();
  TextEditingController barcode_barang = TextEditingController();
  TextEditingController barcode_rak = TextEditingController();
  TextEditingController scan_zebra = TextEditingController();

  String code = "";
  String getcode = "";

  String result_barcode = "";
  String barcode_strip = "";
  String barcode_no_strip = "";

  void _decodeAndAssign(String jsonString) {
    Map<String, dynamic> user = jsonDecode(jsonString);

    if (user['pesan'].toString() == "barcode_barang_tidak_sesuai") {
      _showAlertDialog('Gagal', 'Barcode Barang tidak sesuai!');
    }

    if (user['pesan'].toString() == "barcode_rak_tidak_sesuai") {
      _showAlertDialog('Gagal', 'Barcode Rak tidak sesuai!');
    }

    if (widget.ListData['barcode_barang'] != "") {
      if (user['code'].toString() != "null") {
        barcode_barang.text = user['code'].toString();
      }
    } else {
      if (user['code'].toString() != "null") {
        barcode_barang.text = user['code'].toString();
      }
    }

    if (widget.ListData['barcode_rak'] != "") {
      if (user['code-strip'].toString() != "null") {
        barcode_rak.text = user['code-strip'].toString();
      }
    } else {
      if (user['code-strip'].toString() != "null") {
        barcode_rak.text = user['code-strip'].toString();
      }
    }
  }

  Future scanbarcode() async {
    getcode = await FlutterBarcodeScanner.scanBarcode(
        "#009922", "CANCEL", true, ScanMode.DEFAULT);
    setState(() {
      code = getcode;
    });

    final uri = Uri.http(
        'hayami.id',
        '/apps/erp/api-hayami-dev/get_results_barcode.php',
        {"code": code, "sku": widget.ListData['sku']});
    final response =
        await http.get(uri, headers: {"Access-Control-Allow-Origin": "*"});

    if (response.statusCode == 200) {
      setState(() {
        result_barcode = jsonDecode(response.body);
        _decodeAndAssign(result_barcode);
      });
    }
  }

  void _onTextChanged(String code) async {
    final uri = Uri.http(
        'hayami.id',
        '/apps/erp/api-hayami-dev/get_results_barcode.php',
        {"code": code, "sku": widget.ListData['sku']});
    final response =
        await http.get(uri, headers: {"Access-Control-Allow-Origin": "*"});

    if (response.statusCode == 200) {
      setState(() {
        result_barcode = jsonDecode(response.body);
        _decodeAndAssign(result_barcode);
        scan_zebra.text = "";
        // _decodeAndAssignValidasi(result_barcode);
      });
    }
  }

  // Future getresultbarcode() async {

  //   final uri = Uri.http('hayami.id', '/apps/erp/api-hayami-dev/get_results_barcode.php', {"code" : code} );
  //   final response = await http.get(uri,headers: {"Access-Control-Allow-Origin": "*"});

  //   if (response.statusCode == 200) {

  //     Map<String, dynamic> result = jsonDecode(response.body);

  //     result_barcode = result['jenis_barcode'];

  //     print(result_barcode);

  //     // return json.decode(response.body);

  //   } else {
  //     throw Exception('Failed to get data');
  //   }
  // }

  Future _updateOutbound() async {
    setState(() {
      _isButtonDisabled = true; // Menonaktifkan tombol
    });

    final respone = await http.post(
        Uri.parse(
            "https://hayami.id/apps/erp/api-hayami-dev/edit_product_outbound.php"),
        body: {
          'no_outbound': no_outbound.text,
          'tgl': tgl.text,
          'sku': sku.text,
          'suggestion': suggestion.text,
          'barcode_barang': barcode_barang.text,
          'barcode_rak': barcode_rak.text,
        });
    if (respone.statusCode == 200) {
      setState(() {
        _isButtonDisabled = false; // Menonaktifkan tombol
      });
      return true;
    }
    return false;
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
    no_outbound.text = widget.ListData['no_outbound'];
    tgl.text = widget.ListData['tgl'];
    sku.text = widget.ListData['sku'];
    suggestion.text = widget.ListData['suggestion'];

    if (barcode_barang.text == "") {
      barcode_barang.text = widget.ListData['barcode_barang'];
    }

    if (barcode_rak.text == "") {
      barcode_rak.text = widget.ListData['barcode_rak'];
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text("Scan Barcode"),
      ),
      body: Form(
          key: formkey,
          child: Container(
            padding: const EdgeInsets.all(16.0),
            child: Column(children: [
              TextFormField(
                focusNode: _textFieldFocusNode,
                controller: sku,
                decoration: const InputDecoration(
                    labelText: "SKU",
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.all(
                        Radius.circular(10.0),
                      ),
                    )),
                readOnly: true,
                maxLines: null,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return "SKU tidak boleh kosong";
                  }
                },
              ),
              // DropdownButtonFormField<String>(
              //   value: _selectedSuggestion,
              //   onChanged: (String? newValue) {
              //     setState(() {
              //       _selectedSuggestion = newValue!;
              //     });
              //   },
              //   items: <String>['5A', '5B', '5C', '5D']
              //       .map<DropdownMenuItem<String>>((String value) {
              //     return DropdownMenuItem<String>(
              //       value: value,
              //       child: Text(value),
              //     );
              //   }).toList(),
              //   decoration: InputDecoration(labelText: 'Suggestion'),
              // ),
              const SizedBox(height: 16.0),
              TextFormField(
                controller: suggestion,
                decoration: const InputDecoration(
                    labelText: "Suggestion",
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.all(Radius.circular(10.0)),
                    )),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return "Suggestion tidak boleh kosong";
                  }
                },
                readOnly: true,
                maxLines: null,
              ),
              const SizedBox(height: 16.0),
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.yellow,
                  // shape: RoundedRectangleBorder(
                  //   borderRadius: BorderRadius.circular(12),
                  // ),
                  padding:
                      EdgeInsets.symmetric(horizontal: 24.0, vertical: 12.0),
                ),
                onPressed: () {
                  scanbarcode();
                },
                icon: Icon(Icons.qr_code_scanner), // Ikon pemindai kode QR
                label: Text('Scan Barcode'), // Teks di dalam tombol
                // child: const Text("Scan Barcode", style: TextStyle(color: Colors.blueGrey),),
              ),
              const SizedBox(height: 16.0),
              TextFormField(
                focusNode: _textFieldFocusNode,
                controller: scan_zebra,
                onChanged: _onTextChanged,
                decoration: const InputDecoration(
                    filled: true,
                    fillColor: Colors.yellow,
                    hintText: 'Scan Disini!',
                    // labelText: "Scan Disini!",
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.all(Radius.circular(10.0)),
                    )),
              ),
              const SizedBox(height: 16.0),
              TextFormField(
                controller: barcode_barang,
                decoration: const InputDecoration(
                    labelText: "Barcode Barang",
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.all(Radius.circular(10.0)),
                    )),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return "Barcode Barang tidak boleh kosong";
                  }
                },
              ),
              SizedBox(height: 16.0),
              TextFormField(
                controller: barcode_rak,
                decoration: const InputDecoration(
                    labelText: "Barcode Rak",
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.all(Radius.circular(10.0)),
                    )),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return "Barcode Rak tidak boleh kosong";
                  }
                },
              ),
              SizedBox(height: 16.0),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  minimumSize: Size(400, 40),
                ),
                onPressed: () {
                  if (formkey.currentState!.validate()) {
                    _updateOutbound().then((value) {
                      if (value) {
                        // ScaffoldMessenger.of(context).showSnackBar(
                        //     const SnackBar(content: Text("Data berhasil diupdate!")));
                        final snackBar = SnackBar(
                          content: Text('Data berhasil disimpan'),
                          action: SnackBarAction(
                            label: 'Kembali',
                            onPressed: () {
                              // Tindakan untuk kembali ke screen sebelumnya
                              Navigator.pop(context);
                              setState(() {});
                            },
                          ),
                        );

                        // Menampilkan snackbar
                        ScaffoldMessenger.of(context).showSnackBar(snackBar);
                      } else {
                        ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                                content: Text("Data gagal disimpan")));
                      }
                    });
                    // Future.delayed(Duration(microseconds: 200))
                    //         .then((value) {
                    // Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: ((context)=>DetailInbound(
                    // ListData: {
                    //           "no_inbound": widget.ListData['no_inbound'],
                    //           "tgl": widget.ListData['tgl'],
                    //         },
                    // ))), (route) => false);
                    // });

                    // Navigator.pop(context);
                    // Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: ((context)=>DetailInbound(
                    //   ListData: {
                    //             "no_inbound": widget.ListData['no_inbound'],
                    //             "tgl": widget.ListData['tgl'],
                    //           },
                    // ))), (route) => false);
                    // Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: ((context)=>MyHomePage(title: "Test"))), (route) => false);
                  }
                },
                // child: const Text(
                //   "Save",
                //   style: TextStyle(color: Colors.white),
                // ),
                child: _isButtonDisabled
                    ? CircularProgressIndicator(
                        color: Colors.white) // Menampilkan indikator proses
                    : Text(
                        'Save',
                        style: TextStyle(color: Colors.white),
                      ),
              )
            ]),
          )),
    );
  }
}
