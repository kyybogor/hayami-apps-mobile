import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AddExpenseToll extends StatefulWidget {
  const AddExpenseToll({Key? key}) : super(key: key);

  @override
  State<AddExpenseToll> createState() => _AddExpenseTollState();
}

class _AddExpenseTollState extends State<AddExpenseToll> {
  final formkey = GlobalKey<FormState>();

  FocusNode? _textFieldFocusNode;

  bool _isButtonDisabled = false;

  String? _selectedOptionMobil;
  String? _selectedOptionPengiriman;

  TextEditingController biaya = TextEditingController();
  TextEditingController saldo_etoll_terakhir = TextEditingController();

  bool _hasUserEdited =
      false; // Flag to track if user has manually edited the text field

  List<String> _items = [];

  String? _id_user, _grup, _id_supir;

  Future<void> _loadUserData() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    setState(() {
      _id_supir = prefs.getString('id_supir');
      _id_user = prefs.getString('id_user');
      _grup = prefs.getString('grup');
    });
  }

  @override
  void initState() {
    getDriver();
    super.initState();
    _textFieldFocusNode = FocusNode();
    // Memfokuskan TextFormField saat inisialisasi
    WidgetsBinding.instance.addPostFrameCallback((_) {
      FocusScope.of(context).requestFocus(_textFieldFocusNode);
    });
    // biaya.addListener(_handleTextChange);
    _fetchKendaraan();
  }

  Future<void> _fetchKendaraan() async {
    final response = await http.get(Uri.parse(
        'https://hayami.id/apps/erp/api-hayami/get_kendaraan.php'));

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

  String code = "";
  String getcode = "";

  String result_barcode = "";
  String barcode_strip = "";
  String barcode_no_strip = "";

  String result_update = "";

  File? _image;

  final picker = ImagePicker();

  Future<void> _openCamera() async {
    final pickedFile =
        await ImagePicker().pickImage(source: ImageSource.camera);
    // final pickedFile = await picker.pickImage(source: ImageSource.gallery);

    if (pickedFile != null) {
      File? compressedImage = await _compressImage(File(pickedFile.path));
      setState(() {
        // _image = File(pickedFile.path);
        _image = compressedImage;
      });
    }
  }

  Future<File?> _compressImage(File file) async {
  final filePath = file.absolute.path;

  // Tentukan path output baru
  final lastIndex = filePath.lastIndexOf(RegExp(r'.jp'));
  final outPath;
  if (lastIndex != -1) {
    final splitted = filePath.substring(0, lastIndex);
    outPath = "${splitted}_out${filePath.substring(lastIndex)}";
  } else {
    // Jika tidak ditemukan ekstensi .jpg atau .jpeg
    outPath = "${filePath}_out.jpg";
  }

  // Kompres gambar
  final result = await FlutterImageCompress.compressAndGetFile(
    file.absolute.path,
    outPath,
    quality: 50,
  );

  // Ubah XFile? menjadi File? agar cocok dengan tipe pengembalian Future<File?>
  return result == null ? null : File(result.path);
}

  Future<String?> getIdSupir() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.getString('id_supir');
  }

  String id_supir = 'SP000001';

  String get_etoll = '';

  Future getDriver() async {
    String? idSupir = await getIdSupir();

    final uri = Uri.http('hayami.id/apps/erp', '/api-hayami/get_driver.php',
        {"id_supir": idSupir});
    final response =
        await http.get(uri, headers: {"Access-Control-Allow-Origin": "*"});

    final result = json.decode(response.body);

    setState(() {
      get_etoll = result['saldo_etoll'];
    });
  }

  Future _insert() async {
    setState(() {
      _isButtonDisabled = true; // Menonaktifkan tombol
    });

    String? idSupir = await getIdSupir();

    final uri =
        Uri.parse('https://hayami.id/apps/erp/api-hayami/add_expense.php');

    var request = http.MultipartRequest('POST', uri);

    request.fields['id_supir'] = idSupir!;
    request.fields['mobil'] = _selectedOptionMobil!;
    request.fields['biaya'] = biaya.text;
    request.fields['jenis_pengiriman'] = _selectedOptionPengiriman!;
    request.fields['jenis_transaksi'] = 'toll';

    var pic = await http.MultipartFile.fromPath("image", _image!.path);
    request.files.add(pic);
    var response = await request.send();

    if (response.statusCode == 200) {
      setState(() {
        getDriver();
        _isButtonDisabled = false; // Menonaktifkan tombol
      });
      print('Image Uploaded');
      return true;
    } else {
      print('Image Not Uploaded');
    }

    return false;
  }

  int sisa_etoll = 0;
  String format_sisa_etoll = "";
  String result_sisa_etoll = "";

  void _onTextChanged(String text) {
    // try {
    //   setState(() {
    //     sisa_etoll = int.parse(get_etoll)  - int.parse(text);
    //   });
    //   print("Text field value: $sisa_etoll");
    // } catch (e) {
    //   print("Error: Unable to convert the string to an integer.");
    // }
    setState(() {
      if (text != "") {
        sisa_etoll = int.parse(get_etoll.replaceAll('.', '')) - int.parse(text);
      } else {
        sisa_etoll = int.parse(get_etoll.replaceAll('.', ''));
      }
      format_sisa_etoll = formatCurrency(sisa_etoll);
      result_sisa_etoll =
          format_sisa_etoll.substring(0, format_sisa_etoll.length - 3);
    });
    print("Text field value: $sisa_etoll");
  }

  // Method to handle text changes in the text field
  void _handleTextChange() {
    if (biaya.text.isEmpty) {
      biaya.text = '0';
    } else {
      _hasUserEdited = true;
    }
  }

  @override
  void dispose() {
    // TODO: implement dispose
    super.dispose();
  }

  void _showSnackbarAndRedirect(BuildContext context) {
    // Tampilkan Snackbar
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Sukses, Data berhasil disimpan!'),
        duration: Duration(seconds: 2), // Snackbar akan tampil selama 2 detik
      ),
    );

    // Tunggu selama 2 detik sebelum melakukan navigasi
    Future.delayed(Duration(seconds: 2), () {
      Navigator.pop(context);
      setState(() {});
      // Navigator.pushReplacementNamed(context, "/delivery_status_list");
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFAF7F2),
      appBar: AppBar(
        title: const Text("Toll"),
        backgroundColor: const Color(0xFF73461A),
        elevation: 0,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Form(
            key: formkey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Info Card for driver's wallet/cash
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16.0),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFAF3EB),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: const Color(0xFFE6D7C3), width: 1),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: const Color(0xFF73461A).withOpacity(0.1),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.account_balance_wallet_rounded,
                          color: Color(0xFF73461A),
                          size: 22,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            "Saldo E-toll Terakhir Anda",
                            style: TextStyle(
                              fontSize: 11,
                              color: Colors.grey,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            "Rp. $get_etoll",
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF73461A),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                // Form Container
                Container(
                  padding: const EdgeInsets.all(16.0),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: const Color(0xFFE6D7C3), width: 1),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.02),
                        blurRadius: 8,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        "Detail Pengeluaran",
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF73461A),
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Dropdown Mobil
                      DropdownButtonFormField<String>(
                        value: _selectedOptionMobil,
                        decoration: InputDecoration(
                          labelText: 'Pilih Mobil',
                          labelStyle: const TextStyle(color: Color(0xFF73461A), fontSize: 13),
                          prefixIcon: const Icon(Icons.directions_car_filled_rounded, color: Color(0xFF73461A), size: 20),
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
                            borderSide: const BorderSide(color: Color(0xFF73461A), width: 1.5),
                          ),
                          contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                        ),
                        onChanged: (String? newValue) {
                          setState(() {
                            _selectedOptionMobil = newValue;
                          });
                        },
                        items: _items.map<DropdownMenuItem<String>>((String value) {
                          return DropdownMenuItem<String>(
                            value: value,
                            child: Text(value.replaceAll('/', ' ')),
                          );
                        }).toList(),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return "Mobil tidak boleh kosong";
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),

                      // Biaya
                      TextFormField(
                        controller: biaya,
                        onChanged: _onTextChanged,
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        decoration: InputDecoration(
                          labelText: "Biaya / Nominal",
                          labelStyle: const TextStyle(color: Color(0xFF73461A), fontSize: 13),
                          prefixIcon: const Icon(Icons.monetization_on_rounded, color: Color(0xFF73461A), size: 20),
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
                            borderSide: const BorderSide(color: Color(0xFF73461A), width: 1.5),
                          ),
                          contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return "Biaya tidak boleh kosong";
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),

                      // Dropdown Jenis Pengiriman
                      DropdownButtonFormField<String>(
                        value: _selectedOptionPengiriman,
                        decoration: InputDecoration(
                          labelText: 'Jenis Pengiriman',
                          labelStyle: const TextStyle(color: Color(0xFF73461A), fontSize: 13),
                          prefixIcon: const Icon(Icons.local_shipping_rounded, color: Color(0xFF73461A), size: 20),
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
                            borderSide: const BorderSide(color: Color(0xFF73461A), width: 1.5),
                          ),
                          contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                        ),
                        onChanged: (String? newValue) {
                          setState(() {
                            _selectedOptionPengiriman = newValue;
                          });
                        },
                        items: <String>[
                          'Pengiriman',
                          'Office',
                          'Perjalanan Pulang'
                        ].map<DropdownMenuItem<String>>((String value) {
                          return DropdownMenuItem<String>(
                            value: value,
                            child: Text(value.replaceAll('/', ' ')),
                          );
                        }).toList(),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return "Jenis Pengiriman tidak boleh kosong";
                          }
                          return null;
                        },
                      ),
                      
                      if (result_sisa_etoll.isNotEmpty) ...[
                        const SizedBox(height: 16),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFAF7F2),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: const Color(0xFFE6D7C3)),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    "Sisa E-toll",
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold,
                                      color: Color(0xFF73461A),
                                    ),
                                  ),
                                  Text(
                                    "(setelah pemakaian)",
                                    style: TextStyle(
                                      fontSize: 10,
                                      color: Colors.grey,
                                    ),
                                  ),
                                ],
                              ),
                              Text(
                                "Rp. $result_sisa_etoll",
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF73461A),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                      const SizedBox(height: 20),

                      // Upload Bukti Section
                      const Text(
                        "Foto Bukti / Struk",
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF73461A),
                        ),
                      ),
                      const SizedBox(height: 10),
                      InkWell(
                        onTap: _openCamera,
                        child: Container(
                          width: double.infinity,
                          height: 120,
                          decoration: BoxDecoration(
                            color: const Color(0xFFFAF7F2),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: const Color(0xFFE6D7C3), width: 1),
                          ),
                          child: _image == null
                              ? const Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      Icons.camera_enhance_rounded,
                                      color: Color(0xFF73461A),
                                      size: 32,
                                    ),
                                    SizedBox(height: 8),
                                    Text(
                                      "Ambil Foto Bukti",
                                      style: TextStyle(
                                        color: Color(0xFF73461A),
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                )
                              : ClipRRect(
                                  borderRadius: BorderRadius.circular(12),
                                  child: Image.file(
                                    _image!,
                                    fit: BoxFit.cover,
                                    width: double.infinity,
                                    height: 120,
                                  ),
                                ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // Submit Button
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF73461A),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      elevation: 2,
                    ),
                    onPressed: () {
                      if (_image == null) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text("Harap ambil foto bukti pengeluaran terlebih dahulu"),
                          ),
                        );
                        return;
                      }
                      if (formkey.currentState!.validate()) {
                        _insert().then((value) {
                          if (value) {
                            _showSnackbarAndRedirect(context);
                          } else {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text("Data gagal disimpan")),
                            );
                          }
                        });
                      }
                    },
                    child: _isButtonDisabled
                        ? const CircularProgressIndicator(color: Colors.white)
                        : const Text(
                            'Simpan Pengeluaran',
                            style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                          ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

String formatCurrency(int amount) {
  final formatCurrency = NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ');
  return formatCurrency.format(amount);
}

class ThousandsFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
      TextEditingValue oldValue, TextEditingValue newValue) {
    if (newValue.text.isEmpty) {
      return newValue.copyWith(text: '');
    }

    // Remove non-digits and parse as integer
    int value = int.tryParse(newValue.text.replaceAll('.', '')) ?? 0;

    // Convert back to string with thousands separator
    String newText = NumberFormat.decimalPattern().format(value);

    return newValue.copyWith(
      text: newText,
      selection: TextSelection.collapsed(offset: newText.length),
    );
  }
}
