import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:hayami_apps/login_screen.dart';
import 'package:http/http.dart' as http;
import 'main.dart';
import 'inbound_todo_list.dart';
import 'edit_product.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_barcode_scanner_plus/flutter_barcode_scanner_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';

class DetailInbound extends StatefulWidget {
  // final String no_inbound;
  // final String tgl_inbound;
  // const DetailInbound(this.no_inbound,this.tgl_inbound);
  final Map ListData;
  const DetailInbound({Key? key, required this.ListData}) : super(key: key);

  @override
  State<DetailInbound> createState() => _DetailInboundState();
}

class _DetailInboundState extends State<DetailInbound> {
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
  int myIndex = 0;

  bool _isButtonDisabled = false;

  FocusNode _focusNode = FocusNode();
  TextEditingController scan_zebra = TextEditingController();

  // String status_putter = "";

  // FocusNode? _textFieldFocusNode;
  // TextEditingController scan_zebra = TextEditingController();

  _changeTab(int index) {
    setState(() {
      _selectedTab = index;
    });
  }

  // List<Widget> widgetList = const [
  //   InboundTodoList(),
  //   Center(
  //     child: Text("Inbound List"),
  //   ),
  //   Center(
  //     child: Text("Stock"),
  //   ),
  // ];

  String code = "";
  String getcode = "";

  String barcode_barang = "";

  Future scanbarcode() async {
    getcode = await FlutterBarcodeScanner.scanBarcode(
        "#009922", "CANCEL", true, ScanMode.DEFAULT);
    if (getcode == "-1" || getcode.trim().isEmpty) {
      return;
    }
    setState(() {
      code = getcode;
      scan_zebra.text = code;
    });
  }

  void _onTextChanged(String ambil_code) async {
    if (ambil_code.trim().isEmpty || ambil_code == "-1") return;

    setState(() {
      code = ambil_code;
      // scan_zebra.text = "";
    });
  }

