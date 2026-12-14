import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:http/http.dart' as http;
import 'main.dart';
import 'inbound_todo_list.dart';
import 'detail_inbound.dart';
import 'package:flutter_barcode_scanner_plus/flutter_barcode_scanner_plus.dart';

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
    if (getcode == "-1" || getcode.trim().isEmpty) {
      return;
    }
    setState(() {
      code = getcode;
    });

    final uri = Uri.http(
        'hayami.id/apps/erp', '/api-hayami/get_results_barcode.php', {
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
    if (code.trim().isEmpty || code == "-1") return;

    final uri = Uri.http(
        'hayami.id/apps/erp', '/api-hayami/get_results_barcode.php', {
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
        Uri.parse("https://hayami.id/apps/erp/api-hayami/edit_product.php"),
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
        title: const Text("Scan Barcode"),
        backgroundColor: const Color(0xFF73461A),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        child: Form(
          key: formkey,
          child: Container(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // SKU Field
                TextFormField(
                  controller: sku,
                  decoration: InputDecoration(
                    labelText: "SKU",
                    labelStyle: const TextStyle(color: Color(0xFF73461A)),
                    prefixIcon: const Icon(Icons.inventory_2_outlined, color: Color(0xFF73461A)),
                    filled: true,
                    fillColor: const Color(0xFFFAF3EB),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12.0),
                      borderSide: const BorderSide(color: Color(0xFFE6D7C3)),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12.0),
                      borderSide: const BorderSide(color: Color(0xFFE6D7C3)),
                    ),
                  ),
                  readOnly: true,
                  maxLines: null,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return "SKU tidak boleh kosong";
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 14.0),

                // Suggestion Field
                TextFormField(
                  controller: suggestion,
                  decoration: InputDecoration(
                    labelText: "Suggestion Location",
                    labelStyle: const TextStyle(color: Color(0xFF73461A)),
                    prefixIcon: const Icon(Icons.location_on_outlined, color: Color(0xFF73461A)),
                    filled: true,
                    fillColor: const Color(0xFFFAF3EB),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12.0),
                      borderSide: const BorderSide(color: Color(0xFFE6D7C3)),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12.0),
                      borderSide: const BorderSide(color: Color(0xFFE6D7C3)),
                    ),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return "Suggestion tidak boleh kosong";
                    }
                    return null;
                  },
                  readOnly: true,
                  maxLines: null,
                ),
                const SizedBox(height: 16.0),

                // Scan Barcode Button
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFCA9B68),
                    padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 12.0),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onPressed: () {
                    scanbarcode();
                  },
                  icon: const Icon(Icons.qr_code_scanner, color: Colors.white),
                  label: const Text(
                    'Scan Camera Barcode',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                ),
                const SizedBox(height: 16.0),

                // Scan Zebra Input Field
                TextFormField(
                  focusNode: _textFieldFocusNode,
                  controller: scan_zebra,
                  onChanged: _onTextChanged,
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: const Color(0xFFFFFDF9),
                    hintText: 'Tap & Scan Zebra Disini!',
                    hintStyle: TextStyle(color: Colors.grey.shade600, fontSize: 13),
                    prefixIcon: const Icon(Icons.scanner_rounded, color: Color(0xFF73461A)),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12.0),
                      borderSide: const BorderSide(color: Color(0xFF73461A)),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12.0),
                      borderSide: const BorderSide(color: Color(0xFFCA9B68)),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12.0),
                      borderSide: const BorderSide(color: Color(0xFF73461A), width: 1.5),
                    ),
                  ),
                ),
                const SizedBox(height: 16.0),

                // Barcode Barang & Barcode Rak Side-by-Side
                Row(
                  children: [
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.only(right: 6.0),
                        child: TextFormField(
                          controller: barcode_barang,
                          decoration: InputDecoration(
                            labelText: "Barcode Barang",
                            labelStyle: const TextStyle(fontSize: 12),
                            prefixIcon: Icon(
                              barcode_barang.text.isNotEmpty ? Icons.check_circle : Icons.qr_code,
                              color: barcode_barang.text.isNotEmpty ? Colors.green : Colors.grey,
                              size: 18,
                            ),
                            filled: true,
                            fillColor: barcode_barang.text.isNotEmpty ? const Color(0xFFE8F5E9) : Colors.grey.shade50,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10.0),
                            ),
                          ),
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return "Tidak boleh kosong";
                            }
                            return null;
                          },
                          readOnly: true,
                        ),
                      ),
                    ),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.only(left: 6.0),
                        child: TextFormField(
                          controller: barcode_rak,
                          decoration: InputDecoration(
                            labelText: "Barcode Rak",
                            labelStyle: const TextStyle(fontSize: 12),
                            prefixIcon: Icon(
                              barcode_rak.text.isNotEmpty ? Icons.check_circle : Icons.shelves,
                              color: barcode_rak.text.isNotEmpty ? Colors.green : Colors.grey,
                              size: 18,
                            ),
                            filled: true,
                            fillColor: barcode_rak.text.isNotEmpty ? const Color(0xFFE8F5E9) : Colors.grey.shade50,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10.0),
                            ),
                          ),
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return "Tidak boleh kosong";
                            }
                            return null;
                          },
                          readOnly: true,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24.0),

                // Save Button
                Center(
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF73461A),
                      padding: const EdgeInsets.symmetric(horizontal: 48, vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      minimumSize: const Size(160, 42),
                    ),
                    onPressed: () {
                      if (formkey.currentState!.validate()) {
                        _isButtonDisabled
                            ? null
                            : _update().then((value) {
                                if (value) {
                                  _showSnackbarAndRedirect(context);
                                } else {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                          content: Text("Data gagal disimpan!")));
                                }
                              });
                      }
                    },
                    child: _isButtonDisabled
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2,
                            ),
                          )
                        : const Text(
                            'Save',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                  ),
                )
              ],
            ),
          ),
        ),
      ),
    );
  }
}
