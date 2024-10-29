import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:http/http.dart' as http;
import 'main.dart';
import 'edit_product.dart';
import 'inbound_todo_list.dart';
import 'detail_inbound.dart';
import 'detail_outbound.dart';

class OutboundTodoList extends StatefulWidget {
  const OutboundTodoList({super.key});

  @override
  State<OutboundTodoList> createState() => _OutboundTodoListState();
}

class _OutboundTodoListState extends State<OutboundTodoList> {
  int _selectedTab = 0;
  int myIndex = 1;

  _changeTab(int index) {
    setState(() {
      _selectedTab = index;
    });
  }

  bool _loading = true;

  var no_outbound = "";
  var tgl_inbound = "";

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
    super.initState();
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

  void _logout(BuildContext context) {
    // Implementasikan logika logout Anda di sini, misalnya membersihkan sesi
    // Anda mungkin ingin menghapus token atau status pengguna dari penyimpanan lokal
    // Setelah itu, navigasikan pengguna kembali ke layar login

    Navigator.pushReplacementNamed(context, '/login');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        appBar: AppBar(
          // backgroundColor: Theme.of(context).colorScheme.inversePrimary,
          title: Text("Outbound To Do List"),
          actions: <Widget>[
            IconButton(
              icon: Icon(Icons.logout),
              onPressed: () {
                _logout(context);
              },
            ),
          ],
        ),
        bottomNavigationBar: BottomNavigationBar(
          type: BottomNavigationBarType.fixed,
          onTap: (index) {
            setState(() {
              myIndex = index;
            });
            switch (index) {
              case 0:
                Navigator.pushReplacementNamed(context, "/inbound_todo_list");
                break;
              case 1:
                Navigator.pushReplacementNamed(context, "/outbound_todo_list");
                break;
              case 2:
                Navigator.pushReplacementNamed(
                    context, "/outbound_pick_todo_list");
                break;
              case 3:
                Navigator.pushReplacementNamed(context, "/outbound_last_check");
                break;
              case 4:
                Navigator.pushReplacementNamed(context, "/stock_location");
                break;
              // case 2:
              //   Navigator.pushNamed(context, "/delivery_status_list");
              //   break;
              // case 3:
              //   Navigator.pushNamed(context, "/expense_list");
              //   break;
            }
          },
          currentIndex: myIndex,
          selectedItemColor: Colors.blue,
          unselectedItemColor: Colors.grey,
          items: const <BottomNavigationBarItem>[
            BottomNavigationBarItem(
              icon: Icon(Icons.list_alt),
              label: 'Inbound To Do List',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.list_alt),
              label: 'Outbond To Do List',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.list_alt),
              label: 'Outbond Pick To Do List',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.list_alt),
              label: 'Outbond Last Check',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.list_alt),
              label: 'Stock Location',
            ),
            // BottomNavigationBarItem(
            //   icon: Icon(Icons.delivery_dining),
            //   label: 'Delivery',
            // ),
            // BottomNavigationBarItem(
            //   icon: Icon(Icons.outbond),
            //   label: 'Expense',
            // ),
            // BottomNavigationBarItem(
            //   icon: Icon(Icons.grid_3x3_outlined),
            //   label: 'Stock',
            // ),
          ],
        ),
        body: FutureBuilder(
            future: getOutbound(),
            builder: (context, snapshot) {
              if (snapshot.hasError) print(snapshot.error);
              return snapshot.hasData
                  ? ListView.builder(
                      itemCount: snapshot.data.length,
                      itemBuilder: (context, index) {
                        List list = snapshot.data;
                        return Container(
                          height: 150,
                          child: GestureDetector(
                            onTap: () async {
                              no_outbound = list[index]['id_do1'];
                              tgl_inbound =
                                  list[index]['tgl'] + " " + list[index]['jam'];

                              // list[index]['status_putter'] == 'Y'
                              // ? _showAlertDialog('Info', 'Outbound sudah selesai!')
                              // // _navigateToNextScreen(context);
                              // : await Navigator.of(context).push(MaterialPageRoute(builder: (context) => DetailOutbound(
                              //   ListData: {
                              //               "no_outbound": list[index]['id_do1'],
                              //               "tgl": list[index]['tgl'] + " " + list[index]['jam'],
                              //             },
                              // )));
                              await Navigator.of(context)
                                  .push(MaterialPageRoute(
                                      builder: (context) => DetailOutbound(
                                            ListData: {
                                              "no_outbound": list[index]
                                                  ['id_do1'],
                                              "tgl": list[index]['tgl'] +
                                                  " " +
                                                  list[index]['jam'],
                                              "status": list[index]
                                                  ['status_putter'],
                                              "status_picked": list[index]
                                                  ['status_picked'],
                                            },
                                          )));
                              // setState(() {});
                            },
                            child: Card(
                              // color: Colors.green,
                              color: list[index]['status_putter'] == 'Y'
                                  ? Colors.greenAccent
                                  : Colors.white,
                              elevation: 4,
                              margin: EdgeInsets.all(10.0),
                              child: Row(
                                children: [
                                  Expanded(
                                    flex: 4,
                                    child: Padding(
                                      padding: const EdgeInsets.only(left: 10),
                                      child: Column(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text("No. Outbound             : " +
                                              list[index]['id_do1']),
                                          Text("Time Outbound          : " +
                                              list[index]['tgl'] +
                                              " " +
                                              list[index]['jam']),
                                          Text("Outbound By              : " +
                                              list[index]['outbound_by']),
                                          Text("Time Picker                : " +
                                              list[index]['date_putter']),
                                          Text(
                                              "Picker By                    : " +
                                                  list[index]['putter_by']),
                                        ],
                                      ),
                                    ),
                                  ),
                                  // Expanded(
                                  //   flex: 6,
                                  //   child: Text("Aligned right")
                                  // ),
                                ],
                              ),
                            ),
                          ),
                        );
                        // return ListTile(

                        //   title: Text(list[index]['sku'] + " (" +  list[index]['barcode'] + ")")
                        // );
                      })
                  : Center(
                      child: CircularProgressIndicator(),
                    );
            })
        // body:
        );
  }
}
