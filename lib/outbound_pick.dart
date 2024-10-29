import 'package:flutter/material.dart';
import 'package:hayami_apps/login_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'db_helper.dart';
import 'api_service.dart';
import 'package:http/http.dart' as http;

class DataPage extends StatefulWidget {
  final Map ListData;
  const DataPage({Key? key, required this.ListData}) : super(key: key);

  @override
  _DataPageState createState() => _DataPageState();
}

class _DataPageState extends State<DataPage> {
  final DBHelper dbHelper = DBHelper();
  final APIService apiService = APIService();
  List<Map<String, dynamic>> data = [];
  late Future<List<Map<String, dynamic>>> dataFuture;

  bool _isButtonDisabled = false;

  final formKey = GlobalKey<FormState>();

  int is_picked = 0;

  String? _id_user, _grup;

  String table_outbound_pick = 'data_outbound_pick';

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

  Future _ubahOutbond() async {
    setState(() {
      _isButtonDisabled = true; // Menonaktifkan tombol
    });

    var url = 'https://hayami.id/apps/erp/api-hayami-dev/edit_outbound.php';
    final response = await http.post(Uri.parse(url), body: {
      'no_outbound': widget.ListData['no_outbound'],
      'dibuat_putter': _id_user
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

  @override
  void initState() {
    super.initState();
    _loadUserData();
    _loadData();
    dataFuture = _fetchAndLoadData();
  }

  void _loadData() async {
    // dbHelper.deleteData(table_outbound_pick, widget.ListData['no_outbound']);
    final dbData = await dbHelper.getDataPick(
        table_outbound_pick, widget.ListData['no_outbound']);
    setState(() {
      data = dbData;
    });
  }

  Future<List<Map<String, dynamic>>> _fetchAndLoadData() async {
    await _fetchAndSaveData();
    // dbHelper.deleteData(table_outbound_pick, widget.ListData['no_outbound']);
    return await dbHelper.getDataPick(
        table_outbound_pick, widget.ListData['no_outbound']);
  }

  Future<void> _fetchAndSaveData() async {
    try {
      final apiData =
          await apiService.fetchData(widget.ListData['no_outbound']);
      bool exists = await dbHelper.dataExists(
          table_outbound_pick, widget.ListData['no_outbound']);
      if (!exists) {
        for (var item in apiData) {
          await dbHelper.insertData(table_outbound_pick, item);
        }
        // await dbHelper.insertData(item);
        _loadData();
      } else {
        _loadData();
      }
    } catch (e) {
      print('Failed to fetch data: $e');
    }
  }

  void _deleteData(String id) async {
    await dbHelper.deleteData(table_outbound_pick, id);
    _loadData();
  }

  void _updateData(int id, bool isPicked) async {
    await dbHelper
        .updateData(table_outbound_pick, id, {'isPicked': isPicked ? 1 : 0});
    _loadData();
  }

  void _deleteDatabase() async {
    await dbHelper.deleteDB();
    _loadData();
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

  void _showSnackbarAndRedirect(BuildContext context) {
    // Tampilkan Snackbar
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Sukses, SKU berhasil di pick!'),
        duration: Duration(seconds: 2), // Snackbar akan tampil selama 2 detik
      ),
    );

    // Tunggu selama 2 detik sebelum melakukan navigasi
    Future.delayed(Duration(seconds: 2), () {
      Navigator.pushReplacementNamed(context, "/outbound_pick_todo_list");
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Detail Outbound Pick'),
      ),
      body: Column(
        children: [
          Column(
            // mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 16.0),
              Text("No. Outbound       : " + widget.ListData['no_outbound']),
              Text("Time Outbound    : " + widget.ListData['tgl']),
              Text("Picker By               : " +
                  (widget.ListData['picker_by'] == null
                      ? "-"
                      : widget.ListData['picker_by'])),
              Text("Time Picker           : " +
                  (widget.ListData['time_picker'] == null
                      ? "-"
                      : widget.ListData['time_picker'])),
              const SizedBox(height: 16.0),
            ],
          ),
          // ),
          Expanded(
            child: FutureBuilder<List<Map<String, dynamic>>>(
                future: dataFuture,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return Center(child: CircularProgressIndicator());
                  } else if (snapshot.hasError) {
                    return Center(child: Text('Error: ${snapshot.error}'));
                  } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
                    return Center(child: Text('No Data Found'));
                  } else {
                    return RefreshIndicator(
                      onRefresh: () async {
                        // await _fetchAndLoadData();
                        setState(() {
                          dataFuture = dbHelper.getDataPick(table_outbound_pick,
                              widget.ListData['no_outbound']);
                        });
                      },
                      child: ListView.builder(
                        itemCount: data.length,
                        itemBuilder: (context, index) {
                          final item = data[index];
                          is_picked = item['isPicked'];
                          return Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: Container(
                              color: item['isPicked'] == 1
                                  ? Colors.greenAccent
                                  : Colors.grey[200],
                              child: ListTile(
                                title: Text(item['title']),
                                subtitle: Text(item['body']),
                                // trailing: IconButton(
                                //   icon: Icon(Icons.delete),
                                //   onPressed: () => _deleteData(item['id']),
                                // ),
                                trailing: Checkbox(
                                  value: item['isPicked'] == 1,
                                  onChanged: (bool? value) {
                                    _updateData(item['id'], value ?? false);
                                  },
                                ),
                                // onTap: () => _deleteData(item['no_outbound']),
                                // onTap: () => _deleteDatabase(),
                              ),
                            ),
                          );
                        },
                      ),
                    );
                  }
                }),
          ),
          Form(
            key: formKey,
            child: Column(children: [
              Center(
                child: widget.ListData['status_picked'] == 'Y'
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
                          // _ubahOutbond();
                          // final snackBar = SnackBar(
                          //   content: Text('Data Outbound berhasil diupdate'),
                          //   action: SnackBarAction(
                          //     label: 'Kembali',
                          //     onPressed: () {
                          //       // Tindakan untuk kembali ke screen sebelumnya
                          //       Navigator.pushReplacementNamed(
                          //           context, "/outbound_pick_todo_list");
                          //       setState(() {});
                          //     },
                          //   ),
                          // );

                          // Menampilkan snackbar
                          // ScaffoldMessenger.of(context).showSnackBar(snackBar);

                          if (formKey.currentState!.validate()) {
                            (is_picked == 1)
                                ? _ubahOutbond().then((value) {
                                    if (value) {
                                      _showSnackbarAndRedirect(context);
                                      // final snackBar = SnackBar(
                                      //   content: Text(
                                      //       'Sukses, SKU berhasil di pick!'),
                                      //   action: SnackBarAction(
                                      //     label: 'Kembali',
                                      //     onPressed: () {
                                      //       // Tindakan untuk kembali ke screen sebelumnya
                                      //       // Navigator.pop(context);
                                      //       Navigator.pushReplacementNamed(
                                      //           context,
                                      //           "/outbound_pick_todo_list");
                                      //       setState(() {});
                                      //     },
                                      //   ),
                                      // );
                                      // ScaffoldMessenger.of(context)
                                      //     .showSnackBar(snackBar);
                                    }
                                  })
                                : _showAlertDialog(
                                    'Gagal', 'SKU belum di pick semua!');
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
                          //   //   // MaterialPageRoute(builder: ((context) => DetailOutboundPick(no_inbound.text,tgl.text))),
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
        ],
      ),
    );
  }
}
