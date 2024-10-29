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

    // Get the temporary directory path
    final lastIndex = filePath.lastIndexOf(RegExp(r'.jp'));
    final outPath;
    if (lastIndex != -1) {
      final splitted = filePath.substring(0, lastIndex);
      outPath = "${splitted}_out${filePath.substring(lastIndex)}";
    } else {
      // Handle the case when the extension is not found
      outPath =
          "${filePath}_out.jpg"; // Default path with .jpg extension if '.jp' is not found
    }

    var result = await FlutterImageCompress.compressAndGetFile(
      file.absolute.path,
      outPath,
      quality: 50,
    );

    return result;
  }

  Future<String?> getIdSupir() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.getString('id_supir');
  }

  String id_supir = 'SP000001';

  String get_etoll = '';

  Future getDriver() async {
    String? idSupir = await getIdSupir();

    final uri = Uri.http('hayami.id', '/apps/erp/api-hayami-dev/get_driver.php',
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
        Uri.parse('https://hayami.id/apps/erp/api-hayami-dev/add_expense.php');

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
    saldo_etoll_terakhir.text = get_etoll;
    return Scaffold(
      appBar: AppBar(
        title: const Text("Toll"),
      ),
      body: SingleChildScrollView(
        child: Form(
            key: formkey,
            child: Container(
              padding: const EdgeInsets.all(16.0),
              child: Column(children: [
                Column(
                  children: <Widget>[
                    SizedBox(
                      width: 350.0,
                      child: DropdownButtonFormField<String>(
                        hint: Text('-- Pilih Mobil --'),
                        value: _selectedOptionMobil,
                        onChanged: (String? newValue) {
                          _selectedOptionMobil =
                              newValue; // Navigate to selected screen
                        },
                        items: _items
                            .map<DropdownMenuItem<String>>((String value) {
                          return DropdownMenuItem<String>(
                            value: value,
                            child: Text(value.replaceAll('/', ' ')),
                          );
                        }).toList(),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return "Mobil tidak boleh kosong";
                          }
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16.0),
                TextFormField(
                  controller: saldo_etoll_terakhir,
                  decoration: const InputDecoration(
                      labelText: "Saldo E-toll terakhir",
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.all(Radius.circular(10.0)),
                      )),
                  readOnly: true,
                  // validator: (value) {
                  //   if (value == null || value.isEmpty) {
                  //     return "KM sekarang tidak boleh kosong";
                  //   }
                  // },
                ),
                const SizedBox(height: 16.0),
                TextFormField(
                  controller: biaya,
                  onChanged: _onTextChanged,
                  keyboardType: TextInputType.numberWithOptions(decimal: true),
                  // inputFormatters: [
                  //   FilteringTextInputFormatter.digitsOnly,
                  //   ThousandsFormatter(),
                  // ],
                  decoration: const InputDecoration(
                      labelText: "Biaya",
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.all(Radius.circular(10.0)),
                      )),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return "Biaya tidak boleh kosong";
                    }
                  },
                ),
                const SizedBox(height: 16.0),
                Column(
                  children: <Widget>[
                    SizedBox(
                      width: 350.0,
                      child: DropdownButtonFormField<String>(
                        hint: Text('--Jenis Pengiriman--'),
                        value: _selectedOptionPengiriman,
                        onChanged: (String? newValue) {
                          _selectedOptionPengiriman =
                              newValue; // Navigate to selected screen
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
                        },
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 16.0),
                Text('Sisa E-toll : $result_sisa_etoll'),
                Text('(setelah pemakaian)'),
                SizedBox(height: 16.0),
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.yellow,
                    // shape: RoundedRectangleBorder(
                    //   borderRadius: BorderRadius.circular(12),
                    // ),
                    padding:
                        EdgeInsets.symmetric(horizontal: 24.0, vertical: 12.0),
                  ),
                  onPressed: () {
                    _openCamera();
                  },
                  icon: Icon(Icons.camera_alt), // Ikon pemindai kode QR
                  label: Text('Upload Bukti'), // Teks di dalam tombol
                ),
                SizedBox(height: 16.0),
                _image == null
                    ? Text('No image selected.')
                    : SizedBox(
                        width: 200,
                        height: 200,
                        child: Image.file(
                          _image!,
                          fit: BoxFit.cover, // Contoh penggunaan BoxFit
                        ),
                      ),
                SizedBox(height: 16.0),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    minimumSize: Size(400, 40),
                  ),
                  onPressed: () {
                    if (formkey.currentState!.validate()) {
                      _insert().then((value) {
                        if (value) {
                          _showSnackbarAndRedirect(context);
                          // final snackBar = SnackBar(
                          //   content: Text('Data berhasil disimpan'),
                          //   action: SnackBarAction(
                          //     label: 'Kembali',
                          //     onPressed: () {
                          //       // Tindakan untuk kembali ke screen sebelumnya
                          //       Navigator.pop(context);
                          //       setState(() {});
                          //     },
                          //   ),
                          // );

                          // // Menampilkan snackbar
                          // ScaffoldMessenger.of(context).showSnackBar(snackBar);
                        } else {
                          ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                  content: Text("Data gagal disimpan")));
                        }
                      });
                    }
                  },
                  child: _isButtonDisabled
                      ? CircularProgressIndicator(
                          color: Colors.white) // Menampilkan indikator proses
                      : Text(
                          'Payment',
                          style: TextStyle(color: Colors.white),
                        ),
                )
              ]),
            )),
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
