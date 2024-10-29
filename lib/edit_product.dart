import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:http/http.dart' as http;
import 'main.dart';
import 'inbound_todo_list.dart';
import 'detail_inbound.dart';
import 'package:flutter_barcode_scanner/flutter_barcode_scanner.dart';

class EditProduct extends StatefulWidget {
  final Map ListData;
  const EditProduct({Key? key, required this.ListData}) : super(key: key);

  @override
  State<EditProduct> createState() => _EditProductState();
}

class _EditProductState extends State<EditProduct> {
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

  TextEditingController no_inbound = TextEditingController();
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

  String result_update = "";

  void _decodeAndAssign(String jsonString) {
    Map<String, dynamic> user = jsonDecode(jsonString);

    if (user['pesan'].toString() == "barcode_barang_tidak_sesuai") {
      _showAlertDialog('Gagal', 'Barcode Barang tidak sesuai!');
    }

    if (user['pesan'].toString() == "barcode_rak_tidak_sesuai") {
      _showAlertDialog('Gagal', 'Barcode Rak tidak sesuai!');
    }

    if (widget.ListData['barcode_barang'] != "") {
      if (user['pesan'].toString() == "null") {
        if (user['code'].toString() != "null") {
          barcode_barang.text = user['code'].toString();
        }
      }
    } else {
      if (user['pesan'].toString() == "null") {
        if (user['code'].toString() != "null") {
          barcode_barang.text = user['code'].toString();
        }
      }
    }

    if (widget.ListData['barcode_rak'] != "") {
      if (user['pesan'].toString() == "null") {
        if (user['code-strip'].toString() != "null") {
          barcode_rak.text = user['code-strip'].toString();
        }
      }
    } else {
      if (user['pesan'].toString() == "null") {
        if (user['code-strip'].toString() != "null") {
          barcode_rak.text = user['code-strip'].toString();
        }
      }
    }
  }

  // void _decodeAndAssignValidasi(String jsonString) {

  //   Map<String, dynamic> validasi = jsonDecode(jsonString);

  //   if(validasi['pesan'].toString() == "barcode_barang_tidak_sesuai"){

  //     _showAlertDialog('Gagal', 'Barcode Barang tidak sesuai!');

  //   }

  //   if(validasi['pesan'].toString() == "barcode_rak_tidak_sesuai"){

  //     _showAlertDialog('Gagal', 'Barcode Rak tidak sesuai!');

  //   }

  // }

  Future scanbarcode() async {
    getcode = await FlutterBarcodeScanner.scanBarcode(
        "#009922", "CANCEL", true, ScanMode.DEFAULT);
    setState(() {
      code = getcode;
    });

    final uri = Uri.http(
        'hayami.id', '/apps/erp/api-hayami-dev/get_results_barcode.php', {
      "code": code,
      "sku": widget.ListData['sku'],
      "no_inbound": widget.ListData['no_inbound']
    });
    final response =
        await http.get(uri, headers: {"Access-Control-Allow-Origin": "*"});

    if (response.statusCode == 200) {
      // print(response.body);
      setState(() {
        result_barcode = jsonDecode(response.body);
        _decodeAndAssign(result_barcode);
        // _decodeAndAssignValidasi(result_barcode);
      });
    }
  }

  void _onTextChanged(String code) async {
    final uri = Uri.http(
        'hayami.id', '/apps/erp/api-hayami-dev/get_results_barcode.php', {
      "code": code,
      "sku": widget.ListData['sku'],
      "no_inbound": widget.ListData['no_inbound']
    });
    final response =
        await http.get(uri, headers: {"Access-Control-Allow-Origin": "*"});

    if (response.statusCode == 200) {
      // _showAlertDialog('Info', 'Scan Berhasil!');
      setState(() {
        result_barcode = jsonDecode(response.body);
        _decodeAndAssign(result_barcode);
        scan_zebra.text = "";
        // _decodeAndAssignValidasi(result_barcode);
      });
      _textFieldFocusNode?.unfocus();
    }
  }

