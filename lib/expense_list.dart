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

class ExpenseList extends StatefulWidget {
  const ExpenseList({super.key});

  @override
  State<ExpenseList> createState() => _ExpenseListState();
}

class _ExpenseListState extends State<ExpenseList> {
  int _selectedTab = 0;
  int myIndex = 1;

  List<Map<String, dynamic>> _allData = [];
  List<Map<String, dynamic>> _filteredData = [];
  // String _filter = '';
  String _paymentFilter = '';
  String _expenseFilter = '';
  String _dateFilter = '';

  String? _id_user, _grup, _id_supir;

  bool _ascending = true;
  int _sortColumnIndex = 0; // Column index of 'date' column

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
    final uri = Uri.http('hayami.id',
        '/apps/erp/api-hayami-dev/get_expense.php', {"id_supir": _id_supir});
    final response =
        await http.get(uri, headers: {"Access-Control-Allow-Origin": "*"});

    // var response = await http.get(Uri.parse(url));
    if (response.statusCode == 200) {
      List<dynamic> data = json.decode(response.body);
      List<Map<String, dynamic>> fetchedData = [];

      for (var item in data) {
        fetchedData.add({
          'tgl_expense': item['tgl_expense'],
          'jenis_transaksi': item['jenis_transaksi'],
          'metode': item['metode'],
          'nominal_out': item['nominal_out'],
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

    Navigator.pushReplacementNamed(context, '/login');
  }

  void _filterData() {
    setState(() {
      // _filter = query;
      _filteredData = _allData.where((item) {
        print(item);
        return item['metode']
                .toLowerCase()
                .contains(_paymentFilter.toLowerCase()) &&
            item['jenis_transaksi']
                .toLowerCase()
                .contains(_expenseFilter.toLowerCase());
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
        String dateA = a['tgl_expense'];
        String dateB = b['tgl_expense'];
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
        title: Text("Expense List"),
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
                // Expanded(
                //   child: TextField(
                //     controller: _filterDate,
                //     decoration: InputDecoration(
                //       labelText: 'Filter Date',
                //       border: OutlineInputBorder(),
                //     ),
                //     onTap: () => _selectDate(context),
                //     onChanged: (value) {
                //       _dateFilter = value;
                //       _filterData();
                //     },
                //   ),
                // ),
                Expanded(
                  child: TextField(
                    // controller: _filterDate,
                    decoration: InputDecoration(
                      labelText: 'Filter Expense',
                      border: OutlineInputBorder(),
                    ),
                    onChanged: (value) {
                      _expenseFilter = value;
                      _filterData();
                    },
                  ),
                ),
                SizedBox(width: 16.0),
                Expanded(
                  child: TextField(
                    decoration: InputDecoration(
                      labelText: 'Filter Payment',
                      border: OutlineInputBorder(),
                    ),
                    onChanged: (value) {
                      _paymentFilter = value;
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
                            'Expense',
                            textAlign: TextAlign.center,
                          ))),
                          DataColumn(
                              label: Expanded(
                                  child: Text(
                            'Payment',
                            textAlign: TextAlign.center,
                          ))),
                        ],
                        rows: _filteredData.map((item) {
                          return DataRow(cells: [
                            DataCell(Container(
                                width: screenSize.width * 0.4,
                                child: Column(
                                  children: [
                                    Expanded(
                                        child: Text(
                                      item['expense_date'],
                                      textAlign: TextAlign.center,
                                    ))
                                  ],
                                ))),
                            DataCell(Container(
                                width: screenSize.width * 0.2,
                                child: Column(
                                  children: [
                                    Expanded(
                                        child: Text(
                                            item['jenis_transaksi'] ?? '',
                                            textAlign: TextAlign.center)),
                                  ],
                                ))),
                            DataCell(Container(
                                width: screenSize.width * 0.3,
                                child: Column(
                                  children: [
                                    Expanded(
                                        child: (item['metode'] == 'Kas')
                                            ? Text('Kas Driver',
                                                textAlign: TextAlign.center)
                                            : Text(item['metode'],
                                                textAlign: TextAlign.center)),
                                    Expanded(
                                        child: Text(
                                            "Rp. " + item['nominal_out'],
                                            textAlign: TextAlign.center)),
                                    // Expanded(
                                    //     child: ElevatedButton(
                                    //   onPressed: () async {
                                    //     await Navigator.of(context).push(
                                    //         MaterialPageRoute(
                                    //             builder: (context) =>
                                    //                 DetailExpense(
                                    //                   ListData: {
                                    //                     "jenis_transaksi": item[
                                    //                         'jenis_transaksi'],
                                    //                     "tgl": item['tgl'],
                                    //                     "metode":
                                    //                         item['metode'],
                                    //                   },
                                    //                 )));
                                    //     setState(() {});
                                    //   },
                                    //   style: ElevatedButton.styleFrom(
                                    //     backgroundColor:
                                    //         Colors.blue, // Background color
                                    //     // shape:
                                    //     //     CircleBorder(), // Make the button circular
                                    //   ),
                                    //   // child: Icon(
                                    //   //   Icons.remove_red_eye,
                                    //   //   color: Colors.white,
                                    //   // ),
                                    //   child: Text(
                                    //     'Detail',
                                    //     style: TextStyle(color: Colors.white),
                                    //   ),
                                    // )),
                                    const SizedBox(height: 8.0)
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
      // floatingActionButton: FloatingActionButton(
      //   onPressed: () {
      //     // Handle button press
      //     print('Floating Action Button Pressed');
      //     showDialog(
      //       context: context,
      //       builder: (BuildContext context) {
      //         return AlertDialog(
      //           title: Text("Jenis Expense"),
      //           content: Container(
      //             height: 100.0, // Set the height you want
      //             child: Column(
      //               children: <Widget>[
      //                 DropdownButton<String>(
      //                   hint: Text('--Pilih--'),
      //                   value: _selectedOption,
      //                   onChanged: (String? newValue) {
      //                     _selectedOption = newValue;
      //                     Navigator.of(context).pop(); // Close the dialog
      //                     Navigator.pushNamed(context,
      //                         _selectedOption!); // Navigate to selected screen
      //                   },
      //                   items: <String>['/Bensin', '/Toll', '/Service']
      //                       .map<DropdownMenuItem<String>>((String value) {
      //                     return DropdownMenuItem<String>(
      //                       value: value,
      //                       child: Text(value.replaceAll('/', ' ')),
      //                     );
      //                   }).toList(),
      //                 ),
      //               ],
      //             ),
      //           ),
      //           // actions: <Widget>[
      //           //   TextButton(
      //           //     onPressed: () {
      //           //       Navigator.of(context).pop();
      //           //     },
      //           //     child: Text('OK'),
      //           //   ),
      //           // ],
      //         );
      //       },
      //     );
      //   },
      //   child: Icon(Icons.add),
      //   backgroundColor: Colors.blueAccent,
      // ),
      // floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
      // body:
    );
  }
}

class Screen1 extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Screen 1'),
      ),
      body: Center(
        child: Text('Welcome to Screen 1'),
      ),
    );
  }
}

class Screen2 extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Screen 2'),
      ),
      body: Center(
        child: Text('Welcome to Screen 2'),
      ),
    );
  }
}

class Screen3 extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Screen 3'),
      ),
      body: Center(
        child: Text('Welcome to Screen 3'),
      ),
    );
  }
}
