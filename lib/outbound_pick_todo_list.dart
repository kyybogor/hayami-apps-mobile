import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:hayami_apps/login_screen.dart';
import 'package:hayami_apps/outbound.dart';
import 'package:hayami_apps/outbound_pick.dart';
import 'package:http/http.dart' as http;
import 'main.dart';
import 'edit_product.dart';
import 'inbound_todo_list.dart';
import 'detail_inbound.dart';
import 'detail_outbound_pick.dart';
import 'package:shared_preferences/shared_preferences.dart';

class OutboundPickTodoList extends StatefulWidget {
  const OutboundPickTodoList({super.key});

  @override
  State<OutboundPickTodoList> createState() => _OutboundPickTodoListState();
}

class _OutboundPickTodoListState extends State<OutboundPickTodoList> {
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
  int myIndex = 2;

  List<Map<String, dynamic>> _allData = [];
  List<Map<String, dynamic>> _filteredData = [];
  // String _filter = '';
  String _customerFilter = '';
  String _personFilter = '';
  String _dateFilter = '';

  bool _loading = true;

  var no_outbound = "";
  var tgl_inbound = "";

  Future<void> fetchData() async {
    // var url = 'https://hayami.id/apps/erp/api-hayami-dev/get_outbound.php';
    var url = 'https://hayami.id/apps/erp/api-hayami-dev/get_outbound.php';
    var response = await http.get(Uri.parse(url));
    if (response.statusCode == 200) {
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

  Future getOutbound() async {
    // var url = 'https://hayami.id/apps/erp/api-hayami-dev/get_outbound.php';
    var url = 'https://hayami.id/apps/erp/api-hayami-dev/get_outbound.php';
    var response = await http.get(Uri.parse(url));
    return json.decode(response.body);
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
    getOutbound();
    fetchData();
    _loadUserData();
    super.initState();
  }

  void _filterData() {
    setState(() {
      // _filter = query;
      _filteredData = _allData.where((item) {
        print(item);
        return item['id_cust']
                .toLowerCase()
                .contains(_customerFilter.toLowerCase()) &&
            item['putter_by']
                .toLowerCase()
                .contains(_personFilter.toLowerCase()) &&
            item['tgl'].toLowerCase().contains(_dateFilter.toLowerCase());
      }).toList();
    });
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

  // void _logout(BuildContext context) {
  //   // Implementasikan logika logout Anda di sini, misalnya membersihkan sesi
  //   // Anda mungkin ingin menghapus token atau status pengguna dari penyimpanan lokal
  //   // Setelah itu, navigasikan pengguna kembali ke layar login

  //   Navigator.pushReplacementNamed(context, '/login');
  // }

  @override
  Widget build(BuildContext context) {
    // Mendapatkan ukuran layar
    var screenSize = MediaQuery.of(context).size;

    return Scaffold(
      appBar: AppBar(
        // automaticallyImplyLeading: false, // Menyembunyikan tombol kembali default
        // backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: Text("Outbound Pick Order"),
        actions: <Widget>[
          IconButton(
            icon: Icon(Icons.logout),
            onPressed: () {
              _logout();
            },
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Row(
              // mainAxisAlignment: MainAxisAlignment.end,
              children: <Widget>[
                // Expanded(
                //   child: ElevatedButton(
                //       onPressed: () {
                //         Navigator.pushNamed(context, "/outbound");
                //       },
                //       child: Text("Back"),
                //       style: ElevatedButton.styleFrom(
                //           foregroundColor: Colors.black,
                //           backgroundColor: Colors.yellow, // Text color
                //           minimumSize: Size(30, 30))),
                // ),
                SizedBox(width: 220),
                Expanded(
                  child: Text(
                    'ID: $_id_user',
                     style: TextStyle(fontSize: 18),
                  ),
                ),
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
                      labelText: 'Filter Picker By',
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
                            'No. DO',
                            textAlign: TextAlign.center,
                          ))),
                          DataColumn(
                              label: Expanded(
                                  child: Text(
                            'Action',
                            textAlign: TextAlign.center,
                          ))),
                        ],
                        rows: _filteredData.map((item) {
                          return DataRow(cells: [
                            DataCell(Container(
                                width: screenSize.width * 0.6,
                                child: Column(
                                  children: [
                                    Expanded(
                                        child: Text(item['no_do'] ?? '',
                                            textAlign: TextAlign.center)),
                                    Expanded(
                                        child: Text(
                                      item['id_cust'] ?? '',
                                      textAlign: TextAlign.center,
                                    ))
                                  ],
                                ))),
                            // DataCell(Container(
                            //     width: 130,
                            //     child: Text(item['id_cust'] ?? ''))),
                            DataCell(Container(
                                width: screenSize.width * 0.3,
                                child: Column(
                                  children: [
                                    Expanded(
                                        child: Text(
                                            item['total_qty'] + " Lusin" ?? '',
                                            textAlign: TextAlign.center)),
                                    Expanded(
                                      child: item['status_picked'] == 'Y'
                                          ? ElevatedButton(
                                              onPressed: () async {
                                                await Navigator.of(context)
                                                    .push(MaterialPageRoute(
                                                        builder: (context) =>
                                                            DataPage(
                                                              // DetailOutboundPick(
                                                              ListData: {
                                                                "no_outbound":
                                                                    item[
                                                                        'id_do1'],
                                                                "tgl": item[
                                                                        'tgl'] +
                                                                    " " +
                                                                    item['jam'],
                                                                "status": item[
                                                                    'status_putter'],
                                                                "picker_by": item[
                                                                    'picker_by'],
                                                                "time_picker": item[
                                                                    'time_picker'],
                                                                "status_picked":
                                                                    item[
                                                                        'status_picked'],
                                                              },
                                                            )));
                                                setState(() {});
                                              },
                                              style: ElevatedButton.styleFrom(
                                                backgroundColor: Colors
                                                    .blue, // Background color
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
                                            )
                                          : ElevatedButton(
                                              onPressed: () async {
                                                await Navigator.of(context)
                                                    .push(MaterialPageRoute(
                                                        builder: (context) =>
                                                            DataPage(
                                                              // DetailOutboundPick(
                                                              ListData: {
                                                                "no_outbound":
                                                                    item[
                                                                        'id_do1'],
                                                                "tgl": item[
                                                                        'tgl'] +
                                                                    " " +
                                                                    item['jam'],
                                                                "status": item[
                                                                    'status_putter'],
                                                                "status_picked":
                                                                    item[
                                                                        'status_picked'],
                                                              },
                                                            )));
                                                setState(() {});
                                              },
                                              style: ElevatedButton.styleFrom(
                                                backgroundColor: Colors
                                                    .green, // Background color
                                                // shape:
                                                //     CircleBorder(), // Make the button circular
                                              ),
                                              // child: Icon(
                                              //   Icons.edit,
                                              //   color: Colors.white,
                                              // ),
                                              child: Text(
                                                'Proses',
                                                style: TextStyle(
                                                    color: Colors.white),
                                              ),
                                            ),
                                    ),
                                    const SizedBox(height: 8.0)
                                  ],
                                ))),
                            // DataCell(
                            // item['status_picked'] == 'Y'
                            //     ? ElevatedButton(
                            //         onPressed: () async {
                            //           await Navigator.of(context).push(
                            //               MaterialPageRoute(
                            //                   builder: (context) =>
                            //                       DetailOutboundPick(
                            //                         ListData: {
                            //                           "no_outbound":
                            //                               item['id_do1'],
                            //                           "tgl": item['tgl'] +
                            //                               " " +
                            //                               item['jam'],
                            //                           "status": item[
                            //                               'status_putter'],
                            //                           "picker_by":
                            //                               item['putter_by'],
                            //                           "time_picker":
                            //                               item['date_putter'],
                            //                           "status_picked": item[
                            //                               'status_picked'],
                            //                         },
                            //                       )));
                            //           setState(() {});
                            //         },
                            //         style: ElevatedButton.styleFrom(
                            //           backgroundColor:
                            //               Colors.blue, // Background color
                            //           shape:
                            //               CircleBorder(), // Make the button circular
                            //         ),
                            //         child: Icon(
                            //           Icons.remove_red_eye,
                            //           color: Colors.white,
                            //         ),
                            //       )
                            //     : ElevatedButton(
                            //         onPressed: () async {
                            //           await Navigator.of(context).push(
                            //               MaterialPageRoute(
                            //                   builder: (context) =>
                            //                       DetailOutboundPick(
                            //                         ListData: {
                            //                           "no_outbound":
                            //                               item['id_do1'],
                            //                           "tgl": item['tgl'] +
                            //                               " " +
                            //                               item['jam'],
                            //                           "status": item[
                            //                               'status_putter'],
                            //                           "status_picked": item[
                            //                               'status_picked'],
                            //                         },
                            //                       )));
                            //           setState(() {});
                            //         },
                            //         style: ElevatedButton.styleFrom(
                            //           backgroundColor:
                            //               Colors.orange, // Background color
                            //           shape:
                            //               CircleBorder(), // Make the button circular
                            //         ),
                            //         child: Icon(
                            //           Icons.edit,
                            //           color: Colors.white,
                            //         ),
                            //       ),
                            // ),
                          ]);
                        }).toList(),
                      ),
                    ),
                  ),
          ],
        ),
      ),
    );
  }
}
