import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:hayami_apps/detail_inbound.dart';
import 'package:hayami_apps/login_screen.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class InboundTodoList extends StatefulWidget {
  const InboundTodoList({super.key});

  @override
  State<InboundTodoList> createState() => _InboundTodoListState();
}

class _InboundTodoListState extends State<InboundTodoList> {
  String? _id_user, _grup;

  List<Map<String, dynamic>> _allData = [];
  List<Map<String, dynamic>> _filteredData = [];

  bool _isLoading = true;
  bool _hasError = false;
  String _errorMessage = '';

  String _supplierFilter = '';
  String _personFilter = '';

  final TextEditingController _filterPersonCtrl = TextEditingController();
  final TextEditingController _filterSupplierCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadUserData();
    fetchData();
  }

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
    if (mounted) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => LoginScreen()),
      );
    }
  }

  Future<void> fetchData() async {
    setState(() {
      _isLoading = true;
      _hasError = false;
      _errorMessage = '';
    });

    try {
      var url = 'https://hayami.id/apps/erp/api-hayami/get_inbound.php';
      var response = await http
          .get(Uri.parse(url))
          .timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        List<dynamic> data = json.decode(response.body);
        setState(() {
          _allData = data.map((item) => item as Map<String, dynamic>).toList();
          _filteredData = _allData;
          _isLoading = false;
        });
      } else {
        setState(() {
          _hasError = true;
          _errorMessage = 'Gagal memuat data (Status ${response.statusCode})';
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _hasError = true;
        _errorMessage = 'Koneksi Gagal: Silakan periksa jaringan / server.';
        _isLoading = false;
      });
    }
  }

  void _filterData() {
    setState(() {
      _filteredData = _allData.where((item) {
        final supplier = item['supplier']?.toString().toLowerCase() ?? '';
        final putter = item['putter_by']?.toString().toLowerCase() ?? '';

        return supplier.contains(_supplierFilter.toLowerCase()) &&
            putter.contains(_personFilter.toLowerCase());
      }).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    var screenSize = MediaQuery.of(context).size;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Inbound To Do List"),
        backgroundColor: const Color(0xFF73461A),
        actions: <Widget>[
          IconButton(
            icon: const Icon(Icons.logout_rounded),
            tooltip: 'Logout',
            onPressed: () => _logout(),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // Filters Row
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
                            "Filter",
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF73461A),
                            ),
                          ),
                        ],
                      ),
                      if (_personFilter.isNotEmpty || _supplierFilter.isNotEmpty)
                        TextButton(
                          style: TextButton.styleFrom(
                            padding: EdgeInsets.zero,
                            minimumSize: const Size(50, 30),
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          ),
                          onPressed: () {
                            setState(() {
                              _filterPersonCtrl.clear();
                              _filterSupplierCtrl.clear();
                              _personFilter = '';
                              _supplierFilter = '';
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
                            controller: _filterPersonCtrl,
                            style: const TextStyle(fontSize: 13),
                            decoration: InputDecoration(
                              labelText: 'Putter By',
                              labelStyle: const TextStyle(color: Color(0xFF73461A), fontSize: 12),
                              prefixIcon: const Icon(Icons.person_search_rounded, color: Color(0xFF73461A), size: 16),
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
                              _personFilter = value;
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
                            controller: _filterSupplierCtrl,
                            style: const TextStyle(fontSize: 13),
                            decoration: InputDecoration(
                              labelText: 'Supplier',
                              labelStyle: const TextStyle(color: Color(0xFF73461A), fontSize: 12),
                              prefixIcon: const Icon(Icons.business_rounded, color: Color(0xFF73461A), size: 16),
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
                              _supplierFilter = value;
                              _filterData();
                            },
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16.0),

            // Content Body Area
            Expanded(
              child: RefreshIndicator(
                onRefresh: fetchData,
                child: _buildBodyContent(screenSize),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBodyContent(Size screenSize) {
    if (_isLoading) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF73461A)),
            ),
            SizedBox(height: 16),
            Text(
              "Memuat data Inbound...",
              style: TextStyle(color: Colors.grey),
            ),
          ],
        ),
      );
    }

    if (_hasError) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          SizedBox(height: screenSize.height * 0.15),
          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.error_outline_rounded,
                  size: 60,
                  color: Colors.redAccent,
                ),
                const SizedBox(height: 12),
                Text(
                  _errorMessage,
                  style: const TextStyle(fontSize: 14, color: Colors.redAccent),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF73461A),
                  ),
                  onPressed: fetchData,
                  icon: const Icon(Icons.refresh, color: Colors.white),
                  label: const Text(
                    "Coba Lagi",
                    style: TextStyle(color: Colors.white),
                  ),
                ),
              ],
            ),
          ),
        ],
      );
    }

    if (_filteredData.isEmpty) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          SizedBox(height: screenSize.height * 0.15),
          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.inbox_outlined,
                  size: 70,
                  color: Colors.grey.shade400,
                ),
                const SizedBox(height: 12),
                Text(
                  _allData.isEmpty
                      ? "Belum ada data Inbound To Do"
                      : "Tidak ada data Inbound yang sesuai filter",
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                    color: Colors.grey.shade600,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  "Tarik ke bawah untuk memuat ulang",
                  style: TextStyle(fontSize: 12, color: Colors.grey.shade400),
                ),
              ],
            ),
          ),
        ],
      );
    }

    return ListView.builder(
      physics: const AlwaysScrollableScrollPhysics(),
      itemCount: _filteredData.length,
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      itemBuilder: (context, index) {
        final item = _filteredData[index];
        final bool isCompleted = (item['status_putter']?.toString() == 'Y');
        final String noSj = item['id_sj1']?.toString() ?? '';
        final String tglStr = "${item['tgl'] ?? ''} ${item['jam'] ?? ''}";

        return Card(
          margin: const EdgeInsets.only(bottom: 12.0),
          color: Colors.white,
          elevation: 2,
          shadowColor: Colors.black.withOpacity(0.04),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: const BorderSide(color: Color(0xFFE6D7C3), width: 1),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      item['no_inbound']?.toString() ?? '',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                        color: Color(0xFF73461A),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: isCompleted
                            ? const Color(0xFFE2F0D9)
                            : const Color(0xFFFFF2CC),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        isCompleted ? 'Completed' : 'Pending',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          color: isCompleted
                              ? const Color(0xFF385723)
                              : const Color(0xFF7F6000),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    const Icon(Icons.business_rounded, color: Colors.grey, size: 16),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        item['supplier']?.toString() ?? '',
                        style: TextStyle(
                          fontSize: 13,
                          color: Colors.grey.shade800,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Icon(Icons.calendar_month_rounded, color: Colors.grey, size: 16),
                    const SizedBox(width: 8),
                    Text(
                      item['inbound_date']?.toString() ?? '',
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.grey.shade600,
                      ),
                    ),
                  ],
                ),
                if (isCompleted && item['putter_by'] != null && item['putter_by'] != '') ...[
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      const Icon(Icons.person_rounded, color: Colors.grey, size: 16),
                      const SizedBox(width: 8),
                      Text(
                        "Putter: ${item['putter_by']}",
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey.shade600,
                        ),
                      ),
                    ],
                  ),
                ],
                const SizedBox(height: 14),
                const Divider(color: Color(0xFFE6D7C3), height: 1),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    ElevatedButton(
                      onPressed: () async {
                        await Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (context) => DetailInbound(
                              ListData: isCompleted
                                  ? {
                                      "no_inbound": noSj,
                                      "tgl": tglStr,
                                      "status_putter": item['status_putter']?.toString() ?? '',
                                      "putter_by": item['putter_by']?.toString() ?? '',
                                      "date_putter": item['date_putter']?.toString() ?? '',
                                    }
                                  : {
                                      "no_inbound": noSj,
                                      "tgl": tglStr,
                                      "status": item['status_putter']?.toString() ?? '',
                                    },
                            ),
                          ),
                        );
                        fetchData();
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: isCompleted
                            ? const Color(0xFF73461A)
                            : const Color(0xFFCA9B68),
                        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        elevation: 1,
                      ),
                      child: Text(
                        isCompleted ? 'Detail' : 'Proses',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

