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

    var url = 'https://hayami.id/apps/erp/api-hayami/edit_outbound.php';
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

  String _formatBodyText(String body) {
    if (body.isEmpty) return body;

    if (body.contains("Lusin") && !body.contains("PCS")) {
      final RegExp exp = RegExp(r'(\d+(?:\.\d+)?)\s*Lusin');
      return body.replaceAllMapped(exp, (match) {
        double pcs = double.tryParse(match.group(1)!) ?? 0.0;
        double lusin = pcs / 12.0;

        String pcsText = (pcs % 1 == 0) ? pcs.toInt().toString() : pcs.toStringAsFixed(2);
        String lusinText = (lusin % 1 == 0) ? lusin.toInt().toString() : lusin.toStringAsFixed(2);

        return "$pcsText PCS / $lusinText Lusin";
      });
    }

    return body;
  }

  Widget _buildHeaderRow(String label, String value) {
    return Row(
      children: [
        SizedBox(
          width: 110,
          child: Text(
            label,
            style: TextStyle(fontSize: 12, color: Colors.grey.shade700),
          ),
        ),
        const Text(": ", style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Colors.black87),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFAF7F2),
      appBar: AppBar(
        title: const Text('Detail Outbound Pick'),
        backgroundColor: const Color(0xFF73461A),
      ),
      body: Column(
        children: [
          // Header Information Card
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14.0),
              decoration: BoxDecoration(
                color: const Color(0xFFFAF3EB),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: const Color(0xFFE6D7C3)),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.03),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.receipt_long_rounded, color: Color(0xFF73461A), size: 20),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          "No. Outbound: ${widget.ListData['no_outbound'] ?? '-'}",
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                            color: Color(0xFF73461A),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const Divider(height: 16, thickness: 1, color: Color(0xFFE6D7C3)),
                  _buildHeaderRow("Time Outbound", widget.ListData['tgl']?.toString() ?? '-'),
                  const SizedBox(height: 4),
                  _buildHeaderRow(
                    "Picker By",
                    widget.ListData['picker_by'] == null || widget.ListData['picker_by'] == ""
                        ? "-"
                        : widget.ListData['picker_by'].toString(),
                  ),
                  const SizedBox(height: 4),
                  _buildHeaderRow(
                    "Time Picker",
                    widget.ListData['time_picker'] == null || widget.ListData['time_picker'] == ""
                        ? "-"
                        : widget.ListData['time_picker'].toString(),
                  ),
                ],
              ),
            ),
          ),

          // Items List Area
          Expanded(
            child: FutureBuilder<List<Map<String, dynamic>>>(
              future: dataFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(
                    child: CircularProgressIndicator(
                      valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF73461A)),
                    ),
                  );
                } else if (snapshot.hasError) {
                  return Center(
                    child: Text(
                      'Error: ${snapshot.error}',
                      style: const TextStyle(color: Colors.redAccent),
                    ),
                  );
                } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  return Center(
                    child: Text(
                      'Belum ada data barang',
                      style: TextStyle(color: Colors.grey.shade600),
                    ),
                  );
                } else {
                  return RefreshIndicator(
                    onRefresh: () async {
                      setState(() {
                        dataFuture = dbHelper.getDataPick(
                            table_outbound_pick, widget.ListData['no_outbound']);
                      });
                    },
                    child: ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                      itemCount: data.length,
                      itemBuilder: (context, index) {
                        final item = data[index];
                        final bool picked = (item['isPicked'] == 1);
                        is_picked = item['isPicked'];

                        return Padding(
                          padding: const EdgeInsets.only(bottom: 10.0),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 250),
                            decoration: BoxDecoration(
                              color: picked ? const Color(0xFFE8F5E9) : Colors.white,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: picked ? const Color(0xFFA5D6A7) : const Color(0xFFE6D7C3),
                                width: 1.2,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.03),
                                  blurRadius: 4,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            child: ListTile(
                              contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                              title: Text(
                                item['title'] ?? '',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 14,
                                  color: picked ? Colors.green.shade900 : Colors.black87,
                                ),
                              ),
                              subtitle: Padding(
                                padding: const EdgeInsets.only(top: 4.0),
                                child: Text(
                                  _formatBodyText(item['body'] ?? ''),
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.grey.shade700,
                                  ),
                                ),
                              ),
                              trailing: Checkbox(
                                value: picked,
                                activeColor: const Color(0xFF73461A),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                onChanged: (bool? value) {
                                  _updateData(item['id'], value ?? false);
                                },
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  );
                }
              },
            ),
          ),

          // Save Form Button Section
          Form(
            key: formKey,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 12.0),
              child: Center(
                child: widget.ListData['status_picked'] == 'Y'
                    ? const SizedBox.shrink()
                    : ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF73461A),
                          padding: const EdgeInsets.symmetric(horizontal: 44, vertical: 10),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          minimumSize: const Size(160, 42),
                        ),
                        onPressed: () {
                          if (formKey.currentState!.validate()) {
                            (is_picked == 1)
                                ? _ubahOutbond().then((value) {
                                    if (value) {
                                      _showSnackbarAndRedirect(context);
                                    }
                                  })
                                : _showAlertDialog(
                                    'Gagal', 'SKU belum di pick semua!');
                          }
                        },
                        child: _isButtonDisabled
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  color: Colors.white,
                                  strokeWidth: 2,
                                ),
                              )
                            : const Text(
                                'Save',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 15,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                      ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
