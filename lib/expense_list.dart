import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:hayami_apps/add_expense_bensin.dart';
import 'package:hayami_apps/detail_expense.dart';
import 'package:hayami_apps/login_screen.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'main.dart';
import 'edit_product.dart';
import 'inbound_todo_list.dart';
import 'outbound_todo_list.dart';
import 'detail_inbound.dart';
import 'detail_outbound.dart';
import 'edit_delivery.dart';
import 'package:flutter_barcode_scanner_plus/flutter_barcode_scanner_plus.dart';

class ExpenseList extends StatefulWidget {
  const ExpenseList({super.key});

  @override
  State<ExpenseList> createState() => _ExpenseListState();
}

class _ExpenseListState extends State<ExpenseList> {
  int _selectedTab = 0;
  int myIndex = 1;

  List<Map<String, dynamic>> _allData = [];
  List<Map<String, dynamic>> _filteredData = [];
  // String _filter = '';
  String _paymentFilter = '';
  String _expenseFilter = '';
  String _dateFilter = '';

  String? _id_user, _grup, _id_supir;

  bool _ascending = true;
  int _sortColumnIndex = 0; // Column index of 'date' column

  final TextEditingController _filterExpenseCtrl = TextEditingController();
  final TextEditingController _filterPaymentCtrl = TextEditingController();