  Future<List<dynamic>> getProduct(String no_inbound) async {
    //no_inbound = widget.ListData['no_inbound'];
    print("no_inbound1 : $no_inbound");
    print("code1 : $code");

    final uri = Uri.parse(
        'https://hayami.id/apps/erp/api-hayami/get_products.php?no_inbound=$no_inbound&code=$code');
    final response =
        await http.get(uri, headers: {"Access-Control-Allow-Origin": "*"});

    // SchedulerBinding.instance.addPostFrameCallback((_) {
    //   Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: ((context)=>DetailInbound(
    //   ListData: {
    //             "no_inbound": widget.ListData['nso_inbound'],
    //             "tgl": widget.ListData['tgl'],
    //           },
    //   ))), (route) => false);
    // });
    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      print(data);
      // if(data != ""){
      //   _showAlertDialog('Info', 'Barang ditemukan!');
      // }else{
      //   _showAlertDialog('Info', 'Barang tidak ditemukan!');
      // }
      return json.decode(response.body);
    } else {
      throw Exception('Failed to load data');
    }
    // return json.decode(response.body);
  }

  final formKey = GlobalKey<FormState>();

  Future _ubahInbound() async {
    setState(() {
      _isButtonDisabled = true; // Menonaktifkan tombol
    });

    var url = 'https://hayami.id/apps/erp/api-hayami/edit_inbound.php';
    final response = await http.post(Uri.parse(url), body: {
      'no_inbound': widget.ListData['no_inbound'],
      'dibuat_putter': _id_user
    });
    if (response.statusCode == 200) {
      setState(() {
        _isButtonDisabled = false; // Menonaktifkan tombol
        getProduct(widget.ListData['no_inbound']);
      });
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
  void initState() {
    setState(() {});
    print("init no_inbound : " + widget.ListData['no_inbound']);
    getProduct(widget.ListData['no_inbound']);
    _loadUserData();
    super.initState();
    // Mengatur fokus setelah frame dirender
    // _focusNode.addListener(() {
    //   if (!_focusNode.hasFocus) {
    //     SystemChannels.textInput.invokeMethod('TextInput.hide');
    //   }
    // });
    _focusNode.requestFocus();
    // WidgetsBinding.instance.addPostFrameCallback((_) {
    //   FocusScope.of(context).requestFocus(_textFieldFocusNode);
    // });
  }

  @override
  void dispose() {
    _focusNode.dispose();
    // scan_zebra.dispose();
    super.dispose();
  }

  void _reloadData() {
    print(widget.ListData['no_inbound']);
    print('masuk refreshhh');
    setState(() {
      getProduct(widget.ListData['no_inbound']);
    });
  }

  void _showSnackbarAndRedirect(BuildContext context) {
    // Tampilkan Snackbar
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Sukses, Data Inbound berhasil diupdate!'),
        duration: Duration(seconds: 2), // Snackbar akan tampil selama 2 detik
      ),
    );

    // Tunggu selama 2 detik sebelum melakukan navigasi
    Future.delayed(Duration(seconds: 2), () {
      Navigator.pushReplacementNamed(context, "/inbound_todo_list");
    });
  }

  @override
  Widget build(BuildContext context) {
    // status_putter = widget.ListData['status_putter'];
    return Scaffold(
      appBar: AppBar(
        title: const Text('Detail Inbound'),
        backgroundColor: const Color(0xFF73461A),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Card Section
          Container(
            width: double.infinity,
            margin: const EdgeInsets.all(12.0),
            padding: const EdgeInsets.all(14.0),
            decoration: BoxDecoration(
              color: const Color(0xFFFAF3EB),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: const Color(0xFFE6D7C3)),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.04),
                  blurRadius: 6,
                  offset: const Offset(0, 2),
                )
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.receipt_long_rounded, color: Color(0xFF73461A), size: 20),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        "No. Inbound: ${widget.ListData['no_inbound'] ?? '-'}",
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF73461A),
                        ),
                      ),
                    ),
                  ],
                ),
                const Divider(height: 16, color: Color(0xFFE6D7C3)),
                Text(
                  "Time Inbound  : ${widget.ListData['tgl'] ?? '-'}",
                  style: const TextStyle(fontSize: 13, color: Colors.black87),
                ),
                const SizedBox(height: 4),
                Text(
                  "Putter By          : ${widget.ListData['putter_by'] == null || widget.ListData['putter_by'] == '' ? '-' : widget.ListData['putter_by']}",
                  style: const TextStyle(fontSize: 13, color: Colors.black87),
                ),
                const SizedBox(height: 4),
                Text(
                  "Time Putter      : ${widget.ListData['date_putter'] == null || widget.ListData['date_putter'] == '' ? '-' : widget.ListData['date_putter']}",
                  style: const TextStyle(fontSize: 13, color: Colors.black87),
                ),
              ],
            ),
          ),

          // Scan Input Box
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 4.0),
            child: TextFormField(
              focusNode: _focusNode,
              controller: scan_zebra,
              onChanged: _onTextChanged,
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.qr_code_scanner_rounded, color: Color(0xFF73461A)),
                suffixIcon: scan_zebra.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear, color: Colors.grey),
                        onPressed: () {
                          scan_zebra.clear();
                          setState(() {
                            code = "";
                          });
                        },
                      )
                    : null,
                filled: true,
                fillColor: const Color(0xFFFFFDF9),
                hintText: 'Tap & Scan disini untuk cari barang!',
                hintStyle: TextStyle(color: Colors.grey.shade600, fontSize: 13),
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12.0),
                  borderSide: const BorderSide(color: Color(0xFFCA9B68)),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12.0),
                  borderSide: BorderSide(color: const Color(0xFFCA9B68).withOpacity(0.6)),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12.0),
                  borderSide: const BorderSide(color: Color(0xFF73461A), width: 1.5),
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),

          // Products List Area
          Expanded(
            child: FutureBuilder(
                future: getProduct(widget.ListData['no_inbound']),
                builder: (context, snapshot) {
                  if (snapshot.hasError) print(snapshot.error);
                  return snapshot.hasData
                      ? ListView.builder(
                          itemCount: snapshot.data?.length ?? 0,
                          itemBuilder: (context, index) {
                            List list = snapshot.data!;
                            final String bBarang = list[index]['barcode_barang']?.toString() ?? '';
                            final String bRak = list[index]['stock_located1']?.toString() ?? '';
                            barcode_barang = bBarang;

                            final bool isDoneScanned = bBarang.isNotEmpty && bRak.isNotEmpty;

                            return Container(
                              margin: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 6.0),
                              child: GestureDetector(
                                onTap: () async {
                                  isDoneScanned
                                      ? _showAlertDialog('Info',
                                          'Barang dan Rak sudah selesai di scan!')
                                      : await Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                              builder: (context) =>
                                                  EditProduct(ListData: {
                                                    'no_inbound': list[index]
                                                            ['id_sj1']?.toString() ?? '',
                                                    'tgl': list[index]['tgl']?.toString() ?? '',
                                                    'sku': list[index]['sku']?.toString() ?? '',
                                                    'suggestion': list[index]
                                                            ['suggestion']?.toString() ?? '',
                                                    'barcode_barang': bBarang,
                                                    'barcode_rak': bRak,
                                                  })));
                                  setState(() {});
                                },
                                child: Card(
                                  color: isDoneScanned ? const Color(0xFFE8F5E9) : Colors.white,
                                  elevation: 3,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                    side: BorderSide(
                                      color: isDoneScanned ? Colors.green.shade300 : Colors.grey.shade200,
                                    ),
                                  ),
                                  child: Padding(
                                    padding: const EdgeInsets.all(12.0),
                                    child: Row(
                                      children: [
                                        Expanded(
                                          child: Column(
                                            mainAxisAlignment: MainAxisAlignment.center,
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              Row(
                                                children: [
                                                  Expanded(
                                                    child: Text(
                                                      "SKU: ${list[index]['sku'] ?? '-'}",
                                                      style: const TextStyle(
                                                        fontWeight: FontWeight.bold,
                                                        fontSize: 13,
                                                      ),
                                                    ),
                                                  ),
                                                  if (isDoneScanned)
                                                    const Icon(
                                                      Icons.check_circle_rounded,
                                                      color: Colors.green,
                                                      size: 18,
                                                    ),
                                                ],
                                              ),
                                              const SizedBox(height: 6),
                                              Text(
                                                "Qty: ${list[index]['lusin'] ?? '0'} Lusin ${list[index]['pcs'] ?? '0'} Pcs",
                                                style: TextStyle(
                                                  fontSize: 12,
                                                  color: Colors.grey.shade800,
                                                ),
                                              ),
                                              const SizedBox(height: 4),
                                              Text(
                                                "Suggestion: ${list[index]['suggestion'] ?? '-'}",
                                                style: TextStyle(
                                                  fontSize: 12,
                                                  color: Colors.grey.shade600,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        IconButton(
                                          icon: Icon(
                                            Icons.qr_code_scanner_rounded,
                                            color: isDoneScanned ? Colors.green.shade700 : const Color(0xFF73461A),
                                          ),
                                          onPressed: () async {
                                            print('Barcode icon pressed');

                                            isDoneScanned
                                                ? _showAlertDialog('Info',
                                                    'Barang dan Rak sudah selesai di scan!')
                                                : await Navigator.push(
                                                    context,
                                                    MaterialPageRoute(
                                                        builder: (context) =>
                                                            EditProduct(
                                                                ListData: {
                                                                  'no_inbound':
                                                                      list[index][
                                                                          'id_sj1']?.toString() ?? '',
                                                                  'tgl':
                                                                      list[index]
                                                                          ['tgl']?.toString() ?? '',
                                                                  'sku':
                                                                      list[index]
                                                                          ['sku']?.toString() ?? '',
                                                                  'suggestion': list[
                                                                          index][
                                                                      'suggestion']?.toString() ?? '',
                                                                  'barcode_barang': bBarang,
                                                                  'barcode_rak': bRak,
                                                                })));
                                            setState(() {});
                                          },
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            );
                          })
                      : const Center(
                          child: CircularProgressIndicator(
                            valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF73461A)),
                          ),
                        );
                }),
          ),

          // Save Form Button Section
          Form(
            key: formKey,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16.0, 6.0, 90.0, 14.0),
              child: Align(
                alignment: Alignment.centerLeft,
                child: widget.ListData['status_putter'] == 'Y'
                    ? const SizedBox.shrink()
                    : ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF73461A),
                          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                          minimumSize: const Size(120, 38),
                        ),
                        onPressed: () {
                          if (formKey.currentState!.validate()) {
                            (barcode_barang != "")
                                ? _ubahInbound().then((value) {
                                    if (value) {
                                      _showSnackbarAndRedirect(context);
                                    }
                                  })
                                : _showAlertDialog('Gagal',
                                    'Ada barang atau rak yang belum di scan!');
                          }
                        },
                        child: _isButtonDisabled
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  color: Colors.white,
                                  strokeWidth: 2,
                                ),
                              )
                            : const Text(
                                'Save',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                      ),
              ),
            ),
          )
        ],
      ),
      floatingActionButton: widget.ListData['status_putter'] == 'Y'
          ? null
          : FloatingActionButton.extended(
              onPressed: scanbarcode,
              icon: const Icon(Icons.qr_code_scanner, color: Colors.white, size: 20),
              label: const Text('Scan', style: TextStyle(color: Colors.white, fontSize: 13)),
              backgroundColor: const Color(0xFFCA9B68),
            ),
    );
  }
}

