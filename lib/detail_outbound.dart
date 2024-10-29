import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:hayami_apps/edit_product_outbound.dart';
import 'package:http/http.dart' as http;
import 'main.dart';
import 'inbound_todo_list.dart';
import 'edit_product.dart';
import 'package:flutter/scheduler.dart';

class DetailOutbound extends StatefulWidget {
  final Map ListData;
  const DetailOutbound({Key? key, required this.ListData}) : super(key: key);

  @override
  State<DetailOutbound> createState() => _DetailOutboundState();
}

class _DetailOutboundState extends State<DetailOutbound> {
  int _selectedTab = 0;
  int myIndex = 1;

  bool _isButtonDisabled = false;

  FocusNode? _textFieldFocusNode;

  TextEditingController scan_zebra = TextEditingController();

  _changeTab(int index) {
    setState(() {
      _selectedTab = index;
    });
  }

  // List<Widget> widgetList = const [
  //   InboundTodoList(),
  //   Center(
  //     child: Text("Inbound List"),
  //   ),
  //   Center(
  //     child: Text("Stock"),
  //   ),
  // ];

  String code = "";

  void _onTextChanged(String ambil_code) async {
    setState(() {
      code = ambil_code;
      scan_zebra.text = "";
    });
  }

  Future<List<dynamic>> getProductOutbound() async {
    final uri = Uri.http(
        'hayami.id',
        '/apps/erp/api-hayami-dev/get_products_outbound.php',
        {"no_outbound": widget.ListData['no_outbound'], "code": code});
    final response =
        await http.get(uri, headers: {"Access-Control-Allow-Origin": "*"});

    if (response.statusCode == 200) {
      return json.decode(response.body);
    } else {
      throw Exception('Failed to load data');
    }
    // return json.decode(response.body);
  }

  final formKey = GlobalKey<FormState>();