  Future<void> _loadUserData() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    setState(() {
      _id_supir = prefs.getString('id_supir');
      _id_user = prefs.getString('id_user');
      _grup = prefs.getString('grup');
    });
  }

  Future<String?> getIdSupir() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.getString('id_supir');
  }

  _changeTab(int index) {
    setState(() {
      _selectedTab = index;
    });
  }

  List<Map<String, dynamic>> _data = [];

  Future<void> fetchData() async {
    String? idSupir = await getIdSupir();

    final uri = Uri.parse(
        'https://hayami.id/apps/erp/api-hayami/get_expense.php?id_supir=${idSupir ?? ''}');
    final response =
        await http.get(uri, headers: {"Access-Control-Allow-Origin": "*"});

    // var response = await http.get(Uri.parse(url));
    if (response.statusCode == 200) {
      List<dynamic> data = json.decode(response.body);
      List<Map<String, dynamic>> fetchedData = [];

      for (var item in data) {
        fetchedData.add({
          'tgl_expense': item['tgl'] ?? '',
          'jenis_transaksi': item['jenis_transaksi'] ?? '',
          'metode': item['metode'] ?? '',
          'nominal_out': item['nominal_out'] ?? '0',
        });
      }

      setState(() {
        _allData = data.map((item) => item as Map<String, dynamic>).toList();
        _filteredData = _allData;
        _data = fetchedData;
      });
    } else {
      throw Exception('Failed to load data');
    }
  }

  @override
  void initState() {
    setState(() {});
    _loadUserData();
    fetchData();
    super.initState();
  }

  String code = "";
  String getcode = "";

  Future scanbarcode() async {
    getcode = await FlutterBarcodeScanner.scanBarcode(
        "#009922", "CANCEL", true, ScanMode.DEFAULT);
    setState(() {
      code = getcode;
    });
  }

  Future getExpense() async {
    final uri = Uri.parse('https://hayami.id/apps/erp/api-hayami/get_expense.php');
    final response = await http.get(uri, headers: {"Access-Control-Allow-Origin": "*"});

    return json.decode(response.body);
  }

  Future<void> _logout(BuildContext context) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => LoginScreen()),
    );
  }

  void _filterData() {
    setState(() {
      // _filter = query;
      _filteredData = _allData.where((item) {
        print(item);
        return item['metode']
                .toLowerCase()
                .contains(_paymentFilter.toLowerCase()) &&
            item['jenis_transaksi']
                .toLowerCase()
                .contains(_expenseFilter.toLowerCase());
      }).toList();
    });
  }

  String? _selectedOption;

  void _navigateToSelectedScreen() {
    if (_selectedOption != null) {
      Navigator.pushNamed(context, _selectedOption!);
    }
  }

  void _sortData(int columnIndex, bool ascending) {
    setState(() {
      _sortColumnIndex = columnIndex;
      _ascending = ascending;

      _allData.sort((a, b) {
        String dateA = (a['tgl'] ?? '').toString();
        String dateB = (b['tgl'] ?? '').toString();
        return _ascending ? dateA.compareTo(dateB) : dateB.compareTo(dateA);
      });
    });
  }

  // Fungsi untuk menarik data
  Future<void> _refreshData() async {
    await fetchData();
  }

  @override
  Widget build(BuildContext context) {
    var screenSize = MediaQuery.of(context).size;
    return Scaffold(
      appBar: AppBar(
        // backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: Text("Expense List"),
        actions: <Widget>[
          IconButton(
            icon: Icon(Icons.logout),
            onPressed: () {
              _logout(context);
            },
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _refreshData, // Menambahkan fungsi refresh
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14.0),
                decoration: BoxDecoration(
                  color: const Color(0xFFFAF3EB),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0xFFE6D7C3), width: 1),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Row(
                          children: [
                            Icon(Icons.tune_rounded, color: Color(0xFF73461A), size: 18),
                            SizedBox(width: 6),
                            Text(
                              "Filter & Sort",
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF73461A),
                              ),
                            ),
                          ],
                        ),
                        if (_expenseFilter.isNotEmpty || _paymentFilter.isNotEmpty)
                          TextButton(
                            style: TextButton.styleFrom(
                              padding: EdgeInsets.zero,
                              minimumSize: const Size(50, 30),
                              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            ),
                            onPressed: () {
                              setState(() {
                                _filterExpenseCtrl.clear();
                                _filterPaymentCtrl.clear();
                                _expenseFilter = '';
                                _paymentFilter = '';
                                _filterData();
                              });
                            },
                            child: const Text(
                              "Reset",
                              style: TextStyle(
                                color: Colors.redAccent,
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: SizedBox(
                            height: 46,
                            child: TextField(
                              controller: _filterExpenseCtrl,
                              style: const TextStyle(fontSize: 13),
                              decoration: InputDecoration(
                                labelText: 'Expense',
                                labelStyle: const TextStyle(color: Color(0xFF73461A), fontSize: 12),
                                prefixIcon: const Icon(Icons.receipt_long_rounded, color: Color(0xFF73461A), size: 16),
                                filled: true,
                                fillColor: Colors.white,
                                contentPadding: const EdgeInsets.symmetric(vertical: 8),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(10.0),
                                  borderSide: const BorderSide(color: Color(0xFFE6D7C3)),
                                ),
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(10.0),
                                  borderSide: const BorderSide(color: Color(0xFFE6D7C3)),
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(10.0),
                                  borderSide: const BorderSide(color: Color(0xFF73461A), width: 1.5),
                                ),
                              ),
                              onChanged: (value) {
                                _expenseFilter = value;
                                _filterData();
                              },
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: SizedBox(
                            height: 46,
                            child: TextField(
                              controller: _filterPaymentCtrl,
                              style: const TextStyle(fontSize: 13),
                              decoration: InputDecoration(
                                labelText: 'Payment',
                                labelStyle: const TextStyle(color: Color(0xFF73461A), fontSize: 12),
                                prefixIcon: const Icon(Icons.account_balance_wallet_outlined, color: Color(0xFF73461A), size: 16),
                                filled: true,
                                fillColor: Colors.white,
                                contentPadding: const EdgeInsets.symmetric(vertical: 8),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(10.0),
                                  borderSide: const BorderSide(color: Color(0xFFE6D7C3)),
                                ),
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(10.0),
                                  borderSide: const BorderSide(color: Color(0xFFE6D7C3)),
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(10.0),
                                  borderSide: const BorderSide(color: Color(0xFF73461A), width: 1.5),
                                ),
                              ),
                              onChanged: (value) {
                                _paymentFilter = value;
                                _filterData();
                              },
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        InkWell(
                          onTap: () {
                            _sortData(0, !_ascending);
                          },
                          child: Container(
                            height: 46,
                            padding: const EdgeInsets.symmetric(horizontal: 10.0),
                            decoration: BoxDecoration(
                              color: const Color(0xFF73461A),
                              borderRadius: BorderRadius.circular(10.0),
                              boxShadow: [
                                BoxShadow(
                                  color: const Color(0xFF73461A).withOpacity(0.2),
                                  blurRadius: 4,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  _ascending ? Icons.arrow_upward_rounded : Icons.arrow_downward_rounded,
                                  size: 16,
                                  color: Colors.white,
                                ),
                                const SizedBox(width: 4),
                                const Text(
                                  "Date",
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16.0),
              _allData.isEmpty
                  ? const Expanded(
                      child: Center(
                        child: CircularProgressIndicator(
                          valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF73461A)),
                        ),
                      ),
                    )
                  : Expanded(
                      child: ListView.builder(
                        physics: const AlwaysScrollableScrollPhysics(),
                        itemCount: _filteredData.length,
                        itemBuilder: (context, index) {
                          final item = _filteredData[index];
                          final String metode = (item['metode'] ?? '').toString();
                          final String jenisTransaksi = (item['jenis_transaksi'] ?? '').toString();
                          final String nominal = (item['nominal_out'] ?? '0').toString();
                          
                          IconData expenseIcon = Icons.payment_rounded;
                          if (jenisTransaksi.toLowerCase() == 'bensin') {
                            expenseIcon = Icons.local_gas_station_rounded;
                          } else if (jenisTransaksi.toLowerCase() == 'toll') {
                            expenseIcon = Icons.toll_rounded;
                          } else if (jenisTransaksi.toLowerCase() == 'service') {
                            expenseIcon = Icons.build_rounded;
                          }

                          return Container(
                            margin: const EdgeInsets.symmetric(vertical: 6.0, horizontal: 4.0),
                            padding: const EdgeInsets.all(14.0),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(color: const Color(0xFFE6D7C3), width: 1),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.03),
                                  blurRadius: 6,
                                  offset: const Offset(0, 3),
                                ),
                              ],
                            ),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFFAF3EB),
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Icon(
                                    expenseIcon,
                                    color: const Color(0xFF73461A),
                                    size: 20,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                        children: [
                                          Text(
                                            jenisTransaksi.toUpperCase(),
                                            style: const TextStyle(
                                              fontWeight: FontWeight.bold,
                                              fontSize: 13,
                                              color: Color(0xFF73461A),
                                            ),
                                          ),
                                          Row(
                                            children: [
                                              const Icon(
                                                Icons.calendar_today_outlined,
                                                size: 11,
                                                color: Colors.grey,
                                              ),
                                              const SizedBox(width: 4),
                                              Text(
                                                (item['tgl'] ?? '').toString(),
                                                style: const TextStyle(
                                                  fontSize: 10,
                                                  color: Colors.grey,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 6),
                                      const Divider(height: 1, color: Color(0xFFFAF3EB)),
                                      const SizedBox(height: 6),
                                      Row(
                                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                        children: [
                                          Row(
                                            children: [
                                              const Icon(
                                                Icons.account_balance_wallet_outlined,
                                                size: 14,
                                                color: Color(0xFFCA9B68),
                                              ),
                                              const SizedBox(width: 4),
                                              Text(
                                                metode == 'Kas' ? 'Kas Driver' : metode,
                                                style: const TextStyle(
                                                  fontSize: 11,
                                                  fontWeight: FontWeight.bold,
                                                  color: Colors.black87,
                                                ),
                                              ),
                                            ],
                                          ),
                                          Text(
                                            "Rp. $nominal",
                                            style: const TextStyle(
                                              fontSize: 13,
                                              fontWeight: FontWeight.bold,
                                              color: Colors.redAccent,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ),
            ],
          ),
        ),
      ),
      // floatingActionButton: FloatingActionButton(
      //   onPressed: () {
      //     // Handle button press
      //     print('Floating Action Button Pressed');
      //     showDialog(
      //       context: context,
      //       builder: (BuildContext context) {
      //         return AlertDialog(
      //           title: Text("Jenis Expense"),
      //           content: Container(
      //             height: 100.0, // Set the height you want
      //             child: Column(
      //               children: <Widget>[
      //                 DropdownButton<String>(
      //                   hint: Text('--Pilih--'),
      //                   value: _selectedOption,
      //                   onChanged: (String? newValue) {
      //                     _selectedOption = newValue;
      //                     Navigator.of(context).pop(); // Close the dialog
      //                     Navigator.pushNamed(context,
      //                         _selectedOption!); // Navigate to selected screen
      //                   },
      //                   items: <String>['/Bensin', '/Toll', '/Service']
      //                       .map<DropdownMenuItem<String>>((String value) {
      //                     return DropdownMenuItem<String>(
      //                       value: value,
      //                       child: Text(value.replaceAll('/', ' ')),
      //                     );
      //                   }).toList(),
      //                 ),
      //               ],
      //             ),
      //           ),
      //           // actions: <Widget>[
      //           //   TextButton(
      //           //     onPressed: () {
      //           //       Navigator.of(context).pop();
      //           //     },
      //           //     child: Text('OK'),
      //           //   ),
      //           // ],
      //         );
      //       },
      //     );
      //   },
      //   child: Icon(Icons.add),
      //   backgroundColor: Colors.blueAccent,
      // ),
      // floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
      // body:
    );
  }
}

class Screen1 extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Screen 1'),
      ),
      body: Center(
        child: Text('Welcome to Screen 1'),
      ),
    );
  }
}

class Screen2 extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Screen 2'),
      ),
      body: Center(
        child: Text('Welcome to Screen 2'),
      ),
    );
  }
}

class Screen3 extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Screen 3'),
      ),
      body: Center(
        child: Text('Welcome to Screen 3'),
      ),
    );
  }
}
