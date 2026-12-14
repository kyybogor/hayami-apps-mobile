import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_barcode_scanner_plus/flutter_barcode_scanner_plus.dart';
import 'package:hayami_apps/login_screen.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class EditStockLocation extends StatefulWidget {
  final Map ListData;
  const EditStockLocation({Key? key, required this.ListData}) : super(key: key);

  @override
  State<EditStockLocation> createState() => _EditStockLocationState();
}

class _EditStockLocationState extends State<EditStockLocation> {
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

  final formkey = GlobalKey<FormState>();

  FocusNode _focusNode = FocusNode();

  bool _isButtonDisabled = false;

  String code = "";
  String getcode = "";

  Future scanbarcode() async {
    getcode = await FlutterBarcodeScanner.scanBarcode(
        "#009922", "CANCEL", true, ScanMode.DEFAULT);
    if (getcode != "-1" && getcode.isNotEmpty) {
      setState(() {
        code = getcode;
        lokasi_tujuan.text = code;
      });
    }
  }

  @override
  void initState() {
    getQtyLocated();
    _loadUserData();
    super.initState();
  }

  TextEditingController sku = TextEditingController();
  TextEditingController located = TextEditingController();
  TextEditingController qty = TextEditingController();
  TextEditingController lusin_sumber = TextEditingController();
  TextEditingController pcs_sumber = TextEditingController();
  TextEditingController lokasi_tujuan = TextEditingController();
  TextEditingController qty_tujuan = TextEditingController();
  TextEditingController pcs_tujuan = TextEditingController();
  TextEditingController scan_zebra = TextEditingController();

  String get_lusin = "";
  String get_pcs = "";

  Future getQtyLocated() async {
    final uri = Uri.http(
        'hayami.id/apps/erp',
        '/api-hayami/get_qty_located.php',
        {"sku": (widget.ListData['sku'] ?? '').toString(), "located": (widget.ListData['located'] ?? '').toString()});
    final response =
        await http.get(uri, headers: {"Access-Control-Allow-Origin": "*"});

    if (response.statusCode == 200) {
      setState(() {
        print(response.body);
        final data = json.decode(response.body);
        if (data != null) {
          get_lusin = (data['lusin'] ?? '0').toString();
          get_pcs = (data['pcs'] ?? data['qty_pcs'] ?? '0').toString();
        }
      });
    } else {
      print("error loading qty located");
    }
  }

  Future<Map<String, dynamic>> _move() async {
    setState(() {
      _isButtonDisabled = true;
    });

    qty_tujuan.text = pcs_tujuan.text;

    try {
      final response = await http.post(
          Uri.parse("https://hayami.id/apps/erp/api-hayami/edit_stock_located.php"),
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
        _isButtonDisabled = false;
      });

      if (response.statusCode == 200) {
        print(response.body);
        final res = json.decode(response.body);
        if (res['pesan'] == 'Sukses') {
          return {'success': true, 'message': 'Sukses'};
        } else {
          return {'success': false, 'message': res['error'] ?? 'Data gagal disimpan'};
        }
      }
    } catch (e) {
      print(e);
    }

