import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:hayami_apps/login_screen.dart';
import 'package:http/http.dart' as http;
import 'main.dart';
import 'inbound_todo_list.dart';
import 'edit_product.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_barcode_scanner/flutter_barcode_scanner.dart';
import 'package:shared_preferences/shared_preferences.dart';

class DetailInbound extends StatefulWidget {
  // final String no_inbound;
  // final String tgl_inbound;
  // const DetailInbound(this.no_inbound,this.tgl_inbound);
  final Map ListData;
  const DetailInbound({Key? key, required this.ListData}) : super(key: key);

  @override
  State<DetailInbound> createState() => _DetailInboundState();
}

class _DetailInboundState extends State<DetailInbound> {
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
  int myIndex = 0;

  bool _isButtonDisabled = false;

  FocusNode _focusNode = FocusNode();
  TextEditingController scan_zebra = TextEditingController();

  // String status_putter = "";

  // FocusNode? _textFieldFocusNode;
  // TextEditingController scan_zebra = TextEditingController();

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
  String getcode = "";

  String barcode_barang = "";

  Future scanbarcode() async {
    getcode = await FlutterBarcodeScanner.scanBarcode(
        "#009922", "CANCEL", true, ScanMode.DEFAULT);
    setState(() {
      code = getcode;
      scan_zebra.text = code;
    });
  }

  void _onTextChanged(String ambil_code) async {
    // if(code == ambil_code){
    //   _showAlertDialog('Info', 'Barang ditemukan!');
    // }else{
    //   _showAlertDialog('Info', 'Barang tidak ditemukan!');
    // }

    setState(() {
      code = ambil_code;
      // scan_zebra.text = "";
    });
  }

