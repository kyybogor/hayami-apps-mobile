import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:hayami_apps/login_screen.dart';
import 'package:hayami_apps/opname_detail.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

class OpnameList extends StatefulWidget {
  const OpnameList({super.key});

  @override
  State<OpnameList> createState() => _OpnameListState();
}

class _OpnameListState extends State<OpnameList> {
  List<dynamic> _allData = [];
  List<dynamic> _filteredData = [];
  bool _isLoading = true;
  bool _hasError = false;
  String _errorMessage = '';

  String _searchFilter = '';
  final TextEditingController _searchCtrl = TextEditingController();

  void _confirmDelete(BuildContext context, String idOpname) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return Dialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.red.shade50,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.delete_outline_rounded,
                    color: Colors.red.shade600,
                    size: 32,
                  ),
                ),
                const SizedBox(height: 18),
                const Text(
                  "Hapus Transaksi",
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF2C2C2C),
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  "Apakah Anda yakin ingin menghapus transaksi $idOpname? Tindakan ini tidak dapat dibatalkan.",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 13,
                    color: Colors.grey.shade600,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 24),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => Navigator.of(context).pop(),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          side: BorderSide(color: Colors.grey.shade300),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        child: Text(
                          "Batal",
                          style: TextStyle(
                            color: Colors.grey.shade700,
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () {
                          Navigator.of(context).pop();
                          _deleteOpname(idOpname);
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.red.shade600,
                          elevation: 0,
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        child: const Text(
                          "Ya, Hapus",
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
                          ),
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

  Future<void> _deleteOpname(String idOpname) async {
    setState(() {
      _isLoading = true;
    });

    try {
      final uri = Uri.parse('https://hayami.id/apps/erp/api-hayami/delete_opname.php?id_opname=${Uri.encodeComponent(idOpname)}');
      final response = await http.get(uri).timeout(const Duration(seconds: 10));
      
      if (response.statusCode == 200) {
        final resData = json.decode(response.body);
        if (resData['pesan'] == 'Sukses') {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text("Transaksi $idOpname berhasil dihapus"), backgroundColor: const Color(0xFF73461A)),
          );
          fetchData(); // Reload list
        } else {
          _showErrorSnackBar("Gagal menghapus: ${resData['error'] ?? 'Terjadi kesalahan'}");
          setState(() => _isLoading = false);
        }
      } else {
        _showErrorSnackBar("Gagal menghapus (Status ${response.statusCode})");
        setState(() => _isLoading = false);
      }
    } catch (e) {
      _showErrorSnackBar("Koneksi gagal saat menghubungi server");
      setState(() => _isLoading = false);
    }
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.redAccent),
    );
  }

  Future<void> _printOpname(Map<String, dynamic> item) async {
    final List<dynamic> details = item['details'] ?? [];
    final String idOpname = item['id_opname'] ?? '-';
    final String dibuatOleh = item['dibuat_oleh'] ?? '-';
    final String tgl = item['tgl'] ?? '-';
    final String status = item['sts'] ?? 'NOT APPROVE';

    await Printing.layoutPdf(
      onLayout: (PdfPageFormat format) async {
        final pdf = pw.Document();

        pdf.addPage(
          pw.Page(
            pageFormat: PdfPageFormat.a4.landscape,
            margin: const pw.EdgeInsets.all(24),
            build: (pw.Context context) {
              return pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  // Header Block
                  pw.Row(
                    mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                    children: [
                      pw.Column(
                        crossAxisAlignment: pw.CrossAxisAlignment.start,
                        children: [
                          pw.Row(
                            children: [
                              pw.SizedBox(width: 90, child: pw.Text("ID Opname", style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 10))),
                              pw.Text(": $idOpname", style: const pw.TextStyle(fontSize: 10)),
                            ],
                          ),
                          pw.SizedBox(height: 6),
                          pw.Row(
                            children: [
                              pw.SizedBox(width: 90, child: pw.Text("By", style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 10))),
                              pw.Text(": $dibuatOleh", style: const pw.TextStyle(fontSize: 10)),
                            ],
                          ),
                        ],
                      ),
                      pw.Column(
                        crossAxisAlignment: pw.CrossAxisAlignment.start,
                        children: [
                          pw.Row(
                            children: [
                              pw.SizedBox(width: 90, child: pw.Text("Tanggal", style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 10))),
                              pw.Text(": $tgl", style: const pw.TextStyle(fontSize: 10)),
                            ],
                          ),
                          pw.SizedBox(height: 6),
                          pw.Row(
                            children: [
                              pw.SizedBox(width: 90, child: pw.Text("Status", style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 10))),
                              pw.Text(": $status", style: const pw.TextStyle(fontSize: 10)),
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),
                  pw.SizedBox(height: 18),
                  
                  // Table Block
                  pw.Table(
                    border: pw.TableBorder.all(color: PdfColors.grey300, width: 0.5),
                    columnWidths: {
                      0: const pw.FlexColumnWidth(0.5),  // No
                      1: const pw.FlexColumnWidth(3),    // SKU
                      2: const pw.FlexColumnWidth(3),    // Name Barang
                      3: const pw.FlexColumnWidth(1),    // Qty Awal
                      4: const pw.FlexColumnWidth(1),    // Qty Opname
                      5: const pw.FlexColumnWidth(1),    // Qty New
                    },
                    children: [
                      // Header Row
                      pw.TableRow(
                        decoration: const pw.BoxDecoration(color: PdfColors.grey100),
                        children: [
                          pw.Padding(padding: const pw.EdgeInsets.all(6), child: pw.Text("No", style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 9))),
                          pw.Padding(padding: const pw.EdgeInsets.all(6), child: pw.Text("SKU", style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 9))),
                          pw.Padding(padding: const pw.EdgeInsets.all(6), child: pw.Text("Name Barang", style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 9))),
                          pw.Padding(padding: const pw.EdgeInsets.all(6), child: pw.Text("Qty Awal", style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 9))),
                          pw.Padding(padding: const pw.EdgeInsets.all(6), child: pw.Text("Qty Opname", style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 9))),
                          pw.Padding(padding: const pw.EdgeInsets.all(6), child: pw.Text("Qty New", style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 9))),
                        ],
                      ),
                      
                      // Data Rows
                      ...List.generate(details.length, (idx) {
                        final det = details[idx];
                        return pw.TableRow(
                          children: [
                            pw.Padding(padding: const pw.EdgeInsets.all(6), child: pw.Text((idx + 1).toString(), style: const pw.TextStyle(fontSize: 8))),
                            pw.Padding(padding: const pw.EdgeInsets.all(6), child: pw.Text(det['sku'] ?? '-', style: const pw.TextStyle(fontSize: 8))),
                            pw.Padding(padding: const pw.EdgeInsets.all(6), child: pw.Text(det['sku'] ?? '-', style: const pw.TextStyle(fontSize: 8))),
                            pw.Padding(padding: const pw.EdgeInsets.all(6), child: pw.Text(det['qty']?.toString() ?? '0.00', style: const pw.TextStyle(fontSize: 8))),
                            pw.Padding(padding: const pw.EdgeInsets.all(6), child: pw.Text(det['opqty']?.toString() ?? '0.00', style: const pw.TextStyle(fontSize: 8))),
                            pw.Padding(padding: const pw.EdgeInsets.all(6), child: pw.Text(det['newqty']?.toString() ?? '0.00', style: const pw.TextStyle(fontSize: 8))),
                          ],
                        );
                      }),
                    ],
                  ),
                ],
              );
            },
          ),
        );

        return pdf.save();
      },
    );
  }

  @override
  void initState() {
    super.initState();
    fetchData();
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
      var url = 'https://hayami.id/apps/erp/api-hayami/list_opname.php';
      var response = await http
          .get(Uri.parse(url))
          .timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        List<dynamic> data = json.decode(response.body);
        
        // Urutkan data berdasarkan tanggal, jam, dan ID terbaru (descending)
        data.sort((a, b) {
          String tglA = a['tgl']?.toString() ?? '';
          String tglB = b['tgl']?.toString() ?? '';
          int tglComp = tglB.compareTo(tglA);
          if (tglComp != 0) return tglComp;

          String jamA = a['jam']?.toString() ?? '';
          String jamB = b['jam']?.toString() ?? '';
          int jamComp = jamB.compareTo(jamA);
          if (jamComp != 0) return jamComp;

          String idA = a['id_opname']?.toString() ?? '';
          String idB = b['id_opname']?.toString() ?? '';
          return idB.compareTo(idA);
        });

        setState(() {
          _allData = data;
          _filteredData = data;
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
        final idOp = item['id_opname']?.toString().toLowerCase() ?? '';
        final oleh = item['dibuat_oleh']?.toString().toLowerCase() ?? '';
        final query = _searchFilter.toLowerCase();
        return idOp.contains(query) || oleh.contains(query);
      }).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    var screenSize = MediaQuery.of(context).size;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Stock Opname List"),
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
            // Search Row
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 14.0, vertical: 10.0),
              decoration: BoxDecoration(
                color: const Color(0xFFFAF3EB),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFFE6D7C3), width: 1),
              ),
              child: SizedBox(
                height: 46,
                child: TextField(
                  controller: _searchCtrl,
                  style: const TextStyle(fontSize: 13),
                  decoration: InputDecoration(
                    labelText: 'Cari Opname / Pembuat',
                    labelStyle: const TextStyle(color: Color(0xFF73461A), fontSize: 12),
                    prefixIcon: const Icon(Icons.search_rounded, color: Color(0xFF73461A), size: 18),
                    suffixIcon: _searchCtrl.text.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear_rounded, size: 18, color: Colors.grey),
                            onPressed: () {
                              setState(() {
                                _searchCtrl.clear();
                                _searchFilter = '';
                                _filterData();
                              });
                            },
                          )
                        : null,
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
                    _searchFilter = value;
                    _filterData();
                  },
                ),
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
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.of(context).pushNamed('/opname_add').then((result) {
            if (result == true) {
              fetchData();
            }
          });
        },
        backgroundColor: const Color(0xFF73461A),
        child: const Icon(Icons.add, color: Colors.white),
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
              "Memuat data Opname...",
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
                      ? "Belum ada data Stock Opname"
                      : "Tidak ada data Opname yang sesuai",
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
        final String status = item['sts']?.toString() ?? 'NOT APPROVE';
        final bool isApproved = status.toUpperCase() == 'APPROVED';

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
                      item['id_opname']?.toString() ?? '',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                        color: Color(0xFF73461A),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: isApproved
                            ? const Color(0xFFE2F0D9)
                            : const Color(0xFFFFF2CC),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        status,
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          color: isApproved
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
                    const Icon(Icons.person_rounded, color: Colors.grey, size: 16),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        "Dibuat Oleh: ${item['dibuat_oleh'] ?? '-'}",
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
                      "Tanggal: ${item['tgl'] ?? '-'}",
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.grey.shade600,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                const Divider(color: Color(0xFFE6D7C3), height: 1),
                const SizedBox(height: 12),
                Align(
                  alignment: Alignment.centerRight,
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    alignment: WrapAlignment.end,
                    children: [
                      ElevatedButton.icon(
                        onPressed: () {
                          _confirmDelete(context, item['id_opname']?.toString() ?? '');
                        },
                        icon: const Icon(Icons.delete_forever_rounded, color: Colors.white, size: 14),
                        label: const Text(
                          'Hapus',
                          style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.red.shade700,
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                          elevation: 1,
                        ),
                      ),
                      ElevatedButton.icon(
                        onPressed: () {
                          _printOpname(item);
                        },
                        icon: const Icon(Icons.print_rounded, color: Colors.white, size: 14),
                        label: const Text(
                          'Print',
                          style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.blueGrey.shade700,
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                          elevation: 1,
                        ),
                      ),
                      ElevatedButton(
                        onPressed: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (context) => OpnameDetail(
                                opnameData: item,
                              ),
                            ),
                          ).then((result) {
                            if (result == true) {
                              fetchData();
                            }
                          });
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF73461A),
                          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                          elevation: 1,
                        ),
                        child: const Text(
                          'Detail',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
