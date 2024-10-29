import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:hayami_apps/detail_outbound_last_check.dart';
import 'package:hayami_apps/login_screen.dart';
import 'package:hayami_apps/outbound_check.dart';
import 'package:http/http.dart' as http;
import 'main.dart';
import 'edit_product.dart';
import 'inbound_todo_list.dart';
import 'detail_inbound.dart';
import 'detail_outbound.dart';
import 'package:shared_preferences/shared_preferences.dart';

class OutboundLastCheck extends StatefulWidget {
  const OutboundLastCheck({super.key});

  @override
  State<OutboundLastCheck> createState() => _OutboundLastCheckState();
}

class _OutboundLastCheckState extends State<OutboundLastCheck> {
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

  _changeTab(int index) {
    setState(() {
      _selectedTab = index;
    });
  }

  bool _loading = true;

  var no_outbound = "";
  var tgl_inbound = "";

  Future<void> fetchData() async {
    // var url = 'https://hayami.id/apps/erp/api-hayami-dev/get_outbound.php';
    var url =
        'https://hayami.id/apps/erp/api-hayami-dev/get_outbound_last_check.php';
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
    var url =
        'https://hayami.id/apps/erp/api-hayami-dev/get_outbound_last_check.php';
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

  // List<Widget> widgetList = const [
  //   InboundTodoList(),
  //   OutboundLastCheck(),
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
        // backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: Text("Outbound Check Order"),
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
      //     switch(index){
      //       case 0:
      //         Navigator.pushReplacementNamed(context, "/inbound_todo_list");
      //         break;
      //       case 1:
      //         Navigator.pushReplacementNamed(context, "/outbound_todo_list");
      //         break;
      //       case 2:
      //         Navigator.pushReplacementNamed(context, "/outbound_last_check");
      //         break;
      //       case 3:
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
      // future: getOutbound(),
      // builder: (context, snapshot){

      //   if(snapshot.hasError) print(snapshot.error);
      //   return snapshot.hasData ? ListView.builder(
      //     itemCount: snapshot.data.length,
      //     itemBuilder: (context, index){
      //       List list = snapshot.data;
      //       return Container(
      //         height: 150,
      //         child: GestureDetector(
      //           onTap: () async {

      //             no_outbound = list[index]['id_do1'];
      //             tgl_inbound = list[index]['tgl'] + " " + list[index]['jam'];

      //             // list[index]['status_putter'] == 'Y'
      //             // ? _showAlertDialog('Info', 'Outbound sudah selesai!')
      //             // // _navigateToNextScreen(context);
      //             // : await Navigator.of(context).push(MaterialPageRoute(builder: (context) => DetailOutbound(
      //             //   ListData: {
      //             //               "no_outbound": list[index]['id_do1'],
      //             //               "tgl": list[index]['tgl'] + " " + list[index]['jam'],
      //             //             },
      //             // )));
      //             await Navigator.of(context).push(MaterialPageRoute(builder: (context) => DetailOutboundLastCheck(
      //               ListData: {
      //                           "no_outbound": list[index]['id_do1'],
      //                           "tgl": list[index]['tgl'] + " " + list[index]['jam'],
      //                           "status": list[index]['status_check'],
      //                         },
      //             )));
      //             // setState(() {});
      //           },
      //           child: Card(
      //             // color: Colors.green,
      //             color: list[index]['status_check'] == 'Y'
      //                   ? Colors.greenAccent
      //                   : Colors.white,
      //             elevation: 4,
      //             margin: EdgeInsets.all(10.0),
      //             child:
      //               Row(
      //                 children: [
      //                   Expanded(
      //                     flex: 4,
      //                     child: Padding(
      //                       padding: const EdgeInsets.only(left: 10),
      //                       child: Column(
      //                         mainAxisAlignment: MainAxisAlignment.center,
      //                         crossAxisAlignment: CrossAxisAlignment.start,
      //                         children: [
      //                           Text("No. Outbound             : " + list[index]['id_do1']),
      //                           Text("Time Outbound          : " + list[index]['tgl'] + " " + list[index]['jam']),
      //                           Text("Outbound By              : " + list[index]['outbound_by']),
      //                           Text("Time Checking           : " + list[index]['checking_date']),
      //                           Text("Checking By               : " + list[index]['checking_by']),
      //                         ],
      //                       ),
      //                     ),
      //                   ),
      //                   // Expanded(
      //                   //   flex: 6,
      //                   //   child: Text("Aligned right")
      //                   // ),
      //                 ],
      //               ),
      //           ),
      //         ),
      //       );
      //       // return ListTile(

      //       //   title: Text(list[index]['sku'] + " (" +  list[index]['barcode'] + ")")
      //       // );
      //     }
      //   ) : Center(
      //     child: CircularProgressIndicator(),
      //   );
      // })
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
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
                // Text(
                //   'ID: $_id_user',
                //   //  style: TextStyle(fontSize: 24),
                // ),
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
                      labelText: 'Filter Checker By',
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
                                      child: item['status_check'] == 'Y'
                                          ? ElevatedButton(
                                              onPressed: () async {
                                                await Navigator.of(context)
                                                    .push(MaterialPageRoute(
                                                        builder: (context) =>
                                                            OutboundCheck(
                                                              // DetailOutboundLastCheck(
                                                              ListData: {
                                                                "no_outbound":
                                                                    item[
                                                                        'id_do1'],
                                                                "tgl": item[
                                                                        'tgl'] +
                                                                    " " +
                                                                    item['jam'],
                                                                "status": item[
                                                                    'status_check'],
                                                                "checking_by": item[
                                                                    'checking_by'],
                                                                "suggestion": item[
                                                                    'suggestion'],
                                                                "checking_date":
                                                                    item[
                                                                        'checking_date'],
                                                                "status_picked":
                                                                    item[
                                                                        'status_picked'],
                                                                "barcode": item[
                                                                    'barcode'],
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
                                                            OutboundCheck(
                                                              // DetailOutboundLastCheck(
                                                              ListData: {
                                                                "no_outbound":
                                                                    item[
                                                                        'id_do1'],
                                                                "tgl": item[
                                                                        'tgl'] +
                                                                    " " +
                                                                    item['jam'],
                                                                "suggestion": item[
                                                                    'suggestion'],
                                                                "status": item[
                                                                    'status_check'],
                                                                "status_picked":
                                                                    item[
                                                                        'status_picked'],
                                                                "barcode": item[
                                                                    'barcode'],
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
