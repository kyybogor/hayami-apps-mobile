import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:hayami_apps/opname_detail.dart';

class OpnameAdd extends StatefulWidget {
  const OpnameAdd({super.key});

  @override
  State<OpnameAdd> createState() => _OpnameAddState();
}

class _OpnameAddState extends State<OpnameAdd> {
  // Selections
  String? _selectedType;
  String? _selectedModel;

  // Data Lists
  List<String> _typesList = [];
  List<String> _modelsList = [];
  List<dynamic> _itemsList = [];

  // Controllers and Loading State
  bool _isLoadingTypes = true;
  bool _isLoadingModels = false;
  bool _isLoadingItems = false;

  final Map<String, TextEditingController> _opnameControllers = {};

  final TextEditingController _typeSearchCtrl = TextEditingController();
  final TextEditingController _modelSearchCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _fetchTypes();
  }

  @override
  void dispose() {
    _opnameControllers.forEach((_, controller) => controller.dispose());
    _typeSearchCtrl.dispose();
    _modelSearchCtrl.dispose();
    super.dispose();
  }

  // Fetch Types
  Future<void> _fetchTypes() async {
    setState(() {
      _isLoadingTypes = true;
    });

    try {
      final response = await http.get(Uri.parse('https://hayami.id/apps/erp/api-hayami/get_opname_types.php'));
      if (response.statusCode == 200) {
        List<dynamic> data = json.decode(response.body);
        setState(() {
          _typesList = data.map((t) => t.toString()).toList();
          _isLoadingTypes = false;
        });
      } else {
        _showSnackBar('Gagal memuat tipe: status ${response.statusCode}');
        setState(() => _isLoadingTypes = false);
      }
    } catch (e) {
      _showSnackBar('Koneksi Gagal memuat tipe');
      setState(() => _isLoadingTypes = false);
    }
  }

  // Fetch Models based on Type
  Future<void> _fetchModels(String type) async {
    List<dynamic> modifiedItems = [];
    for (var item in _itemsList) {
      String sku = item['sku'];
      if (_opnameControllers[sku]?.text.trim().isNotEmpty == true) {
        modifiedItems.add(item);
      }
    }

    setState(() {
      _isLoadingModels = true;
      _modelsList = [];
      _selectedModel = null;
      _modelSearchCtrl.clear();
      _itemsList = modifiedItems;
    });

    try {
      final response = await http.get(Uri.parse('https://hayami.id/apps/erp/api-hayami/get_opname_models.php?type=${Uri.encodeComponent(type)}'));
      if (response.statusCode == 200) {
        List<dynamic> data = json.decode(response.body);
        setState(() {
          _modelsList = data.map((m) => m.toString()).toList();
          _isLoadingModels = false;
        });
      } else {
        _showSnackBar('Gagal memuat model: status ${response.statusCode}');
        setState(() => _isLoadingModels = false);
      }
    } catch (e) {
      _showSnackBar('Koneksi Gagal memuat model');
      setState(() => _isLoadingModels = false);
    }
  }

  // Fetch Items based on Type and Model
  Future<void> _fetchItems(String type, String model) async {
    List<dynamic> modifiedItems = [];
    for (var item in _itemsList) {
      String sku = item['sku'];
      if (_opnameControllers[sku]?.text.trim().isNotEmpty == true) {
        modifiedItems.add(item);
      }
    }

    setState(() {
      _isLoadingItems = true;
      _itemsList = modifiedItems;
    });

    try {
      final response = await http.get(Uri.parse('https://hayami.id/apps/erp/api-hayami/get_opname_items.php?type=${Uri.encodeComponent(type)}&model=${Uri.encodeComponent(model)}'));
      if (response.statusCode == 200) {
        List<dynamic> data = json.decode(response.body);
        setState(() {
          Set<String> newSkuSet = data.map((e) => e['sku'].toString()).toSet();
          List<dynamic> merged = List.from(data);
          for (var item in modifiedItems) {
            if (!newSkuSet.contains(item['sku'].toString())) {
              merged.add(item);
            }
          }
          _itemsList = merged;
          for (var item in _itemsList) {
            String sku = item['sku'];
            if (!_opnameControllers.containsKey(sku)) {
              _opnameControllers[sku] = TextEditingController(text: '');
              _opnameControllers[sku]!.addListener(() {
                setState(() {}); // Rebuild to update Final Qty calculations
              });
            }
          }
          _isLoadingItems = false;
        });
      } else {
        _showSnackBar('Gagal memuat daftar barang: status ${response.statusCode}');
        setState(() => _isLoadingItems = false);
      }
    } catch (e) {
      _showSnackBar('Koneksi Gagal memuat daftar barang');
      setState(() => _isLoadingItems = false);
    }
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: const Color(0xFF73461A)),
    );
  }

  void _saveOpname() {
    List<Map<String, dynamic>> itemsPayload = [];
    _opnameControllers.forEach((sku, controller) {
      String textVal = controller.text.trim();
      if (textVal.isNotEmpty) {
        double opqtyVal = double.tryParse(textVal) ?? 0.0;
        final matchedItem = _itemsList.firstWhere(
          (element) => element['sku'] == sku,
          orElse: () => null,
        );
        if (matchedItem != null) {
          double currentStock = double.tryParse((matchedItem['qty_total_pcs'] ?? '0').toString()) ?? 0.0;
          double newqtyVal = opqtyVal;
          
          itemsPayload.add({
            'id_tipe_jadi': matchedItem['id_tipe_jadi'] ?? '',
            'gambar': matchedItem['gambar'] ?? '',
            'size': matchedItem['size'] ?? '',
            'sku': matchedItem['sku'] ?? sku,
            'qty': currentStock,
            'opqty': opqtyVal,
            'newqty': newqtyVal,
          });
        }
      }
    });

    if (itemsPayload.isEmpty) {
      _showSnackBar("Tidak ada barang dengan Qty Opname terisi untuk disimpan!");
      return;
    }

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text(
          "Konfirmasi Simpan",
          style: TextStyle(color: Color(0xFF73461A), fontWeight: FontWeight.bold),
        ),
        content: Text(
          "Apakah Anda yakin ingin menyimpan data opname ini?\n\n"
          "Total barang: ${itemsPayload.length} item."
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Batal", style: TextStyle(color: Colors.grey, fontWeight: FontWeight.bold)),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _submitOpnameToDb(itemsPayload);
            },
            child: const Text("Ya, Simpan", style: TextStyle(color: Color(0xFF73461A), fontWeight: FontWeight.bold)),
          )
        ],
      ),
    );
  }

  Future<void> _submitOpnameToDb(List<Map<String, dynamic>> itemsPayload) async {
    setState(() {
      _isLoadingItems = true;
    });

    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String idUser = prefs.getString('id_user') ?? '';
      String idGudang = prefs.getString('id_gudang') ?? '';

      final payload = {
        'dibuat_oleh': idUser,
        'id_gudang': idGudang,
        'items': itemsPayload,
      };

      final response = await http.post(
        Uri.parse('https://hayami.id/apps/erp/api-hayami/save_opname.php'),
        headers: {
          'Content-Type': 'application/json',
        },
        body: json.encode(payload),
      );

      if (response.statusCode == 200) {
        final resData = json.decode(response.body);
        if (resData['pesan'] == 'Sukses') {
          _showSnackBar("Stock Opname berhasil disimpan dengan No: ${resData['id_opname']}");
          
          final String newId = resData['id_opname'];
          final String todayStr = DateTime.now().toLocal().toString().split(' ')[0];
          final String timeStr = DateTime.now().toLocal().toString().split(' ')[1].split('.')[0];
          
          final List<Map<String, dynamic>> mappedDetails = itemsPayload.map((item) {
            return {
              'id_tipe_jadi': item['id_tipe_jadi'],
              'gambar': item['gambar'],
              'size': item['size'],
              'sku': item['sku'] ?? '-',
              'qty': item['qty'].toString(),
              'opqty': item['opqty'].toString(),
              'newqty': item['newqty'].toString(),
            };
          }).toList();

          final Map<String, dynamic> newOpnameData = {
            'id_opname': newId,
            'tgl': todayStr,
            'jam': timeStr,
            'sts': 'NOT APPROVE',
            'dibuat_oleh': idUser,
            'details': mappedDetails,
          };

          if (mounted) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (context) => OpnameDetail(opnameData: newOpnameData),
              ),
              result: true,
            );
          }
        } else {
          _showSnackBar("Gagal menyimpan opname: ${resData['error'] ?? 'Terjadi kesalahan'}");
          setState(() {
            _isLoadingItems = false;
          });
        }
      } else {
        _showSnackBar("Server Error: Status ${response.statusCode}");
        setState(() {
          _isLoadingItems = false;
        });
      }
    } catch (e) {
      _showSnackBar("Koneksi gagal saat mengirim data opname ke server.");
      setState(() {
        _isLoadingItems = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFAF7F2),
      appBar: AppBar(
        title: const Text("Tambah Stock Opname"),
        backgroundColor: const Color(0xFF73461A),
        elevation: 0,
      ),
      body: Column(
        children: [
          // Selectors Card
          Container(
            width: double.infinity,
            margin: const EdgeInsets.all(12.0),
            padding: const EdgeInsets.all(16.0),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFFE6D7C3)),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.03),
                  blurRadius: 8,
                  offset: const Offset(0, 3),
                )
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Type Input Selector
                const Text(
                  "Type",
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Color(0xFF73461A)),
                ),
                const SizedBox(height: 6),
                _isLoadingTypes
                    ? const LinearProgressIndicator(color: Color(0xFF73461A))
                    : Autocomplete<String>(
                        optionsBuilder: (TextEditingValue textEditingValue) {
                          if (textEditingValue.text.isEmpty) {
                            return _typesList;
                          }
                          return _typesList.where((String option) {
                            return option.toLowerCase().contains(textEditingValue.text.toLowerCase());
                          });
                        },
                        onSelected: (String selection) {
                          setState(() {
                            _selectedType = selection;
                          });
                          _fetchModels(selection);
                        },
                        fieldViewBuilder: (context, textController, focusNode, onFieldSubmitted) {
                          return TextField(
                            controller: textController,
                            focusNode: focusNode,
                            decoration: InputDecoration(
                              hintText: 'Cari & Pilih Type...',
                              hintStyle: TextStyle(color: Colors.grey.shade400, fontSize: 12),
                              contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                              filled: true,
                              fillColor: const Color(0xFFFAF3EB),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10),
                                borderSide: const BorderSide(color: Color(0xFFE6D7C3)),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10),
                                borderSide: const BorderSide(color: Color(0xFFE6D7C3)),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10),
                                borderSide: const BorderSide(color: Color(0xFF73461A)),
                              ),
                            ),
                          );
                        },
                      ),
                const SizedBox(height: 16),

                // Model Input Selector
                const Text(
                  "Model",
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Color(0xFF73461A)),
                ),
                const SizedBox(height: 6),
                _isLoadingModels
                    ? const LinearProgressIndicator(color: Color(0xFF73461A))
                    : Autocomplete<String>(
                        optionsBuilder: (TextEditingValue textEditingValue) {
                          if (textEditingValue.text.isEmpty) {
                            return _modelsList;
                          }
                          return _modelsList.where((String option) {
                            return option.toLowerCase().contains(textEditingValue.text.toLowerCase());
                          });
                        },
                        onSelected: (String selection) {
                          setState(() {
                            _selectedModel = selection;
                          });
                          if (_selectedType != null) {
                            _fetchItems(_selectedType!, selection);
                          }
                        },
                        fieldViewBuilder: (context, textController, focusNode, onFieldSubmitted) {
                          _modelSearchCtrl.text = textController.text;
                          return TextField(
                            controller: textController,
                            focusNode: focusNode,
                            enabled: _selectedType != null,
                            decoration: InputDecoration(
                              hintText: _selectedType == null ? 'Pilih tipe terlebih dahulu' : 'Cari & Pilih Model...',
                              hintStyle: TextStyle(color: Colors.grey.shade400, fontSize: 12),
                              contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                              filled: true,
                              fillColor: _selectedType == null ? Colors.grey.shade100 : const Color(0xFFFAF3EB),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10),
                                borderSide: const BorderSide(color: Color(0xFFE6D7C3)),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10),
                                borderSide: const BorderSide(color: Color(0xFFE6D7C3)),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10),
                                borderSide: const BorderSide(color: Color(0xFF73461A)),
                              ),
                            ),
                          );
                        },
                      ),
              ],
            ),
          ),

          // Items Area
          Expanded(
            child: _buildItemsList(),
          ),
        ],
      ),
      bottomNavigationBar: _itemsList.isNotEmpty
          ? Container(
              padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
              decoration: BoxDecoration(
                color: Colors.white,
                border: const Border(top: BorderSide(color: Color(0xFFE6D7C3), width: 1)),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.04),
                    blurRadius: 10,
                    offset: const Offset(0, -4),
                  )
                ],
              ),
              child: SafeArea(
                child: ElevatedButton.icon(
                  onPressed: _saveOpname,
                  icon: const Icon(Icons.save_rounded, color: Colors.white),
                  label: const Text(
                    "SAVE OPNAME",
                    style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF73461A),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
            )
          : null,
    );
  }

  Widget _buildItemsList() {
    if (_isLoadingItems) {
      return const Center(
        child: CircularProgressIndicator(color: Color(0xFF73461A)),
      );
    }

    if (_selectedModel == null && _itemsList.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.inventory_2_outlined, size: 54, color: Colors.grey.shade300),
            const SizedBox(height: 12),
            Text(
              "Pilih Type dan Model terlebih dahulu",
              style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
            ),
          ],
        ),
      );
    }

    if (_itemsList.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.warning_amber_rounded, size: 54, color: Colors.amber.shade300),
            const SizedBox(height: 12),
            Text(
              "Tidak ada barang untuk Model ini di GUDANG A",
              style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 12.0),
      itemCount: _itemsList.length,
      itemBuilder: (context, index) {
        final item = _itemsList[index];
        final String sku = item['sku'] ?? '-';
        final double currentStock = double.tryParse((item['qty_total_pcs'] ?? '0').toString()) ?? 0.0;

        final controller = _opnameControllers[sku] ?? TextEditingController(text: '');
        final String inputText = controller.text.trim();
        final double? opnameInput = double.tryParse(inputText);
        final double finalQty = opnameInput ?? currentStock;

        return Card(
          margin: const EdgeInsets.only(bottom: 12.0),
          color: Colors.white,
          elevation: 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: const BorderSide(color: Color(0xFFE6D7C3), width: 0.8),
          ),
          child: Padding(
            padding: const EdgeInsets.all(14.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // SKU Text
                Text(
                  sku,
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Colors.black87),
                ),
                const Divider(height: 20, color: Color(0xFFFAF3EB)),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Column 1: Current Stock
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text("Stok Sekarang", style: TextStyle(fontSize: 10, color: Colors.grey.shade500)),
                        const SizedBox(height: 4),
                        Text(
                          currentStock.toStringAsFixed(2),
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Colors.black54),
                        ),
                      ],
                    ),

                    // Column 2: Opname Input Box
                    SizedBox(
                      width: 100,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text("Qty Opname", style: TextStyle(fontSize: 10, color: Colors.grey.shade500)),
                          const SizedBox(height: 4),
                          SizedBox(
                            height: 38,
                            child: TextField(
                              controller: controller,
                              keyboardType: const TextInputType.numberWithOptions(decimal: true, signed: true),
                              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
                              decoration: InputDecoration(
                                hintText: '0',
                                hintStyle: TextStyle(color: Colors.grey.shade400, fontSize: 12),
                                contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                                filled: true,
                                fillColor: const Color(0xFFFAF3EB),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(8),
                                  borderSide: const BorderSide(color: Color(0xFFE6D7C3)),
                                ),
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(8),
                                  borderSide: const BorderSide(color: Color(0xFFE6D7C3)),
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(8),
                                  borderSide: const BorderSide(color: Color(0xFF73461A)),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Column 3: Final Qty Display
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text("Qty Final", style: TextStyle(fontSize: 10, color: Colors.grey.shade500)),
                        const SizedBox(height: 4),
                        Text(
                          finalQty.toStringAsFixed(2),
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Color(0xFFCA9B68)),
                        ),
                      ],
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