// import 'dart:convert';
// import 'dart:io';

// import 'package:flutter/material.dart';
// import 'package:http/http.dart' as http;
// import 'edit_product.dart';
// import 'package:flutter/scheduler.dart';

// class DetailInbound extends StatefulWidget {
//   // const DetailInbound({super.key});
//   final Map ListData;
//   const DetailInbound({Key? key, required this.ListData}) : super(key: key);

//   // final String no_inbound;
//   // final String tgl_inbound;
//   // const DetailInbound(this.no_inbound,this.tgl_inbound);

//   @override
//   State<DetailInbound> createState() => _DetailInboundState();
// }

// class _DetailInboundState extends State<DetailInbound> {
//   List _listdata = [];

//   Future _getdata() async {
//     try {

//       final uri = Uri.http('hayami.id/apps/erp', '/api-hayami/get_products.php', {"no_inbound" : widget.ListData['no_inbound']} );
//       final response = await http.get(uri,headers: {"Access-Control-Allow-Origin": "*"});

//       // final response = await http.post(
//       //                       Uri.parse("https://hayami.id/apps/erp/api-hayami/get_products.php"),
//       //                       body: {
//       //                         "no_inbound" : widget.ListData['no_inbound']
//       //                       });

//       if (response.statusCode == 200) {
//         final data = jsonDecode(response.body);
//         setState(() {
//           _listdata = data;
//         });
//       }

