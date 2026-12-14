import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_barcode_scanner_plus/flutter_barcode_scanner_plus.dart';
import 'package:hayami_apps/api_service.dart';
import 'package:hayami_apps/db_helper.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'package:searchfield/searchfield.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AddPo extends StatefulWidget {
  const AddPo({super.key});

  @override
  State<AddPo> createState() => _AddPoState();
}

class _AddPoState extends State<AddPo> {
  final DBHelper dbHelper = DBHelper();
  final APIService apiService = APIService();
  List<Map<String, dynamic>> data = [];
  late Future<List<Map<String, dynamic>>> dataFuture;
  final formkey = GlobalKey<FormState>();

  String? _selectedCustomer;
  List<String> _customerOptions = [];

  String? _selectedOptionCust;

  String getcode = "";
  String code = "";

  TextEditingController customers_controller = TextEditingController();
  TextEditingController id_customer = TextEditingController();
  TextEditingController qty_order_input = TextEditingController();
  TextEditingController _paymentController = TextEditingController();

  String? _selectedOptionPayment;

  Map<int, TextEditingController> qtyOrderControllers = {};

  final formKey = GlobalKey<FormState>();

  String table_po = 'data_purchase_order';

  String _id_user = "";
  String _id_gudang = "";

  double total_qty = 0.00;
  double subtotal = 0.00;
  double grand_total = 0.00;

  double discountPercent = 0;
  double discountAmount = 0;
  double grandTotal = 0;

  final _discountPercentController = TextEditingController();
  final _discountAmountController = TextEditingController();

