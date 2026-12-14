import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:hayami_apps/login_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'db_helper.dart';
import 'api_service.dart';
import 'package:http/http.dart' as http;
import 'package:flutter_barcode_scanner_plus/flutter_barcode_scanner_plus.dart';

class OutboundCheck extends StatefulWidget {
  final Map ListData;
  const OutboundCheck({Key? key, required this.ListData}) : super(key: key);

  @override
  _OutboundCheckState createState() => _OutboundCheckState();
}

class _OutboundCheckState extends State<OutboundCheck> {
  final DBHelper dbHelper = DBHelper();
  final APIService apiService = APIService();
  List<Map<String, dynamic>> data = [];
  late Future<List<Map<String, dynamic>>> dataFuture;

  String qty_local = "";
  String qty_check_local = "";

  bool _isButtonDisabled = false;

  FocusNode _focusNode = FocusNode();

  TextEditingController scan_zebra = TextEditingController();

  String code = "";
  String getcode = "";

  String barcode_barang = "";

  Future scanbarcode() async {
    getcode = await FlutterBarcodeScanner.scanBarcode(
        "#009922", "CANCEL", true, ScanMode.DEFAULT);
    setState(() {
      code = getcode;
      _loadDataSkuBarcode(code);
      _checkData(widget.ListData['no_outbound'], code);
    });
    _focusNode.requestFocus();
  }

  void _onTextChanged(String ambil_code) async {
    String cleanCode = ambil_code.trim();
    if (cleanCode.length < 6) return;

    scan_zebra.clear();

    setState(() {
      code = cleanCode;
      _loadDataSkuBarcode(code);
      _checkData(widget.ListData['no_outbound'], code);
    });

    Future.microtask(() {
      if (mounted) {
        _focusNode.requestFocus();
      }
    });
  }

  final formKey = GlobalKey<FormState>();

  final _hiddenSkuController = TextEditingController();

  String? _id_user, _grup;

  String table_outbound_check = 'data_outbound_check';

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

  // get http => null;

  Future _checkingSelesai() async {
    setState(() {
      _isButtonDisabled = true;
    });

    final currentData = await dbHelper.getData(
        table_outbound_check, widget.ListData['no_outbound']);

    List<Map<String, dynamic>> itemsList = currentData.map((item) {
      return {
        'sku': item['sku'],
        'qty_check': item['qty_check'],
      };
    }).toList();

    var url = 'https://hayami.id/apps/erp/api-hayami/checking_outbound.php';
    final response = await http.post(Uri.parse(url), body: {
      'no_outbound': widget.ListData['no_outbound'],
      'checking_by': _id_user ?? '',
      'items': jsonEncode(itemsList),
    });

    if (response.statusCode == 200) {
      setState(() {
        _isButtonDisabled = false;
      });
      return true;
    }

    setState(() {
      _isButtonDisabled = false;
    });
    return false;
  }

