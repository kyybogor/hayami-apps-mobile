import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class InboundList extends StatefulWidget {
  const InboundList({super.key, required this.user});

  final String user;

  @override
  State<InboundList> createState() => _InboundListState();
}

class _InboundListState extends State<InboundList> {
  var no_inbound = "";
  var tgl_inbound = "";

  int _selectedTab = 0;
  int myIndex = 0;


  _changeTab(int index) {
    setState(() {
      _selectedTab = index;
    });
  }

  Future getInbound() async{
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        // backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: Text("Inbound List"),
      ),
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        onTap: (index) {
          setState(() {
            myIndex = index;
          });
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
      // floatingActionButton: FloatingActionButton(
      //   child: Icon(Icons.add),
      //   onPressed: (){
      //     Navigator.push;
      //   },
      // ),
      body: FutureBuilder(
      future: getInbound(), 
      builder: (context, snapshot){

        if(snapshot.hasError) print(snapshot.error);
        return snapshot.hasData ? ListView.builder(
          itemCount: snapshot.data.length,
          itemBuilder: (context, index){
            List list = snapshot.data;
            return Container(
              height: 70,
              child: GestureDetector(
                onTap: () {
                  
                  no_inbound = list[index]['id_sj1'];
                  tgl_inbound = list[index]['tgl'];
                  
                  // _navigateToNextScreen(context);
                  // Navigator.of(context).push(MaterialPageRoute(builder: (context) => DetailInbound(no_inbound,tgl_inbound)));
                },
                child: Card(
                  color: Colors.green,
                  elevation: 4,
                  margin: EdgeInsets.all(10.0),
                  // child: Column(
                  //   mainAxisAlignment: MainAxisAlignment.center,
                  //   crossAxisAlignment: CrossAxisAlignment.start,
                  //   children: [
                  //     Text("No. Inbound   : " + list[index]['id_sj1']),
                  //     Text("Tanggal          : " + list[index]['tgl']),
                  //   ],
                  // ),
                  child: 
                    Row(
                      children: [
                        Expanded(
                          flex: 4,
                          child: Padding(
                            padding: const EdgeInsets.only(left: 10),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text("No. Inbound   : " + list[index]['id_sj1']),
                                Text("Tanggal          : " + list[index]['tgl']),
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
          }
        ) : Center(
          child: CircularProgressIndicator(),
        );
      })
      // body: 
    );
  }
}