  Future<void> _loadUserData() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    setState(() {
      _id_user = prefs.getString('id_user')!;
      _id_gudang = prefs.getString('id_gudang')!;
    });
  }

  late Future<List<String>> _data;
  late Future<List<String>> _dataSku;
  List<String> _allItems = [];
  List<String> _filteredItems = [];
  List<String> _allItemsSku = [];
  List<String> _filteredItemsSku = [];
  final TextEditingController _customerController = TextEditingController();
  final TextEditingController _skuController = TextEditingController();

  FocusNode? _textFieldFocusNode;

  @override
  void initState() {
    super.initState();
    _loadUserData().then((_) {
      _loadData();
    });
    _getCust();
    _data = _getCust();
    _data.then((items) {
      setState(() {
        _allItems = items;
        _filteredItems = items;
      });
    });
    _getSku();
    _dataSku = _getSku();
    _dataSku.then((items) {
      setState(() {
        _allItemsSku = items;
        _filteredItemsSku = items;
      });
    });
    _customerController.addListener(_filterSuggestions);
    _skuController.addListener(_filterSuggestionsSku);
    _textFieldFocusNode = FocusNode();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      FocusScope.of(context).requestFocus(_textFieldFocusNode);
    });
  }

  @override
  void dispose() {
    qtyOrderControllers.forEach((key, controller) {
      controller.dispose();
    });
    super.dispose();
  }

  TextEditingController scan_barang_po = TextEditingController();

  void _onTextChanged(String code) async {
    if (code.length == 7 || code.length == 8) {
      setState(() {
        _fetchAndLoadData(code);
        scan_barang_po.text = "";
      });
    }
  }

  void _loadData() async {
    final dbData = await dbHelper.getDataPo(table_po, _id_user);
    print("id_user : " + _id_user);
    print(dbData);
    setState(() {
      data = dbData;
      data.forEach((item) {
        double q = double.tryParse(item['qty_order'].toString()) ?? 0.0;
        String qText = (q % 1 == 0) ? q.toInt().toString() : q.toString();
        qtyOrderControllers[item['id']] = TextEditingController(text: qText);
      });
    });
  }

  double getTotalQtyOrder() {
    return data.fold(
        0, (sum, item) => sum + double.parse(item['qty_order'].toString()));
  }

  double getTotalPrice() {
    return data.fold(
        0,
        (sum, item) =>
            sum +
            double.parse(item['qty_order'].toString()) *
                double.parse(item['price'].toString()));
  }

  Future<List<Map<String, dynamic>>> _fetchAndLoadData(String code) async {
    await _fetchAndSaveData(code);
    return await dbHelper.getDataPo(table_po, _id_user);
  }

  Future<void> _fetchAndSaveData(String code) async {
    String replaced_err = "";
    try {
      final apiData = await apiService.fetchDataPo(_id_user, code);
      bool exists = await dbHelper.dataExistsSku(table_po, code);
      if (!exists) {
        for (var item in apiData) {
          await dbHelper.insertData(table_po, item);
        }
        _loadData();
      } else {
        print("Masuk else nih");
        try {
          await dbHelper.updateQtySkuExistPo(table_po, code);
          _loadData();
        } catch (e) {
          String errorMessage = 'Terjadi kesalahan.';
          if (e is Exception) {
            errorMessage = e.toString();
          }
          replaced_err = errorMessage.replaceAll('Exception: ', '');
          _showAlertDialog('Info', replaced_err);
        }
      }
    } catch (e) {
      print('Failed to fetch data: $e');
    }
  }

  Future<List<Map<String, dynamic>>> _fetchAndLoadDataBySku(String sku) async {
    await _fetchAndSaveDataBySku(sku);
    return await dbHelper.getDataPo(table_po, _id_user);
  }

  Future<void> _fetchAndSaveDataBySku(String sku) async {
    try {
      final apiData = await apiService.fetchDataPoBySku(_id_user, sku);
      for (var item in apiData) {
        await dbHelper.insertData(table_po, item);
      }
      _loadData();
    } catch (e) {
      print('Failed to fetch data: $e');
    }
  }

  void _updateData(int id, double qty_order) async {
    await dbHelper.updateDataPo(table_po, id, {'qty_order': qty_order});
    _loadData();
  }

  void _deleteData(String id) async {
    await dbHelper.deleteDataPo(table_po, id);
    _loadData();
  }

  void _deleteDataPoSku(int id) async {
    await dbHelper.deleteDataPoSku(table_po, id);
    _loadData();
  }

  Future scanbarcode() async {
    getcode = await FlutterBarcodeScanner.scanBarcode(
        "#009922", "CANCEL", true, ScanMode.DEFAULT);
    setState(() {
      code = getcode;
    });

    _fetchAndLoadData(code);
  }

  Future getCustomer(String id_customer) async {
    print("id cust : " + id_customer);
    final uri = Uri.http(
        'hayami.id/apps/erp',
        '/api-hayami/get_customer.php',
        {"id_customer": id_customer});
    final response =
        await http.get(uri, headers: {"Access-Control-Allow-Origin": "*"});

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      print(data);
    } else {
      throw Exception('Failed to load customer data');
    }

    final result = json.decode(response.body);
    print(result);
  }

  List<String> _items = [];

  Future<List<String>> _getCust() async {
    final response = await http.get(Uri.parse(
        'https://hayami.id/apps/erp/api-hayami/get_customer.php'));

    if (response.statusCode == 200) {
      List<dynamic> data = json.decode(response.body);
      return data
          .map((item) => item['nm_customer'].toString())
          .toList();
    } else {
      throw Exception('Failed to load data');
    }
  }

  Future<List<String>> _getSku() async {
    final response = await http.get(
        Uri.parse('https://hayami.id/apps/erp/api-hayami/get_sku.php'));

    if (response.statusCode == 200) {
      List<dynamic> data = json.decode(response.body);
      return data
          .map((item) => item['sku'].toString())
          .toList();
    } else {
      throw Exception('Failed to load data');
    }
  }

  String cust_name = "";
  String cust_address = "";
  String cust_contact_number = "";
  String cust_salesman = "";
  String cust_prefered_exp = "";

  Future<void> getDetailCust(String id_customer) async {
    print("id cust : " + id_customer);
    final uri = Uri.http(
        'hayami.id/apps/erp',
        '/api-hayami/get_detail_customer.php',
        {"id_customer": id_customer});
    final response =
        await http.get(uri, headers: {"Access-Control-Allow-Origin": "*"});

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      print(data);
      setState(() {
        cust_name = data['nm_customer'];
        cust_address = data['address'];
        cust_contact_number = data['telp'];
        cust_salesman = data['salesman'];
        cust_prefered_exp = data['exp'];
      });
    } else {
      throw Exception('Failed to load customer data');
    }

    final result = json.decode(response.body);
    print(result);
  }

  bool _isButtonDisabled = false;

  Future _addPurchaseOrder() async {
    double totalQtyOrder = getTotalQtyOrder();
    double totalPrice = getTotalPrice();
    setState(() {
      _isButtonDisabled = true;
    });

    List<Map<String, dynamic>> orders = [];

    data.forEach((item) {
      orders.add({
        'id': item['id'],
        'sku': item['sku'],
        'qty_order': item['qty_order'],
        'price': item['price'],
      });
    });

    Map<String, dynamic> data_post = {
      'id_cust': _customerController.text,
      'total_qty': totalQtyOrder.toString(),
      'subtotal': totalPrice.toString(),
      'diskon': _discountAmountController.text,
      'total_harga': totalPrice.toString(),
      'payment': _selectedOptionPayment,
      'orders': orders,
      'id_gudang': _id_gudang,
      'dibuat_oleh': _id_user
    };

    print('data_post');
    print(data_post);

    print('orders');
    print(orders);

    var url =
        'https://hayami.id/apps/erp/api-hayami/add_purchase_order.php';
    final response = await http.post(Uri.parse(url),
        body: json.encode(data_post));
    if (response.statusCode == 200) {
      _deleteData(_id_user);
      print(response.body);
      setState(() {
        _isButtonDisabled = false;
      });
      return true;
    }

    return false;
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

  void _filterSuggestions() {
    final query = _customerController.text;

    if (query.length >= 3) {
      setState(() {
        _filteredItems = _allItems
            .where((item) => item.toLowerCase().contains(query.toLowerCase()))
            .toList();
      });
    } else {
      setState(() {
        _filteredItems = [];
      });
    }
  }

  void _filterSuggestionsSku() {
    final query = _skuController.text;

    if (query.length >= 3) {
      setState(() {
        _filteredItemsSku = _allItemsSku
            .where((item) => item.toLowerCase().contains(query.toLowerCase()))
            .toList();
      });
    } else {
      setState(() {
        _filteredItemsSku = [];
      });
    }
  }

  double discount = 0.00;

  void _navigateToAdditionalDetails() {
    if (_customerController.text.trim().isEmpty) {
      _showAlertDialog('Peringatan', 'Customer belum dipilih!');
      return;
    }

    if (data.isEmpty) {
      _showAlertDialog('Peringatan', 'Daftar barang pesanan masih kosong!');
      return;
    }

    double totalQtyOrder = getTotalQtyOrder();
    if (totalQtyOrder <= 0) {
      _showAlertDialog('Peringatan', 'Jumlah total pesanan (Qty) tidak boleh 0!');
      return;
    }

    double totalPrice = getTotalPrice();

    List<Map<String, dynamic>> orders = [];

    data.forEach((item) {
      orders.add({
        'id': item['id'],
        'sku': item['sku'],
        'qty_order': item['qty_order'],
        'price': item['price'],
      });
    });

    Map<String, dynamic> formData = {
      'id_cust': _customerController.text,
      'total_qty': totalQtyOrder.toString(),
      'subtotal': totalPrice.toString(),
      'diskon': _discountAmountController.text,
      'total_harga': totalPrice.toString(),
      'orders': orders,
      'id_gudang': _id_gudang,
      'dibuat_oleh': _id_user
    };

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AdditionalForm(formData: formData),
      ),
    );
  }

  void _showSnackbarAndRedirect(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Sukses, Purchase Order berhasil dibuat!'),
        duration: Duration(seconds: 2),
        backgroundColor: Color(0xFF73461A),
      ),
    );

    Future.delayed(const Duration(seconds: 2), () {
      Navigator.pushReplacementNamed(context, "/po_direct");
    });
  }

  @override
  Widget build(BuildContext context) {
    double totalQtyOrder = getTotalQtyOrder();
    double totalPrice = getTotalPrice();

    final suggestions = _filteredItems
        .map((item) => SearchFieldListItem<String>(item))
        .toList();
    final suggestionsSku = _filteredItemsSku
        .map((item) => SearchFieldListItem<String>(item))
        .toList();
    var screenSize = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: const Color(0xFFFAF7F2),
      appBar: AppBar(
        title: const Text(
          "Tambah Purchase Order",
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        backgroundColor: const Color(0xFF73461A),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        key: formkey,
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Header Card
              Container(
                padding: const EdgeInsets.all(16.0),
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
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      children: [
                        Icon(Icons.shopping_bag_outlined, color: Color(0xFF73461A), size: 22),
                        SizedBox(width: 8),
                        Text(
                          "Form Order Baru",
                          style: TextStyle(
                            fontSize: 16.0,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF73461A),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    
                    // Customer Search Field
                    SearchField<String>(
                      hint: 'Pilih Customer',
                      controller: _customerController,
                      suggestions: suggestions,
                      searchInputDecoration: SearchInputDecoration(
                        hintText: 'Pilih Customer',
                        prefixIcon: const Icon(Icons.person_outline_rounded, color: Color(0xFF73461A)),
                        filled: true,
                        fillColor: const Color(0xFFFAF3EB),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12.0),
                          borderSide: const BorderSide(color: Color(0xFFE6D7C3)),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12.0),
                          borderSide: const BorderSide(color: Color(0xFFE6D7C3)),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12.0),
                          borderSide: const BorderSide(color: Color(0xFF73461A), width: 2),
                        ),
                      ),
                      onSuggestionTap: (suggestion) {
                        setState(() {
                          _customerController.text = suggestion.searchKey;
                        });
                        getDetailCust(suggestion.searchKey);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('Customer Dipilih: ${suggestion.searchKey}'),
                            duration: const Duration(seconds: 1),
                            backgroundColor: const Color(0xFF73461A),
                          ),
                        );
                      },
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return "Customer tidak boleh kosong";
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 12),

                    // SKU Search Field
                    SearchField<String>(
                      hint: 'Cari Berdasarkan SKU...',
                      controller: _skuController,
                      suggestions: suggestionsSku,
                      searchInputDecoration: SearchInputDecoration(
                        hintText: 'Cari Berdasarkan SKU...',
                        prefixIcon: const Icon(Icons.inventory_2_outlined, color: Color(0xFF73461A)),
                        filled: true,
                        fillColor: const Color(0xFFFAF3EB),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12.0),
                          borderSide: const BorderSide(color: Color(0xFFE6D7C3)),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12.0),
                          borderSide: const BorderSide(color: Color(0xFFE6D7C3)),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12.0),
                          borderSide: const BorderSide(color: Color(0xFF73461A), width: 2),
                        ),
                      ),
                      onSuggestionTap: (suggestion) {
                        _fetchAndLoadDataBySku(suggestion.searchKey);
                        setState(() {
                          _skuController.text = suggestion.searchKey;
                        });
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('SKU Dipilih: ${suggestion.searchKey}'),
                            duration: const Duration(seconds: 1),
                            backgroundColor: const Color(0xFF73461A),
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 12),

                    // Scanner Section
                    Row(
                      children: [
                        Expanded(
                          child: TextFormField(
                            focusNode: _textFieldFocusNode,
                            controller: scan_barang_po,
                            onChanged: _onTextChanged,
                            onFieldSubmitted: (value) {
                              setState(() {
                                _fetchAndLoadData(value);
                                scan_barang_po.text = "";
                              });
                            },
                            keyboardType: TextInputType.number,
                            decoration: InputDecoration(
                              hintText: 'Tap & Scan Disini!',
                              hintStyle: TextStyle(color: Colors.grey.shade400, fontSize: 13),
                              prefixIcon: const Icon(Icons.qr_code_scanner_rounded, color: Color(0xFF73461A)),
                              suffixIcon: scan_barang_po.text.isNotEmpty
                                  ? IconButton(
                                      icon: const Icon(Icons.clear_rounded, color: Colors.grey),
                                      onPressed: () {
                                        scan_barang_po.clear();
                                        setState(() {
                                          code = "";
                                        });
                                      },
                                    )
                                  : null,
                              filled: true,
                              fillColor: const Color(0xFFFAF3EB),
                              contentPadding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12.0),
                                borderSide: const BorderSide(color: Color(0xFFE6D7C3)),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12.0),
                                borderSide: const BorderSide(color: Color(0xFFE6D7C3)),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12.0),
                                borderSide: const BorderSide(color: Color(0xFF73461A), width: 2),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFCA9B68),
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 14.0),
                          ),
                          onPressed: () {
                            scanbarcode();
                          },
                          icon: const Icon(Icons.camera_alt_outlined, color: Colors.white, size: 18),
                          label: const Text(
                            'Scan',
                            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              // Item Cards Section
              ...data.map((item) {
                double price = double.parse(item['price'].toString());
                double total_price = double.parse(item['qty_order'].toString()) *
                    double.parse(item['price'].toString());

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
                        // SKU Title & Delete Button
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Text(
                                item['sku'],
                                style: const TextStyle(
                                  fontSize: 13.0,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF73461A),
                                ),
                              ),
                            ),
                            InkWell(
                              onTap: () {
                                setState(() {
                                  _deleteDataPoSku(item['id']);
                                });
                              },
                              child: const Padding(
                                padding: EdgeInsets.all(2.0),
                                child: Icon(
                                  Icons.delete_outline_rounded,
                                  color: Colors.redAccent,
                                  size: 20,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const Divider(height: 16, color: Color(0xFFF0E5D8)),

                        // Available & Stepper Quantity & Subtotal
                        Row(
                          children: [
                            // Available Stock Tag
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: const Color(0xFFFAF3EB),
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(color: const Color(0xFFE6D7C3)),
                              ),
                              child: Text(
                                "Stok: ${item['qty_available']}",
                                style: const TextStyle(
                                  fontSize: 11.0,
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xFF73461A),
                                ),
                              ),
                            ),
                            const Spacer(),

                            // Stepper Controls (- Qty +)
                            Container(
                              decoration: BoxDecoration(
                                color: const Color(0xFFFAF7F2),
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(color: const Color(0xFFE6D7C3)),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  IconButton(
                                    constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                                    padding: EdgeInsets.zero,
                                    icon: const Icon(Icons.remove_rounded, size: 16, color: Color(0xFF73461A)),
                                    onPressed: () {
                                      double qty_remove = double.parse(item['qty_order'].toString());
                                      setState(() {
                                        qty_remove -= 1;
                                        String qtyText = (qty_remove % 1 == 0)
                                            ? qty_remove.toInt().toString()
                                            : qty_remove.toString();
                                        qtyOrderControllers[item['id']] =
                                            TextEditingController(text: qtyText);

                                        if (qty_remove < 0) {
                                          _showAlertDialog('Info', 'Qty tidak boleh kurang dari 0!');
                                          qtyOrderControllers[item['id']] =
                                              TextEditingController(text: "0");
                                        } else {
                                          _updateData(item['id'], qty_remove);
                                        }
                                      });
                                    },
                                  ),
                                  SizedBox(
                                    width: 44,
                                    child: TextFormField(
                                      controller: qtyOrderControllers[item['id']],
                                      textAlign: TextAlign.center,
                                      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                                      keyboardType: TextInputType.number,
                                      decoration: const InputDecoration(
                                        isDense: true,
                                        contentPadding: EdgeInsets.symmetric(vertical: 4, horizontal: 2),
                                        border: InputBorder.none,
                                      ),
                                      onChanged: (value) {
                                        setState(() {
                                          if (value == "") {
                                            value = "0";
                                          }
                                          if (double.parse(value) >
                                              double.parse(item['qty_available'])) {
                                            _showAlertDialog('Info', 'Qty melebihi yang tersedia');
                                            value = "0";
                                          } else {
                                            _updateData(item['id'], double.parse(value));
                                          }
                                        });
                                      },
                                    ),
                                  ),
                                  IconButton(
                                    constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                                    padding: EdgeInsets.zero,
                                    icon: const Icon(Icons.add_rounded, size: 16, color: Color(0xFF73461A)),
                                    onPressed: () {
                                      double qty_add = double.parse(item['qty_order'].toString());
                                      setState(() {
                                        qty_add += 1;
                                        String qtyText = (qty_add % 1 == 0)
                                            ? qty_add.toInt().toString()
                                            : qty_add.toString();
                                        qtyOrderControllers[item['id']] =
                                            TextEditingController(text: qtyText);

                                        if (qty_add > double.parse(item['qty_available'])) {
                                          _showAlertDialog('Info', 'Qty melebihi yang tersedia');
                                          qtyOrderControllers[item['id']] =
                                              TextEditingController(text: item['qty_available'].toString());
                                        } else {
                                          _updateData(item['id'], qty_add);
                                        }
                                      });
                                    },
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),

                        // Subtotal Text
                        Align(
                          alignment: Alignment.centerRight,
                          child: Text(
                            "Rp ${NumberFormat.decimalPattern('id').format(total_price)}",
                            style: const TextStyle(
                              fontSize: 13.0,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFFCA9B68),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),

              const SizedBox(height: 16),

              // Action Button NEXT
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF73461A),
                  elevation: 2,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  minimumSize: const Size(double.infinity, 48),
                ),
                onPressed: _navigateToAdditionalDetails,
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      "LANJUTKAN (SUMMARY)",
                      style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14),
                    ),
                    SizedBox(width: 8),
                    Icon(Icons.arrow_forward_rounded, color: Colors.white, size: 18),
                  ],
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}

