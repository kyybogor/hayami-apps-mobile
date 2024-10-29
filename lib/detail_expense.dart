import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';

class DetailExpense extends StatefulWidget {
  final Map ListData;
  const DetailExpense({Key? key, required this.ListData}) : super(key: key);

  @override
  State<DetailExpense> createState() => _DetailExpenseState();
}

class _DetailExpenseState extends State<DetailExpense> {
  final formkey = GlobalKey<FormState>();

  FocusNode? _textFieldFocusNode;

  bool _isButtonDisabled = false;

  List<String> _items = [];

  @override
  void initState() {
    getDriver();
    super.initState();
    _textFieldFocusNode = FocusNode();
    // Memfokuskan TextFormField saat inisialisasi
    WidgetsBinding.instance.addPostFrameCallback((_) {
      FocusScope.of(context).requestFocus(_textFieldFocusNode);
    });
    _fetchKendaraan();
  }

  Future<void> _fetchKendaraan() async {
    final response = await http.get(Uri.parse(
        'https://hayami.id/apps/erp/api-hayami-dev/get_kendaraan.php'));

    if (response.statusCode == 200) {
      List<dynamic> data = json.decode(response.body);
      List<String> items =
          data.map((item) => item['model'].toString()).toList();

      setState(() {
        _items = items;
      });
    } else {
      throw Exception('Failed to load data');
    }
  }

  TextEditingController mobil = TextEditingController();
  TextEditingController km_sekarang = TextEditingController();
  TextEditingController biaya = TextEditingController();
  TextEditingController pembayaran = TextEditingController();

  String result_update = "";

  File? _image;

  String? _selectedOptionMobil;
  String? _selectedOptionPembayaran;

  Future<void> _openCamera() async {
    final pickedFile =
        await ImagePicker().pickImage(source: ImageSource.camera);

    if (pickedFile != null) {
      setState(() {
        _image = File(pickedFile.path);
      });
    }
  }

  String id_supir = 'SP000001';

  String get_duit_kas = '';

  Future getDriver() async {
    final uri = Uri.http('hayami.id', '/apps/erp/api-hayami-dev/get_driver.php',
        {"id_supir": id_supir});
    final response =
        await http.get(uri, headers: {"Access-Control-Allow-Origin": "*"});

    final result = json.decode(response.body);

    setState(() {
      get_duit_kas = result['saldo_kas'];
    });
  }

  Future _insert() async {
    setState(() {
      _isButtonDisabled = true; // Menonaktifkan tombol
    });

    final uri =
        Uri.parse('https://hayami.id/apps/erp/api-hayami-dev/add_expense.php');

    var request = http.MultipartRequest('POST', uri);

    request.fields['id_supir'] = id_supir;
    request.fields['mobil'] = _selectedOptionMobil!;
    request.fields['km_sekarang'] = km_sekarang.text;
    request.fields['biaya'] = biaya.text;
    request.fields['pembayaran'] = _selectedOptionPembayaran!;
    request.fields['jenis_transaksi'] = 'bensin';

    var pic = await http.MultipartFile.fromPath("image", _image!.path);
    request.files.add(pic);
    var response = await request.send();

    if (response.statusCode == 200) {
      setState(() {
        _isButtonDisabled = false; // Menonaktifkan tombol
      });
      print('Image Uploaded');
      return true;
    } else {
      print('Image Not Uploaded');
    }

    return false;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Expense"),
      ),
      body: SingleChildScrollView(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(left: 16.0, top: 8.0),
              child: SizedBox(
                  child: Column(
                children: [Text("Mobil : ", style: TextStyle(fontSize: 14))],
              )),
            ),
            Padding(
              padding: const EdgeInsets.only(left: 16.0),
              child: SizedBox(
                  child: Column(
                children: [
                  Text("Location        : ", style: TextStyle(fontSize: 14)),
                ],
              )),
            ),
            Padding(
              padding: const EdgeInsets.only(left: 16.0),
              child: SizedBox(
                  child: Column(
                children: [
                  Text("Qty : ", style: TextStyle(fontSize: 14)),
                ],
              )),
            ),
          ],
        ),
        // child: Form(
        //     key: formkey,
        //     child: Container(
        //       padding: const EdgeInsets.all(16.0),
        //       child: Column(children: [
        //         const SizedBox(height: 16.0),
        //         TextFormField(
        //           controller: km_sekarang,
        //           decoration: const InputDecoration(
        //               labelText: "Mobil",
        //               border: OutlineInputBorder(
        //                 borderRadius: BorderRadius.all(Radius.circular(10.0)),
        //               )),
        //           // validator: (value) {
        //           //   if (value == null || value.isEmpty) {
        //           //     return "KM sekarang tidak boleh kosong";
        //           //   }
        //           // },
        //         ),
        //         const SizedBox(height: 16.0),
        //         TextFormField(
        //           controller: km_sekarang,
        //           decoration: const InputDecoration(
        //               labelText: "KM Sekarang",
        //               border: OutlineInputBorder(
        //                 borderRadius: BorderRadius.all(Radius.circular(10.0)),
        //               )),
        //           // validator: (value) {
        //           //   if (value == null || value.isEmpty) {
        //           //     return "KM sekarang tidak boleh kosong";
        //           //   }
        //           // },
        //         ),
        //         const SizedBox(height: 16.0),
        //         TextFormField(
        //           controller: biaya,
        //           decoration: const InputDecoration(
        //               labelText: "Biaya",
        //               border: OutlineInputBorder(
        //                 borderRadius: BorderRadius.all(Radius.circular(10.0)),
        //               )),
        //           // validator: (value) {
        //           //   if (value == null || value.isEmpty) {
        //           //     return "Biaya tidak boleh kosong";
        //           //   }
        //           // },
        //         ),
        //       ]),
        //     )),
      ),
    );
  }
}
