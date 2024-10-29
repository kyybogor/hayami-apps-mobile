import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:hayami_apps/login_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'db_helper.dart';
import 'api_service.dart';
import 'package:http/http.dart' as http;
import 'package:flutter_barcode_scanner/flutter_barcode_scanner.dart';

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
  }

  void _onTextChanged(String ambil_code) async {
    setState(() {
      code = ambil_code;
      scan_zebra.text = "";
      _loadDataSkuBarcode(code);
      _checkData(widget.ListData['no_outbound'], code);
      // _checkQty();
    });
    // _focusNode.unfocus();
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

  @override
  void initState() {
    super.initState();
    _loadUserData();
    _loadData();
    dataFuture = _fetchAndLoadData();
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
    // print("barcode : " + barcode);
    // print("current time : " + _currentTime);
    try {
      await dbHelper.getCheckQty(
          table_outbound_check, no_inbound, barcode, _currentTime);
      _loadData();
      // _showAlertDialog('Info', 'Qty berhasil diupdate!');
    } catch (e) {
      String errorMessage = 'Terjadi kesalahan.';
      if (e is Exception) {
        errorMessage = e.toString(); // Ambil pesan dari exception
      }
      replaced_err = errorMessage.replaceAll('Exception: ', '');
      _showAlertDialog('Info', replaced_err);
      _loadData();
    }
    // await dbHelper
    //     .getCheckQty(table_outbound_check, no_inbound, barcode);
    // _loadData();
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
        content: Text('Sukses, SKU berhasil di cek!'),
        duration: Duration(seconds: 2), // Snackbar akan tampil selama 2 detik
      ),
    );

    // Tunggu selama 2 detik sebelum melakukan navigasi
    Future.delayed(Duration(seconds: 2), () {
      Navigator.pushReplacementNamed(context, "/outbound_last_check");
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Detail Outbound Check'),
      ),
      body: Column(
        children: [
          Column(
            // mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 16.0),
              Text("No. Outbound       : " + widget.ListData['no_outbound']),
              Text("Time Outbound     : " + widget.ListData['tgl']),
              Text("Checker By            : " +
                  (widget.ListData['checking_by'] == null
                      ? "-"
                      : widget.ListData['checking_by'])),
              Text("Time Checker        : " +
                  (widget.ListData['checking_date'] == null
                      ? "-"
                      : widget.ListData['checking_date'])),
              const SizedBox(height: 16.0),
            ],
          ),
          // ),
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Row(
              children: [
                Expanded(
                  child: TextFormField(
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
                                  _focusNode.unfocus();

                                  // setState(() {
                                  //   code = "";
                                  //   // scan_zebra.text = "";
                                  // });
                                },
                              )
                            : null,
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
            child: FutureBuilder<List<Map<String, dynamic>>>(
                future: dataFuture,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return Center(child: CircularProgressIndicator());
                  } else if (snapshot.hasError) {
                    return Center(child: Text('Error: ${snapshot.error}'));
                  } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
                    return Center(child: Text('No Data Found'));
                  } else {
                    return RefreshIndicator(
                      onRefresh: () async {
                        // await _fetchAndLoadData();
                        setState(() {
                          dataFuture = dbHelper.getData(table_outbound_check,
                              widget.ListData['no_outbound']);
                        });
                      },
                      child: ListView.builder(
                        itemCount: data.length,
                        itemBuilder: (context, index) {
                          final item = data[index];
                          return Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: Container(
                              color: item['qty'] == item['qty_check']
                                  ? Colors.greenAccent
                                  : Colors.grey[200],
                              child: ListTile(
                                title: Text(item['sku']),
                                subtitle: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    // Text(item['location']),
                                    Text("Qty\t\t\t\t\t\t\t\t\t\t\t\t\t\t\t: " +
                                        item['qty'] +
                                        " Lusin"),
                                    Text("Qty Check\t\t\t: " +
                                        item['qty_check'] +
                                        " Lusin"),
                                    // Text("Result\t\t\t: $item"),
                                  ],
                                ),
                                // trailing: IconButton(
                                //   icon: Icon(Icons.delete),
                                //   onPressed: () => _deleteData(item['id']),
                                // ),
                                // trailing: Checkbox(
                                //   value: item['isChecked'] == 1,
                                //   onChanged: (bool? value) {
                                //     _updateData(item['id'], value ?? false);
                                //   },
                                // ),
                                onTap: () => _deleteData(item['no_outbound']),
                                // onTap: () => _deleteDatabase(),
                              ),
                            ),
                          );
                        },
                      ),
                    );
                  }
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
                          // _checkingSelesai();
                          // final snackBar = SnackBar(
                          //   content: Text('Data Outbound berhasil dicek!'),
                          //   action: SnackBarAction(
                          //     label: 'Kembali',
                          //     onPressed: () {
                          //       // Tindakan untuk kembali ke screen sebelumnya
                          //       Navigator.pushReplacementNamed(
                          //           context, "/outbound_last_check");
                          //       // Navigator.pop(context);
                          //       // setState(() {});
                          //     },
                          //   ),
                          // );

                          // Menampilkan snackbar
                          // ScaffoldMessenger.of(context).showSnackBar(snackBar);
                          if (formKey.currentState!.validate()) {
                            // (qty_local == qty_check_local)
                            (qty_local != qty_check_local ||
                                    qty_check_local == 0)
                                ? _showAlertDialog(
                                    'Gagal', 'SKU belum di cek semua!')
                                // ? _showAlertDialog('Info', 'Qty belum dicek semua!')
                                : _checkingSelesai().then((value) {
                                    if (value) {
                                      _showSnackbarAndRedirect(context);
                                      // AlertDialog(
                                      //   title: Text('Info'),
                                      //   content: Text(
                                      //       "Sukses, SKU berhasil di cek!"),
                                      //   actions: <Widget>[
                                      //     TextButton(
                                      //       onPressed: () {
                                      //         Navigator.pushReplacementNamed(
                                      //             context,
                                      //             "/outbound_last_check");
                                      //         setState(() {});
                                      //       },
                                      //       child: Text('OK'),
                                      //     ),
                                      //   ],
                                      // );
                                      // final snackBar = SnackBar(
                                      //   content: Text(
                                      //       'Sukses, SKU berhasil di cek!'),
                                      //   duration: Duration(seconds: 2),
                                      //   action: SnackBarAction(
                                      //     label: 'Kembali',
                                      //     onPressed: () {
                                      //       // Tindakan untuk kembali ke screen sebelumnya
                                      //       // Navigator.pop(context);
                                      //       Navigator.pushReplacementNamed(
                                      //           context,
                                      //           "/outbound_last_check");
                                      //       setState(() {});
                                      //     },
                                      //   ),
                                      // );
                                      // ScaffoldMessenger.of(context)
                                      //     .showSnackBar(snackBar);
                                    }
                                  });
                            // :
                            // _showAlertDialog('Gagal', 'SKU belum di cek semua!');
                          }

                          //       // Menampilkan snackbar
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
        ],
      ),
      // floatingActionButton: FloatingActionButton.extended(
      //   onPressed: scanbarcode,
      //   icon: Icon(Icons.qr_code_scanner),
      //   label: Text(''),
      //   backgroundColor: Colors.yellow,
      // ),
      floatingActionButton: FloatingActionButton(
        onPressed: scanbarcode,
        child: Icon(Icons.qr_code_scanner),
        backgroundColor: Colors.yellow,
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
    );
  }
}
