import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_barcode_scanner_plus/flutter_barcode_scanner_plus.dart';
import 'package:hayami_apps/edit_stock_location.dart';
import 'package:hayami_apps/login_screen.dart';
import 'package:http/http.dart' as http;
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

  String code = "";
  String getcode = "";

  Future scanbarcode() async {
    getcode = await FlutterBarcodeScanner.scanBarcode(
        "#009922", "CANCEL", true, ScanMode.DEFAULT);
    if (getcode != "-1" && getcode.isNotEmpty) {
      setState(() {
        code = getcode;
      });
    }
  }

  void _onTextChanged(String ambil_code) async {
    String cleanCode = ambil_code.trim();
    if (cleanCode.length < 6) return;

    setState(() {
      code = cleanCode;
    });
    _focusNode.unfocus();
  }

  Future getStockLocated() async {
    final uri = Uri.parse('https://hayami.id/apps/erp/api-hayami/get_stock_located.php?code=$code');
    final response =
        await http.get(uri, headers: {"Access-Control-Allow-Origin": "*"});

    if (response.statusCode == 200) {
      final List<dynamic> data = json.decode(response.body);
      return data.where((item) {
        final pcs = double.tryParse((item['pcs'] ?? item['qty_pcs'] ?? '0').toString()) ?? 0.0;
        return pcs > 0;
      }).toList();
    } else {
      throw Exception('Failed to load data');
    }
  }

  Future getStockUnlocated() async {
    final uri = Uri.parse('https://hayami.id/apps/erp/api-hayami/get_stock_unlocated.php?code=$code');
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
  }

  void _showAlertDialog(String title, String message) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: Text(title, style: const TextStyle(color: Color(0xFF73461A), fontWeight: FontWeight.bold)),
          content: Text(message),
          actions: <Widget>[
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: const Text('OK', style: TextStyle(color: Color(0xFF73461A), fontWeight: FontWeight.bold)),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFAF7F2),
      appBar: AppBar(
        title: const Text(
          "Pindah Stok Lokasi",
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        backgroundColor: const Color(0xFF73461A),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        actions: <Widget>[
          IconButton(
            icon: const Icon(Icons.logout_rounded, color: Colors.white),
            tooltip: 'Logout',
            onPressed: () {
              _logout();
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // User Badge Header & Zebra Scanner Card
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Container(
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
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        "Scan Barcode Barang / Rak",
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF73461A),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    focusNode: _focusNode,
                    controller: scan_zebra,
                    onChanged: _onTextChanged,
                    decoration: InputDecoration(
                      hintText: 'Tap & Scan Disini!',
                      hintStyle: TextStyle(color: Colors.grey.shade400, fontSize: 13),
                      prefixIcon: const Icon(Icons.qr_code_scanner_rounded, color: Color(0xFF73461A)),
                      suffixIcon: scan_zebra.text.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.clear_rounded, color: Colors.grey),
                              onPressed: () {
                                scan_zebra.clear();
                                setState(() {
                                  code = "";
                                });
                              },
                            )
                          : null,
                      filled: true,
                      fillColor: const Color(0xFFFAF3EB),
                      contentPadding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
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
                ],
              ),
            ),
          ),

          // FutureBuilder Results List
          Flexible(
            child: FutureBuilder(
              future: getStockLocated(),
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  print(snapshot.error);
                  return Center(
                    child: Text(
                      'Terjadi kesalahan memuat data',
                      style: TextStyle(color: Colors.grey.shade600),
                    ),
                  );
                }

                if (!snapshot.hasData) {
                  return const Center(
                    child: CircularProgressIndicator(color: Color(0xFF73461A)),
                  );
                }

                List list = snapshot.data as List;
                if (list.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.swap_horiz_rounded, size: 64, color: Colors.grey.shade300),
                        const SizedBox(height: 12),
                        Text(
                          code.isEmpty
                              ? "Silakan pindai barcode barang atau rak"
                              : "Stok tidak ditemukan untuk '$code'",
                          style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
                        ),
                      ],
                    ),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  itemCount: list.length,
                  itemBuilder: (context, index) {
                    var item = list[index];
                    bool isUnlocated = item['located'] == 'UNLOCATED';
                    String pcsVal = (item['pcs'] ?? item['qty_pcs'] ?? '0').toString();

                    return Container(
                      margin: const EdgeInsets.only(bottom: 12.0),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.03),
                            blurRadius: 8,
                            offset: const Offset(0, 3),
                          ),
                        ],
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Location Tag Header
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                                  decoration: BoxDecoration(
                                    color: isUnlocated
                                        ? const Color(0xFFFFEBEE)
                                        : const Color(0xFFFAF3EB),
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(
                                      color: isUnlocated
                                          ? const Color(0xFFFFCDD2)
                                          : const Color(0xFFE6D7C3),
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        isUnlocated
                                            ? Icons.warning_amber_rounded
                                            : Icons.location_on_outlined,
                                        size: 14,
                                        color: isUnlocated
                                            ? Colors.red.shade700
                                            : const Color(0xFF73461A),
                                      ),
                                      const SizedBox(width: 4),
                                      Text(
                                        item['located'] ?? '-',
                                        style: TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.bold,
                                          color: isUnlocated
                                              ? Colors.red.shade700
                                              : const Color(0xFF73461A),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const Spacer(),
                                Text(
                                  "Item #${index + 1}",
                                  style: TextStyle(fontSize: 11, color: Colors.grey.shade500),
                                ),
                              ],
                            ),
                            const Divider(height: 20, color: Color(0xFFF0E5D8)),

                            // SKU Info
                            _buildInfoRow("SKU", item['sku'] ?? '-', isBold: true),
                            const SizedBox(height: 8),

                            // Quantity Info (PCS only)
                            _buildInfoRow(
                              "Jumlah Stok",
                              "$pcsVal PCS",
                              valueColor: const Color(0xFFCA9B68),
                              isBold: true,
                            ),
                            const SizedBox(height: 12),

                            // Pindahkan Button
                            SizedBox(
                              width: double.infinity,
                              child: ElevatedButton.icon(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFF73461A),
                                  foregroundColor: Colors.white,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  padding: const EdgeInsets.symmetric(vertical: 10),
                                  elevation: 0,
                                ),
                                icon: const Icon(Icons.swap_horiz_rounded, size: 18),
                                label: const Text(
                                  'Pindahkan Stok',
                                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                                ),
                                onPressed: () async {
                                  await Navigator.of(context).push(
                                    MaterialPageRoute(
                                      builder: (context) => EditStockLocation(
                                        ListData: {
                                          "sku": (item['sku'] ?? '').toString(),
                                          "sku_view": (item['sku_view'] ?? item['sku'] ?? '').toString(),
                                          "located": (item['located'] ?? '').toString(),
                                          "qty": pcsVal,
                                          "lusin": "0",
                                          "pcs": pcsVal,
                                        },
                                      ),
                                    ),
                                  );
                                  setState(() {});
                                },
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: scanbarcode,
        icon: const Icon(Icons.qr_code_scanner_rounded, color: Colors.white),
        label: const Text('Scan Camera', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        backgroundColor: const Color(0xFFCA9B68),
        elevation: 3,
      ),
    );
  }

  Widget _buildInfoRow(String label, String value,
      {bool isBold = false, Color? valueColor}) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 90,
          child: Text(
            label,
            style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
          ),
        ),
        const Text(": ", style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
        Expanded(
          child: Text(
            value,
            style: TextStyle(
              fontSize: 12,
              fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
              color: valueColor ?? Colors.black87,
            ),
          ),
        ),
      ],
    );
  }
}
