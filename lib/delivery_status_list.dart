import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_barcode_scanner_plus/flutter_barcode_scanner_plus.dart';
import 'package:hayami_apps/add_delivery.dart';
import 'package:hayami_apps/edit_delivery.dart';
import 'package:hayami_apps/login_screen.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class DeliveryStatus extends StatefulWidget {
  const DeliveryStatus({super.key});

  @override
  State<DeliveryStatus> createState() => _DeliveryStatusState();
}

class _DeliveryStatusState extends State<DeliveryStatus> {
  int _selectedTab = 0;
  int myIndex = 0;

  List<Map<String, dynamic>> _allData = [];
  List<Map<String, dynamic>> _filteredData = [];
  String _customerFilter = '';
  String _kotaFilter = '';
  String _personFilter = '';
  String _dateFilter = '';
  DateTime? _selectedDate;

  TextEditingController _filterDate = TextEditingController();

  bool _ascending = true;
  int _sortColumnIndex = 0;

  _changeTab(int index) {
    setState(() {
      _selectedTab = index;
    });
  }

  String? _id_user, _grup, _id_supir;

  Future<void> _loadUserData() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    setState(() {
      _id_supir = prefs.getString('id_supir');
      _id_user = prefs.getString('id_user');
      _grup = prefs.getString('grup');
    });
  }

  String code = "";
  String getcode = "";

  Future scanbarcode() async {
    getcode = await FlutterBarcodeScanner.scanBarcode(
        "#009922", "CANCEL", true, ScanMode.DEFAULT);
    if (getcode != "-1" && getcode.isNotEmpty) {
      setState(() {
        code = getcode;
        fetchData();
      });
    }
  }

  void _pickDate() async {
    DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2101),
    );

    if (pickedDate != null && pickedDate != _selectedDate) {
      setState(() {
        _selectedDate = pickedDate;
      });
    }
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
        _filterDate.text = "${picked.toLocal()}".split(' ')[0];
        _dateFilter = "${picked.toLocal()}".split(' ')[0];
        fetchData();
      });
    }
  }

  bool _isLoading = true;

  Future<void> fetchData() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final uri = Uri.parse(
          'https://hayami.id/apps/erp/api-hayami/get_delivery_status.php'
          '?no_outbound=$code'
          '&date=$_dateFilter'
          '&customer=$_customerFilter'
          '&kota=$_kotaFilter'
          '&limit=10'
          '&offset=${myIndex * 10}');

      final response =
          await http.get(uri, headers: {"Access-Control-Allow-Origin": "*"});
      if (response.statusCode == 200) {
        List<dynamic> data = json.decode(response.body);
        setState(() {
          _allData = data.map((item) => item as Map<String, dynamic>).toList();
          _filteredData = _allData;
          _isLoading = false;
        });
      } else {
        setState(() {
          _isLoading = false;
        });
      }
    } catch (e) {
      print(e);
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _nextPage() {
    setState(() {
      myIndex++;
      fetchData();
    });
  }

  void _prevPage() {
    if (myIndex > 0) {
      setState(() {
        myIndex--;
        fetchData();
      });
    }
  }

  Future getDelivery() async {
    final uri = Uri.http(
        'hayami.id/apps/erp',
        '/api-hayami/get_delivery_status.php',
        {"no_outbound": code});
    final response =
        await http.get(uri, headers: {"Access-Control-Allow-Origin": "*"});

    return json.decode(response.body);
  }

  @override
  void initState() {
    setState(() {});
    _loadUserData();
    fetchData();
    super.initState();
  }

  void _filterData() {
    setState(() {
      _filteredData = _allData.where((item) {
        return (item['id_cust'] ?? '')
                .toString()
                .toLowerCase()
                .contains(_customerFilter.toLowerCase()) &&
            (item['ekspedisi'] ?? '')
                .toString()
                .toLowerCase()
                .contains(_personFilter.toLowerCase()) &&
            (item['tgl'] ?? '')
                .toString()
                .toLowerCase()
                .contains(_dateFilter.toLowerCase());
      }).toList();
    });
  }

  void _showAlertDialog(String title, String message) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: Text(title, style: const TextStyle(color: Color(0xFF73461A), fontWeight: FontWeight.bold)),
          content: Text(message),
          actions: <Widget>[
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: const Text('OK', style: TextStyle(color: Color(0xFF73461A), fontWeight: FontWeight.bold)),
            ),
          ],
        );
      },
    );
  }

  void _logout(BuildContext context) {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => LoginScreen()),
    );
  }

  void _sortData(int columnIndex, bool ascending) {
    setState(() {
      _sortColumnIndex = columnIndex;
      _ascending = ascending;

      _allData.sort((a, b) {
        String dateA = a['tgl'] ?? '';
        String dateB = b['tgl'] ?? '';
        return _ascending ? dateA.compareTo(dateB) : dateB.compareTo(dateA);
      });
    });
  }

  Future<void> _refreshData() async {
    await fetchData();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFAF7F2),
      appBar: AppBar(
        title: const Text(
          "Status Pengiriman",
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        backgroundColor: const Color(0xFF73461A),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        actions: <Widget>[
          IconButton(
            icon: const Icon(Icons.logout_rounded, color: Colors.white),
            tooltip: 'Logout',
            onPressed: () {
              _logout(context);
            },
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _refreshData,
        color: const Color(0xFF73461A),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              // User Info & Filters Section
              Container(
                padding: const EdgeInsets.all(14.0),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.04),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          "Pencarian & Filter Pengiriman",
                          style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Color(0xFF73461A)),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _filterDate,
                            readOnly: true,
                            onTap: () => _selectDate(context),
                            decoration: _buildInputDecoration('Filter Date', Icons.calendar_today_outlined),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: TextField(
                            onChanged: (value) {
                              _kotaFilter = value;
                              fetchData();
                            },
                            decoration: _buildInputDecoration('Filter Kota', Icons.location_city_outlined),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            onChanged: (value) {
                              _personFilter = value;
                              _filterData();
                            },
                            decoration: _buildInputDecoration('Filter Ekspedisi', Icons.local_shipping_outlined),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: TextField(
                            onChanged: (value) {
                              _customerFilter = value;
                              fetchData();
                            },
                            decoration: _buildInputDecoration('Filter Customer', Icons.person_outline_rounded),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 14),

              // Data List / Loading / Empty View
              _isLoading
                  ? const Expanded(
                      child: Center(
                        child: CircularProgressIndicator(color: Color(0xFF73461A)),
                      ),
                    )
                  : _filteredData.isEmpty
                      ? Expanded(
                          child: Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.local_shipping_outlined, size: 64, color: Colors.grey.shade300),
                                const SizedBox(height: 12),
                                Text(
                                  "Data pengiriman tidak ditemukan",
                                  style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
                                ),
                              ],
                            ),
                          ),
                        )
                      : Expanded(
                          child: ListView.builder(
                            itemCount: _filteredData.length,
                            itemBuilder: (context, index) {
                              var item = _filteredData[index];
                              String customerName = item['customer'] ?? item['id_cust'] ?? '-';
                              String dateText = item['outbound_date'] ?? item['tgl'] ?? '-';
                              String ekspedisiText = item['ekspedisi'] ?? '-';
                              bool hasFile = item['file'] != null && item['file'].toString().isNotEmpty;

                              return Container(
                                margin: const EdgeInsets.only(bottom: 12.0),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(16),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withOpacity(0.03),
                                      blurRadius: 8,
                                      offset: const Offset(0, 3),
                                    ),
                                  ],
                                ),
                                child: Padding(
                                  padding: const EdgeInsets.all(14.0),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      // Customer Header & Date Tag
                                      Row(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Expanded(
                                            child: Text(
                                              customerName,
                                              style: const TextStyle(
                                                fontSize: 13,
                                                fontWeight: FontWeight.bold,
                                                color: Color(0xFF73461A),
                                              ),
                                              maxLines: 2,
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          ),
                                          const SizedBox(width: 8),
                                          Container(
                                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                            decoration: BoxDecoration(
                                              color: const Color(0xFFFAF3EB),
                                              borderRadius: BorderRadius.circular(6),
                                              border: Border.all(color: const Color(0xFFE6D7C3)),
                                            ),
                                            child: Text(
                                              dateText,
                                              style: const TextStyle(fontSize: 11, color: Color(0xFF73461A)),
                                            ),
                                          ),
                                        ],
                                      ),
                                      const Divider(height: 18, color: Color(0xFFF0E5D8)),

                                      // Ekspedisi & Detail Row
                                      Row(
                                        children: [
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment: CrossAxisAlignment.start,
                                              children: [
                                                const Text("Ekspedisi", style: TextStyle(fontSize: 11, color: Colors.grey)),
                                                const SizedBox(height: 2),
                                                Text(
                                                  ekspedisiText,
                                                  style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Colors.black87),
                                                ),
                                              ],
                                            ),
                                          ),
                                          ElevatedButton.icon(
                                            style: ElevatedButton.styleFrom(
                                              backgroundColor: hasFile ? const Color(0xFF73461A) : const Color(0xFFCA9B68),
                                              foregroundColor: Colors.white,
                                              shape: RoundedRectangleBorder(
                                                borderRadius: BorderRadius.circular(10),
                                              ),
                                              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                                              elevation: 0,
                                            ),
                                            icon: Icon(hasFile ? Icons.visibility_outlined : Icons.edit_outlined, size: 16),
                                            label: Text(
                                              hasFile ? 'Detail' : 'Edit',
                                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
                                            ),
                                            onPressed: () async {
                                              await Navigator.of(context).push(
                                                MaterialPageRoute(
                                                  builder: (context) => EditDelivery(
                                                    ListData: {
                                                      "no_sj": (item['id_do1'] ?? '').toString(),
                                                      "tgl": "${item['tgl'] ?? ''} ${item['jam'] ?? ''}",
                                                      "nama_customer": (item['customer'] ?? item['id_cust'] ?? '').toString(),
                                                      "ekspedisi": (item['ekspedisi'] ?? '').toString(),
                                                      "no_resi": (item['resi'] ?? '').toString(),
                                                      "foto_resi": (item['file'] ?? '').toString(),
                                                      "notes": (item['remark2'] ?? '').toString(),
                                                      "alamat": (item['address'] ?? '').toString(),
                                                      "deliver_by": (item['deliver_by'] ?? '').toString(),
                                                    },
                                                  ),
                                                ),
                                              );
                                              setState(() {});
                                            },
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                        ),

              // Pagination Footer (Compact Icon-Only Buttons)
              Padding(
                padding: const EdgeInsets.only(top: 4.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    IconButton(
                      onPressed: myIndex > 0 ? _prevPage : null,
                      icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 16),
                      style: IconButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: const Color(0xFF73461A),
                        disabledForegroundColor: Colors.grey.shade300,
                        side: const BorderSide(color: Color(0xFFE6D7C3)),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFAF3EB),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: const Color(0xFFE6D7C3)),
                      ),
                      child: Text(
                        'Halaman ${myIndex + 1}',
                        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF73461A)),
                      ),
                    ),
                    IconButton(
                      onPressed: _nextPage,
                      icon: const Icon(Icons.arrow_forward_ios_rounded, size: 16),
                      style: IconButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: const Color(0xFF73461A),
                        disabledForegroundColor: Colors.grey.shade300,
                        side: const BorderSide(color: Color(0xFFE6D7C3)),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: scanbarcode,
        icon: const Icon(Icons.qr_code_scanner_rounded, color: Colors.white),
        label: const Text('Scan SJ', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        backgroundColor: const Color(0xFFCA9B68),
        elevation: 3,
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
    );
  }

  InputDecoration _buildInputDecoration(String hint, IconData icon) {
    return InputDecoration(
      hintText: hint,
      hintStyle: TextStyle(color: Colors.grey.shade400, fontSize: 12),
      prefixIcon: Icon(icon, color: const Color(0xFF73461A), size: 18),
      filled: true,
      fillColor: const Color(0xFFFAF3EB),
      contentPadding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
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
    );
  }
}