class AdditionalForm extends StatefulWidget {
  final Map<String, dynamic> formData;

  AdditionalForm({required this.formData});

  @override
  State<AdditionalForm> createState() => _AdditionalFormState();
}

class _AdditionalFormState extends State<AdditionalForm> {
  final DBHelper dbHelper = DBHelper();
  final APIService apiService = APIService();
  List<Map<String, dynamic>> data = [];
  late Future<List<Map<String, dynamic>>> dataFuture;
  final formkey = GlobalKey<FormState>();

  String getcode = "";
  String code = "";

  TextEditingController customers_controller = TextEditingController();
  TextEditingController id_customer = TextEditingController();
  TextEditingController qty_order_input = TextEditingController();
  TextEditingController _paymentController = TextEditingController();

  String? _selectedOptionPayment;

  Map<int, TextEditingController> qtyOrderControllers = {};

  final formKey = GlobalKey<FormState>();

  String table_po = 'data_purchase_order';

  String _id_user = "";
  String _id_gudang = "";

  double total_qty = 0.00;
  double subtotal = 0.00;
  double grand_total = 0.00;

  double discountPercent = 0;
  double discountAmount = 0;
  double grandTotal = 0;

  final _discountPercentController = TextEditingController();
  final _discountAmountController = TextEditingController();