//       // Wrap Navigator with SchedulerBinding to wait for rendering state before navigating
//       // SchedulerBinding.instance.addPostFrameCallback((_) {
//       //   Navigator.pushReplacement(context, MaterialPageRoute(builder: ((context)=>DetailInbound(
//       //   ListData: {
//       //             "no_inbound": widget.ListData['no_inbound'],
//       //             "tgl": widget.ListData['tgl'],
//       //           },
//       //   ))));
//       // });

//       // SchedulerBinding.instance.addPersistentFrameCallback(callback)

//     } catch (e) {
//       print(e);
//     }
//   }

//   @override
//   void initState() {
//     _getdata();
//     print(_listdata);
//     super.initState();
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//         appBar: AppBar(
//           title: const Text("Detail Inbound"),
//         ),
//         body: ListView.builder(
//             itemCount: _listdata.length,
//             itemBuilder: (context, index) {
//               return Card(
//                 child: InkWell(
//                   onTap: () {
//                     Navigator.push(
//                       context,
//                       MaterialPageRoute(
//                         builder: ((context) => EditProduct(
//                               ListData: {
//                                 "no_inbound": _listdata[index]['id_sj1'],
//                                 "tgl": _listdata[index]['tgl'],
//                                 "sku": _listdata[index]['sku'],
//                                 "suggestion": _listdata[index]['suggestion'],
//                                 "barcode_barang": _listdata[index]['barcode_barang'],
//                                 "barcode_rak": _listdata[index]['barcode_rak'],
//                               },
//                             )),
//                       ),
//                     );
//                   },
//                   child: ListTile(
//                     title: Text(_listdata[index]['sku']),
//                     subtitle: Text(_listdata[index]['barcode_barang']),
//                   ),
//                 ),
//               );
//             }),
//         );
//   }
// }