    setState(() {
      _isButtonDisabled = false;
    });
    return {'success': false, 'message': 'Terjadi kesalahan koneksi server'};
  }

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  void _showSnackbarAndRedirect(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Sukses, Data berhasil dipindahkan!'),
        duration: Duration(seconds: 2),
        backgroundColor: Color(0xFF73461A),
      ),
    );

    Future.delayed(const Duration(seconds: 2), () {
      Navigator.pushReplacementNamed(context, "/move_stock_location");
    });
  }

  void _onTextChanged(String code) async {
    setState(() {
      scan_zebra.text = "";
      lokasi_tujuan.text = code;
    });
    _focusNode.unfocus();
  }

  @override
  Widget build(BuildContext context) {
    sku.text = (widget.ListData['sku_view'] ?? widget.ListData['sku'] ?? '').toString();
    located.text = (widget.ListData['located'] ?? '').toString();
    String pcsVal = (widget.ListData['pcs'] ?? widget.ListData['qty'] ?? '0').toString();
    qty.text = pcsVal;
    lusin_sumber.text = "0";
    pcs_sumber.text = pcsVal;
    if (pcs_tujuan.text.isEmpty) {
      pcs_tujuan.text = pcsVal;
      qty_tujuan.text = pcsVal;
    }

    String skuDisplay = sku.text.isNotEmpty ? sku.text : '-';
    String locatedDisplay = located.text.isNotEmpty ? located.text : '-';

    return Scaffold(
      backgroundColor: const Color(0xFFFAF7F2),
      appBar: AppBar(
        title: const Text(
          "Pindahkan Stok",
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        backgroundColor: const Color(0xFF73461A),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Product & Location Summary Card
              Container(
                padding: const EdgeInsets.all(16.0),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.04),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      children: [
                        Icon(Icons.inventory_2_outlined, color: Color(0xFF73461A), size: 20),
                        SizedBox(width: 8),
                        Text(
                          "Informasi Barang Asal",
                          style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Color(0xFF73461A)),
                        ),
                      ],
                    ),
                    const Divider(height: 20, color: Color(0xFFF0E5D8)),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(width: 100, child: Text("SKU", style: TextStyle(fontSize: 12, color: Colors.grey))),
                        const Text(": ", style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                        Expanded(child: Text(skuDisplay, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold))),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        const SizedBox(width: 100, child: Text("Lokasi Asal", style: TextStyle(fontSize: 12, color: Colors.grey))),
                        const Text(": ", style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                        Expanded(
                          child: Text(
                            locatedDisplay,
                            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF73461A)),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        const SizedBox(width: 100, child: Text("Stok Asal (PCS)", style: TextStyle(fontSize: 12, color: Colors.grey))),
                        const Text(": ", style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                        Expanded(
                          child: Text(
                            "$pcsVal PCS",
                            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFFCA9B68)),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              // Destination Location & Qty Form Card
              Container(
                padding: const EdgeInsets.all(16.0),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.04),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Form(
                  key: formkey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Row(
                        children: [
                          Icon(Icons.edit_location_alt_outlined, color: Color(0xFF73461A), size: 20),
                          SizedBox(width: 8),
                          Text(
                            "Form Tujuan Pemindahan",
                            style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Color(0xFF73461A)),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),

                      // Zebra Scanner Input
                      TextFormField(
                        focusNode: _focusNode,
                        controller: scan_zebra,
                        onChanged: _onTextChanged,
                        decoration: InputDecoration(
                          hintText: 'Tap & Scan Tujuan Rak Disini!',
                          hintStyle: TextStyle(color: Colors.grey.shade400, fontSize: 13),
                          prefixIcon: const Icon(Icons.qr_code_scanner_rounded, color: Color(0xFF73461A)),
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
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12.0),
                            borderSide: const BorderSide(color: Color(0xFF73461A), width: 2),
                          ),
                        ),
                      ),

                      const SizedBox(height: 14),

                      // Lokasi Tujuan Display Field
                      TextFormField(
                        controller: lokasi_tujuan,
                        readOnly: true,
                        decoration: InputDecoration(
                          labelText: "Lokasi Tujuan",
                          labelStyle: const TextStyle(color: Color(0xFF73461A), fontSize: 13),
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
                          if (value == null || value.trim().isEmpty) {
                            return "Tujuan Rak tidak boleh kosong!";
                          }
                          return null;
                        },
                      ),

                      const SizedBox(height: 14),

                      // Qty Tujuan (PCS) Field
                      TextFormField(
                        controller: pcs_tujuan,
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        onChanged: (val) {
                          qty_tujuan.text = val;
                        },
                        decoration: InputDecoration(
                          labelText: "Jumlah Qty Dipindahkan (PCS)",
                          labelStyle: const TextStyle(color: Color(0xFF73461A), fontSize: 13),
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
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12.0),
                            borderSide: const BorderSide(color: Color(0xFF73461A), width: 2),
                          ),
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return "Jumlah Qty dipindahkan wajib diisi!";
                          }
                          double valNum = double.tryParse(value) ?? 0;
                          if (valNum <= 0) {
                            return "Jumlah Qty harus lebih dari 0!";
                          }
                          return null;
                        },
                      ),

                      const SizedBox(height: 20),

                      // Submit Button
                      SizedBox(
                        width: double.infinity,
                        height: 48,
                        child: ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF73461A),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                            elevation: 2,
                          ),
                          onPressed: () {
                            if (formkey.currentState!.validate()) {
                              if (!_isButtonDisabled) {
                                _move().then((res) {
                                  if (res['success'] == true) {
                                    _showSnackbarAndRedirect(context);
                                  } else {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text(res['message'] ?? "Data gagal disimpan!"),
                                        backgroundColor: Colors.red,
                                      ),
                                    );
                                  }
                                });
                              }
                            }
                          },
                          icon: _isButtonDisabled
                              ? const SizedBox.shrink()
                              : const Icon(Icons.check_circle_outline_rounded, color: Colors.white, size: 20),
                          label: _isButtonDisabled
                              ? const SizedBox(
                                  width: 24,
                                  height: 24,
                                  child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5),
                                )
                              : const Text(
                                  'PINDAHKAN STOK',
                                  style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14),
                                ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: scanbarcode,
        icon: const Icon(Icons.qr_code_scanner_rounded, color: Colors.white),
        label: const Text('Scan Camera Rak', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        backgroundColor: const Color(0xFFCA9B68),
        elevation: 3,
      ),
    );
  }
}
