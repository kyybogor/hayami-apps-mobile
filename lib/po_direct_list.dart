import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:hayami_apps/add_po.dart';
import 'package:hayami_apps/login_screen.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class PoDirect extends StatefulWidget {
  const PoDirect({super.key});

  @override
  State<PoDirect> createState() => _PoDirectState();
}

class _PoDirectState extends State<PoDirect> {
  List<Map<String, dynamic>> _allData = [];
  List<Map<String, dynamic>> _filteredData = [];
  List<Map<String, dynamic>> _data = [];

  bool _isLoading = true;
  bool _hasError = false;
  String _errorMessage = '';

  String _customerFilter = '';
  String _noPoFilter = '';
  String _dateFilter = '';

  String? _id_user, _grup, _id_supir;

  bool _ascending = true;
  int _sortColumnIndex = 0;

  final TextEditingController _filterDate = TextEditingController();
  final TextEditingController _noPoController = TextEditingController();
  final TextEditingController _customerController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadUserData();
    fetchData();
  }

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

  Future<void> fetchData() async {
    setState(() {
      _isLoading = true;
      _hasError = false;
      _errorMessage = '';
    });

    try {
      final uri = Uri.parse('https://hayami.id/apps/erp/api-hayami/get_po_direct.php');
      final response = await http
          .get(uri, headers: {"Access-Control-Allow-Origin": "*"})
          .timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        List<dynamic> data = json.decode(response.body);
        List<Map<String, dynamic>> fetchedData = [];

        for (var item in data) {
          fetchedData.add({
            'dibuat_tgl': item['dibuat_tgl'] ?? '',
            'id_po1': item['id_po1'] ?? '',
            'id_cust': item['id_cust'] ?? '',
          });
        }

        setState(() {
          _allData = data.map((item) => item as Map<String, dynamic>).toList();
          _filteredData = _allData;
          _data = fetchedData;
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

  void _logout(BuildContext context) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    if (context.mounted) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => LoginScreen()),
      );
    }
  }

  void _filterData() {
    setState(() {
      _filteredData = _allData.where((item) {
        final cust = item['id_cust']?.toString().toLowerCase() ?? '';
        final po = item['id_po1']?.toString().toLowerCase() ?? '';
        final tgl = (item['tgl'] ?? item['dibuat_tgl'])?.toString().toLowerCase() ?? '';

        return cust.contains(_customerFilter.toLowerCase()) &&
            po.contains(_noPoFilter.toLowerCase()) &&
            tgl.contains(_dateFilter.toLowerCase());
      }).toList();
    });
  }

  void _sortData(int columnIndex, bool ascending) {
    setState(() {
      _sortColumnIndex = columnIndex;
      _ascending = ascending;

      _allData.sort((a, b) {
        String dateA = a['dibuat_tgl']?.toString() ?? '';
        String dateB = b['dibuat_tgl']?.toString() ?? '';
        return _ascending ? dateA.compareTo(dateB) : dateB.compareTo(dateA);
      });
      _filterData();
    });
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
        _filterData();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    var screenSize = MediaQuery.of(context).size;

    return Scaffold(
      appBar: AppBar(
        title: const Text("List Purchase Order"),
        actions: <Widget>[
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () => _logout(context),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            const SizedBox(height: 10),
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
                      if (_dateFilter.isNotEmpty || _noPoFilter.isNotEmpty || _customerFilter.isNotEmpty)
                        TextButton(
                          style: TextButton.styleFrom(
                            padding: EdgeInsets.zero,
                            minimumSize: const Size(50, 30),
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          ),
                          onPressed: () {
                            setState(() {
                              _filterDate.clear();
                              _noPoController.clear();
                              _customerController.clear();
                              _dateFilter = '';
                              _noPoFilter = '';
                              _customerFilter = '';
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
                        flex: 3,
                        child: SizedBox(
                          height: 46,
                          child: TextField(
                            controller: _filterDate,
                            readOnly: true,
                            style: const TextStyle(fontSize: 13),
                            decoration: InputDecoration(
                              labelText: 'Filter Date',
                              labelStyle: const TextStyle(color: Color(0xFF73461A), fontSize: 12),
                              prefixIcon: const Icon(Icons.calendar_today_rounded, color: Color(0xFF73461A), size: 16),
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
                              suffixIcon: _filterDate.text.isNotEmpty
                                  ? IconButton(
                                      icon: const Icon(Icons.clear, size: 16, color: Colors.grey),
                                      onPressed: () {
                                        setState(() {
                                          _filterDate.clear();
                                          _dateFilter = '';
                                          _filterData();
                                        });
                                      },
                                    )
                                  : null,
                            ),
                            onTap: () => _selectDate(context),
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
                          padding: const EdgeInsets.symmetric(horizontal: 12.0),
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
                              const SizedBox(width: 6),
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
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: SizedBox(
                          height: 46,
                          child: TextField(
                            controller: _noPoController,
                            style: const TextStyle(fontSize: 13),
                            decoration: InputDecoration(
                              labelText: 'No. PO',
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
                              _noPoFilter = value;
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
                            controller: _customerController,
                            style: const TextStyle(fontSize: 13),
                            decoration: InputDecoration(
                              labelText: 'Customer',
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
                              _customerFilter = value;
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

            // Content Area (Loading / Error / Empty / DataTable)
            Expanded(
              child: RefreshIndicator(
                onRefresh: fetchData,
                child: _buildBodyContent(screenSize),
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          await Navigator.of(context)
              .push(MaterialPageRoute(builder: (context) => const AddPo()));
          fetchData();
        },
        backgroundColor: const Color(0xFF73461A),
        child: const Icon(Icons.add, color: Colors.white),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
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
              "Memuat data PO...",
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
                      ? "Belum ada data Purchase Order"
                      : "Tidak ada data PO yang sesuai filter",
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
      itemBuilder: (context, index) {
        final item = _filteredData[index];
        return Container(
          margin: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 4.0),
          padding: const EdgeInsets.all(16.0),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFFE6D7C3), width: 1),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.03),
                blurRadius: 8,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: const Color(0xFFFAF3EB),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.assignment_outlined,
                  color: Color(0xFF73461A),
                  size: 24,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            item['id_po1']?.toString() ?? '-',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 15,
                              color: Color(0xFF73461A),
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Row(
                          children: [
                            const Icon(
                              Icons.calendar_today_outlined,
                              size: 12,
                              color: Colors.grey,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              item['dibuat_tgl']?.toString() ?? '-',
                              style: const TextStyle(
                                fontSize: 11,
                                color: Colors.grey,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    const Divider(height: 1, color: Color(0xFFFAF3EB)),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        const Icon(
                          Icons.person_outline_rounded,
                          size: 15,
                          color: Color(0xFFCA9B68),
                        ),
                        const SizedBox(width: 6),
                        const Text(
                          "Customer : ",
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: Colors.grey,
                          ),
                        ),
                        Expanded(
                          child: Text(
                            item['id_cust']?.toString() ?? '-',
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: Colors.black87,
                            ),
                            overflow: TextOverflow.ellipsis,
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
    );
  }
}