  Future _update() async {
    setState(() {
      _isButtonDisabled = true; // Menonaktifkan tombol
    });

    // Simulasi penyimpanan data dengan delay
    await Future.delayed(Duration(seconds: 2));

    final response = await http.post(
        Uri.parse("https://hayami.id/apps/erp/api-hayami-dev/edit_product.php"),
        body: {
          'no_inbound': no_inbound.text,
          'tgl': tgl.text,
          'sku': sku.text,
          'suggestion': suggestion.text,
          'barcode_barang': barcode_barang.text,
          'barcode_rak': barcode_rak.text,
        });
    if (response.statusCode == 200) {
      // setState((){
      // result_update = jsonDecode(response.body);
      // _decodeAndAssignUpdate(result_update);
      // });
      // final Map<String, dynamic> responseData = jsonDecode(response.body);

      // if (responseData['pesan'] == 'barcode_barang_tidak_sesuai') {
      //   _showAlertDialog('Gagal', 'Barcode Barang tidak sesuai!');
      // }else if (responseData['pesan'] == 'barcode_rak_tidak_sesuai') {
      //   _showAlertDialog('Gagal', 'Barcode Rak tidak sesuai!');
      // }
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

  void _showSnackbarAndRedirect(BuildContext context) {
    // Tampilkan Snackbar
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Data berhasil disimpan!'),
        duration: Duration(seconds: 2), // Snackbar akan tampil selama 2 detik
      ),
    );

    // Tunggu selama 2 detik sebelum melakukan navigasi
    Future.delayed(Duration(seconds: 2), () {
      Navigator.pop(context);
      // Navigator.pushReplacementNamed(context, "/outbound_pick_todo_list");
    });
  }

  @override
  Widget build(BuildContext context) {
    no_inbound.text = widget.ListData['no_inbound'];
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
        automaticallyImplyLeading:
            false, // Menyembunyikan tombol kembali default
        title: const Text("Scan Barcode"),
      ),
      body: SingleChildScrollView(
        child: Form(
            key: formkey,
            child: Container(
              padding: const EdgeInsets.all(16.0),
              child: Column(children: [
                TextFormField(
                  // focusNode: _textFieldFocusNode,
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
                Row(
                  children: [
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: TextFormField(
                          controller: barcode_barang,
                          decoration: const InputDecoration(
                              labelText: "Barcode Barang",
                              border: OutlineInputBorder(
                                borderRadius:
                                    BorderRadius.all(Radius.circular(10.0)),
                              )),
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return "Tidak boleh kosong";
                            }
                          },
                          readOnly: true,
                        ),
                      ),
                    ),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: TextFormField(
                          controller: barcode_rak,
                          decoration: const InputDecoration(
                              labelText: "Barcode Rak",
                              border: OutlineInputBorder(
                                borderRadius:
                                    BorderRadius.all(Radius.circular(10.0)),
                              )),
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return "Tidak boleh kosong";
                            }
                          },
                          readOnly: true,
                        ),
                      ),
                    ),
                  ],
                ),
                // SizedBox(height: 16.0),
                // TextFormField(
                //   controller: barcode_rak,
                //   decoration: const InputDecoration(
                //       labelText: "Barcode Rak",
                //       border: OutlineInputBorder(
                //         borderRadius: BorderRadius.all(Radius.circular(10.0)),
                //       )),
                //   validator: (value) {
                //     if (value == null || value.isEmpty) {
                //       return "Barcode Rak tidak boleh kosong";
                //     }
                //   },
                //   readOnly: true,
                // ),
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
                      _isButtonDisabled
                          ? null
                          : _update().then((value) {
                              if (value) {
                                _showSnackbarAndRedirect(context);
                                // ScaffoldMessenger.of(context).showSnackBar(
                                //     const SnackBar(content: Text("Data berhasil diupdate!")));
                                // final snackBar = SnackBar(
                                //   content: Text('Data berhasil disimpan!'),
                                //   action: SnackBarAction(
                                //     label: 'Kembali',
                                //     onPressed: () {
                                //       // Tindakan untuk kembali ke screen sebelumnya
                                //       Navigator.pop(context);
                                //       setState(() {});
                                //     },
                                //   ),
                                // );

                                // // Menampilkan snackbar
                                // ScaffoldMessenger.of(context)
                                //     .showSnackBar(snackBar);
                              } else {
                                ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                        content: Text("Data gagal disimpan!")));
                              }
                            });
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
      ),
    );
  }
}
