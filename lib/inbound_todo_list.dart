import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:hayami_apps/login_screen.dart';
import 'package:http/http.dart' as http;
import 'main.dart';
import 'edit_product.dart';
import 'inbound_todo_list.dart';
import 'detail_inbound.dart';
import 'detail_outbound_pick.dart';
import 'package:shared_preferences/shared_preferences.dart';

class InboundTodoList extends StatefulWidget {
  const InboundTodoList({super.key});

  @override
  State<InboundTodoList> createState() => _InboundTodoListState();
}

Future<List<dynamic>> getInbound() async {
  // var url = 'https://hayami.id/apps/erp/api-hayami-dev/api/get_inbound.php';
  var url = 'https://hayami.id/apps/erp/api-hayami-dev/get_inbound.php';
  var response = await http.get(Uri.parse(url));
  return json.decode(response.body);
  // if (response.statusCode == 200) {
  //   setState(() {
  //     _loading = false;
  //   });
  //   return json.decode(response.body);
  // }
}

class _InboundTodoListState extends State<InboundTodoList> {
  var no_inbound = "";
  var tgl_inbound = "";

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

  List<Map<String, dynamic>> _allData = [];
  List<Map<String, dynamic>> _filteredData = [];
  // String _filter = '';
  String _supplierFilter = '';
  String _personFilter = '';
  String _dateFilter = '';

  Future<List<dynamic>>? futureInbound;

  TextEditingController _filterDate = TextEditingController();

  @override
  void initState() {
    setState(() {});
    fetchData();
    _loadUserData();
    futureInbound = getInbound();
    super.initState();
  }

  Future<void> fetchData() async {
    var url = 'https://hayami.id/apps/erp/api-hayami-dev/get_inbound.php';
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
  }

