import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:http/http.dart' as http;
import 'main.dart';
import 'inbound_todo_list.dart';
import 'edit_product.dart';

class DetailInbound extends StatefulWidget {

  final String no_inbound;
  final String tgl_inbound;
  const DetailInbound(this.no_inbound,this.tgl_inbound);

  @override
  State<DetailInbound> createState() => _DetailInboundState();
}

class _DetailInboundState extends State<DetailInbound> {

  int _selectedTab = 0;
  int myIndex = 0;

  List _listdata = [];


  _changeTab(int index) {
    setState(() {
      _selectedTab = index;
    });
  }


  // List<Widget> widgetList = const[
  //   InboundTodoList(),
  //   Center(
  //     child: Text("Inbound List"),
  //   ),
  //   Center(
  //     child: Text("Stock"),
  //   ),
  // ];

  Future getProduct() async{
    var url = 'https://hayami.id/apps/erp/api-hayami-dev/get_products.php/';
    // var response = await http.get(Uri.parse(url));
    var response = await http.post(
                                    Uri.parse(url),
                                    body: {
                                      "no_inbound" : widget.no_inbound
                                    });
    if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        setState(() {
          _listdata = data;
        });
        // return json.decode(response.body);
      }
  }

  final formKey = GlobalKey<FormState>();

  Future _ubahInbound() async{
    var url = 'https://hayami.id/apps/erp/api-hayami-dev/edit_inbound.php';
    final response = 
          await http.post(Uri.parse(url),
          body:{
            'no_inbound': widget.no_inbound,
          });
    // return json.decode(response.body);
  }

  @override
  void initState() {
    getProduct();
    print(_listdata);
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        // backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: const Text('Detail Inbound')
      ),
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        onTap: (index) {
          // setState(() {
          //   myIndex = index;
          //   // widgetList[index];
          // });
          switch(index){
            case 0:
              Navigator.pushNamed(context, "/inbound_todo_list");
              // Navigator.of(context).push(MaterialPageRoute(builder: (context) => InboundTodoList()));
              break;
            case 1:
              Navigator.pushNamed(context, "/inbound_list");
              break;
            case 2:
              Navigator.pushNamed(context, "/stock");
              break;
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
            icon: Icon(Icons.list),
            label: 'Inbound List',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.grid_3x3_outlined),
            label: 'Stock',
          ),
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
                          "No. Inbound          : " + widget.no_inbound,
                          style: TextStyle(fontSize: 18),
                        ),
                        Text(
                          "Time Inbound        : " + widget.tgl_inbound,
                          style: TextStyle(fontSize: 18),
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
            Expanded(
              child:
              // child: FutureBuilder(
              //   future: getProduct(), 
              //   builder: (context, snapshot){

              //     if(snapshot.hasError) print(snapshot.error);
              //     return snapshot.hasData ? ListView.builder(
              //       itemCount: snapshot.data.length,
              //       itemBuilder: (context, index){
              //         List list = snapshot.data;
              //         return Container(
              //           height: 140,
              //           child: GestureDetector(
              //             onTap: () {
              //               Navigator.push(
              //                 context,
              //                 MaterialPageRoute(builder: (context) => EditProduct(
              //                   ListData: {
              //                     'no_inbound' : list[index]['id_sj1'],
              //                     'tgl' : list[index]['tgl'],
              //                     'sku' : list[index]['sku'],
              //                     'suggestion' : list[index]['suggestion'],
              //                     'barcode_barang' : list[index]['barcode_barang'],
              //                     'barcode_rak' : list[index]['barcode_rak'],
              //                   }
              //                 ))
              //               );
              //             },
              //             child: Card(
              //               // color: ,
              //               elevation: 4,
              //               margin: EdgeInsets.all(10.0),
              //               child: 
              //                 Row(
              //                   children: [
              //                     Expanded(
              //                       flex: 4,
              //                       child: Padding(
              //                         padding: const EdgeInsets.only(left: 10),
              //                         child: Column(
              //                           mainAxisAlignment: MainAxisAlignment.center,
              //                           crossAxisAlignment: CrossAxisAlignment.start,
              //                           children: [
              //                                 Text("SKU                       : " + list[index]['sku']),
              //                                 Text("Qty                        : " + list[index]['lusin'] + " Lusin " + list[index]['pcs'] + " Pcs"),
              //                                 Text("Suggestion            : " + list[index]['suggestion']),
              //                                 Text("Barcode Product   : " + list[index]['barcode_barang']),
              //                                 Text("Barcode Rak          : " + list[index]['barcode_rak']),
              //                           ],
              //                         ),
              //                       ),
              //                     ),
              //                     // Expanded(
              //                     //   flex: 6,
              //                     //   child: Text("Aligned right")
              //                     // ),
              //                   ],
              //                 ),
              //             ),
                          
              //           ),
              //         );
              //         // return ListTile(
                        
              //         //   title: Text(list[index]['sku'] + " (" +  list[index]['barcode'] + ")")
              //         // );
              //       }
              //     ) : Center(
              //       child: CircularProgressIndicator(),
              //     );
              //   }),
              ListView.builder(
            itemCount: _listdata.length,
            itemBuilder: (context, index) {
              return Card(
                child: InkWell(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: ((context) => EditProduct(
                              ListData: {
                                'no_inbound' : _listdata[index]['id_sj1'],
                                'tgl' : _listdata[index]['tgl'],
                                'sku' : _listdata[index]['sku'],
                                'suggestion' : _listdata[index]['suggestion'],
                                'barcode_barang' : _listdata[index]['barcode_barang'],
                                'barcode_rak' : _listdata[index]['barcode_rak'],
                              },
                            )),
                      ),
                    );
                  },
                  child: ListTile(
                    title: Text(_listdata[index]['id_sj1']),
                    subtitle: Text(_listdata[index]['sku']),
                  ),
                )
                );
              }
            ),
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
    );
  }
}