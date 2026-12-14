import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class OpnameDetail extends StatefulWidget {
  final Map<String, dynamic> opnameData;

  const OpnameDetail({super.key, required this.opnameData});

  @override
  State<OpnameDetail> createState() => _OpnameDetailState();
}

class _OpnameDetailState extends State<OpnameDetail> {
  bool _isLoading = false;
  late String _status;
  late bool _isApproved;

  @override
  void initState() {
    super.initState();
    _status = widget.opnameData['sts']?.toString() ?? 'NOT APPROVE';
    _isApproved = _status.toUpperCase() == 'APPROVED';
  }

  Future<void> _approveOpname() async {
    setState(() {
      _isLoading = true;
    });

    final String idOpname = widget.opnameData['id_opname']?.toString() ?? '';

    try {
      final uri = Uri.parse('https://hayami.id/apps/erp/api-hayami/approve_opname.php');
      final response = await http.post(
        uri,
        headers: {'Content-Type': 'application/json'},
        body: json.encode({'id_opname': idOpname}),
      ).timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final resData = json.decode(response.body);
        if (resData['pesan'] == 'Sukses') {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text("Stock Opname berhasil disetujui (APPROVED)"),
                backgroundColor: Color(0xFF73461A),
              ),
            );
            
            setState(() {
              _status = 'APPROVED';
              _isApproved = true;
              _isLoading = false;
            });
            
            // Pop kembali ke halaman list dengan membawa nilai true untuk merefresh list
            Future.delayed(const Duration(milliseconds: 500), () {
              if (mounted) {
                Navigator.of(context).pop(true);
              }
            });
          }
        } else {
          _showError(resData['error'] ?? 'Terjadi kesalahan pada server');
        }
      } else {
        _showError('Server error (Status ${response.statusCode})');
      }
    } catch (e) {
      _showError('Koneksi Gagal: Silakan periksa jaringan / server.');
    }
  }

  void _showError(String message) {
    if (mounted) {
      setState(() {
        _isLoading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: Colors.redAccent,
        ),
      );
    }
  }

  void _confirmApprove() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: const Row(
            children: [
              Icon(Icons.warning_amber_rounded, color: Colors.orange, size: 24),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  "Konfirmasi Approve",
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
          content: const Text(
            "Apakah Anda yakin ingin menyetujui (APPROVE) Stock Opname ini?",
            style: TextStyle(fontSize: 14),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text("Batal", style: TextStyle(color: Colors.grey)),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF73461A),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              onPressed: () {
                Navigator.of(context).pop();
                _approveOpname();
              },
              child: const Text("Ya, Approve", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final List<dynamic> details = widget.opnameData['details'] ?? [];

    return Scaffold(
      backgroundColor: const Color(0xFFFAF7F2),
      appBar: AppBar(
        title: const Text("Detail Stock Opname"),
        backgroundColor: const Color(0xFF73461A),
        elevation: 0,
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Card Section
          Container(
            width: double.infinity,
            margin: const EdgeInsets.all(12.0),
            padding: const EdgeInsets.all(16.0),
            decoration: BoxDecoration(
              color: const Color(0xFFFAF3EB),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFFE6D7C3)),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.04),
                  blurRadius: 6,
                  offset: const Offset(0, 2),
                )
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Row(
                        children: [
                          const Icon(Icons.receipt_long_rounded, color: Color(0xFF73461A), size: 20),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              "No. Opname: ${widget.opnameData['id_opname'] ?? '-'}",
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF73461A),
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: _isApproved
                            ? const Color(0xFFE2F0D9)
                            : const Color(0xFFFFF2CC),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        _status,
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          color: _isApproved
                              ? const Color(0xFF385723)
                              : const Color(0xFF7F6000),
                        ),
                      ),
                    ),
                  ],
                ),
                const Divider(height: 24, color: Color(0xFFE6D7C3)),
                _buildHeaderRow("Dibuat Oleh", widget.opnameData['dibuat_oleh']),
                const SizedBox(height: 6),
                _buildHeaderRow("Tanggal", widget.opnameData['tgl']),
                const SizedBox(height: 6),
                _buildHeaderRow("Jam", widget.opnameData['jam']),
              ],
            ),
          ),

          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
            child: Text(
              "Daftar Barang",
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.bold,
                color: Color(0xFF73461A),
              ),
            ),
          ),

          // Details List Area
          Expanded(
            child: details.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.inventory_2_outlined, size: 54, color: Colors.grey.shade300),
                        const SizedBox(height: 12),
                        Text(
                          "Tidak ada rincian barang",
                          style: TextStyle(color: Colors.grey.shade600),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 4.0),
                    itemCount: details.length,
                    itemBuilder: (context, index) {
                      final item = details[index];
                      return Card(
                        margin: const EdgeInsets.only(bottom: 12.0),
                        color: Colors.white,
                        elevation: 2,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                          side: BorderSide(color: Colors.grey.shade200),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(14.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "SKU: ${item['sku'] ?? '-'}",
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 13,
                                  color: Colors.black87,
                                ),
                              ),
                              const Divider(height: 20, color: Color(0xFFFAF3EB)),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  _buildQtyCol("Qty Awal", item['qty']),
                                  _buildQtyCol("Qty Opname", item['opqty']),
                                  _buildQtyCol("Qty Baru", item['newqty']),
                                ],
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: !_isApproved
          ? FloatingActionButton.extended(
              onPressed: _isLoading ? null : _confirmApprove,
              backgroundColor: _isLoading ? Colors.grey : const Color(0xFF73461A),
              icon: _isLoading
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                      ),
                    )
                  : const Icon(Icons.check_circle_outline_rounded, color: Colors.white),
              label: Text(
                _isLoading ? "PROCESSING..." : "APPROVE",
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            )
          : null,
    );
  }

  Widget _buildHeaderRow(String label, String? value) {
    return Row(
      children: [
        SizedBox(
          width: 100,
          child: Text(
            label,
            style: TextStyle(fontSize: 13, color: Colors.grey.shade600),
          ),
        ),
        const Text(": ", style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
        Expanded(
          child: Text(
            value ?? '-',
            style: const TextStyle(fontSize: 13, color: Colors.black87),
          ),
        ),
      ],
    );
  }

  Widget _buildQtyCol(String label, dynamic value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(fontSize: 11, color: Colors.grey.shade500),
        ),
        const SizedBox(height: 4),
        Text(
          value?.toString() ?? '0.00',
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.bold,
            color: Color(0xFFCA9B68),
          ),
        ),
      ],
    );
  }
}
