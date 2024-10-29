import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:hayami_apps/add_delivery.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'main.dart';
import 'edit_product.dart';
import 'inbound_todo_list.dart';
import 'outbound_todo_list.dart';
import 'detail_inbound.dart';
import 'detail_outbound.dart';
import 'edit_delivery.dart';
import 'package:flutter_barcode_scanner/flutter_barcode_scanner.dart';

class DeliveryStatus extends StatefulWidget {
  const DeliveryStatus({super.key});

  @override
  State<DeliveryStatus> createState() => _DeliveryStatusState();
}

class _DeliveryStatusState extends State<DeliveryStatus> {
  int _selectedTab = 0;
  int myIndex = 0;

  List<Map<String, dynamic>> _allData = [];
  List<Map<String, dynamic>> _filteredData = [];
  // String _filter = '';
  String _customerFilter = '';
  String _kotaFilter = '';
  String _personFilter = '';
  String _dateFilter = '';
  DateTime? _selectedDate;

  TextEditingController _filterDate = TextEditingController();

  bool _ascending = true;
  int _sortColumnIndex = 0; // Column index of 'date' column

  _changeTab(int index) {
    setState(() {
      _selectedTab = index;
    });
  }

  String? _id_user, _grup, _id_supir;

  Future<void> _loadUserData() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    setState(() {
      _id_supir = prefs.getString('id_supir');
      _id_user = prefs.getString('id_user');
      _grup = prefs.getString('grup');
    });
  }

  String code = "";
  String getcode = "";

  Future scanbarcode() async {
    getcode = await FlutterBarcodeScanner.scanBarcode(
        "#009922", "CANCEL", true, ScanMode.DEFAULT);
    setState(() {
      code = getcode;
      fetchData();
    });
  }

  Future<void> fetchData() async {
    // var url = 'https://hayami.id/apps/erp/api-hayami-dev/get_outbound.php';
    final uri = Uri.http(
        'hayami.id',
        '/apps/erp/api-hayami-dev/get_delivery_status.php',
        {"no_outbound": code});
    final response =
        await http.get(uri, headers: {"Access-Control-Allow-Origin": "*"});
    if (response.statusCode == 200) {
      print(response.body);
      List<dynamic> data = json.decode(response.body);
      setState(() {
        _allData = data.map((item) => item as Map<String, dynamic>).toList();
        _filteredData = _allData;
      });
    } else {
      throw Exception('Failed to load data');
    }
    // return json.decode(response.body);
    // if (response.statusCode == 200) {
    //   setState(() {
    //     _loading = false;
    //   });
    //   return json.decode(response.body);
    // }
  }

  Future getDelivery() async {
    // var url = 'https://hayami.id/apps/erp/api-hayami-dev/get_delivery_status.php';
    // var response = await http.get(Uri.parse(url));

    final uri = Uri.http(
        'hayami.id',
        '/apps/erp/api-hayami-dev/get_delivery_status.php',
        {"no_outbound": code});
    final response =
        await http.get(uri, headers: {"Access-Control-Allow-Origin": "*"});

    return json.decode(response.body);
  }

  @override
  void initState() {
    setState(() {});
    _loadUserData();
    fetchData();
    super.initState();
  }

  void _filterData() {
    setState(() {
      // _filter = query;
      _filteredData = _allData.where((item) {
        DateTime itemDate = DateTime.parse(item['tgl']);
        // print(item);
        return item['id_cust']
                .toLowerCase()
                .contains(_customerFilter.toLowerCase()) &&
            item['ekspedisi']
                .toLowerCase()
                .contains(_personFilter.toLowerCase()) &&
            item['kota'].toLowerCase().contains(_kotaFilter.toLowerCase()) &&
            item['tgl'].toLowerCase().contains(_dateFilter.toLowerCase());
      }).toList();
    });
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

  String replaceFirstTwoCharacters(String input, String replacement) {
    if (input.length < 2) {
      // Jika string kurang dari 2 karakter, gantikan seluruh string
      return replacement;
    } else {
      return replacement + input.substring(2);
    }
  }

  void _logout(BuildContext context) {
    // Implementasikan logika logout Anda di sini, misalnya membersihkan sesi
    // Anda mungkin ingin menghapus token atau status pengguna dari penyimpanan lokal
    // Setelah itu, navigasikan pengguna kembali ke layar login

    Navigator.pushReplacementNamed(context, '/login_screen');
  }

  void _pickDate() async {
    DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2101),
    );

    if (pickedDate != null && pickedDate != _selectedDate)
      setState(() {
        _selectedDate = pickedDate;
      });
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2101),
    );

    if (picked != null) {
      setState(() {
        _filterDate.text = "${picked.toLocal()}"
            .split(' ')[0]; // Format tanggal sesuai kebutuhan Anda
        _dateFilter = "${picked.toLocal()}".split(' ')[0];
        _filterData();
      });
    }
  }

  void _sortData(int columnIndex, bool ascending) {
    setState(() {
      _sortColumnIndex = columnIndex;
      _ascending = ascending;

      _allData.sort((a, b) {
        String dateA = a['tgl'];
        String dateB = b['tgl'];
        return _ascending ? dateA.compareTo(dateB) : dateB.compareTo(dateA);
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    var screenSize = MediaQuery.of(context).size;
    return Scaffold(
      appBar: AppBar(
        // backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: Text("Delivery"),
        actions: <Widget>[
          IconButton(
            icon: Icon(Icons.logout),
            onPressed: () {
              _logout(context);
            },
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: <Widget>[
                Text(
                  'ID: $_id_user',
                  style: TextStyle(fontSize: 18),
                ),
                // Text(
                //   'Grup: $_grup',
                //   //  style: TextStyle(fontSize: 24),
                // ),
              ],
            ),
            const SizedBox(height: 16.0),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _filterDate,
                    // controller: _filterDate,
                    decoration: InputDecoration(
                      labelText: 'Filter Date',
                      border: OutlineInputBorder(),
                    ),
                    onTap: () => _selectDate(context),
                    // onChanged: (value) {
                    //   _dateFilter = value;
                    //   _filterData();
                    // },
                  ),
                ),
                SizedBox(width: 16.0),
                Expanded(
                  child: TextField(
                    decoration: InputDecoration(
                      labelText: 'Filter Kota',
                      border: OutlineInputBorder(),
                    ),
                    onChanged: (value) {
                      _kotaFilter = value;
                      _filterData();
                    },
                  ),
                ),
              ],
            ),
            SizedBox(height: 16.0),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    // controller: _filterDate,
                    decoration: InputDecoration(
                      labelText: 'Filter Status',
                      border: OutlineInputBorder(),
                    ),
                    onChanged: (value) {
                      _personFilter = value;
                      _filterData();
                    },
                  ),
                ),
                SizedBox(width: 16.0),
                Expanded(
                  child: TextField(
                    decoration: InputDecoration(
                      labelText: 'Filter Customer',
                      border: OutlineInputBorder(),
                    ),
                    onChanged: (value) {
                      _customerFilter = value;
                      _filterData();
                    },
                  ),
                ),
              ],
            ),
            SizedBox(height: 16.0),
            _allData.isEmpty
                ? CircularProgressIndicator()
                : Expanded(
                    child: SingleChildScrollView(
                      // scrollDirection: Axis.vertical,
                      child: DataTable(
                        sortColumnIndex: _sortColumnIndex,
                        sortAscending: _ascending,
                        headingRowColor: WidgetStateColor.resolveWith(
                            (states) => Colors.lightBlueAccent),
                        horizontalMargin: 0,
                        border: TableBorder.all(),
                        columnSpacing: 0,
                        // columns: [
                        //   DataColumn(
                        //       label: Container(
                        //           width: 100, // Set the width of the column
                        //           child: Text('No. DO'))),
                        //   DataColumn(label: Text('Customer')),
                        //   DataColumn(label: Text('Lusin')),
                        //   DataColumn(label: Text('Action')),
                        // ],
                        columns: [
                          DataColumn(
                            label: Expanded(
                                child: Text(
                              'Date',
                              textAlign: TextAlign.center,
                            )),
                            onSort: (columnIndex, ascending) {
                              _sortData(columnIndex, ascending);
                            },
                          ),
                          DataColumn(
                              label: Expanded(
                                  child: Text(
                            'Customer',
                            textAlign: TextAlign.center,
                          ))),
                          DataColumn(
                              label: Expanded(
                                  child: Text(
                            'Expedisi',
                            textAlign: TextAlign.center,
                          ))),
                        ],
                        rows: _filteredData.map((item) {
                          return DataRow(cells: [
                            DataCell(Container(
                                width: screenSize.width * 0.25,
                                child: Column(
                                  children: [
                                    Expanded(
                                        child: Text(item['outbound_date'],
                                            textAlign: TextAlign.center)),
                                  ],
                                ))),
                            DataCell(Container(
                                width: screenSize.width * 0.4,
                                child: Column(
                                  children: [
                                    // Expanded(
                                    //     child: Text(item['no_do'],
                                    //         textAlign: TextAlign.center)),
                                    Expanded(
                                        child: Text(item['customer'] ?? '',
                                            textAlign: TextAlign.center)),
                                  ],
                                ))),
                            DataCell(Container(
                                width: screenSize.width * 0.25,
                                child: Column(
                                  children: [
                                    Expanded(
                                        child: Text(item['ekspedisi'] ?? '',
                                            textAlign: TextAlign.center)),
                                    // Expanded(
                                    //     child: Text(
                                    //   item['tgl'] ?? '',
                                    //   textAlign: TextAlign.center,
                                    // )),
                                    Expanded(
                                        child: item['file'] == ''
                                            ? ElevatedButton(
                                                onPressed: () async {
                                                  await Navigator.of(context)
                                                      .push(MaterialPageRoute(
                                                          builder: (context) =>
                                                              EditDelivery(
                                                                ListData: {
                                                                  "no_sj": item[
                                                                      'id_do1'],
                                                                  "tgl": item[
                                                                          'tgl'] +
                                                                      " " +
                                                                      item[
                                                                          'jam'],
                                                                  "nama_customer":
                                                                      item[
                                                                          'id_cust'],
                                                                  "ekspedisi": item[
                                                                      'ekspedisi'],
                                                                  "no_resi": item[
                                                                      'resi'],
                                                                  "foto_resi":
                                                                      item[
                                                                          'file'],
                                                                  "notes": item[
                                                                      'remark2'],
                                                                  "alamat": item[
                                                                      'address'],
                                                                  "deliver_by":
                                                                      item[
                                                                          'deliver_by'],
                                                                },
                                                              )));
                                                  setState(() {});
                                                },
                                                style: ElevatedButton.styleFrom(
                                                  backgroundColor: Colors
                                                      .orange, // Background color
                                                  // shape:
                                                  //     CircleBorder(), // Make the button circular
                                                ),
                                                // child: Icon(
                                                //   Icons.remove_red_eye,
                                                //   color: Colors.white,
                                                // ),
                                                child: Text(
                                                  'Edit',
                                                  style: TextStyle(
                                                      color: Colors.white),
                                                ),
                                              )
                                            : ElevatedButton(
                                                onPressed: () async {
                                                  await Navigator.of(context)
                                                      .push(MaterialPageRoute(
                                                          builder: (context) =>
                                                              EditDelivery(
                                                                ListData: {
                                                                  "no_sj": item[
                                                                      'id_do1'],
                                                                  "tgl": item[
                                                                          'tgl'] +
                                                                      " " +
                                                                      item[
                                                                          'jam'],
                                                                  "nama_customer":
                                                                      item[
                                                                          'id_cust'],
                                                                  "ekspedisi": item[
                                                                      'ekspedisi'],
                                                                  "no_resi": item[
                                                                      'resi'],
                                                                  "foto_resi":
                                                                      item[
                                                                          'file'],
                                                                  "notes": item[
                                                                      'remark2'],
                                                                  "alamat": item[
                                                                      'address'],
                                                                  "deliver_by":
                                                                      item[
                                                                          'deliver_by'],
                                                                },
                                                              )));
                                                  setState(() {});
                                                },
                                                style: ElevatedButton.styleFrom(
                                                    // backgroundColor: const Color.fromRGBO(33, 150, 243, 1), // Background color
                                                    backgroundColor: Colors.blue
                                                    // shape:
                                                    //     CircleBorder(), // Make the button circular
                                                    ),
                                                // child: Icon(
                                                //   Icons.remove_red_eye,
                                                //   color: Colors.white,
                                                // ),
                                                child: Text(
                                                  'Detail',
                                                  style: TextStyle(
                                                      color: Colors.white),
                                                ),
                                              )),
                                    const SizedBox(height: 8.0),
                                  ],
                                ))),
                          ]);
                        }).toList(),
                      ),
                    ),
                  ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: scanbarcode,
        icon: Icon(Icons.qr_code_scanner),
        label: Text('Scan SJ'),
        backgroundColor: Colors.yellow,
      ),
      // body:
    );
  }
}