  int? _selectedOptionTop;

  final List<int> _values = [0, 30, 60, 90];

  Future<void> _loadUserData() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    setState(() {
      _id_user = prefs.getString('id_user')!;
      _id_gudang = prefs.getString('id_gudang')!;
    });
  }

  late Future<List<String>> _data;
  List<String> _allItems = [];
  List<String> _filteredItems = [];
  final TextEditingController _customerController = TextEditingController();

  @override
  void initState() {
    super.initState();
    print("formdata awal");
    print(widget.formData);
    print("formdata akhir");
    _loadUserData();
    _loadData();
    data.forEach((item) {
      qtyOrderControllers[item['id']] =
          TextEditingController(text: item['qty_order'].toString());
    });
    _getCust();
    _data = _getCust();
    _data.then((items) {
      setState(() {
        _allItems = items;
        _filteredItems = items;
      });
    });
    _customerController.addListener(_filterSuggestions);
  }

  @override
  void dispose() {
    qtyOrderControllers.forEach((key, controller) {
      controller.dispose();
    });
    super.dispose();
  }

  void _onTextChanged(String id_cust) async {
    print("id_cust : " + id_cust);
    setState(() {
      print("id_cust : " + id_cust);
    });
  }

  void _loadData() async {
    final dbData = await dbHelper.getDataPo(table_po, _id_user);
    print("id_user : " + _id_user);
    print(dbData);
    setState(() {
      data = dbData;
    });
  }

  double getTotalQtyOrder() {
    return data.fold(
        0, (sum, item) => sum + double.parse(item['qty_order'].toString()));
  }

  double getTotalPrice() {
    return data.fold(
        0,
        (sum, item) =>
            sum +
            double.parse(item['qty_order'].toString()) *
                double.parse(item['price'].toString()));
  }

  Future<List<Map<String, dynamic>>> _fetchAndLoadData(String code) async {
    await _fetchAndSaveData(code);
    return await dbHelper.getDataPo(table_po, _id_user);
  }

  Future<void> _fetchAndSaveData(String code) async {
    try {
      final apiData = await apiService.fetchDataPo(_id_user, code);
      bool exists = await dbHelper.dataExistsSku(table_po, code);
      if (!exists) {
        for (var item in apiData) {
          await dbHelper.insertData(table_po, item);
        }
        _loadData();
      } else {
        _showAlertDialog('Info', 'SKU ini sudah ada!');
        _loadData();
      }
    } catch (e) {
      print('Failed to fetch data: $e');
    }
  }

  void _deleteData(String id) async {
    await dbHelper.deleteDataPo(table_po, id);
    _loadData();
  }

  Future scanbarcode() async {
    getcode = await FlutterBarcodeScanner.scanBarcode(
        "#009922", "CANCEL", true, ScanMode.DEFAULT);
    setState(() {
      code = getcode;
    });

    _fetchAndLoadData(code);
  }

  Future getCustomer(String id_customer) async {
    print("id cust : " + id_customer);
    final uri = Uri.http(
        'hayami.id/apps/erp',
        '/api-hayami/get_customer.php',
        {"id_customer": id_customer});
    final response =
        await http.get(uri, headers: {"Access-Control-Allow-Origin": "*"});

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      print(data);
    } else {
      throw Exception('Failed to load customer data');
    }

    final result = json.decode(response.body);
    print(result);
  }

  Future<List<String>> _getCust() async {
    final response = await http.get(Uri.parse(
        'https://hayami.id/apps/erp/api-hayami/get_customer.php'));

    if (response.statusCode == 200) {
      List<dynamic> data = json.decode(response.body);
      return data
          .map((item) => item['nm_customer'].toString())
          .toList();
    } else {
      throw Exception('Failed to load data');
    }
  }

  String cust_name = "";
  String cust_address = "";
  String cust_contact_number = "";
  String cust_salesman = "";
  String cust_prefered_exp = "";

  Future<void> getDetailCust(String id_customer) async {
    print("id cust : " + id_customer);
    final uri = Uri.http(
        'hayami.id/apps/erp',
        '/api-hayami/get_detail_customer.php',
        {"id_customer": id_customer});
    final response =
        await http.get(uri, headers: {"Access-Control-Allow-Origin": "*"});

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      print(data);
      setState(() {
        cust_name = data['nm_customer'];
        cust_address = data['address'];
        cust_contact_number = data['telp'];
        cust_salesman = data['salesman'];
        cust_prefered_exp = data['exp'];
      });
    } else {
      throw Exception('Failed to load customer data');
    }

    final result = json.decode(response.body);
    print(result);
  }

  bool _isButtonDisabled = false;

  Future _addPurchaseOrder() async {
    double totalQtyOrder = getTotalQtyOrder();
    double totalPrice = getTotalPrice();
    setState(() {
      _isButtonDisabled = true;
    });

    List<Map<String, dynamic>> orders = [];

    data.forEach((item) {
      orders.add({
        'id': item['id'],
        'sku': item['sku'],
        'qty_order': item['qty_order'],
        'price': item['price'],
      });
    });

    Map<String, dynamic> data_post = {
      'id_cust': widget.formData['id_cust'],
      'total_qty': widget.formData['total_qty'],
      'subtotal': widget.formData['subtotal'],
      'diskon_persen': _discountPercentController.text,
      'diskon': _discountAmountController.text,
      'total_harga': widget.formData['total_harga'],
      'payment': _selectedOptionPayment,
      'top': _selectedOptionTop,
      'orders': widget.formData['orders'],
      'id_gudang': widget.formData['id_gudang'],
      'dibuat_oleh': widget.formData['dibuat_oleh']
    };

    print('data_post additional');
    print(data_post);

    print('orders additional');
    print(orders);

    var url =
        'https://hayami.id/apps/erp/api-hayami/add_purchase_order.php';
    final response = await http.post(Uri.parse(url),
        body: json.encode(data_post));
    if (response.statusCode == 200) {
      _deleteData(_id_user);
      print(response.body);
      setState(() {
        _isButtonDisabled = false;
      });
      return true;
    }

    return false;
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

  void _filterSuggestions() {
    final query = _customerController.text;

    if (query.length >= 3) {
      setState(() {
        _filteredItems = _allItems
            .where((item) => item.toLowerCase().contains(query.toLowerCase()))
            .toList();
      });
    } else {
      setState(() {
        _filteredItems = [];
      });
    }
  }

  void _showSnackbarAndRedirect(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Sukses, Purchase Order berhasil dibuat!'),
        duration: Duration(seconds: 2),
        backgroundColor: Color(0xFF73461A),
      ),
    );

    Future.delayed(const Duration(seconds: 2), () {
      Navigator.pushReplacementNamed(context, "/po_direct");
    });
  }

  double discount = 0.00;

  @override
  Widget build(BuildContext context) {
    double totalQtyOrder =
        double.parse(widget.formData['total_qty'].toString());
    double totalPrice = double.parse(widget.formData['subtotal'].toString());

    final suggestions = _filteredItems
        .map((item) => SearchFieldListItem<String>(item))
        .toList();

    return Scaffold(
      backgroundColor: const Color(0xFFFAF7F2),
      appBar: AppBar(
        title: const Text(
          "Ringkasan & Pembayaran",
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        backgroundColor: const Color(0xFF73461A),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Form(
            key: formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Discount Fields Section
                Container(
                  padding: const EdgeInsets.all(16.0),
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
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Row(
                        children: [
                          Icon(Icons.discount_outlined, color: Color(0xFF73461A), size: 20),
                          SizedBox(width: 8),
                          Text(
                            "Diskon Order",
                            style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Color(0xFF73461A)),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          Expanded(
                            flex: 2,
                            child: TextFormField(
                              controller: _discountPercentController,
                              keyboardType: TextInputType.number,
                              decoration: InputDecoration(
                                labelText: 'Disc (%)',
                                labelStyle: const TextStyle(color: Color(0xFF73461A), fontSize: 13),
                                filled: true,
                                fillColor: const Color(0xFFFAF3EB),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: const BorderSide(color: Color(0xFFE6D7C3)),
                                ),
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: const BorderSide(color: Color(0xFFE6D7C3)),
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: const BorderSide(color: Color(0xFF73461A), width: 2),
                                ),
                              ),
                              onChanged: (value) {
                                setState(() {
                                  if (value == "") {
                                    value = "0";
                                  }
                                  double percentDiscount =
                                      (int.parse(value) / 100) * totalPrice;
                                  discount = percentDiscount;
                                  grandTotal = totalPrice - percentDiscount;
                                  if (grandTotal < 0) {
                                    grandTotal = 0;
                                  }
                                });
                              },
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            flex: 3,
                            child: TextFormField(
                              controller: _discountAmountController,
                              keyboardType: TextInputType.number,
                              decoration: InputDecoration(
                                labelText: 'Disc (Rp)',
                                labelStyle: const TextStyle(color: Color(0xFF73461A), fontSize: 13),
                                filled: true,
                                fillColor: const Color(0xFFFAF3EB),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: const BorderSide(color: Color(0xFFE6D7C3)),
                                ),
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: const BorderSide(color: Color(0xFFE6D7C3)),
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: const BorderSide(color: Color(0xFF73461A), width: 2),
                                ),
                              ),
                              onChanged: (value) {
                                setState(() {
                                  if (value == "") {
                                    value = "0";
                                  }
                                  grandTotal = totalPrice - double.parse(value);
                                  if (grandTotal < 0) {
                                    grandTotal = 0;
                                  }
                                  discount = double.parse(value);
                                });
                              },
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 16),

                // Summary Information Card
                Container(
                  padding: const EdgeInsets.all(16.0),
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
                      _buildSummaryRow(
                        "Total Qty",
                        "${(totalQtyOrder % 1 == 0) ? totalQtyOrder.toInt() : totalQtyOrder} PCS",
                        isBold: true,
                      ),
                      const Divider(height: 20, color: Color(0xFFF0E5D8)),
                      _buildSummaryRow("Sub-Total", "Rp ${NumberFormat.decimalPattern('id').format(totalPrice)}"),
                      const SizedBox(height: 8),
                      _buildSummaryRow("Diskon", "Rp ${NumberFormat.decimalPattern('id').format(discount)}"),
                      const Divider(height: 20, color: Color(0xFFF0E5D8)),
                      _buildSummaryRow(
                        "Grand Total",
                        "Rp ${NumberFormat.decimalPattern('id').format(grandTotal > 0 ? grandTotal : totalPrice - discount)}",
                        isBold: true,
                        valueColor: const Color(0xFFCA9B68),
                        fontSize: 16,
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 16),

                // Payment & TOP Section
                Container(
                  padding: const EdgeInsets.all(16.0),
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
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Row(
                        children: [
                          Icon(Icons.payment_outlined, color: Color(0xFF73461A), size: 20),
                          SizedBox(width: 8),
                          Text(
                            "Metode Pembayaran",
                            style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Color(0xFF73461A)),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          Expanded(
                            flex: 2,
                            child: DropdownButtonFormField<String>(
                              value: _selectedOptionPayment,
                              decoration: InputDecoration(
                                labelText: 'Payment',
                                labelStyle: const TextStyle(color: Color(0xFF73461A), fontSize: 13),
                                filled: true,
                                fillColor: const Color(0xFFFAF3EB),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: const BorderSide(color: Color(0xFFE6D7C3)),
                                ),
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: const BorderSide(color: Color(0xFFE6D7C3)),
                                ),
                              ),
                              items: <String>['Cash', 'Kredit'].map((String value) {
                                return DropdownMenuItem<String>(
                                  value: value,
                                  child: Text(value),
                                );
                              }).toList(),
                              onChanged: (String? newValue) {
                                setState(() {
                                  _selectedOptionPayment = newValue!;
                                });
                              },
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            flex: 3,
                            child: DropdownButtonFormField<int>(
                              value: _selectedOptionTop,
                              hint: const Text("Durasi TOP", style: TextStyle(fontSize: 13, color: Color(0xFF73461A))),
                              decoration: InputDecoration(
                                labelText: 'Durasi TOP',
                                labelStyle: const TextStyle(color: Color(0xFF73461A), fontSize: 13),
                                filled: true,
                                fillColor: const Color(0xFFFAF3EB),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: const BorderSide(color: Color(0xFFE6D7C3)),
                                ),
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: const BorderSide(color: Color(0xFFE6D7C3)),
                                ),
                              ),
                              onChanged: (int? newValue) {
                                setState(() {
                                  _selectedOptionTop = newValue!;
                                });
                              },
                              items: _values.map<DropdownMenuItem<int>>((int value) {
                                return DropdownMenuItem<int>(
                                  value: value,
                                  child: Text("$value Hari"),
                                );
                              }).toList(),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 24),

                // Save PO Button
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF73461A),
                    elevation: 2,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    minimumSize: const Size(double.infinity, 50),
                  ),
                  onPressed: _isButtonDisabled
                      ? null
                      : () {
                          _addPurchaseOrder().then((value) {
                            if (value) {
                              _showSnackbarAndRedirect(context);
                            }
                          });
                        },
                  child: _isButtonDisabled
                      ? const SizedBox(
                          width: 24,
                          height: 24,
                          child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5),
                        )
                      : const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.save_outlined, color: Colors.white, size: 20),
                            SizedBox(width: 8),
                            Text(
                              'SIMPAN PURCHASE ORDER',
                              style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14),
                            ),
                          ],
                        ),
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSummaryRow(String label, String value,
      {bool isBold = false, Color? valueColor, double fontSize = 14}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: fontSize,
            color: Colors.grey.shade700,
            fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: fontSize,
            color: valueColor ?? (isBold ? const Color(0xFF73461A) : Colors.black87),
            fontWeight: isBold ? FontWeight.bold : FontWeight.w600,
          ),
        ),
      ],
    );
  }
}