  void _filterData() {
    setState(() {
      // _filter = query;
      _filteredData = _allData.where((item) {
        // print(item);
        return item['supplier']
                .toLowerCase()
                .contains(_supplierFilter.toLowerCase()) &&
            item['putter_by']
                .toLowerCase()
                .contains(_personFilter.toLowerCase()) &&
            item['tgl'].toLowerCase().contains(_dateFilter.toLowerCase());
      }).toList();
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
      });
    }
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
          // automaticallyImplyLeading:
          //     false, // Menyembunyikan tombol kembali default
          // backgroundColor: Theme.of(context).colorScheme.inversePrimary,
          title: Text("Inbound To Do List"),
          actions: <Widget>[
            IconButton(
              icon: Icon(Icons.logout),
              onPressed: () {
                _logout();
              },
            ),
          ],
        ),
        // bottomNavigationBar: BottomNavigationBar(
        //   type: BottomNavigationBarType.fixed,
        //   onTap: (index) {
        //     setState(() {
        //       myIndex = index;
        //     });
        //     switch (index) {
        //       case 0:
        //         Navigator.pushReplacementNamed(context, "/inbound_todo_list");
        //         break;
        //       case 1:
        //         Navigator.pushReplacementNamed(context, "/outbound_todo_list");
        //         break;
        //       case 2:
        //         Navigator.pushReplacementNamed(
        //             context, "/outbound_pick_todo_list");
        //         break;
        //       case 3:
        //         Navigator.pushReplacementNamed(context, "/outbound_last_check");
        //         break;
        //       case 4:
        //         Navigator.pushReplacementNamed(context, "/stock_location");
        //         break;
        //       // case 2:
        //       //   Navigator.pushNamed(context, "/delivery_status_list");
        //       //   break;
        //       // case 3:
        //       //   Navigator.pushNamed(context, "/expense_list");
        //       //   break;
        //     }
        //   },
        //   currentIndex: myIndex,
        //   selectedItemColor: Colors.blue,
        //   unselectedItemColor: Colors.grey,
        //   items: const <BottomNavigationBarItem>[
        //     BottomNavigationBarItem(
        //       icon: Icon(Icons.list_alt),
        //       label: 'Inbound To Do List',
        //     ),
        //     BottomNavigationBarItem(
        //       icon: Icon(Icons.list_alt),
        //       label: 'Outbond To Do List',
        //     ),
        //     BottomNavigationBarItem(
        //       icon: Icon(Icons.list_alt),
        //       label: 'Outbond Pick To Do List',
        //     ),
        //     BottomNavigationBarItem(
        //       icon: Icon(Icons.list_alt),
        //       label: 'Outbond Last Check',
        //     ),
        //     BottomNavigationBarItem(
        //       icon: Icon(Icons.list_alt),
        //       label: 'Stock Location',
        //     ),
        //     // BottomNavigationBarItem(
        //     //   icon: Icon(Icons.delivery_dining),
        //     //   label: 'Delivery',
        //     // ),
        //     // BottomNavigationBarItem(
        //     //   icon: Icon(Icons.outbond),
        //     //   label: 'Expense',
        //     // ),
        //     // BottomNavigationBarItem(
        //     //   icon: Icon(Icons.grid_3x3_outlined),
        //     //   label: 'Stock',
        //     // ),
        //   ],
        // ),
        // body: FutureBuilder(
        //     future: getOutbound(),
        //     builder: (context, snapshot) {
        //       if (snapshot.hasError) print(snapshot.error);
        //       return snapshot.hasData
        //           ? ListView.builder(
        //               itemCount: snapshot.data.length,
        //               itemBuilder: (context, index) {
        //                 List list = snapshot.data;
        //                 return Container(
        //                   height: 150,
        //                   child: GestureDetector(
        //                     onTap: () async {
        //                       no_outbound = list[index]['id_do1'];
        //                       tgl_inbound =
        //                           list[index]['tgl'] + " " + list[index]['jam'];

        //                       // list[index]['status_putter'] == 'Y'
        //                       // ? _showAlertDialog('Info', 'Outbound sudah selesai!')
        //                       // // _navigateToNextScreen(context);
        //                       // : await Navigator.of(context).push(MaterialPageRoute(builder: (context) => DetailOutbound(
        //                       //   ListData: {
        //                       //               "no_outbound": list[index]['id_do1'],
        //                       //               "tgl": list[index]['tgl'] + " " + list[index]['jam'],
        //                       //             },
        //                       // )));
        //                       await Navigator.of(context)
        //                           .push(MaterialPageRoute(
        //                               builder: (context) => DetailOutboundPick(
        //                                     ListData: {
        //                                       "no_outbound": list[index]
        //                                           ['id_do1'],
        //                                       "tgl": list[index]['tgl'] +
        //                                           " " +
        //                                           list[index]['jam'],
        //                                       "status": list[index]
        //                                           ['status_putter'],
        //                                       "picker_by": list[index]
        //                                           ['putter_by'],
        //                                       "time_picker": list[index]
        //                                           ['date_putter'],
        //                                       "status_picked": list[index]
        //                                           ['status_picked'],
        //                                     },
        //                                   )));
        //                       // setState(() {});
        //                     },
        //                     child: Card(
        //                       // color: Colors.green,
        //                       color: list[index]['status_putter'] == 'Y'
        //                           ? Colors.greenAccent
        //                           : Colors.white,
        //                       elevation: 4,
        //                       margin: EdgeInsets.all(10.0),
        //                       child: Row(
        //                         children: [
        //                           Expanded(
        //                             flex: 4,
        //                             child: Padding(
        //                               padding: const EdgeInsets.only(left: 10),
        //                               child: Column(
        //                                 mainAxisAlignment:
        //                                     MainAxisAlignment.center,
        //                                 crossAxisAlignment:
        //                                     CrossAxisAlignment.start,
        //                                 children: [
        //                                   Text("No. Outbound             : " +
        //                                       list[index]['id_do1']),
        //                                   Text("Time Outbound          : " +
        //                                       list[index]['tgl'] +
        //                                       " " +
        //                                       list[index]['jam']),
        //                                   Text("Outbound By              : " +
        //                                       list[index]['outbound_by']),
        //                                   Text("Time Picker                : " +
        //                                       list[index]['date_putter']),
        //                                   Text(
        //                                       "Picker By                    : " +
        //                                           list[index]['putter_by']),
        //                                 ],
        //                               ),
        //                             ),
        //                           ),
        //                           // Expanded(
        //                           //   flex: 6,
        //                           //   child: Text("Aligned right")
        //                           // ),
        //                         ],
        //                       ),
        //                     ),
        //                   ),
        //                 );
        //                 // return ListTile(

        //                 //   title: Text(list[index]['sku'] + " (" +  list[index]['barcode'] + ")")
        //                 // );
        //               })
        //           : Center(
        //               child: CircularProgressIndicator(),
        //             );
        //     })
        // // body:
        // );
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
                      controller: _filterDate,
                      decoration: InputDecoration(
                        labelText: 'Filter Putter By',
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
                        labelText: 'Filter Supplier',
                        border: OutlineInputBorder(),
                      ),
                      onChanged: (value) {
                        _supplierFilter = value;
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
                          columns: [
                            DataColumn(
                                label: Expanded(
                                    child: Text(
                              'No. Inbound',
                              textAlign: TextAlign.center,
                            ))),
                            DataColumn(
                                label: Expanded(
                                    child: Text(
                              'Date',
                              textAlign: TextAlign.center,
                            ))),
                          ],
                          rows: _filteredData.map((item) {
                            return DataRow(cells: [
                              DataCell(Container(
                                  width: screenSize.width * 0.4,
                                  height: 100,
                                  child: Column(
                                    children: [
                                      Expanded(
                                          child: Text(item['no_inbound'] ?? '',
                                              textAlign: TextAlign.center)),
                                      Expanded(
                                          child: Text(
                                        item['supplier'] ?? '',
                                        textAlign: TextAlign.center,
                                      ))
                                    ],
                                  ))),
                              DataCell(Container(
                                  width: screenSize.width * 0.5,
                                  // height: 50,
                                  child: Column(
                                    children: [
                                      Expanded(
                                          child: Text(
                                        item['inbound_date'] ?? '',
                                        textAlign: TextAlign.center,
                                      )),
                                      Expanded(
                                        child: item['status_putter'] == 'Y'
                                            ? ElevatedButton(
                                                onPressed: () async {
                                                  await Navigator.of(context)
                                                      .push(MaterialPageRoute(
                                                          builder: (context) =>
                                                              DetailInbound(
                                                                ListData: {
                                                                  "no_inbound":
                                                                      item[
                                                                          'id_sj1'],
                                                                  "tgl": item[
                                                                          'tgl'] +
                                                                      " " +
                                                                      item[
                                                                          'jam'],
                                                                  "status_putter":
                                                                      item[
                                                                          'status_putter'],
                                                                  "putter_by": item[
                                                                      'putter_by'],
                                                                  "date_putter":
                                                                      item[
                                                                          'date_putter'],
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
                                                              DetailInbound(
                                                                ListData: {
                                                                  "no_inbound":
                                                                      item[
                                                                          'id_sj1'],
                                                                  "tgl": item[
                                                                          'tgl'] +
                                                                      " " +
                                                                      item[
                                                                          'jam'],
                                                                  "status": item[
                                                                      'status_putter'],
                                                                },
                                                              )));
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
                              // DataCell(Container(
                              //     width: 100, child: Text(item['supplier'] ?? ''))),
                              // DataCell(
                              //   item['status_putter'] == 'Y'
                              //       ? ElevatedButton(
                              //           onPressed: () async {
                              //             await Navigator.of(context).push(
                              //                 MaterialPageRoute(
                              //                     builder: (context) =>
                              //                         DetailInbound(
                              //                           ListData: {
                              //                             "no_inbound":
                              //                                 item['id_sj1'],
                              //                             "tgl": item['tgl'] +
                              //                                 " " +
                              //                                 item['jam'],
                              //                             "status_putter":
                              //                                 item['status_putter'],
                              //                             "putter_by":
                              //                                 item['putter_by'],
                              //                             "date_putter":
                              //                                 item['date_putter'],
                              //                           },
                              //                         )));
                              //             setState(() {});
                              //           },
                              //           style: ElevatedButton.styleFrom(
                              //             backgroundColor:
                              //                 Colors.blue, // Background color
                              //             shape:
                              //                 CircleBorder(), // Make the button circular
                              //           ),
                              //           child: Icon(
                              //             Icons.remove_red_eye,
                              //             color: Colors.white,
                              //           ),
                              //         )
                              //       : ElevatedButton(
                              //           onPressed: () async {
                              //             await Navigator.of(context).push(
                              //                 MaterialPageRoute(
                              //                     builder: (context) =>
                              //                         DetailInbound(
                              //                           ListData: {
                              //                             "no_inbound":
                              //                                 item['id_sj1'],
                              //                             "tgl": item['tgl'] +
                              //                                 " " +
                              //                                 item['jam'],
                              //                             "status":
                              //                                 item['status_putter'],
                              //                           },
                              //                         )));
                              //           },
                              //           style: ElevatedButton.styleFrom(
                              //             backgroundColor:
                              //                 Colors.orange, // Background color
                              //             shape:
                              //                 CircleBorder(), // Make the button circular
                              //           ),
                              //           child: Icon(
                              //             Icons.edit,
                              //             color: Colors.white,
                              //           ),
                              //         ),
                              // ),
                            ]);
                          }).toList(),
                        ),
                      ),
                    ),
            ],
          ),
        ));
  }
}