  @override
  void initState() {
    super.initState();
    _loadUserData();
    _loadData();
    dataFuture = _fetchAndLoadData();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _focusNode.requestFocus();
      }
    });
  }

  void _loadData() async {
    final dbData = await dbHelper.getData(
        table_outbound_check, widget.ListData['no_outbound']);
    setState(() {
      data = dbData;
    });
  }

  void _loadDataSkuBarcode(String barcode) async {
    print("barcode : " + barcode);
    final dbData = await dbHelper.getDataCheck(
        table_outbound_check, widget.ListData['no_outbound'], barcode);
    print("dbData $dbData");
    setState(() {
      data = dbData;
    });
  }

  Future<List<Map<String, dynamic>>> _fetchAndLoadData() async {
    await _fetchAndSaveData();
    return await dbHelper.getData(
        table_outbound_check, widget.ListData['no_outbound']);
  }

  Future<void> _fetchAndSaveData() async {
    try {
      final apiData =
          await apiService.fetchDataCheck(widget.ListData['no_outbound'], '');
      print("no_outbound : " + widget.ListData['no_outbound']);
      bool exists = await dbHelper.dataExists(
          table_outbound_check, widget.ListData['no_outbound']);
      if (!exists) {
        for (var item in apiData) {
          await dbHelper.insertData(table_outbound_check, item);
        }
        // await dbHelper.insertData(item);
        _loadData();
      } else {
        _loadData();
      }
    } catch (e) {
      print('Failed to fetch data: $e');
    }
  }

  void _deleteData(String id) async {
    await dbHelper.deleteData(table_outbound_check, id);
    _loadData();
  }

  String _currentTime = '';

  void _checkData(String no_inbound, String barcode) async {
    final now = DateTime.now();
    String replaced_err = "";
    setState(() {
      _currentTime = '${now.hour}:${now.minute}:${now.second}';
    });
    try {
      await dbHelper.getCheckQty(
          table_outbound_check, no_inbound, barcode, _currentTime);
      _loadData();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const Icon(Icons.check_circle_outline_rounded, color: Colors.white, size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Berhasil memindai barcode: $barcode',
                  style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w500),
                ),
              ),
            ],
          ),
          duration: const Duration(seconds: 2),
          backgroundColor: const Color(0xFF73461A),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          margin: const EdgeInsets.all(12),
        ),
      );
    } catch (e) {
      String errorMessage = 'Terjadi kesalahan.';
      if (e is Exception) {
        errorMessage = e.toString();
      }
      replaced_err = errorMessage.replaceAll('Exception: ', '');
      _showAlertDialog('Info', replaced_err);
      _loadData();
    }
  }

  void _deleteDatabase() async {
    await dbHelper.deleteDB();
    _loadData();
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
                _focusNode.requestFocus();
              },
              child: const Text('OK'),
            ),
          ],
        );
      },
    );
  }

  void _confirmReload() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          title: const Row(
            children: [
              Icon(Icons.warning_amber_rounded, color: Colors.orange, size: 24),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Konfirmasi Reload',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
          content: const Text(
            'Apakah Anda yakin ingin memuat ulang data? Hasil pengecekan lokal akan di-reset.',
            style: TextStyle(fontSize: 14),
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                _focusNode.requestFocus();
              },
              child: const Text('Batal', style: TextStyle(color: Colors.grey)),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF73461A),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              onPressed: () async {
                Navigator.of(context).pop();
                await _reloadData();
              },
              child: const Text(
                'Ya, Reload',
                style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        );
      },
    );
  }

  Future<void> _reloadData() async {
    await dbHelper.deleteData(
        table_outbound_check, widget.ListData['no_outbound']);
    await _fetchAndSaveData();
    setState(() {
      dataFuture = dbHelper.getData(
          table_outbound_check, widget.ListData['no_outbound']);
    });
    if (mounted) {
      _focusNode.requestFocus();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Row(
            children: [
              Icon(Icons.refresh_rounded, color: Colors.white, size: 20),
              SizedBox(width: 8),
              Text('Data berhasil dimuat ulang'),
            ],
          ),
          duration: const Duration(seconds: 2),
          backgroundColor: const Color(0xFF73461A),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          margin: const EdgeInsets.all(12),
        ),
      );
    }
  }

  void _showSnackbarAndRedirect(BuildContext context) {
    // Tampilkan Snackbar
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Sukses, SKU berhasil di cek!'),
        duration: Duration(seconds: 2), // Snackbar akan tampil selama 2 detik
      ),
    );

    // Tunggu selama 2 detik sebelum melakukan navigasi
    Future.delayed(Duration(seconds: 2), () {
      Navigator.pushReplacementNamed(context, "/outbound_last_check");
    });
  }

  String _formatQtyWithLusin(dynamic rawQty) {
    if (rawQty == null || rawQty.toString().isEmpty) return "0 PCS / 0 Lusin";
    double pcs = double.tryParse(rawQty.toString()) ?? 0.0;
    if (pcs < 0) pcs = 0.0;
    double lusin = pcs / 12.0;

    String pcsText = (pcs % 1 == 0) ? pcs.toInt().toString() : pcs.toStringAsFixed(2);
    String lusinText = (lusin % 1 == 0) ? lusin.toInt().toString() : lusin.toStringAsFixed(2);

    return "$pcsText PCS / $lusinText Lusin";
  }

  Widget _buildHeaderRow(String label, String value) {
    return Row(
      children: [
        SizedBox(
          width: 110,
          child: Text(
            label,
            style: TextStyle(fontSize: 12, color: Colors.grey.shade700),
          ),
        ),
        const Text(": ", style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Colors.black87),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFAF7F2),
      appBar: AppBar(
        title: const Text('Detail Outbound Check'),
        backgroundColor: const Color(0xFF73461A),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded, color: Colors.white),
            tooltip: 'Reload Data',
            onPressed: _confirmReload,
          ),
        ],
      ),
      body: Column(
        children: [
          // Header Information Card
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14.0),
              decoration: BoxDecoration(
                color: const Color(0xFFFAF3EB),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: const Color(0xFFE6D7C3)),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.03),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  ),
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
                          "No. Outbound: ${widget.ListData['no_outbound'] ?? '-'}",
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                            color: Color(0xFF73461A),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const Divider(height: 16, thickness: 1, color: Color(0xFFE6D7C3)),
                  _buildHeaderRow("Time Outbound", widget.ListData['tgl']?.toString() ?? '-'),
                  const SizedBox(height: 4),
                  _buildHeaderRow(
                    "Checker By",
                    widget.ListData['checking_by'] == null || widget.ListData['checking_by'] == ""
                        ? "-"
                        : widget.ListData['checking_by'].toString(),
                  ),
                  const SizedBox(height: 4),
                  _buildHeaderRow(
                    "Time Checker",
                    widget.ListData['checking_date'] == null || widget.ListData['checking_date'] == ""
                        ? "-"
                        : widget.ListData['checking_date'].toString(),
                  ),
                ],
              ),
            ),
          ),

          // Scan Zebra Input Field
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: TextFormField(
              focusNode: _focusNode,
              autofocus: true,
              controller: scan_zebra,
              onChanged: _onTextChanged,
              onFieldSubmitted: (value) {
                if (value.trim().isNotEmpty) {
                  _onTextChanged(value);
                }
                scan_zebra.clear();
                _focusNode.requestFocus();
              },
              decoration: InputDecoration(
                filled: true,
                fillColor: const Color(0xFFFFFDF9),
                hintText: 'Tap & Scan Disini!',
                hintStyle: TextStyle(color: Colors.grey.shade600, fontSize: 13),
                prefixIcon: const Icon(Icons.scanner_rounded, color: Color(0xFF73461A)),
                suffixIcon: scan_zebra.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear_rounded),
                        onPressed: () {
                          scan_zebra.clear();
                          _focusNode.requestFocus();
                        },
                      )
                    : null,
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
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
          ),
          const SizedBox(height: 12),

          // Product List Area
          Expanded(
            child: FutureBuilder<List<Map<String, dynamic>>>(
              future: dataFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(
                    child: CircularProgressIndicator(
                      valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF73461A)),
                    ),
                  );
                } else if (snapshot.hasError) {
                  return Center(
                    child: Text(
                      'Error: ${snapshot.error}',
                      style: const TextStyle(color: Colors.redAccent),
                    ),
                  );
                } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  return Center(
                    child: Text(
                      'Belum ada data barang',
                      style: TextStyle(color: Colors.grey.shade600),
                    ),
                  );
                } else {
                  return ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                    itemCount: data.length,
                    itemBuilder: (context, index) {
                      final item = data[index];
                      double reqPcs = double.tryParse(item['qty']?.toString() ?? '0') ?? 0.0;
                      double checkPcs = double.tryParse(item['qty_check']?.toString() ?? '0') ?? 0.0;
                      if (checkPcs < 0) checkPcs = 0.0;
                      final bool isComplete = (checkPcs >= reqPcs && reqPcs > 0);

                      return Padding(
                        padding: const EdgeInsets.only(bottom: 10.0),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 250),
                          decoration: BoxDecoration(
                            color: isComplete ? const Color(0xFFE8F5E9) : Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: isComplete ? const Color(0xFFA5D6A7) : const Color(0xFFE6D7C3),
                              width: 1.2,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.03),
                                blurRadius: 4,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: ListTile(
                            contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                            title: Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    item['sku'] ?? '',
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 13,
                                      color: isComplete ? Colors.green.shade900 : Colors.black87,
                                    ),
                                  ),
                                ),
                                if (isComplete)
                                  const Icon(Icons.check_circle_rounded, color: Colors.green, size: 20),
                              ],
                            ),
                            subtitle: Padding(
                              padding: const EdgeInsets.only(top: 6.0),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    "Qty Request : ${_formatQtyWithLusin(item['qty'])}",
                                    style: TextStyle(fontSize: 11, color: Colors.grey.shade700),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    "Qty Check   : ${_formatQtyWithLusin(item['qty_check'])}",
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.bold,
                                      color: isComplete ? Colors.green.shade800 : const Color(0xFF73461A),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  );
                }
              },
            ),
          ),

          // Save Form Button Section
          Form(
            key: formKey,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16.0, 6.0, 90.0, 14.0),
              child: Align(
                alignment: Alignment.centerLeft,
                child: widget.ListData['status'] == 'Y'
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
                            (qty_local != qty_check_local || qty_check_local == "0")
                                ? _showAlertDialog('Gagal', 'SKU belum di cek semua!')
                                : _checkingSelesai().then((value) {
                                    if (value) {
                                      _showSnackbarAndRedirect(context);
                                    }
                                  });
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
          ),
        ],
      ),
      floatingActionButton: widget.ListData['status'] == 'Y'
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
