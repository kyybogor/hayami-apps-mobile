import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_barcode_scanner_plus/flutter_barcode_scanner_plus.dart';
import 'package:http/http.dart' as http;

class CheckStockSku extends StatefulWidget {
  const CheckStockSku({super.key});

  @override
  State<CheckStockSku> createState() => _CheckStockSkuState();
}

class _CheckStockSkuState extends State<CheckStockSku> {
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _focusNode = FocusNode();

  bool _isLoading = false;
  String _errorMessage = '';
  List<dynamic> _skuList = [];
  bool _hasSearched = false;

  @override
  void dispose() {
    _searchController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  Future<void> _scanBarcode() async {
    try {
      String getcode = await FlutterBarcodeScanner.scanBarcode(
        "#73461A",
        "BATAL",
        true,
        ScanMode.DEFAULT,
      );

      if (getcode != "-1" && getcode.trim().isNotEmpty) {
        _searchController.text = getcode.trim();
        _fetchStockBySku(getcode.trim());
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Gagal scan barcode: $e")),
      );
    }
  }

  Future<void> _fetchStockBySku(String searchKey) async {
    String cleanKey = searchKey.trim();
    if (cleanKey.isEmpty) return;

    setState(() {
      _isLoading = true;
      _errorMessage = '';
      _hasSearched = true;
    });

    _focusNode.unfocus();

    try {
      final uri = Uri.parse(
        'https://hayami.id/apps/erp/api-hayami/get_stock_by_sku.php?code=${Uri.encodeComponent(cleanKey)}',
      );
      final response = await http.get(
        uri,
        headers: {"Access-Control-Allow-Origin": "*"},
      );

      if (response.statusCode == 200) {
        final decoded = json.decode(response.body);
        List<dynamic> items = [];

        if (decoded is Map<String, dynamic> && decoded.containsKey('data')) {
          items = decoded['data'] ?? [];
        } else if (decoded is List) {
          items = decoded;
        }

        setState(() {
          _skuList = items;
          _isLoading = false;
        });
      } else {
        setState(() {
          _errorMessage = 'Gagal mengambil data dari server (${response.statusCode})';
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _errorMessage = 'Terjadi kesalahan koneksi: $e';
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFAF7F2),
      appBar: AppBar(
        title: const Text(
          "Cek Stok SKU",
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        backgroundColor: const Color(0xFF73461A),
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Search Input Box
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      "Cari Berdasarkan SKU / Barcode",
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF73461A),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _searchController,
                            focusNode: _focusNode,
                            textInputAction: TextInputAction.search,
                            decoration: InputDecoration(
                              hintText: "Scan / Ketik Kode SKU...",
                              hintStyle: TextStyle(color: Colors.grey[400], fontSize: 14),
                              contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: const BorderSide(color: Color(0xFFCA9B68)),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: const BorderSide(color: Color(0xFF73461A), width: 2),
                              ),
                              suffixIcon: _searchController.text.isNotEmpty
                                  ? IconButton(
                                      icon: const Icon(Icons.clear_rounded, size: 20),
                                      onPressed: () {
                                        _searchController.clear();
                                        setState(() {
                                          _skuList = [];
                                          _hasSearched = false;
                                        });
                                      },
                                    )
                                  : null,
                            ),
                            onSubmitted: (val) => _fetchStockBySku(val),
                          ),
                        ),
                        const SizedBox(width: 8),
                        // Scan Barcode Button
                        Material(
                          color: const Color(0xFF73461A),
                          borderRadius: BorderRadius.circular(12),
                          child: InkWell(
                            onTap: _scanBarcode,
                            borderRadius: BorderRadius.circular(12),
                            child: Container(
                              padding: const EdgeInsets.all(12),
                              child: const Icon(
                                Icons.qr_code_scanner_rounded,
                                color: Colors.white,
                                size: 24,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        // Search Button
                        Material(
                          color: const Color(0xFFCA9B68),
                          borderRadius: BorderRadius.circular(12),
                          child: InkWell(
                            onTap: () => _fetchStockBySku(_searchController.text),
                            borderRadius: BorderRadius.circular(12),
                            child: Container(
                              padding: const EdgeInsets.all(12),
                              child: const Icon(
                                Icons.search_rounded,
                                color: Colors.white,
                                size: 24,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              // Content Area
              Expanded(
                child: _isLoading
                    ? const Center(
                        child: CircularProgressIndicator(
                          color: Color(0xFF73461A),
                        ),
                      )
                    : _errorMessage.isNotEmpty
                        ? _buildErrorWidget()
                        : !_hasSearched
                            ? _buildEmptyPromptWidget()
                            : _skuList.isEmpty
                                ? _buildNotFoundWidget()
                                : ListView.builder(
                                    itemCount: _skuList.length,
                                    itemBuilder: (context, index) {
                                      return _buildSkuCard(_skuList[index]);
                                    },
                                  ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyPromptWidget() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.inventory_2_outlined,
            size: 64,
            color: const Color(0xFF73461A).withOpacity(0.4),
          ),
          const SizedBox(height: 12),
          Text(
            "Masukkan Kode SKU atau Scan Barcode",
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.bold,
              color: Colors.grey[700],
            ),
          ),
          const SizedBox(height: 4),
          Text(
            "Sistem akan menampilkan total stok dan lokasi penyimpanannya",
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey[500],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNotFoundWidget() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.search_off_rounded,
            size: 56,
            color: Colors.orange[400],
          ),
          const SizedBox(height: 12),
          Text(
            "Stok SKU Tidak Ditemukan",
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Colors.grey[800],
            ),
          ),
          const SizedBox(height: 4),
          Text(
            "Tidak ada stok aktif untuk kode '${_searchController.text}'",
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 13, color: Colors.grey[600]),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorWidget() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.error_outline_rounded, size: 56, color: Colors.redAccent),
          const SizedBox(height: 12),
          Text(
            _errorMessage,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 14, color: Colors.redAccent),
          ),
          const SizedBox(height: 12),
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF73461A),
            ),
            onPressed: () => _fetchStockBySku(_searchController.text),
            icon: const Icon(Icons.refresh_rounded, color: Colors.white),
            label: const Text("Coba Lagi", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  Widget _buildSkuCard(Map<String, dynamic> skuData) {
    String sku = skuData['sku'] ?? '-';
    String barcode = skuData['barcode'] ?? '';
    String totalPcs = skuData['total_pcs']?.toString() ?? '0';
    String totalLusin = skuData['total_lusin']?.toString() ?? '0';

    double pcsNum = double.tryParse(totalPcs) ?? 0.0;
    double lusinNum = double.tryParse(totalLusin) ?? 0.0;
    if (pcsNum > 0 && lusinNum <= 0) {
      lusinNum = pcsNum / 12.0;
      totalLusin = (lusinNum % 1 == 0)
          ? lusinNum.toInt().toString()
          : lusinNum.toStringAsFixed(2);
    }
    List<dynamic> locations = skuData['locations'] ?? [];

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF73461A).withOpacity(0.15)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // SKU Header Info
          Container(
            padding: const EdgeInsets.all(16),
            decoration: const BoxDecoration(
              color: Color(0xFF73461A),
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(15),
                topRight: Radius.circular(15),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        sku,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Row(
                        children: [
                          Icon(Icons.inventory_2_rounded, color: Colors.white, size: 14),
                          SizedBox(width: 4),
                          Text(
                            "SKU Item",
                            style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w600),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                if (barcode.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(Icons.qr_code_rounded, color: Color(0xFFCA9B68), size: 16),
                      const SizedBox(width: 6),
                      Text(
                        "Barcode: $barcode",
                        style: const TextStyle(color: Color(0xFFFAF7F2), fontSize: 13),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),

          // Total Stock Banner Summary
          Container(
            padding: const EdgeInsets.all(14),
            margin: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFFFFF3E0), Color(0xFFFFE0B2)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFFCA9B68).withOpacity(0.5)),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: const Color(0xFF73461A),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(
                    Icons.format_list_numbered_rounded,
                    color: Colors.white,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        "TOTAL KESELURUHAN STOK",
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF73461A),
                          letterSpacing: 0.5,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        "$totalPcs PCS  /  $totalLusin Lusin",
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF73461A),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Location Breakdown Header
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: Row(
              children: [
                const Icon(Icons.location_on_rounded, size: 16, color: Color(0xFF73461A)),
                const SizedBox(width: 6),
                Text(
                  "Rincian Sebaran Lokasi (${locations.length} Lokasi)",
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF73461A),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 6),

          // Location Cards List
          locations.isEmpty
              ? const Padding(
                  padding: EdgeInsets.all(16.0),
                  child: Text(
                    "Tidak ada rincian lokasi ditemukan.",
                    style: TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                )
              : ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                  itemCount: locations.length,
                  itemBuilder: (context, locIndex) {
                    final loc = locations[locIndex];
                    String locName = loc['located'] ?? loc['lokasi'] ?? 'UNLOCATED';
                    String pcs = loc['pcs']?.toString() ?? '0';
                    String lusin = loc['lusin']?.toString() ?? '0';
                    bool isUnlocated = locName.toUpperCase().contains('UNLOCATED');

                    return Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                      decoration: BoxDecoration(
                        color: isUnlocated ? const Color(0xFFFFF8E1) : const Color(0xFFF5F5F5),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: isUnlocated ? Colors.amber.shade300 : Colors.grey.shade300,
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            isUnlocated ? Icons.warning_amber_rounded : Icons.grid_view_rounded,
                            color: isUnlocated ? Colors.amber.shade900 : const Color(0xFF73461A),
                            size: 20,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              locName,
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                                color: isUnlocated ? Colors.amber.shade900 : Colors.grey.shade800,
                              ),
                            ),
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                "$pcs PCS",
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF73461A),
                                ),
                              ),
                              Text(
                                "$lusin Lusin",
                                style: TextStyle(
                                  fontSize: 11,
                                  color: Colors.grey[600],
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    );
                  },
                ),

          const SizedBox(height: 12),
        ],
      ),
    );
  }
}