  Future<List<dynamic>> getProduct(String no_inbound) async {
    //no_inbound = widget.ListData['no_inbound'];
    print("no_inbound1 : $no_inbound");
    print("code1 : $code");

    final uri = Uri.http(
        'hayami.id',
        '/apps/erp/api-hayami-dev/get_products.php',
        {"no_inbound": no_inbound, "code": code});
    final response =
        await http.get(uri, headers: {"Access-Control-Allow-Origin": "*"});

    // SchedulerBinding.instance.addPostFrameCallback((_) {
    //   Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: ((context)=>DetailInbound(
    //   ListData: {
    //             "no_inbound": widget.ListData['nso_inbound'],
    //             "tgl": widget.ListData['tgl'],
    //           },
    //   ))), (route) => false);
    // });
    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      print(data);
      // if(data != ""){
      //   _showAlertDialog('Info', 'Barang ditemukan!');
      // }else{
      //   _showAlertDialog('Info', 'Barang tidak ditemukan!');
      // }
      return json.decode(response.body);
    } else {
      throw Exception('Failed to load data');
    }
    // return json.decode(response.body);
  }

  final formKey = GlobalKey<FormState>();

  Future _ubahInbound() async {
    setState(() {
      _isButtonDisabled = true; // Menonaktifkan tombol
    });

    var url = 'https://hayami.id/apps/erp/api-hayami-dev/edit_inbound.php';
    final response = await http.post(Uri.parse(url), body: {
      'no_inbound': widget.ListData['no_inbound'],
      'dibuat_putter': _id_user
    });
    if (response.statusCode == 200) {
      setState(() {
        _isButtonDisabled = false; // Menonaktifkan tombol
        getProduct(widget.ListData['no_inbound']);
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
  void initState() {
    setState(() {});
    print("init no_inbound : " + widget.ListData['no_inbound']);
    getProduct(widget.ListData['no_inbound']);
    _loadUserData();
    super.initState();
    // Mengatur fokus setelah frame dirender
    // _focusNode.addListener(() {
    //   if (!_focusNode.hasFocus) {
    //     SystemChannels.textInput.invokeMethod('TextInput.hide');
    //   }
    // });
    _focusNode.requestFocus();
    // WidgetsBinding.instance.addPostFrameCallback((_) {
    //   FocusScope.of(context).requestFocus(_textFieldFocusNode);
    // });
  }

  @override
  void dispose() {
    _focusNode.dispose();
    // scan_zebra.dispose();
    super.dispose();
  }

  void _reloadData() {
    print(widget.ListData['no_inbound']);
    print('masuk refreshhh');
    setState(() {
      getProduct(widget.ListData['no_inbound']);
    });
  }

  void _showSnackbarAndRedirect(BuildContext context) {
    // Tampilkan Snackbar
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Sukses, Data Inbound berhasil diupdate!'),
        duration: Duration(seconds: 2), // Snackbar akan tampil selama 2 detik
      ),
    );

    // Tunggu selama 2 detik sebelum melakukan navigasi
    Future.delayed(Duration(seconds: 2), () {
      Navigator.pushReplacementNamed(context, "/inbound_todo_list");
    });
  }

  @override
  Widget build(BuildContext context) {
    // status_putter = widget.ListData['status_putter'];
    return Scaffold(
      appBar: AppBar(
          // automaticallyImplyLeading: false, // Menyembunyikan tombol kembali default
          // backgroundColor: Theme.of(context).colorScheme.inversePrimary,
          title: const Text('Detail Inbound')),
      // bottomNavigationBar: BottomNavigationBar(
      //   type: BottomNavigationBarType.fixed,
      //   onTap: (index) {
      //     // setState(() {
      //     //   myIndex = index;
      //     //   // widgetList[index];
      //     // });
      //     switch (index) {
      //       case 0:
      //         Navigator.pushReplacementNamed(context, "/inbound_todo_list");
      //         // Navigator.of(context).push(MaterialPageRoute(builder: (context) => InboundTodoList()));
      //         break;
      //       case 1:
      //         Navigator.pushReplacementNamed(context, "/outbound_todo_list");
      //         break;
      //       case 2:
      //         Navigator.pushNamed(context, "/outbound_last_check");
      //         break;
      //       case 3:
      //         Navigator.pushNamed(context, "/stock_location");
      //         break;
      //       // case 1:
      //       //   Navigator.pushNamed(context, "/delivery_status_list");
      //       //   break;
      //       // case 2:
      //       //   Navigator.pushNamed(context, "/stock");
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
      //       label: 'Outbound To Do List',
      //     ),
      //     BottomNavigationBarItem(
      //       icon: Icon(Icons.list_alt),
      //       label: 'Outbound Last Check',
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
      //     //   icon: Icon(Icons.grid_3x3_outlined),
      //     //   label: 'Stock',
      //     // ),
      //   ],
      // ),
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
                        "No. Inbound          : " +
                            widget.ListData['no_inbound'],
                        style: TextStyle(fontSize: 14),
                      ),
                      Text(
                        "Time Inbound        : " + widget.ListData['tgl'],
                        style: TextStyle(fontSize: 14),
                      ),
                      Text(
                        "Putter By                : " +
                            (widget.ListData['putter_by'] == null
                                ? "-"
                                : widget.ListData['putter_by']),
                        style: TextStyle(fontSize: 14),
                      ),
                      Text(
                        "Time Putter            : " +
                            (widget.ListData['date_putter'] == null
                                ? "-"
                                : widget.ListData['date_putter']),
                        style: TextStyle(fontSize: 14),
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
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Row(
              children: [
                // Expanded(
                //   child: ElevatedButton(
                //     style: ElevatedButton.styleFrom(
                //       backgroundColor: Colors.blue,
                //       shape: RoundedRectangleBorder(
                //         borderRadius: BorderRadius.circular(12),
                //       ),
                //       minimumSize: Size(200, 40),
                //     ),
                //     onPressed: () async {
                //       getProduct(widget.ListData['no_inbound']+'refresh');
                //       // setState(() {});
                //     },
                //     child: Text(
                //       'Refresh',
                //       style: TextStyle(color: Colors.white),
                //     ),
                //   ),
                // ),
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

                                  setState(() {
                                    code = "";
                                    // scan_zebra.text = "";
                                  });
                                },
                              )
                            : null,
                        filled: true,
                        fillColor: Colors.yellow,
                        hintText: 'Tap & Scan disini untuk cari barang!',
                        // labelText: "Scan Disini!",
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.all(Radius.circular(10.0)),
                        )),
                    onTap: () {
                      // Menghindari munculnya keyboard saat TextFormField di-tap
                      // _focusNode.unfocus();
                    },
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: FutureBuilder(
                future: getProduct(widget.ListData['no_inbound']),
                builder: (context, snapshot) {
                  if (snapshot.hasError) print(snapshot.error);
                  return snapshot.hasData
                      ? ListView.builder(
                          itemCount: snapshot.data?.length ?? 0,
                          itemBuilder: (context, index) {
                            List list = snapshot.data!;
                            barcode_barang = list[index]['barcode_barang'];
                            return Container(
                              height: 110,
                              child: GestureDetector(
                                onTap: () async {
                                  list[index]['barcode_barang'] != '' &&
                                          list[index]['stock_located1'] != ''
                                      ? _showAlertDialog('Info',
                                          'Barang dan Rak sudah selesai di scan!')
                                      : await Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                              builder: (context) =>
                                                  EditProduct(ListData: {
                                                    'no_inbound': list[index]
                                                        ['id_sj1'],
                                                    'tgl': list[index]['tgl'],
                                                    'sku': list[index]['sku'],
                                                    'suggestion': list[index]
                                                        ['suggestion'],
                                                    'barcode_barang':
                                                        list[index]
                                                            ['barcode_barang'],
                                                    'barcode_rak': list[index]
                                                        ['stock_located1'],
                                                  })));
                                  setState(() {});
                                },
                                child: Card(
                                  // color: ,
                                  color: list[index]['barcode_barang'] == '' ||
                                          list[index]['stock_located1'] == ''
                                      ? Colors.white
                                      : Colors.greenAccent,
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
                                              Text("SKU               : " +
                                                  list[index]['sku']),
                                              Text("Qty                : " +
                                                  list[index]['lusin'] +
                                                  " Lusin " +
                                                  list[index]['pcs'] +
                                                  " Pcs"),
                                              Text("Suggestion   : " +
                                                  list[index]['suggestion']),
                                              // Text("Barcode Barang    : " +
                                              //     list[index]
                                              //         ['barcode_barang']),
                                              // Text("Barcode Rak          : " +
                                              //     list[index]
                                              //         ['stock_located1']),
                                            ],
                                          ),
                                        ),
                                      ),
                                      IconButton(
                                        icon: Icon(Icons.qr_code_scanner),
                                        color: Colors.black,
                                        onPressed: () async {
                                          // Tambahkan aksi untuk ikon barcode di sini
                                          print('Barcode icon pressed');

                                          list[index]['barcode_barang'] != '' &&
                                                  list[index]
                                                          ['stock_located1'] !=
                                                      ''
                                              ? _showAlertDialog('Info',
                                                  'Barang dan Rak sudah selesai di scan!')
                                              : await Navigator.push(
                                                  context,
                                                  MaterialPageRoute(
                                                      builder: (context) =>
                                                          EditProduct(
                                                              ListData: {
                                                                'no_inbound':
                                                                    list[index][
                                                                        'id_sj1'],
                                                                'tgl':
                                                                    list[index]
                                                                        ['tgl'],
                                                                'sku':
                                                                    list[index]
                                                                        ['sku'],
                                                                'suggestion': list[
                                                                        index][
                                                                    'suggestion'],
                                                                'barcode_barang':
                                                                    list[index][
                                                                        'barcode_barang'],
                                                                'barcode_rak':
                                                                    list[index][
                                                                        'stock_located1'],
                                                              })));
                                          setState(() {});
                                        },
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
                child: widget.ListData['status_putter'] == 'Y'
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
                          // _ubahInbound();
                          // final snackBar = SnackBar(
                          //   content: Text('Data Inbound berhasil diupdate'),
                          //   action: SnackBarAction(
                          //     label: 'Kembali',
                          //     onPressed: () {
                          //       // Tindakan untuk kembali ke screen sebelumnya
                          //       Navigator.pushNamed(
                          //           context, "/inbound_todo_list");
                          //       setState(() {});
                          //       // Navigator.pop(context);
                          //     },
                          //   ),
                          // );

                          // // Menampilkan snackbar
                          // ScaffoldMessenger.of(context).showSnackBar(snackBar);

                          if (formKey.currentState!.validate()) {
                            (barcode_barang != "")
                                ? _ubahInbound().then((value) {
                                    if (value) {
                                      _showSnackbarAndRedirect(context);
                                      // final snackBar = SnackBar(
                                      //   content: Text(
                                      //       'Sukses, Data Inbound berhasil diupdate!'),
                                      //   action: SnackBarAction(
                                      //     label: 'Kembali',
                                      //     onPressed: () {
                                      //       // Tindakan untuk kembali ke screen sebelumnya
                                      //       // Navigator.pop(context);
                                      //       Navigator.pushReplacementNamed(
                                      //           context, "/inbound_todo_list");
                                      //       setState(() {});
                                      //     },
                                      //   ),
                                      // );
                                      // ScaffoldMessenger.of(context)
                                      //     .showSnackBar(snackBar);
                                    }
                                  })
                                : _showAlertDialog('Gagal',
                                    'Ada barang atau rak yang belum di scan!');
                          }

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
                          //   //   // MaterialPageRoute(builder: ((context) => DetailInbound(no_inbound.text,tgl.text))),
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
          //                   // MaterialPageRoute(builder: ((context) => DetailInbound(no_inbound.text,tgl.text))),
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
      // if(status_putter == 'Y'){
      floatingActionButton: widget.ListData['status_putter'] == 'Y'
          ? null
          : FloatingActionButton.extended(
              onPressed: scanbarcode,
              icon: Icon(Icons.qr_code_scanner),
              label: Text(''),
              backgroundColor: Colors.yellow,
            ),
      // }
      // floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
    );
  }
}

// import 'dart:convert';
// import 'dart:io';

// import 'package:flutter/material.dart';
// import 'package:http/http.dart' as http;
// import 'edit_product.dart';
// import 'package:flutter/scheduler.dart';

// class DetailInbound extends StatefulWidget {
//   // const DetailInbound({super.key});
//   final Map ListData;
//   const DetailInbound({Key? key, required this.ListData}) : super(key: key);

//   // final String no_inbound;
//   // final String tgl_inbound;
//   // const DetailInbound(this.no_inbound,this.tgl_inbound);

//   @override
//   State<DetailInbound> createState() => _DetailInboundState();
// }

// class _DetailInboundState extends State<DetailInbound> {
//   List _listdata = [];

//   Future _getdata() async {
//     try {

//       final uri = Uri.http('hayami.id', '/api-hayami-dev/get_products.php', {"no_inbound" : widget.ListData['no_inbound']} );
//       final response = await http.get(uri,headers: {"Access-Control-Allow-Origin": "*"});

//       // final response = await http.post(
//       //                       Uri.parse("https://hayami.id/apps/erp/api-hayami-dev/get_products.php"),
//       //                       body: {
//       //                         "no_inbound" : widget.ListData['no_inbound']
//       //                       });

//       if (response.statusCode == 200) {
//         final data = jsonDecode(response.body);
//         setState(() {
//           _listdata = data;
//         });
//       }

//       // Wrap Navigator with SchedulerBinding to wait for rendering state before navigating
//       // SchedulerBinding.instance.addPostFrameCallback((_) {
//       //   Navigator.pushReplacement(context, MaterialPageRoute(builder: ((context)=>DetailInbound(
//       //   ListData: {
//       //             "no_inbound": widget.ListData['no_inbound'],
//       //             "tgl": widget.ListData['tgl'],
//       //           },
//       //   ))));
//       // });

//       // SchedulerBinding.instance.addPersistentFrameCallback(callback)

//     } catch (e) {
//       print(e);
//     }
//   }

//   @override
//   void initState() {
//     _getdata();
//     print(_listdata);
//     super.initState();
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//         appBar: AppBar(
//           title: const Text("Detail Inbound"),
//         ),
//         body: ListView.builder(
//             itemCount: _listdata.length,
//             itemBuilder: (context, index) {
//               return Card(
//                 child: InkWell(
//                   onTap: () {
//                     Navigator.push(
//                       context,
//                       MaterialPageRoute(
//                         builder: ((context) => EditProduct(
//                               ListData: {
//                                 "no_inbound": _listdata[index]['id_sj1'],
//                                 "tgl": _listdata[index]['tgl'],
//                                 "sku": _listdata[index]['sku'],
//                                 "suggestion": _listdata[index]['suggestion'],
//                                 "barcode_barang": _listdata[index]['barcode_barang'],
//                                 "barcode_rak": _listdata[index]['barcode_rak'],
//                               },
//                             )),
//                       ),
//                     );
//                   },
//                   child: ListTile(
//                     title: Text(_listdata[index]['sku']),
//                     subtitle: Text(_listdata[index]['barcode_barang']),
//                   ),
//                 ),
//               );
//             }),
//         );
//   }
// }