  @override
  void initState() {
    setState(() {});
    getProductOutbound();
    super.initState();
    _textFieldFocusNode = FocusNode();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      FocusScope.of(context).requestFocus(_textFieldFocusNode);
    });
  }

  Future _ubahOutbond() async {
    setState(() {
      _isButtonDisabled = true; // Menonaktifkan tombol
    });

    var url = 'https://hayami.id/apps/erp/api-hayami-dev/edit_outbound.php';
    final response = await http.post(Uri.parse(url), body: {
      'no_outbound': widget.ListData['no_outbound'],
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

  Future _pickSKU(String sku) async {
    var url = 'https://hayami.id/apps/erp/api-hayami-dev/pick_sku_outbound.php';
    final response = await http.post(Uri.parse(url), body: {
      'no_outbound': widget.ListData['no_outbound'],
      'sku': sku,
    });
    if (response.statusCode == 200) {
      print(response.body);
      setState(() {
        getProductOutbound();
      });
      return true;
    }

    return false;
    // return json.decode(response.body);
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
          // backgroundColor: Theme.of(context).colorScheme.inversePrimary,
          title: const Text('Detail Outbound Pick')),
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        onTap: (index) {
          // setState(() {
          //   myIndex = index;
          //   // widgetList[index];
          // });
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
            //   Navigator.pushReplacementNamed(context, "/stock");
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
            label: 'Outbound To Do List',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.list_alt),
            label: 'Outbound Pick To Do List',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.list_alt),
            label: 'Outbound Last Check',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.list_alt),
            label: 'Stock Location',
          ),
          // BottomNavigationBarItem(
          //   icon: Icon(Icons.grid_3x3_outlined),
          //   label: 'Stock',
          // ),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.only(top: 10.0),
          ),
          // Text(
          //   "No. Inbound          : " + widget.no_inbound,
          //   style: TextStyle(fontSize: 18),
          // ),
          // Text(
          //   "Tanggal Inbound  : " + widget.tgl_inbound,
          //   style: TextStyle(fontSize: 18),
          // ),
          // Text(
          //   "Dibuat Oleh           : ",
          //   style: TextStyle(fontSize: 18),
          // ),
          // const SizedBox(height: 10.0),
          // SearchBar(),
          // const SizedBox(height: 10.0),
          // Align(
          //   alignment: Alignment.centerLeft,
          //   child: Text(
          //     "No. Inbound : ",
          //     style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          //   ),
          // ),
          Row(
            children: [
              Expanded(
                flex: 4,
                child: Padding(
                  padding: const EdgeInsets.only(left: 10, bottom: 10),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "No. Outbound           : " +
                            widget.ListData['no_outbound'],
                        style: TextStyle(fontSize: 16),
                      ),
                      Text(
                        "Time Outbound        : " + widget.ListData['tgl'],
                        style: TextStyle(fontSize: 16),
                      ),
                      // Text(
                      //   "Dibuat Oleh           : ",
                      //   style: TextStyle(fontSize: 18),
                      // ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          // Row(
          //   children: [
          //     Expanded(
          //       child: TextFormField(
          //         focusNode: _textFieldFocusNode,
          //         controller: scan_zebra,
          //         onChanged: _onTextChanged,
          //         decoration: const InputDecoration(
          //             filled: true,
          //             fillColor: Colors.yellow,
          //             hintText: 'Scan Disini!',
          //             // labelText: "Scan Disini!",
          //             border: OutlineInputBorder(
          //               borderRadius: BorderRadius.all(Radius.circular(10.0)),
          //             )),
          //       ),
          //     ),
          //   ],
          // ),
          Expanded(
            child: FutureBuilder(
                future: getProductOutbound(),
                builder: (context, snapshot) {
                  if (snapshot.hasError) print(snapshot.error);
                  return snapshot.hasData
                      ? ListView.builder(
                          itemCount: snapshot.data?.length ?? 0,
                          itemBuilder: (context, index) {
                            List list = snapshot.data!;
                            return Container(
                              height: 180,
                              child: GestureDetector(
                                onTap: () async {
                                  list[index]['barcode_barang'] != '' ||
                                          list[index]['barcode_rak'] != ''
                                      ? _showAlertDialog('Info',
                                          'Barang dan Rak sudah selesai di scan!')
                                      : await Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                              builder: (context) =>
                                                  EditProductOutbound(
                                                      ListData: {
                                                        'no_outbound':
                                                            list[index]
                                                                ['id_do1'],
                                                        'tgl': list[index]
                                                            ['tgl'],
                                                        'sku': list[index]
                                                            ['sku'],
                                                        'suggestion':
                                                            list[index]
                                                                ['suggestion'],
                                                        'barcode_barang': list[
                                                                index]
                                                            ['barcode_barang'],
                                                        'barcode_rak':
                                                            list[index]
                                                                ['barcode_rak'],
                                                      })));
                                  setState(() {});
                                },
                                child: Card(
                                  // color: ,
                                  color: list[index]['status_picked'] == 'Y'
                                      ? Colors.greenAccent
                                      : Colors.white,
                                  elevation: 4,
                                  margin: EdgeInsets.all(10.0),
                                  child: Row(
                                    children: [
                                      Expanded(
                                        flex: 4,
                                        child: Padding(
                                          padding:
                                              const EdgeInsets.only(left: 10),
                                          child: Column(
                                            mainAxisAlignment:
                                                MainAxisAlignment.center,
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                  "SKU                        : " +
                                                      list[index]['sku']),
                                              Text(
                                                  "Qty                         : " +
                                                      list[index]['qty'] +
                                                      " Lusin"),
                                              // Text("Suggestion            : " +
                                              //     list[index]['suggestion']),
                                              // Text("Barcode Barang    : " +
                                              //     list[index]
                                              //         ['barcode_barang']),
                                              // Text("Barcode Rak          : " +
                                              //     list[index]['barcode_rak']),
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
                }),
          ),
          Form(
            key: formKey,
            child: Column(children: [
              Center(
                child: widget.ListData['status'] == 'Y'
                    ? Text("Outbound sudah closing")
                    : ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.blue,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          minimumSize: Size(200, 40),
                        ),
                        onPressed: () {
                          _ubahOutbond();
                          final snackBar = SnackBar(
                            content: Text('Data Outbound berhasil diupdate'),
                            action: SnackBarAction(
                              label: 'Kembali',
                              onPressed: () {
                                // Tindakan untuk kembali ke screen sebelumnya
                                Navigator.pop(context);
                                setState(() {});
                              },
                            ),
                          );

                          // Menampilkan snackbar
                          ScaffoldMessenger.of(context).showSnackBar(snackBar);
                          // if(formKey.currentState!.validate()){
                          //   _ubahInbound().then((value){
                          //     if(value){
                          //       final snackBar = SnackBar(
                          //         content: Text('Data berhasil diupdate'),
                          //         action: SnackBarAction(
                          //           label: 'Kembali',
                          //           onPressed: () {
                          //             // Tindakan untuk kembali ke screen sebelumnya
                          //             Navigator.pop(context);
                          //             setState(() {});
                          //           },
                          //         ),
                          //       );

                          //       // Menampilkan snackbar
                          //       ScaffoldMessenger.of(context).showSnackBar(snackBar);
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
                          //   //   // MaterialPageRoute(builder: ((context) => DetailOutbound(no_inbound.text,tgl.text))),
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
          // Row(
          //   children: [
          //     Expanded(
          //       key: formKey,
          //       child: Column(
          //         children: [
          //           ElevatedButton(
          //             style: ElevatedButton.styleFrom(
          //               backgroundColor: Colors.blue,
          //               shape: RoundedRectangleBorder(
          //                 borderRadius: BorderRadius.circular(12),
          //               ),
          //               minimumSize: Size(200, 40),
          //             ),
          //             onPressed: () {
          //               if(formKey.currentState!.validate()){
          //                 _ubahInbound().then((value){
          //                   if(value){
          //                     final snackBar = SnackBar(
          //                       content: const Text("Data berhasil disimpan"),
          //                     );
          //                     ScaffoldMessenger.of(context).showSnackBar(snackBar);
          //                   } else {
          //                     final snackBar = SnackBar(
          //                       content: const Text("Data gagal disimpan"),
          //                     );
          //                     ScaffoldMessenger.of(context).showSnackBar(snackBar);
          //                   }
          //                 });
          //                 Navigator.pushAndRemoveUntil(
          //                   context,
          //                   // MaterialPageRoute(builder: ((context) => DetailOutbound(no_inbound.text,tgl.text))),
          //                   MaterialPageRoute(builder: ((context) => MyHomePage(title:'Inbound To Do List'))),
          //                   (route) => true
          //                 );
          //               }
          //             },
          //             child: Text("Save", style: TextStyle(color: Colors.white),),
          //           ),
          //         ]
          //       ),
          //     ),
          //   ],
          // ),
        ],
      ),
    );
  }
}
