import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_barcode_scanner/flutter_barcode_scanner.dart';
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

  // String _textFieldValue = '';

  TextEditingController customers_controller = TextEditingController();
  TextEditingController id_customer = TextEditingController();
  TextEditingController qty_order_input = TextEditingController();
  TextEditingController _paymentController = TextEditingController();

  String? _selectedOptionPayment;

  // List<Map<String, dynamic>> _allData = [];
  // List<Map<String, dynamic>> _filteredData = [];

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
      // _grup = prefs.getString('grup');
    });
  }

  late Future<List<String>> _data;
  List<String> _allItems = [];
  List<String> _filteredItems = [];
  final TextEditingController _customerController = TextEditingController();

  FocusNode? _textFieldFocusNode;

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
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
    // Add listener to the search controller to filter items based on input
    _customerController.addListener(_filterSuggestions);
    _textFieldFocusNode = FocusNode();
    // Memfokuskan TextFormField saat inisialisasi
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
    // setState(() {
    //   code = getcode;
    // });

    _fetchAndLoadData(code);

    // scan_barang_po.text = "";

    // print("id_cust : " + id_cust);
    // if(code == ambil_code){
    //   _showAlertDialog('Info', 'Barang ditemukan!');
    // }else{
    //   _showAlertDialog('Info', 'Barang tidak ditemukan!');
    // }

    // setState(() {
    // print("id_cust : " + id_cust);
    // code = id_cust;
    // scan_zebra.text = "";
    // });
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
        // await dbHelper.insertData(item);
        _loadData();
      } else {
        _showAlertDialog('Info', 'SKU ini sudah ada!');
        _loadData();
      }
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

    // final uri = Uri.http(
    //     'hayami.id', '/apps/erp/api-hayami-dev/get_result_scan_po.php', {
    //   "code": code,
    // });
    // final response =
    //     await http.get(uri, headers: {"Access-Control-Allow-Origin": "*"});

    // if (response.statusCode == 200) {
    //   // final data = response.body;
    //   // print("data : " +data);
    //   List<dynamic> data = json.decode(response.body);
    //   setState(() {
    //     _allData = data.map((item) => item as Map<String, dynamic>).toList();
    //     _filteredData = _allData;
    //   });
    //   // setState(() {
    //   // });
    // }
  }

  Future getCustomer(String id_customer) async {
    print("id cust : " + id_customer);
    final uri = Uri.http(
        'hayami.id',
        '/apps/erp/api-hayami-dev/get_customer.php',
        {"id_customer": id_customer});
    final response =
        await http.get(uri, headers: {"Access-Control-Allow-Origin": "*"});

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      print(data);
      // final List<dynamic> data = json.decode(response.body);
      // setState(() {
      //   _customerOptions = data
      //       .map((e) => e['nm_customer'].toString())
      //       .toList(); // Adjust based on your API response
      // });
    } else {
      throw Exception('Failed to load customer data');
    }

    final result = json.decode(response.body);
    print(result);
  }

  List<String> _items = [];

  Future<List<String>> _getCust() async {
    final response = await http.get(Uri.parse(
        'https://hayami.id/apps/erp/api-hayami-dev/get_customer.php'));

    if (response.statusCode == 200) {
      List<dynamic> data = json.decode(response.body);
      return data
          .map((item) => item['nm_customer'].toString())
          .toList(); // Misalnya 'name' adalah field yang diinginkan
      // List<dynamic> data = json.decode(response.body);
      // List<String> items =
      //     data.map((item) => item['nm_customer'].toString()).toList();

      // setState(() {
      //   _items = items;
      // });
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
        'hayami.id',
        '/apps/erp/api-hayami-dev/get_detail_customer.php',
        {"id_customer": id_customer});
    final response =
        await http.get(uri, headers: {"Access-Control-Allow-Origin": "*"});

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      print(data);
      // final List<dynamic> data = json.decode(response.body);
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
      _isButtonDisabled = true; // Menonaktifkan tombol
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
        'https://hayami.id/apps/erp/api-hayami-dev/add_purchase_order.php';
    final response = await http.post(Uri.parse(url),
        // body: {
        //   'id_cust': customers_controller.text,
        //   'total_qty': totalQtyOrder.toString(),
        //   'subtotal': totalPrice.toString(),
        //   'diskon': _discountAmountController.text,
        //   'total_harga': totalPrice.toString(),
        //   'payment': _selectedOptionPayment,
        //   // 'orders': orders,
        //   'dibuat_oleh': _id_user
        // }
        body: json.encode(data_post));
    if (response.statusCode == 200) {
      _deleteData(_id_user);
      print(response.body);
      setState(() {
        _isButtonDisabled = false; // Menonaktifkan tombol
      });
      return true;
    }

    return false;
    // return json.decode(response.body);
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
        _filteredItems = []; // Clear suggestions if input length is less than 3
      });
    }
  }

  double discount = 0.00;

  void _navigateToAdditionalDetails() {
    double totalQtyOrder = getTotalQtyOrder();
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

    // if (formkey.currentState?.validate() ?? false) {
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
    // }
  }

  void _showSnackbarAndRedirect(BuildContext context) {
    // Tampilkan Snackbar
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Sukses, Purchase Order berhasil dibuat!'),
        duration: Duration(seconds: 2), // Snackbar akan tampil selama 2 detik
      ),
    );

    // Tunggu selama 2 detik sebelum melakukan navigasi
    Future.delayed(Duration(seconds: 2), () {
      Navigator.pushReplacementNamed(context, "/po_direct");
    });
  }

  @override
  Widget build(BuildContext context) {
    double totalQtyOrder = getTotalQtyOrder();
    double totalPrice = getTotalPrice();

    // Ensure items are properly converted to SearchFieldListItem<String>
    final suggestions = _filteredItems
        .map((item) => SearchFieldListItem<String>(item))
        .toList();
    var screenSize = MediaQuery.of(context).size;


    return Scaffold(
      appBar: AppBar(
        title: const Text("Add"),
      ),
      body: SingleChildScrollView(
        key: formkey,
        child: Form(
            child: Container(
          child: Column(
            children: [
              Column(
                children: [
                  SizedBox(height: 20),
                  Column(
                    children: [
                      Text(
                        "Purchase Order",
                        style: TextStyle(
                            fontSize: 20.0, fontWeight: FontWeight.bold),
                      )
                    ],
                  ),
                  SizedBox(height: 20),
                  Padding(
                      padding: const EdgeInsets.all(8.0),
                      // child: Column(
                      //   children: <Widget>[
                      //     SizedBox(
                      //       width: 350.0,
                      //       child: DropdownButtonFormField<String>(
                      //         hint: Text('-- Pilih Customer --'),
                      //         value: _selectedOptionCust,
                      //         onChanged: (String? newValue) {
                      //           _selectedOptionCust =
                      //               newValue; // Navigate to selected screen
                      //         },
                      //         items: _items
                      //             .map<DropdownMenuItem<String>>((String value) {
                      //           return DropdownMenuItem<String>(
                      //             value: value,
                      //             child: Text(value.replaceAll('/', ' ')),
                      //           );
                      //         }).toList(),
                      //         validator: (value) {
                      //           if (value == null || value.isEmpty) {
                      //             return "Mobil tidak boleh kosong";
                      //           }
                      //         },
                      //       ),
                      //     ),
                      //     // ),
                      //   ],
                      // ),
                      // child: TextFormField(
                      //   controller: customers_controller,
                      //   decoration: const InputDecoration(
                      //       labelText: "Select Customer",
                      //       border: OutlineInputBorder(
                      //         borderRadius: BorderRadius.all(
                      //           Radius.circular(10.0),
                      //         ),
                      //       )),
                      //   readOnly: true,
                      //   maxLines: null,
                      //   validator: (value) {
                      //     if (value == null || value.isEmpty) {
                      //       return "Customer tidak boleh kosong";
                      //     }
                      //   },
                      //   onTap: () async {
                      //     showDialog(
                      //       context: context,
                      //       builder: (BuildContext context) {
                      //         return StatefulBuilder(
                      //             builder: (context, setState) {
                      //           return Dialog(
                      //             shape: RoundedRectangleBorder(
                      //               borderRadius: BorderRadius.circular(10),
                      //             ),
                      //             child: SingleChildScrollView(
                      //               child: ConstrainedBox(
                      //                 constraints: BoxConstraints(
                      //                   maxWidth: 1000,
                      //                 ),
                      //                 child: Padding(
                      //                   padding: EdgeInsets.all(16),
                      //                   child: Column(
                      //                     mainAxisSize: MainAxisSize.min,
                      //                     children: [
                      //                       Text(
                      //                         "Select Customer",
                      //                         style: TextStyle(
                      //                           fontWeight: FontWeight.bold,
                      //                           fontSize: 16.0,
                      //                         ),
                      //                       ),
                      //                       SizedBox(height: 20),
                      //                       Row(
                      //                         children: [
                      //                           Expanded(
                      //                             flex: 2,
                      //                             child: Text(
                      //                               'Customer ID',
                      //                               style:
                      //                                   TextStyle(fontSize: 14),
                      //                             ),
                      //                           ),
                      //                           Expanded(
                      //                             flex: 3,
                      //                             child: DropdownButtonFormField<
                      //                                 String>(
                      //                               hint: Text(
                      //                                   '-- Pilih Customer --'),
                      //                               value: _selectedOptionCust,
                      //                               onChanged:
                      //                                   (String? newValue) async {
                      //                                 setState(() {
                      //                                   _selectedOptionCust =
                      //                                       newValue;
                      //                                   // getDetailCust(
                      //                                   //     _selectedOptionCust!);
                      //                                   customers_controller
                      //                                           .text =
                      //                                       _selectedOptionCust!;
                      //                                 });

                      //                                 await getDetailCust(
                      //                                     _selectedOptionCust!);
                      //                                 setState(() {});

                      //                                 // getDetailCust(
                      //                                 //         _selectedOptionCust!)
                      //                                 //     .then((_) {
                      //                                 //   setState(() {});
                      //                                 // });
                      //                               },
                      //                               items: _items.map<
                      //                                       DropdownMenuItem<
                      //                                           String>>(
                      //                                   (String value) {
                      //                                 return DropdownMenuItem<
                      //                                     String>(
                      //                                   value: value,
                      //                                   child: Text(
                      //                                       value.replaceAll(
                      //                                           '/', ' ')),
                      //                                 );
                      //                               }).toList(),
                      //                             ),
                      //                           ),
                      //                         ],
                      //                       ),
                      //                       SizedBox(height: 20),
                      //                       Row(
                      //                         children: [
                      //                           Expanded(
                      //                             flex: 2,
                      //                             child: Text(
                      //                               'Customer Name',
                      //                               style:
                      //                                   TextStyle(fontSize: 14),
                      //                             ),
                      //                           ),
                      //                           Expanded(
                      //                             flex: 3,
                      //                             child: Container(
                      //                               height: 50,
                      //                               child: TextFormField(
                      //                                 decoration: InputDecoration(
                      //                                   filled: true,
                      //                                   fillColor:
                      //                                       Colors.grey[300],
                      //                                   border:
                      //                                       OutlineInputBorder(),
                      //                                 ),
                      //                                 initialValue: cust_name,
                      //                                 readOnly: true,
                      //                               ),
                      //                             ),
                      //                           ),
                      //                         ],
                      //                       ),
                      //                       SizedBox(height: 10),
                      //                       Row(
                      //                         children: [
                      //                           Expanded(
                      //                             flex: 2,
                      //                             child: Text(
                      //                               'Address',
                      //                               style:
                      //                                   TextStyle(fontSize: 14),
                      //                             ),
                      //                           ),
                      //                           Expanded(
                      //                             flex: 3,
                      //                             child: Container(
                      //                               height: 50,
                      //                               child: TextFormField(
                      //                                 decoration: InputDecoration(
                      //                                   filled: true,
                      //                                   fillColor:
                      //                                       Colors.grey[300],
                      //                                   border:
                      //                                       OutlineInputBorder(),
                      //                                 ),
                      //                                 initialValue: cust_address,
                      //                                 readOnly: true,
                      //                               ),
                      //                             ),
                      //                           ),
                      //                         ],
                      //                       ),
                      //                       SizedBox(height: 10),
                      //                       Row(
                      //                         children: [
                      //                           Expanded(
                      //                             flex: 2,
                      //                             child: Text(
                      //                               'Contact Number',
                      //                               style:
                      //                                   TextStyle(fontSize: 14),
                      //                             ),
                      //                           ),
                      //                           Expanded(
                      //                             flex: 3,
                      //                             child: Container(
                      //                               height: 50,
                      //                               child: TextFormField(
                      //                                 decoration: InputDecoration(
                      //                                   filled: true,
                      //                                   fillColor:
                      //                                       Colors.grey[300],
                      //                                   border:
                      //                                       OutlineInputBorder(),
                      //                                 ),
                      //                                 initialValue:
                      //                                     cust_contact_number,
                      //                                 readOnly: true,
                      //                               ),
                      //                             ),
                      //                           ),
                      //                         ],
                      //                       ),
                      //                       SizedBox(height: 10),
                      //                       Row(
                      //                         children: [
                      //                           Expanded(
                      //                             flex: 2,
                      //                             child: Text(
                      //                               'Salesman',
                      //                               style:
                      //                                   TextStyle(fontSize: 14),
                      //                             ),
                      //                           ),
                      //                           Expanded(
                      //                             flex: 3,
                      //                             child: Container(
                      //                               height: 50,
                      //                               child: TextFormField(
                      //                                 decoration: InputDecoration(
                      //                                   filled: true,
                      //                                   fillColor:
                      //                                       Colors.grey[300],
                      //                                   border:
                      //                                       OutlineInputBorder(),
                      //                                 ),
                      //                                 initialValue: cust_salesman,
                      //                                 readOnly: true,
                      //                               ),
                      //                             ),
                      //                           ),
                      //                         ],
                      //                       ),
                      //                       SizedBox(height: 10),
                      //                       Row(
                      //                         children: [
                      //                           Expanded(
                      //                             flex: 2,
                      //                             child: Text(
                      //                               'Prefered Expedition',
                      //                               style:
                      //                                   TextStyle(fontSize: 14),
                      //                             ),
                      //                           ),
                      //                           Expanded(
                      //                             flex: 3,
                      //                             child: Container(
                      //                               height: 50,
                      //                               child: TextFormField(
                      //                                 decoration: InputDecoration(
                      //                                   filled: true,
                      //                                   fillColor:
                      //                                       Colors.grey[300],
                      //                                   border:
                      //                                       OutlineInputBorder(),
                      //                                 ),
                      //                                 initialValue:
                      //                                     cust_prefered_exp,
                      //                                 readOnly: true,
                      //                               ),
                      //                             ),
                      //                           ),
                      //                         ],
                      //                       ),
                      //                       SizedBox(height: 50),
                      //                       Align(
                      //                         alignment: Alignment.bottomRight,
                      //                         child: ElevatedButton(
                      //                           onPressed: () {
                      //                             // Logika untuk menyimpan data
                      //                             Navigator.of(context).pop();
                      //                           },
                      //                           child: Text('Save'),
                      //                         ),
                      //                       ),
                      //                     ],
                      //                   ),
                      //                 ),
                      //               ),
                      //             ),
                      //           );
                      //         });
                      //       },
                      //     );
                      //   },
                      // ),
                      // child: DropdownButtonFormField<String>(
                      //   hint: Text('-- Pilih Customer --'),
                      //   value: _selectedOptionCust,
                      //   onChanged: (String? newValue) async {
                      //     setState(() {
                      //       _selectedOptionCust = newValue;
                      //       // getDetailCust(
                      //       //     _selectedOptionCust!);
                      //       customers_controller.text = _selectedOptionCust!;
                      //     });
                      //     // await getDetailCust(_selectedOptionCust!);
                      //     // setState(() {});
                      //   },
                      //   items:
                      //       _items.map<DropdownMenuItem<String>>((String value) {
                      //     return DropdownMenuItem<String>(
                      //       value: value,
                      //       child: Text(value.replaceAll('/', ' ')),
                      //     );
                      //   }).toList(),
                      // ),
                      child: SearchField<String>(
                        hint: 'Select Customer',
                        controller: _customerController,
                        suggestions: suggestions,
                        onSuggestionTap: (suggestion) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                                content:
                                    Text('Selected: ${suggestion.searchKey}')),
                          );
                        },
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return "Customer tidak boleh kosong";
                          }
                        },
                      )),
                  Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Row(
                      children: [
                        Expanded(
                          child: TextFormField(
                            focusNode: _textFieldFocusNode,
                            controller: scan_barang_po,
                            onChanged: _onTextChanged,
                            keyboardType: TextInputType.number,
                            decoration: InputDecoration(
                              suffixIcon: scan_barang_po.text.isNotEmpty
                            ? IconButton(
                                icon: Icon(Icons.clear),
                                onPressed: () {
                                  // Membersihkan teks di TextFormField
                                  scan_barang_po.clear();

                                  setState(() {
                                    code = "";
                                    // scan_zebra.text = "";
                                  });
                                },
                              )
                            : null,
                                filled: true,
                                // fillColor: Colors.yellow,
                                hintText: 'Tap & Scan Disini!',
                                border: OutlineInputBorder(
                                  borderRadius:
                                      BorderRadius.all(Radius.circular(10.0)),
                                )),
                          ),
                        ),
                        SizedBox(
                            width:
                                10), // Menambahkan jarak antara TextFormField dan Button
                        ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.yellow,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            padding: EdgeInsets.symmetric(
                                horizontal: 24.0, vertical: 12.0),
                          ),
                          onPressed: () {
                            scanbarcode();
                          },
                          icon: Icon(Icons.qr_code_scanner),
                          label: Text('Scan'),
                        ),
                      ],
                    ),
                  ),
                  ...data.map((item) {
                    print("hasil loop : ");
                    print(item);
                    // qty_order.text = item['qty_order'].toString();
                    // qty_order_input.text = item['qty_order'].toString();
                    double price = double.parse(item['price'].toString());
                    double total_price =
                        double.parse(item['qty_order'].toString()) *
                            double.parse(item['price'].toString());
                    return Padding(
                      padding: const EdgeInsets.all(2.0),
                      child: Container(
                        width: screenSize.width * 1,
                        child: Card(
                          color: Colors.white,
                          child: Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    children: [
                                      Text(item['sku'],
                                          style: TextStyle(fontSize: 11.0)),
                                      const SizedBox(
                                        height: 5.0,
                                      ),
                                      Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Text(
                                            "Available : " +
                                                item['qty_available'].toString(),
                                            style: TextStyle(
                                                fontSize: 10.0,
                                                fontWeight: FontWeight.bold),
                                          ),
                                          IconButton(
                                            icon: Icon(Icons.remove, size: 14),
                                            onPressed: () {
                                              double qty_remove = double.parse(
                                                  item['qty_order'].toString());
                                              setState(() {
                                                qty_remove--;
                                                // qtyOrderControllers[item['id']]
                                                //     ?.text = qty_remove.toString();
                                                qtyOrderControllers[item['id']] =
                                                    TextEditingController(
                                                        text:
                                                            qty_remove.toString());
                                
                                                if (double.parse(
                                                        qty_remove.toString()) <
                                                    0) {
                                                  _showAlertDialog('Info',
                                                      'Qty tidak boleh kurang dari 0!');
                                                  qtyOrderControllers[item['id']] =
                                                      TextEditingController(
                                                          text: "0");
                                                } else {
                                                  _updateData(
                                                      item['id'],
                                                      double.parse(
                                                          qty_remove.toString()));
                                                }
                                              });
                                            },
                                          ),
                                          Container(
                                            width: 50,
                                            child: TextFormField(
                                              controller:
                                                  qtyOrderControllers[item['id']],
                                              // initialValue:
                                              //     item['qty_order'].toString(),
                                              keyboardType: TextInputType.number,
                                              decoration: InputDecoration(
                                                contentPadding:
                                                    EdgeInsets.symmetric(
                                                        horizontal: 8.0),
                                                border: OutlineInputBorder(),
                                                // isDense: true,
                                              ),
                                              onChanged: (value) {
                                                setState(() {
                                                  if (value == "") {
                                                    value = "0";
                                                  }
                                                  if (double.parse(value) >
                                                      double.parse(
                                                          item['qty_available'])) {
                                                    _showAlertDialog('Info',
                                                        'Qty melebihi yang tersedia');
                                                    value = "0";
                                                  } else {
                                                    _updateData(item['id'],
                                                        double.parse(value));
                                                  }
                                                });
                                              },
                                            ),
                                          ),
                                          IconButton(
                                            icon: Icon(Icons.add, size: 14),
                                            onPressed: () {
                                              double qty_add = double.parse(
                                                  item['qty_order'].toString());
                                              setState(() {
                                                qty_add++;
                                                // qtyOrderControllers[
                                                //         item['id']] =
                                                //     TextEditingController(
                                                //         text: qty_add.toString());
                                                // qtyOrderControllers[item['id']]
                                                //     ?.text = "ASU";
                                                qtyOrderControllers[item['id']] =
                                                    TextEditingController(
                                                        text: qty_add.toString());
                                
                                                if (double.parse(
                                                        qty_add.toString()) >
                                                    double.parse(
                                                        item['qty_available'])) {
                                                  _showAlertDialog('Info',
                                                      'Qty melebihi yang tersedia');
                                                  qtyOrderControllers[item['id']] =
                                                      TextEditingController(
                                                          text:
                                                              item['qty_available']
                                                                  .toString());
                                                } else {
                                                  _updateData(
                                                      item['id'],
                                                      double.parse(
                                                          qty_add.toString()));
                                                }
                                              });
                                            },
                                          ),
                                          // Text(
                                          //   "Available : " +
                                          //       item['qty_available'].toString(),
                                          //   style: TextStyle(fontSize: 10.0),
                                          // ),
                                          const SizedBox(
                                            width: 10.0,
                                          ),
                                          Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.center,
                                            children: [
                                              Text(
                                                NumberFormat.decimalPattern('id')
                                                    .format(total_price),
                                                style: TextStyle(
                                                    fontSize: 10.0,
                                                    fontWeight: FontWeight.bold),
                                              ),
                                            ],
                                          ),
                                          Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.center,
                                            children: [
                                              IconButton(
                                                color: Colors.red,
                                                icon: Icon(Icons.highlight_remove,
                                                    size: 16),
                                                onPressed: () {
                                                  setState(() {
                                                    _deleteDataPoSku(item['id']);
                                                    // item['qty_order']++;
                                                    // item['totalPrice'] = item[
                                                    //         'qtyOrder'] *
                                                    //     50.0; // Contoh harga per unit
                                                  });
                                                },
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                  // child: Text(
                                  //   "PIYAMA PANJANG PUTIH-785 DORAEMON KOTAK SALUR-S-M-L",
                                  //   style: TextStyle(fontSize: 11.0),
                                  // ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                  // Padding(
                  //   padding: const EdgeInsets.all(8.0),
                  //   child: Table(
                  //     border: TableBorder.all(),
                  //     columnWidths: const <int, TableColumnWidth>{
                  //       0: FixedColumnWidth(100.0),
                  //       1: FlexColumnWidth(2),
                  //       2: FlexColumnWidth(),
                  //     },
                  //     children: [
                  //       TableRow(
                  //         // decoration: BoxDecoration(color: Colors.grey[200]),
                  //         decoration: BoxDecoration(color: Colors.blue[300]),
                  //         children: [
                  //           TableCell(
                  //             child: Padding(
                  //               padding: const EdgeInsets.all(8.0),
                  //               child: Text('SKU'),
                  //             ),
                  //           ),
                  //           TableCell(
                  //             child: Padding(
                  //               padding: const EdgeInsets.all(8.0),
                  //               child: Text('Qty'),
                  //             ),
                  //           ),
                  //           TableCell(
                  //             child: Padding(
                  //               padding: const EdgeInsets.all(8.0),
                  //               child: Text('Total'),
                  //             ),
                  //           ),
                  //         ],
                  //       ),
                  //       ...data.map((item) {
                  //         print(item);
                  //         // qty_order.text = item['qty_order'].toString();
                  //         // qty_order_input.text = item['qty_order'].toString();
                  //         double price = double.parse(item['price'].toString());
                  //         double total_price =
                  //             double.parse(item['qty_order'].toString()) *
                  //                 double.parse(item['price'].toString());
                  //         // subtotal += total_price;
                  //         // total_qty += double.parse(item['qty_order'].toString());
                  //         return TableRow(
                  //           children: [
                  //             TableCell(
                  //               child: Padding(
                  //                 padding: const EdgeInsets.all(8.0),
                  //                 child: Text(item['sku']),
                  //               ),
                  //             ),
                  //             TableCell(
                  //               child: Padding(
                  //                 padding: const EdgeInsets.all(8.0),
                  //                 child: Column(
                  //                   children: [
                  //                     const SizedBox(
                  //                       height: 5.0,
                  //                     ),
                  //                     Text("Available : " +
                  //                         item['qty_available'].toString()),
                  //                     const SizedBox(
                  //                       height: 10.0,
                  //                     ),
                  //                     Row(
                  //                       mainAxisSize: MainAxisSize.min,
                  //                       children: [
                  //                         IconButton(
                  //                           icon: Icon(Icons.remove, size: 16),
                  //                           onPressed: () {
                  //                             double qty_add = double.parse(
                  //                                 item['qty_order'].toString());
                  //                             setState(() {
                  //                               qty_add--;
                  //                               qtyOrderControllers[item['id']]
                  //                                   ?.text = qty_add.toString();

                  //                               if (double.parse(
                  //                                       qty_add.toString()) <
                  //                                   0) {
                  //                                 _showAlertDialog('Info',
                  //                                     'Qty tidak boleh kurang dari 0!');
                  //                               } else {
                  //                                 _updateData(
                  //                                     item['id'],
                  //                                     double.parse(
                  //                                         qty_add.toString()));
                  //                               }
                  //                             });
                  //                           },
                  //                         ),
                  //                         Container(
                  //                           width: 50,
                  //                           child: TextFormField(
                  //                             controller: qtyOrderControllers[
                  //                                 item['id']],
                  //                             initialValue:
                  //                                 item['qty_order'].toString(),
                  //                             keyboardType:
                  //                                 TextInputType.number,
                  //                             decoration: InputDecoration(
                  //                               contentPadding:
                  //                                   EdgeInsets.symmetric(
                  //                                       horizontal: 8.0),
                  //                               border: OutlineInputBorder(),
                  //                               // isDense: true,
                  //                             ),
                  //                             onChanged: (value) {
                  //                               setState(() {
                  //                                 if (value == "") {
                  //                                   value = "0";
                  //                                 }
                  //                                 if (double.parse(value) >
                  //                                     double.parse(item[
                  //                                         'qty_available'])) {
                  //                                   _showAlertDialog('Info',
                  //                                       'Qty melebihi yang tersedia');
                  //                                   value = "0";
                  //                                 } else {
                  //                                   _updateData(item['id'],
                  //                                       double.parse(value));
                  //                                 }
                  //                               });
                  //                             },
                  //                           ),
                  //                         ),
                  //                         IconButton(
                  //                           icon: Icon(Icons.add, size: 16),
                  //                           onPressed: () {
                  //                             double qty_add = double.parse(
                  //                                 item['qty_order'].toString());
                  //                             setState(() {
                  //                               qty_add++;
                  //                               // qtyOrderControllers[
                  //                               //         item['id']] =
                  //                               //     TextEditingController(
                  //                               //         text: qty_add.toString());
                  //                               qtyOrderControllers[item['id']]
                  //                                   ?.text = qty_add.toString();

                  //                               if (double.parse(
                  //                                       qty_add.toString()) >
                  //                                   double.parse(item[
                  //                                       'qty_available'])) {
                  //                                 _showAlertDialog('Info',
                  //                                     'Qty melebihi yang tersedia');
                  //                               } else {
                  //                                 _updateData(
                  //                                     item['id'],
                  //                                     double.parse(
                  //                                         qty_add.toString()));
                  //                               }
                  //                             });
                  //                           },
                  //                         ),
                  //                       ],
                  //                     ),
                  //                     const SizedBox(
                  //                       height: 10.0,
                  //                     ),
                  //                     Text("Price : " +
                  //                         NumberFormat.decimalPattern('id')
                  //                             .format(price)),
                  //                   ],
                  //                 ),
                  //               ),
                  //             ),
                  //             TableCell(
                  //               child: Padding(
                  //                   padding: const EdgeInsets.all(8.0),
                  //                   child: Column(
                  //                     children: [
                  //                       // Row(
                  //                       //   mainAxisAlignment:
                  //                       //       MainAxisAlignment.center,
                  //                       //   children: [
                  //                       //     const SizedBox(
                  //                       //       height: 50.0,
                  //                       //     ),
                  //                       //     Text("Price : Rp." +
                  //                       //         item['price'].toString()),
                  //                       //   ],
                  //                       // ),
                  //                       const SizedBox(
                  //                         height: 40.0,
                  //                       ),
                  //                       Row(
                  //                         mainAxisAlignment:
                  //                             MainAxisAlignment.center,
                  //                         children: [
                  //                           Text(NumberFormat.decimalPattern(
                  //                                   'id')
                  //                               .format(total_price)),
                  //                         ],
                  //                       ),
                  //                       Row(
                  //                         mainAxisAlignment:
                  //                             MainAxisAlignment.center,
                  //                         children: [
                  //                           IconButton(
                  //                             color: Colors.red,
                  //                             icon: Icon(Icons.highlight_remove,
                  //                                 size: 16),
                  //                             onPressed: () {
                  //                               setState(() {
                  //                                 _deleteDataPoSku(item['id']);
                  //                                 // item['qty_order']++;
                  //                                 // item['totalPrice'] = item[
                  //                                 //         'qtyOrder'] *
                  //                                 //     50.0; // Contoh harga per unit
                  //                               });
                  //                             },
                  //                           ),
                  //                         ],
                  //                       ),
                  //                     ],
                  //                   )),
                  //             ),
                  //           ],
                  //         );
                  //       }).toList(),
                  //     ],
                  //   ),
                  // ),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      minimumSize: Size(150, 40),
                    ),
                    onPressed: _navigateToAdditionalDetails,
                    child: Text(
                      "NEXT",
                      style: TextStyle(color: Colors.white),
                    ),
                  ),
                  // Stack(
                  //   children: <Widget>[
                  //     Align(
                  //       alignment: Alignment.bottomRight,
                  //       child: Padding(
                  //         padding: const EdgeInsets.all(8.0),
                  //         child: ElevatedButton(
                  //           style: ElevatedButton.styleFrom(
                  //             backgroundColor: Colors.blueGrey,
                  //             shape: RoundedRectangleBorder(
                  //               borderRadius: BorderRadius.circular(12),
                  //             ),
                  //             minimumSize: Size(150, 40),
                  //           ),
                  //           onPressed: () => showDialog(
                  //             context: context,
                  //             builder: (BuildContext context) {
                  //               return AlertDialog(
                  //                 title: Text("Add Diskon"),
                  //                 content: Row(
                  //                   crossAxisAlignment: CrossAxisAlignment
                  //                       .start, // Align items at the top
                  //                   children: [
                  //                     Expanded(
                  //                       flex: 2,
                  //                       child: TextFormField(
                  //                         controller:
                  //                             _discountPercentController,
                  //                         keyboardType: TextInputType.number,
                  //                         decoration: InputDecoration(
                  //                           labelText: 'Disc (%)',
                  //                           border: OutlineInputBorder(),
                  //                         ),
                  //                         onChanged: (value) {
                  //                           setState(() {
                  //                             if (value == "") {
                  //                               value = "0";
                  //                             }
                  //                             // discountPercent = double.tryParse(value) ?? 0;
                  //                             double percentDiscount =
                  //                                 (int.parse(value) / 100) *
                  //                                     subtotal;
                  //                             grandTotal =
                  //                                 totalPrice - percentDiscount;
                  //                             if (grandTotal < 0) {
                  //                               grandTotal = 0;
                  //                             }
                  //                             // discount = double.parse(value);
                  //                           });
                  //                         },
                  //                       ),
                  //                     ),
                  //                     SizedBox(
                  //                         width:
                  //                             16), // Space between dropdown and text field
                  //                     Expanded(
                  //                       flex: 3,
                  //                       child: TextFormField(
                  //                         controller: _discountAmountController,
                  //                         keyboardType: TextInputType.number,
                  //                         decoration: InputDecoration(
                  //                           labelText: 'Disc (Rp.)',
                  //                           border: OutlineInputBorder(),
                  //                         ),
                  //                         onChanged: (value) {
                  //                           setState(() {
                  //                             if (value == "") {
                  //                               value = "0";
                  //                             }
                  //                             grandTotal = totalPrice -
                  //                                 double.parse(value);
                  //                             if (grandTotal < 0) {
                  //                               grandTotal = 0;
                  //                             }
                  //                             discount = double.parse(value);
                  //                           });
                  //                         },
                  //                       ),
                  //                     ),
                  //                   ],
                  //                 ),
                  //                 actions: <Widget>[
                  //                   TextButton(
                  //                     onPressed: () {
                  //                       Navigator.of(context).pop();
                  //                     },
                  //                     child: Text('Save'),
                  //                   ),
                  //                 ],
                  //               );
                  //             },
                  //           ),
                  //           child: Text(
                  //             "ADD DISKON",
                  //             style: TextStyle(color: Colors.white),
                  //           ),
                  //         ),
                  //       ),
                  //     ),
                  //   ],
                  // ),
                  // const SizedBox(
                  //   height: 10.0,
                  // ),
                  // Padding(
                  //   padding: const EdgeInsets.all(8.0),
                  //   child: Row(
                  //     crossAxisAlignment:
                  //         CrossAxisAlignment.start, // Align items at the top
                  //     children: [
                  //       Expanded(
                  //         flex: 2,
                  //         child: TextFormField(
                  //           controller: _discountPercentController,
                  //           keyboardType: TextInputType.number,
                  //           decoration: InputDecoration(
                  //             labelText: 'Disc (%)',
                  //             border: OutlineInputBorder(),
                  //           ),
                  //           onChanged: (value) {
                  //             setState(() {
                  //               if (value == "") {
                  //                 value = "0";
                  //               }
                  //               // discountPercent = double.tryParse(value) ?? 0;
                  //               double percentDiscount =
                  //                   (int.parse(value) / 100) * subtotal;
                  //               grandTotal = totalPrice - percentDiscount;
                  //               if (grandTotal < 0) {
                  //                 grandTotal = 0;
                  //               }
                  //               // discount = double.parse(value);
                  //             });
                  //           },
                  //         ),
                  //       ),
                  //       SizedBox(
                  //           width: 16), // Space between dropdown and text field
                  //       Expanded(
                  //         flex: 3,
                  //         child: TextFormField(
                  //           controller: _discountAmountController,
                  //           keyboardType: TextInputType.number,
                  //           decoration: InputDecoration(
                  //             labelText: 'Disc (Rp.)',
                  //             border: OutlineInputBorder(),
                  //           ),
                  //           onChanged: (value) {
                  //             setState(() {
                  //               if (value == "") {
                  //                 value = "0";
                  //               }
                  //               grandTotal = totalPrice - double.parse(value);
                  //               if (grandTotal < 0) {
                  //                 grandTotal = 0;
                  //               }
                  //               discount = double.parse(value);
                  //             });
                  //           },
                  //         ),
                  //       ),
                  //     ],
                  //   ),
                  // ),
                  // Padding(
                  //   padding: const EdgeInsets.all(8.0),
                  //   child: Column(
                  //     children: [
                  //       Row(
                  //         children: [
                  //           Text(
                  //             "Total Qty : $totalQtyOrder Lusin",
                  //             style: TextStyle(
                  //                 fontSize: 20.0, fontWeight: FontWeight.bold),
                  //           ),
                  //         ],
                  //       ),
                  //       Row(
                  //         children: [
                  //           Text(
                  //             "Sub-Total : Rp." +
                  //                 NumberFormat.decimalPattern('id')
                  //                     .format(totalPrice),
                  //             style: TextStyle(
                  //                 fontSize: 20.0, fontWeight: FontWeight.bold),
                  //           ),
                  //         ],
                  //       ),
                  //       Row(
                  //         children: [
                  //           Text(
                  //             "Discount : Rp." +
                  //                 NumberFormat.decimalPattern('id')
                  //                     .format((discount)),
                  //             style: TextStyle(
                  //                 fontSize: 20.0, fontWeight: FontWeight.bold),
                  //           ),
                  //         ],
                  //       ),
                  //       Row(
                  //         children: [
                  //           Text(
                  //             "Grand Total : Rp." +
                  //                 NumberFormat.decimalPattern('id')
                  //                     .format((grandTotal)),
                  //             style: TextStyle(
                  //                 fontSize: 20.0, fontWeight: FontWeight.bold),
                  //           ),
                  //         ],
                  //       ),
                  //     ],
                  //   ),
                  // ),
                  // const SizedBox(
                  //   height: 10.0,
                  // ),
                  // Padding(
                  //   padding: const EdgeInsets.all(8.0),
                  //   child: Row(
                  //     crossAxisAlignment:
                  //         CrossAxisAlignment.start, // Align items at the top
                  //     children: [
                  //       Expanded(
                  //         flex: 2,
                  //         child: DropdownButtonFormField<String>(
                  //           value: _selectedOptionPayment,
                  //           decoration: InputDecoration(
                  //             labelText: 'Payment',
                  //             border: OutlineInputBorder(),
                  //           ),
                  //           items:
                  //               <String>['Cash', 'Kredit'].map((String value) {
                  //             return DropdownMenuItem<String>(
                  //               value: value,
                  //               child: Text(value),
                  //             );
                  //           }).toList(),
                  //           onChanged: (String? newValue) {
                  //             setState(() {
                  //               _selectedOptionPayment = newValue!;
                  //             });
                  //           },
                  //         ),
                  //       ),
                  //       SizedBox(
                  //           width: 16), // Space between dropdown and text field
                  //       Expanded(
                  //         flex: 3,
                  //         child: TextFormField(
                  //           controller: _paymentController,
                  //           keyboardType: TextInputType.number,
                  //           decoration: InputDecoration(
                  //             labelText: 'Enter Amount',
                  //             border: OutlineInputBorder(),
                  //           ),
                  //         ),
                  //       ),
                  //     ],
                  //   ),
                  // ),
                  // const SizedBox(
                  //   height: 20.0,
                  // ),
                  // ElevatedButton(
                  //   style: ElevatedButton.styleFrom(
                  //     backgroundColor: Colors.green,
                  //     shape: RoundedRectangleBorder(
                  //       borderRadius: BorderRadius.circular(12),
                  //     ),
                  //     minimumSize: Size(200, 40),
                  //   ),
                  //   onPressed: () => _loadData(),
                  //   child: Text(
                  //     "NEXT",
                  //     style: TextStyle(color: Colors.white),
                  //   ),
                  // ),
                  // ElevatedButton(
                  //   style: ElevatedButton.styleFrom(
                  //     backgroundColor: Colors.green,
                  //     shape: RoundedRectangleBorder(
                  //       borderRadius: BorderRadius.circular(12),
                  //     ),
                  //     minimumSize: Size(200, 40),
                  //   ),
                  //   onPressed: () => _loadData(),
                  //   child: Text(
                  //     "LOAD DATA (TESTING)",
                  //     style: TextStyle(color: Colors.white),
                  //   ),
                  // ),
                  // ElevatedButton(
                  //   style: ElevatedButton.styleFrom(
                  //     backgroundColor: Colors.red,
                  //     shape: RoundedRectangleBorder(
                  //       borderRadius: BorderRadius.circular(12),
                  //     ),
                  //     minimumSize: Size(200, 40),
                  //   ),
                  //   onPressed: () => _deleteData(_id_user),
                  //   child: Text(
                  //     "HAPUS DATA (TESTING)",
                  //     style: TextStyle(color: Colors.white),
                  //   ),
                  // ),
                  // ElevatedButton(
                  //   style: ElevatedButton.styleFrom(
                  //     backgroundColor: Colors.blue,
                  //     shape: RoundedRectangleBorder(
                  //       borderRadius: BorderRadius.circular(12),
                  //     ),
                  //     minimumSize: Size(200, 40),
                  //   ),
                  //   onPressed: () {
                  //     // if (formKey.currentState!.validate()) {
                  //     _addPurchaseOrder().then((value) {
                  //       if (value) {
                  //         final snackBar = SnackBar(
                  //           content:
                  //               Text('Sukses, Purchase Order berhasil dibuat!'),
                  //           action: SnackBarAction(
                  //             label: 'Kembali',
                  //             onPressed: () {
                  //               // Tindakan untuk kembali ke screen sebelumnya
                  //               // Navigator.pop(context);
                  //               Navigator.pushReplacementNamed(
                  //                   context, "/po_direct");
                  //               setState(() {});
                  //             },
                  //           ),
                  //         );
                  //         ScaffoldMessenger.of(context).showSnackBar(snackBar);
                  //       }
                  //     });
                  //     // }
                  //   },
                  //   child: _isButtonDisabled
                  //       ? CircularProgressIndicator(
                  //           color: Colors.white) // Menampilkan indikator proses
                  //       : Text(
                  //           'SAVE PO',
                  //           style: TextStyle(color: Colors.white),
                  //         ),
                  // )
                ],
              ),
            ],
          ),
        )),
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

  // String _textFieldValue = '';

  TextEditingController customers_controller = TextEditingController();
  TextEditingController id_customer = TextEditingController();
  TextEditingController qty_order_input = TextEditingController();
  TextEditingController _paymentController = TextEditingController();

  String? _selectedOptionPayment;

  // List<Map<String, dynamic>> _allData = [];
  // List<Map<String, dynamic>> _filteredData = [];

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

  // Daftar pilihan untuk dropdown
  final List<int> _values = [0, 30, 60, 90];

  Future<void> _loadUserData() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    setState(() {
      _id_user = prefs.getString('id_user')!;
      _id_gudang = prefs.getString('id_gudang')!;
      // _grup = prefs.getString('grup');
    });
  }

  late Future<List<String>> _data;
  List<String> _allItems = [];
  List<String> _filteredItems = [];
  final TextEditingController _customerController = TextEditingController();

  @override
  void initState() {
    // TODO: implement initState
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
    // Add listener to the search controller to filter items based on input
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
    // if(code == ambil_code){
    //   _showAlertDialog('Info', 'Barang ditemukan!');
    // }else{
    //   _showAlertDialog('Info', 'Barang tidak ditemukan!');
    // }

    setState(() {
      print("id_cust : " + id_cust);
      // code = id_cust;
      // scan_zebra.text = "";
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
        // await dbHelper.insertData(item);
        _loadData();
      } else {
        _showAlertDialog('Info', 'SKU ini sudah ada!');
        _loadData();
      }
    } catch (e) {
      print('Failed to fetch data: $e');
    }
  }

  // void _updateData(int id, double qty_order) async {
  //   await dbHelper.updateDataPo(table_po, id, {'qty_order': qty_order});
  //   _loadData();
  // }

  void _deleteData(String id) async {
    await dbHelper.deleteDataPo(table_po, id);
    _loadData();
  }

  // void _deleteDataPoSku(int id) async {
  //   await dbHelper.deleteDataPoSku(table_po, id);
  //   _loadData();
  // }

  Future scanbarcode() async {
    getcode = await FlutterBarcodeScanner.scanBarcode(
        "#009922", "CANCEL", true, ScanMode.DEFAULT);
    setState(() {
      code = getcode;
    });

    _fetchAndLoadData(code);

    // final uri = Uri.http(
    //     'hayami.id', '/apps/erp/api-hayami-dev/get_result_scan_po.php', {
    //   "code": code,
    // });
    // final response =
    //     await http.get(uri, headers: {"Access-Control-Allow-Origin": "*"});

    // if (response.statusCode == 200) {
    //   // final data = response.body;
    //   // print("data : " +data);
    //   List<dynamic> data = json.decode(response.body);
    //   setState(() {
    //     _allData = data.map((item) => item as Map<String, dynamic>).toList();
    //     _filteredData = _allData;
    //   });
    //   // setState(() {
    //   // });
    // }
  }

  Future getCustomer(String id_customer) async {
    print("id cust : " + id_customer);
    final uri = Uri.http(
        'hayami.id',
        '/apps/erp/api-hayami-dev/get_customer.php',
        {"id_customer": id_customer});
    final response =
        await http.get(uri, headers: {"Access-Control-Allow-Origin": "*"});

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      print(data);
      // final List<dynamic> data = json.decode(response.body);
      // setState(() {
      //   _customerOptions = data
      //       .map((e) => e['nm_customer'].toString())
      //       .toList(); // Adjust based on your API response
      // });
    } else {
      throw Exception('Failed to load customer data');
    }

    final result = json.decode(response.body);
    print(result);
  }

  Future<List<String>> _getCust() async {
    final response = await http.get(Uri.parse(
        'https://hayami.id/apps/erp/api-hayami-dev/get_customer.php'));

    if (response.statusCode == 200) {
      List<dynamic> data = json.decode(response.body);
      return data
          .map((item) => item['nm_customer'].toString())
          .toList(); // Misalnya 'name' adalah field yang diinginkan
      // List<dynamic> data = json.decode(response.body);
      // List<String> items =
      //     data.map((item) => item['nm_customer'].toString()).toList();

      // setState(() {
      //   _items = items;
      // });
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
        'hayami.id',
        '/apps/erp/api-hayami-dev/get_detail_customer.php',
        {"id_customer": id_customer});
    final response =
        await http.get(uri, headers: {"Access-Control-Allow-Origin": "*"});

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      print(data);
      // final List<dynamic> data = json.decode(response.body);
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
      _isButtonDisabled = true; // Menonaktifkan tombol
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
        'https://hayami.id/apps/erp/api-hayami-dev/add_purchase_order.php';
    final response = await http.post(Uri.parse(url),
        // body: {
        //   'id_cust': customers_controller.text,
        //   'total_qty': totalQtyOrder.toString(),
        //   'subtotal': totalPrice.toString(),
        //   'diskon': _discountAmountController.text,
        //   'total_harga': totalPrice.toString(),
        //   'payment': _selectedOptionPayment,
        //   // 'orders': orders,
        //   'dibuat_oleh': _id_user
        // }
        body: json.encode(data_post));
    if (response.statusCode == 200) {
      _deleteData(_id_user);
      print(response.body);
      setState(() {
        _isButtonDisabled = false; // Menonaktifkan tombol
      });
      return true;
    }

    return false;
    // return json.decode(response.body);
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
        _filteredItems = []; // Clear suggestions if input length is less than 3
      });
    }
  }

  void _showSnackbarAndRedirect(BuildContext context) {
    // Tampilkan Snackbar
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Sukses, Purchase Order berhasil dibuat!'),
        duration: Duration(seconds: 2), // Snackbar akan tampil selama 2 detik
      ),
    );

    // Tunggu selama 2 detik sebelum melakukan navigasi
    Future.delayed(Duration(seconds: 2), () {
      Navigator.pushReplacementNamed(context, "/po_direct");
    });
  }

  double discount = 0.00;
  @override
  Widget build(BuildContext context) {
    // double totalQtyOrder = getTotalQtyOrder();
    // double totalPrice = getTotalPrice();
    double totalQtyOrder =
        double.parse(widget.formData['total_qty'].toString());
    double totalPrice = double.parse(widget.formData['subtotal'].toString());

    // Ensure items are properly converted to SearchFieldListItem<String>
    final suggestions = _filteredItems
        .map((item) => SearchFieldListItem<String>(item))
        .toList();
    return Scaffold(
        appBar: AppBar(
          title: const Text("Summary"),
        ),
        body: SingleChildScrollView(
            child: Column(
          children: [
            // SizedBox(height: 20),
            // Column(
            //   children: [
            //     Text(
            //       "Purchase Order",
            //       style: TextStyle(fontSize: 20.0, fontWeight: FontWeight.bold),
            //     )
            //   ],
            // ),
            // SizedBox(height: 20),
            Form(
                key: formKey,
                child: Container(
                    child: Column(children: [
                  Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Row(
                      crossAxisAlignment:
                          CrossAxisAlignment.start, // Align items at the top
                      children: [
                        Expanded(
                          flex: 2,
                          child: TextFormField(
                            controller: _discountPercentController,
                            keyboardType: TextInputType.number,
                            decoration: InputDecoration(
                              labelText: 'Disc (%)',
                              border: OutlineInputBorder(),
                            ),
                            onChanged: (value) {
                              setState(() {
                                if (value == "") {
                                  value = "0";
                                }
                                // discountPercent = double.tryParse(value) ?? 0;
                                double percentDiscount =
                                    (int.parse(value) / 100) * totalPrice;
                                discount = percentDiscount;
                                grandTotal = totalPrice - percentDiscount;
                                if (grandTotal < 0) {
                                  grandTotal = 0;
                                }
                                // discount = double.parse(value);
                              });
                            },
                          ),
                        ),
                        SizedBox(
                            width: 16), // Space between dropdown and text field
                        Expanded(
                          flex: 3,
                          child: TextFormField(
                            controller: _discountAmountController,
                            keyboardType: TextInputType.number,
                            decoration: InputDecoration(
                              labelText: 'Disc (Rp.)',
                              border: OutlineInputBorder(),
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
                  ),
                  Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            Text(
                              "Total Qty : $totalQtyOrder Lusin",
                              style: TextStyle(
                                  fontSize: 20.0, fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                        Row(
                          children: [
                            Text(
                              "Sub-Total : Rp." +
                                  NumberFormat.decimalPattern('id')
                                      .format(totalPrice),
                              style: TextStyle(
                                  fontSize: 20.0, fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                        Row(
                          children: [
                            Text(
                              "Discount : Rp." +
                                  NumberFormat.decimalPattern('id')
                                      .format((discount)),
                              style: TextStyle(
                                  fontSize: 20.0, fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                        Row(
                          children: [
                            Text(
                              "Grand Total : Rp." +
                                  NumberFormat.decimalPattern('id')
                                      .format((grandTotal)),
                              style: TextStyle(
                                  fontSize: 20.0, fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(
                    height: 10.0,
                  ),
                  Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Row(
                      crossAxisAlignment:
                          CrossAxisAlignment.start, // Align items at the top
                      children: [
                        Expanded(
                          flex: 2,
                          child: DropdownButtonFormField<String>(
                            value: _selectedOptionPayment,
                            decoration: InputDecoration(
                              labelText: 'Payment',
                              border: OutlineInputBorder(),
                            ),
                            items:
                                <String>['Cash', 'Kredit'].map((String value) {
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
                        SizedBox(
                            width: 16), // Space between dropdown and text field
                        Expanded(
                            flex: 3,
                            // child: TextFormField(
                            //   controller: _paymentController,
                            //   keyboardType: TextInputType.number,
                            //   decoration: InputDecoration(
                            //     labelText: 'Enter Amount',
                            //     border: OutlineInputBorder(),
                            //   ),
                            // ),
                            child: DropdownButton<int>(
                              hint: Text("Durasi Top"),
                              value: _selectedOptionTop,
                              onChanged: (int? newValue) {
                                setState(() {
                                  _selectedOptionTop = newValue!;
                                });
                              },
                              items: _values
                                  .map<DropdownMenuItem<int>>((int value) {
                                return DropdownMenuItem<int>(
                                  value: value,
                                  child: Text(value.toString()),
                                );
                              }).toList(),
                            )),
                      ],
                    ),
                  ),
                  const SizedBox(
                    height: 20.0,
                  ),
                  // ElevatedButton(
                  //   style: ElevatedButton.styleFrom(
                  //     backgroundColor: Colors.green,
                  //     shape: RoundedRectangleBorder(
                  //       borderRadius: BorderRadius.circular(12),
                  //     ),
                  //     minimumSize: Size(200, 40),
                  //   ),
                  //   onPressed: () => _loadData(),
                  //   child: Text(
                  //     "NEXT",
                  //     style: TextStyle(color: Colors.white),
                  //   ),
                  // ),
                  // ElevatedButton(
                  //   style: ElevatedButton.styleFrom(
                  //     backgroundColor: Colors.green,
                  //     shape: RoundedRectangleBorder(
                  //       borderRadius: BorderRadius.circular(12),
                  //     ),
                  //     minimumSize: Size(200, 40),
                  //   ),
                  //   onPressed: () => _loadData(),
                  //   child: Text(
                  //     "LOAD DATA (TESTING)",
                  //     style: TextStyle(color: Colors.white),
                  //   ),
                  // ),
                  // ElevatedButton(
                  //   style: ElevatedButton.styleFrom(
                  //     backgroundColor: Colors.red,
                  //     shape: RoundedRectangleBorder(
                  //       borderRadius: BorderRadius.circular(12),
                  //     ),
                  //     minimumSize: Size(200, 40),
                  //   ),
                  //   onPressed: () => _deleteData(_id_user),
                  //   child: Text(
                  //     "HAPUS DATA (TESTING)",
                  //     style: TextStyle(color: Colors.white),
                  //   ),
                  // ),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      minimumSize: Size(200, 40),
                    ),
                    onPressed: () {
                      // if (formKey.currentState!.validate()) {
                      _addPurchaseOrder().then((value) {
                        if (value) {
                          _showSnackbarAndRedirect(context);
                          // final snackBar = SnackBar(
                          //   content:
                          //       Text('Sukses, Purchase Order berhasil dibuat!'),
                          //   action: SnackBarAction(
                          //     label: 'Kembali',
                          //     onPressed: () {
                          //       // Tindakan untuk kembali ke screen sebelumnya
                          //       // Navigator.pop(context);
                          //       Navigator.pushReplacementNamed(
                          //           context, "/po_direct");
                          //       setState(() {});
                          //     },
                          //   ),
                          // );
                          // ScaffoldMessenger.of(context).showSnackBar(snackBar);
                        }
                      });
                      // }
                    },
                    child: _isButtonDisabled
                        ? CircularProgressIndicator(
                            color: Colors.white) // Menampilkan indikator proses
                        : Text(
                            'SAVE PO',
                            style: TextStyle(color: Colors.white),
                          ),
                  ),
                ]))),
          ],
        )));
  }
}
