import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:hayami_apps/add_expense_bensin.dart';
import 'package:hayami_apps/detail_expense.dart';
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

class PoDirect extends StatefulWidget {
  const PoDirect({super.key});

  @override
  State<PoDirect> createState() => _PoDirectState();
}

class _PoDirectState extends State<PoDirect> {
  int _selectedTab = 0;
  int myIndex = 1;

  List<Map<String, dynamic>> _allData = [];
  List<Map<String, dynamic>> _filteredData = [];
  // String _filter = '';
  String _customerFilter = '';
  String _noPoFilter = '';
  String _dateFilter = '';

  String? _id_user, _grup, _id_supir;

  bool _ascending = true;
  int _sortColumnIndex = 0; // Column index of 'date' column

  TextEditingController _filterDate = TextEditingController();

  Future<void> _loadUserData() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    setState(() {
      _id_supir = prefs.getString('id_supir');
      _id_user = prefs.getString('id_user');
      _grup = prefs.getString('grup');
    });
  }

  Future<String?> getIdSupir() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.getString('id_supir');
  }

  _changeTab(int index) {
    setState(() {
      _selectedTab = index;
    });
  }

  List<Map<String, dynamic>> _data = [];

  Future<void> fetchData() async {
    String? idSupir = await getIdSupir();

    // var url = 'https://hayami.id/apps/erp/api-hayami-dev/get_outbound.php';
    // var url = 'https://hayami.id/apps/erp/api-hayami-dev/get_expense.php';
    final uri =
        Uri.http('hayami.id', '/apps/erp/api-hayami-dev/get_po_direct.php');
    final response =
        await http.get(uri, headers: {"Access-Control-Allow-Origin": "*"});

    // var response = await http.get(Uri.parse(url));
    if (response.statusCode == 200) {
      List<dynamic> data = json.decode(response.body);
      List<Map<String, dynamic>> fetchedData = [];

      for (var item in data) {
        fetchedData.add({
          'dibuat_tgl': item['dibuat_tgl'],
          'id_po1': item['id_po1'],
          'id_cust': item['id_cust'],
        });
      }

      setState(() {
        _allData = data.map((item) => item as Map<String, dynamic>).toList();
        _filteredData = _allData;
        _data = fetchedData;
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

  @override
  void initState() {
    setState(() {});
    _loadUserData();
    fetchData();
    super.initState();
  }

  String code = "";
  String getcode = "";

  Future scanbarcode() async {
    getcode = await FlutterBarcodeScanner.scanBarcode(
        "#009922", "CANCEL", true, ScanMode.DEFAULT);
    setState(() {
      code = getcode;
    });
  }

  Future getExpense() async {
    // var url = 'https://hayami.id/apps/erp/api-hayami-dev/get_delivery_status.php';
    // var response = await http.get(Uri.parse(url));

    final uri =
        Uri.http('hayami.id', '/apps/erp/api-hayami-dev/get_expense.php');
    final response =
        await http.get(uri, headers: {"Access-Control-Allow-Origin": "*"});

    return json.decode(response.body);
  }

  void _logout(BuildContext context) {
    // Implementasikan logika logout Anda di sini, misalnya membersihkan sesi
    // Anda mungkin ingin menghapus token atau status pengguna dari penyimpanan lokal
    // Setelah itu, navigasikan pengguna kembali ke layar login

    Navigator.pushReplacementNamed(context, '/login_screen');
  }

  void _filterData() {
    setState(() {
      // _filter = query;
      _filteredData = _allData.where((item) {
        print(item);
        return item['id_cust']
                .toLowerCase()
                .contains(_customerFilter.toLowerCase()) &&
            item['id_po1'].toLowerCase().contains(_noPoFilter.toLowerCase()) &&
            item['tgl'].toLowerCase().contains(_dateFilter.toLowerCase());
      }).toList();
    });
  }

  String? _selectedOption;

  void _navigateToSelectedScreen() {
    if (_selectedOption != null) {
      Navigator.pushNamed(context, _selectedOption!);
    }
  }

  void _sortData(int columnIndex, bool ascending) {
    setState(() {
      _sortColumnIndex = columnIndex;
      _ascending = ascending;

      _allData.sort((a, b) {
        String dateA = a['dibuat_tgl'];
        String dateB = b['dibuat_tgl'];
        return _ascending ? dateA.compareTo(dateB) : dateB.compareTo(dateA);
      });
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

  @override
  Widget build(BuildContext context) {
    // Mendapatkan ukuran layar
    var screenSize = MediaQuery.of(context).size;

    return Scaffold(
      appBar: AppBar(
        // backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: Text("List Purchase Order"),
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
            // SizedBox(height: 10),
            // Column(
            //   children: [
            //     Text(
            //       "Purchase Order",
            //       style: TextStyle(fontSize: 20.0, fontWeight: FontWeight.bold),
            //     )
            //   ],
            // ),
            SizedBox(height: 10),
            Row(
              children: [
                Container(
                  width: screenSize.width * 0.45, // Ubah lebar TextField
                  height: 50, // Ubah tinggi TextField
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
                // Expanded(child: Text("")),
              ],
            ),
            const SizedBox(height: 16.0),
            Row(
              children: [
                Container(
                  width: screenSize.width * 0.45, // Ubah lebar TextField
                  height: 50, // Ubah tinggi TextField
                  child: TextField(
                    // controller: _filterDate,
                    decoration: InputDecoration(
                      labelText: 'Filter No. PO',
                      border: OutlineInputBorder(),
                    ),
                    onChanged: (value) {
                      _noPoFilter = value;
                      _filterData();
                    },
                  ),
                ),
                SizedBox(width: 16.0),
                Expanded(
                  child: Container(
                    width: screenSize.width * 0.45, // Ubah lebar TextField
                    height: 50, // Ubah tinggi TextField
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
                            'No. PO',
                            textAlign: TextAlign.center,
                          ))),
                          DataColumn(
                              label: Expanded(
                                  child: Text(
                            'Customer',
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
                                        child: Text(
                                      item['dibuat_tgl'],
                                      textAlign: TextAlign.center,
                                    ))
                                  ],
                                ))),
                            DataCell(Container(
                                width: screenSize.width * 0.25,
                                child: Column(
                                  children: [
                                    Expanded(
                                        child: Text(item['id_po1'] ?? '',
                                            textAlign: TextAlign.center)),
                                  ],
                                ))),
                            DataCell(Container(
                                width: screenSize.width * 0.4,
                                child: Column(
                                  children: [
                                    Expanded(
                                        child: Text(item['id_cust'] ?? '',
                                            textAlign: TextAlign.center)),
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
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          // Handle button press
          // print('Floating Action Button Pressed');
          Navigator.pushNamed(context, "/add_po_direct");
        },
        child: Icon(Icons.add),
        backgroundColor: Colors.blue,
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
      // body:
    );
  }
}
