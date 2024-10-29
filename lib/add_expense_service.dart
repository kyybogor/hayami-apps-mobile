import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AddExpenseService extends StatefulWidget {
  const AddExpenseService({Key? key}) : super(key: key);

  @override
  State<AddExpenseService> createState() => _AddExpenseServiceState();
}

class _AddExpenseServiceState extends State<AddExpenseService> {
  final formkey = GlobalKey<FormState>();

  FocusNode? _textFieldFocusNode;

  bool _isButtonDisabled = false;

  String? _selectedOptionMobil;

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

  TextEditingController biaya = TextEditingController();
  TextEditingController next_service_km = TextEditingController();
  TextEditingController next_service_bulan = TextEditingController();

  String result_update = "";

  File? _image;

  final picker = ImagePicker();

  Future<void> _openCamera() async {
    final pickedFile =
        await ImagePicker().pickImage(source: ImageSource.gallery);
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

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2101),
    );

    if (picked != null) {
      setState(() {
        next_service_bulan.text = "${picked.toLocal()}"
            .split(' ')[0]; // Format tanggal sesuai kebutuhan Anda
      });
    }
  }

  Future<String?> getIdSupir() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.getString('id_supir');
  }

  Future<String?> getSupir() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.getString('id_user');
  }

  String nama_supir = 'FIRMAN';
  String id_supir = 'SP000001';

  Future _insert() async {
    setState(() {
      _isButtonDisabled = true; // Menonaktifkan tombol
    });

    String? idSupir = await getIdSupir();
    String? supir = await getSupir();

    final uri =
        Uri.parse('https://hayami.id/apps/erp/api-hayami-dev/add_expense.php');

    var request = http.MultipartRequest('POST', uri);

    request.fields['id_supir'] = idSupir!;
    request.fields['nama_supir'] = supir!;
    request.fields['mobil'] = _selectedOptionMobil!;
    request.fields['biaya'] = biaya.text;
    request.fields['next_service_km'] = next_service_km.text;
    request.fields['next_service_bulan'] = next_service_bulan.text;
    request.fields['pembayaran'] = _selectedOptionPembayaran!;
    request.fields['jenis_transaksi'] = 'service';
    request.fields['jenis_service'] = _selectedOptionJenisService!;

    var pic = await http.MultipartFile.fromPath("image", _image!.path);
    request.files.add(pic);
    var response = await request.send();

    if (response.statusCode == 200) {
      print("response");
      print(response.toString());
      print("response");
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

  var get_last_service_km = "";
  var get_last_service_date = "";

  Future getLastService(id_kendaraan) async {
    final uri = Uri.http(
        'hayami.id',
        '/apps/erp/api-hayami-dev/get_last_service.php',
        {"id_kendaraan": id_kendaraan});
    final response =
        await http.get(uri, headers: {"Access-Control-Allow-Origin": "*"});

    final result = json.decode(response.body);

    setState(() {
      get_last_service_km = result['service_terakhir_km'];
      get_last_service_date = result['service_terakhir_date'];
    });
  }

  String? _selectedOptionJenisService;
  String? _selectedOptionPembayaran;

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
      // Navigator.pushReplacementNamed(context, "/delivery_status_list");
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Service"),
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
                          getLastService(newValue);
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
                Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        "Service Terakhir : KM $get_last_service_km - $get_last_service_date ",
                        textAlign: TextAlign.left,
                      ),
                    ]),
                const SizedBox(height: 16.0),
                // TextFormField(
                //   controller: biaya,
                //   decoration: const InputDecoration(
                //       labelText: "Service Terakhir",
                //       border: OutlineInputBorder(
                //         borderRadius: BorderRadius.all(Radius.circular(10.0)),
                //       )),
                //   // validator: (value) {
                //   //   if (value == null || value.isEmpty) {
                //   //     return "KM sekarang tidak boleh kosong";
                //   //   }
                //   // },
                //   readOnly: true,
                // ),
                // const SizedBox(height: 16.0),
                TextFormField(
                  controller: biaya,
                  keyboardType: TextInputType.numberWithOptions(decimal: true),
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
                SizedBox(height: 16.0),
                Column(
                  children: <Widget>[
                    SizedBox(
                      width: 350.0,
                      child: DropdownButtonFormField<String>(
                        hint: Text('-- Pilih Jenis Service --'),
                        value: _selectedOptionJenisService,
                        onChanged: (String? newValue) {
                          _selectedOptionJenisService =
                              newValue; // Navigate to selected screen
                        },
                        items: <String>[
                          'Service Rutin',
                          'Masalah Ban',
                          'Masalah Mendadak'
                        ].map<DropdownMenuItem<String>>((String value) {
                          return DropdownMenuItem<String>(
                            value: value,
                            child: Text(value.replaceAll('/', ' ')),
                          );
                        }).toList(),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return "Jenis Service tidak boleh kosong";
                          }
                        },
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 16.0),
                Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        "Next Service",
                        textAlign: TextAlign.left,
                      ),
                    ]),
                Row(
                  children: [
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: TextFormField(
                          controller: next_service_km,
                          keyboardType:
                              TextInputType.numberWithOptions(decimal: true),
                          decoration: const InputDecoration(
                              labelText: "KM",
                              border: OutlineInputBorder(
                                borderRadius:
                                    BorderRadius.all(Radius.circular(10.0)),
                              )),
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return "Tidak boleh kosong";
                            }
                          },
                        ),
                      ),
                    ),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: TextFormField(
                          controller: next_service_bulan,
                          decoration: const InputDecoration(
                              // icon: Icon(Icons.calendar_today),
                              labelText: "Tanggal",
                              border: OutlineInputBorder(
                                borderRadius:
                                    BorderRadius.all(Radius.circular(10.0)),
                              )),
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return "Tidak boleh kosong";
                            }
                          },
                          readOnly: true,
                          onTap: () => _selectDate(context),
                        ),
                      ),
                    ),
                  ],
                ),
                // SizedBox(height: 16.0),
                // TextFormField(
                //   controller: next_service_bulan,
                //   decoration: const InputDecoration(
                //       // icon: Icon(Icons.calendar_today),
                //       labelText: "Next Service Bulan",
                //       border: OutlineInputBorder(
                //         borderRadius: BorderRadius.all(Radius.circular(10.0)),
                //       )),
                //   validator: (value) {
                //     if (value == null || value.isEmpty) {
                //       return "Next Service Bulan tidak boleh kosong";
                //     }
                //   },
                //   readOnly: true,
                //   onTap: () => _selectDate(context),
                // ),
                SizedBox(height: 16.0),
                Column(
                  children: <Widget>[
                    SizedBox(
                      width: 350.0,
                      child: DropdownButtonFormField<String>(
                        hint: Text('-- Pilih Pembayaran --'),
                        value: _selectedOptionPembayaran,
                        onChanged: (String? newValue) {
                          _selectedOptionPembayaran = newValue;
                        },
                        items: <String>[
                          'Kas Driver',
                          'Transfer',
                          'Kartu Kredit',
                          // 'Uang dari kantor',
                          // 'Talang Pribadi'
                        ].map<DropdownMenuItem<String>>((String value) {
                          return DropdownMenuItem<String>(
                            value: value,
                            child: Text(value.replaceAll('/', ' ')),
                          );
                        }).toList(),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return "Pembayaran tidak boleh kosong";
                          }
                        },
                      ),
                    ),
                  ],
                ),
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
