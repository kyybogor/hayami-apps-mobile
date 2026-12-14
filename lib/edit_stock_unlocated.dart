import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'main.dart';
import 'inbound_todo_list.dart';
import 'detail_inbound.dart';
import 'package:flutter_barcode_scanner_plus/flutter_barcode_scanner_plus.dart';

class EditStockUnlocated extends StatefulWidget {
  final Map ListData;
  const EditStockUnlocated({Key? key, required this.ListData}) : super(key: key);

  @override
  State<EditStockUnlocated> createState() => _EditStockUnlocatedState();
}

class _EditStockUnlocatedState extends State<EditStockUnlocated> {
  final formkey = GlobalKey<FormState>();

  String? _id_user, _grup;

  Future<void> _loadUserData() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    setState(() {
      _id_user = prefs.getString('id_user');
      _grup = prefs.getString('grup');
    });
  }

  FocusNode? _textFieldFocusNode;
  FocusNode _focusNode = FocusNode();

  bool _isButtonDisabled = false;

  String code = "";
  String getcode = "";

  Future scanbarcode() async {
    getcode = await FlutterBarcodeScanner.scanBarcode(
        "#009922", "CANCEL", true, ScanMode.DEFAULT);
    setState(() {
      code = getcode;
      lokasi_tujuan.text = code;
    });
  }

  @override
  void initState() {
    getQtyLocated();
    _loadUserData();
    super.initState();
    // _textFieldFocusNode = FocusNode();
    // Memfokuskan TextFormField saat inisialisasi
    // WidgetsBinding.instance.addPostFrameCallback((_) {
    //   FocusScope.of(context).requestFocus(_textFieldFocusNode);
    // });
  }

  String _selectedSuggestion = '5A';

  TextEditingController sku = TextEditingController();
  TextEditingController located = TextEditingController();
  TextEditingController qty = TextEditingController();
  TextEditingController lusin_sumber = TextEditingController();
  TextEditingController pcs_sumber = TextEditingController();
  TextEditingController lokasi_tujuan = TextEditingController();
  TextEditingController qty_tujuan = TextEditingController();
  TextEditingController lusin_tujuan = TextEditingController();
  TextEditingController pcs_tujuan = TextEditingController();
  TextEditingController scan_zebra = TextEditingController();

  // String code = "";
  // String getcode = "";

  String result_barcode = "";
  String barcode_strip = "";
  String barcode_no_strip = "";

  String result_update = "";

  void _onTextChanged(String code) async {
    setState(() {
      scan_zebra.text = "";
      lokasi_tujuan.text = code;
    });
    _focusNode.unfocus();
  }

  String get_lusin = "";
  String get_pcs = "";

  Future getQtyLocated() async {
    final uri = Uri.parse(
        'https://hayami.id/apps/erp/api-hayami/get_qty_located.php?sku=${widget.ListData['sku']}&located=${widget.ListData['located']}');
    final response =
        await http.get(uri, headers: {"Access-Control-Allow-Origin": "*"});

    if (response.statusCode == 200) {
      setState(() {
        print(response.body);
        final data = json.decode(response.body);
        get_lusin = data['lusin'].toString();
        get_pcs = data['pcs'].toString();
        return json.decode(response.body);
      });
    } else {
      print("error");
      // throw Exception('Failed to load data');
    }
  }

  Future _move() async {
    setState(() {
      _isButtonDisabled = true; // Menonaktifkan tombol
    });

    try {
      final response = await http.post(
          Uri.parse(
              "https://hayami.id/apps/erp/api-hayami/edit_stock_unlocated.php"),
          body: {
            'sku': sku.text,
            'located': located.text,
            'qty': qty.text,
            'lokasi_tujuan': lokasi_tujuan.text,
            'qty_tujuan': qty_tujuan.text,
            'pcs_tujuan': pcs_tujuan.text,
            'user': _id_user ?? '',
          });
      setState(() {
        _isButtonDisabled = false; // Menonaktifkan tombol
      });
      if (response.statusCode == 200) {
        print(response.body);
        final res = json.decode(response.body);
        if (res['pesan'] == 'Sukses') {
          return true;
        }
      }
    } catch (e) {
      print(e);
      setState(() {
        _isButtonDisabled = false;
      });
    }

    return false;
  }

  @override
  void dispose() {
    _focusNode.dispose();
    // scan_zebra.dispose();
    super.dispose();
  }

  // Future getresultbarcode() async {

  //   final uri = Uri.http('hayami.id/apps/erp', '/api-hayami/get_results_barcode.php', {"code" : code} );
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
    // double get_lusin = double.parse(widget.ListData['qty']) % 12;

    sku.text = widget.ListData['sku'];
    located.text = widget.ListData['located'];
    qty.text = widget.ListData['qty'];
    lusin_sumber.text = widget.ListData['lusin'];
    pcs_sumber.text = widget.ListData['pcs'];
    qty_tujuan.text = widget.ListData['lusin'];
    pcs_tujuan.text = widget.ListData['pcs'];
    // qty_tujuan.text = widget.ListData['qty'];
    // lusin_tujuan.text = get_lusin.toString();

    return Scaffold(
      appBar: AppBar(
        title: const Text("Move Stock Location"),
      ),
      body: SingleChildScrollView(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(left:16.0,top:8.0),
              child: SizedBox(child: Column(
                children: [
                  Text("SKU                : "+widget.ListData['sku'],style: TextStyle(fontSize: 14)),
                ],
              )),
            ),
            Padding(
              padding: const EdgeInsets.only(left:16.0),
              child: SizedBox(child: Column(
                children: [
                  Text("Location        : "+widget.ListData['located'],style: TextStyle(fontSize: 14)),
                ],
              )),
            ),
            Padding(
              padding: const EdgeInsets.only(left:16.0),
              child: SizedBox(child: Column(
                children: [
                  Text("Qty                 : "+widget.ListData['lusin']+" Lusin " + widget.ListData['pcs'] + " Pcs",style: TextStyle(fontSize: 14)),
                ],
              )),
            ),
            Form(
                key: formkey,
                child: Container(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(children: [
                    // TextFormField(
                    //   controller: sku,
                    //   decoration: const InputDecoration(
                    //       labelText: "SKU",
                    //       border: OutlineInputBorder(
                    //         borderRadius: BorderRadius.all(
                    //           Radius.circular(10.0),
                    //         ),
                    //       )),
                    //   readOnly: true,
                    //   maxLines: null,
                    // ),
                    // const SizedBox(height: 16.0),
                    // TextFormField(
                    //   controller: located,
                    //   decoration: const InputDecoration(
                    //       labelText: "Sumber",
                    //       border: OutlineInputBorder(
                    //         borderRadius: BorderRadius.all(
                    //           Radius.circular(10.0),
                    //         ),
                    //       )),
                    //   readOnly: true,
                    //   maxLines: null,
                    // ),
                    // const SizedBox(height: 16.0),
                    // Row(
                    //   children: [
                    //     Expanded(
                    //       child: Padding(
                    //         padding: const EdgeInsets.only(right: 8.0),
                    //         child: TextFormField(
                    //           controller: lusin_sumber,
                    //           decoration: const InputDecoration(
                    //               labelText: "Qty Sumber (Lusin)",
                    //               border: OutlineInputBorder(
                    //                 borderRadius: BorderRadius.all(
                    //                   Radius.circular(10.0),
                    //                 ),
                    //               )),
                    //           readOnly: true,
                    //           maxLines: null,
                    //         ),
                    //       ),
                    //     ),
                    //     Expanded(
                    //       child: TextFormField(
                    //         controller: pcs_sumber,
                    //         decoration: const InputDecoration(
                    //             labelText: "Qty Sumber (Pcs)",
                    //             border: OutlineInputBorder(
                    //               borderRadius: BorderRadius.all(
                    //                 Radius.circular(10.0),
                    //               ),
                    //             )),
                    //         readOnly: true,
                    //         maxLines: null,
                    //       ),
                    //     ),
                    //   ],
                    // ),
                    const SizedBox(height: 16.0),
                    TextFormField(
                      focusNode: _focusNode,
                      controller: scan_zebra,
                      onChanged: _onTextChanged,
                      decoration: const InputDecoration(
                          filled: true,
                          fillColor: Colors.yellow,
                          hintText: 'Tap & Scan Tujuan Rak Disini!',
                          // labelText: "Scan Disini!",
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.all(Radius.circular(10.0)),
                          )),
                    ),
                    const SizedBox(height: 16.0),
                    TextFormField(
                      controller: lokasi_tujuan,
                      decoration: const InputDecoration(
                          labelText: "Lokasi Tujuan",
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.all(
                              Radius.circular(10.0),
                            ),
                          )),
                      readOnly: true,
                    ),
                    const SizedBox(height: 16.0),
                    Row(
                      children: [
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.only(right: 8.0),
                            child: TextFormField(
                              controller: qty_tujuan,
                              keyboardType:
                                  TextInputType.numberWithOptions(decimal: true),
                              decoration: const InputDecoration(
                                  labelText: "Qty Tujuan (Lusin)",
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.all(
                                      Radius.circular(10.0),
                                    ),
                                  )),
                            ),
                          ),
                        ),
                        Expanded(
                          child: TextFormField(
                            controller: pcs_tujuan,
                            keyboardType:
                                TextInputType.numberWithOptions(decimal: true),
                            decoration: const InputDecoration(
                                labelText: "Qty Tujuan (Pcs)",
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.all(
                                    Radius.circular(10.0),
                                  ),
                                )),
                          ),
                        )
                      ],
                    ),
                    const SizedBox(height: 16.0),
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
                          _move().then((value) {
                            if (value) {
                              // ScaffoldMessenger.of(context).showSnackBar(
                              //     const SnackBar(content: Text("Data berhasil diupdate!")));
                              final snackBar = SnackBar(
                                content: Text('Data berhasil disimpan'),
                                action: SnackBarAction(
                                  label: 'Kembali',
                                  onPressed: () {
                                    // Tindakan untuk kembali ke screen sebelumnya
                                    Navigator.pushNamed(
                                        context, "/move_stock_location");
                                    // Navigator.pop(context);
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
                        }
                      },
                      child: _isButtonDisabled
                          ? CircularProgressIndicator(
                              color: Colors.white) // Menampilkan indikator proses
                          : Text(
                              'Pindahkan',
                              style: TextStyle(color: Colors.white),
                            ),
                    )
                  ]),
                )),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: scanbarcode,
        icon: Icon(Icons.qr_code_scanner),
        label: Text('Scan Barcode'),
        backgroundColor: Colors.yellow,
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
    );
  }
}
