import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:http/http.dart' as http;
import 'main.dart';
import 'inbound_todo_list.dart';
import 'detail_inbound.dart';
import 'package:flutter_barcode_scanner_plus/flutter_barcode_scanner_plus.dart';
import 'package:image_picker/image_picker.dart';

class AddDelivery extends StatefulWidget {
  final Map ListData;
  const AddDelivery({Key? key, required this.ListData}) : super(key: key);

  @override
  State<AddDelivery> createState() => _AddDeliveryState();
}

class _AddDeliveryState extends State<AddDelivery> {
  final formkey = GlobalKey<FormState>();

  FocusNode? _textFieldFocusNode;

  bool _isButtonDisabled = false;

  File? _image;
  String? _imageUrl;
  String url_hayami = "https://hayami.id/apps/erp/api-hayami/apps/testing/";

  @override
  void initState() {
    super.initState();
    _textFieldFocusNode = FocusNode();
    // Memfokuskan TextFormField saat inisialisasi
    WidgetsBinding.instance.addPostFrameCallback((_) {
      FocusScope.of(context).requestFocus(_textFieldFocusNode);
    });
  }

  TextEditingController no_sj = TextEditingController();
  TextEditingController nama_customer = TextEditingController();
  TextEditingController pengirim = TextEditingController();
  TextEditingController alamat = TextEditingController();
  TextEditingController notes = TextEditingController();
  TextEditingController ekspedisi = TextEditingController();
  TextEditingController no_resi = TextEditingController();
  TextEditingController foto_resi = TextEditingController();

  Future _update() async {
    setState(() {
      _isButtonDisabled = true; // Menonaktifkan tombol
    });

    final uri = Uri.parse(
        'https://hayami.id/apps/erp/api-hayami/edit_delivery.php');

    var request = http.MultipartRequest('POST', uri);

    request.fields['no_sj'] = no_sj.text;
    request.fields['resi'] = no_resi.text;
    request.fields['deliver_by'] = pengirim.text;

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

    // String uploadUrl = 'https://hayami.id/apps/erp/api-hayami/edit_delivery.php'; // Ganti dengan URL API Anda
    // try {
    //   var request = http.MultipartRequest('POST', Uri.parse(uploadUrl));
    //   request.files.add(await http.MultipartFile.fromPath('image', _image!.path));
    //   request.fields['no_sj'] = no_sj.text;
    //   request.fields['resi'] = no_resi.text;

    //   var response = await request.send();

    //   if (response.statusCode == 200) {
    //     setState(() {
    //       _isButtonDisabled = false; // Menonaktifkan tombol
    //     });
    //     print('Image and data uploaded successfully');
    //     _showAlertDialog('Success', 'Image and data uploaded successfully!');
    //   } else {
    //     print('Failed to upload image and data');
    //     _showAlertDialog('Error', 'Failed to upload image and data');
    //   }
    // } catch (e) {
    //   print('Error uploading image and data: $e');
    //   _showAlertDialog('Error', 'Error uploading image and data: $e');
    // }

    // final response = await http.post(
    //     Uri.parse("https://hayami.id/apps/erp/api-hayami/edit_delivery.php"),
    //     body: {
    //       'no_sj': no_sj.text,
    //       'resi': no_resi.text,
    //       'file': foto_resi.text,
    //     });
    // if (response.statusCode == 200) {
    //     setState(() {
    //       _isButtonDisabled = false; // Menonaktifkan tombol
    //     });
    //   return true;
    // }

    return false;
  }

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
    // Jika ekstensi tidak ditemukan, buat default .jpg
    outPath = "${filePath}_out.jpg";
  }

  // Kompres gambar
  final result = await FlutterImageCompress.compressAndGetFile(
    file.absolute.path,
    outPath,
    quality: 50,
  );

  // Konversi XFile? menjadi File?
  return result == null ? null : File(result.path);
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

  String get_supir = "";

  Future getDriver() async {
    final uri = Uri.http('hayami.id/apps/erp', '/api-hayami/get_driver.php',
        {"id_supir": widget.ListData['id_supir']});
    final response =
        await http.get(uri, headers: {"Access-Control-Allow-Origin": "*"});

    final result = json.decode(response.body);

    setState(() {
      get_supir = result['nama'];
    });
  }

  @override
  Widget build(BuildContext context) {
    no_sj.text = widget.ListData['no_sj'];
    nama_customer.text = widget.ListData['nama_customer'];
    ekspedisi.text = widget.ListData['ekspedisi'];
    no_resi.text = widget.ListData['no_resi'];
    foto_resi.text = widget.ListData['foto_resi'];
    pengirim.text = get_supir;
    alamat.text = widget.ListData['alamat'];
    notes.text = widget.ListData['notes'];

    _imageUrl = url_hayami + widget.ListData['foto_resi'];

    return Scaffold(
      resizeToAvoidBottomInset: false,
      appBar: AppBar(
        title: const Text("Delivery"),
      ),
      body: SingleChildScrollView(
        child: Column(children: [
          const SizedBox(height: 16.0),
          Row(
            children: [
              Expanded(
                flex: 4,
                child: Padding(
                  padding: const EdgeInsets.only(left: 10, bottom: 10),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "No. Outbound          : " + widget.ListData['no_sj'],
                        style: TextStyle(fontSize: 14),
                      ),
                      Text(
                        "Time Outbound        : " + widget.ListData['tgl'],
                        style: TextStyle(fontSize: 14),
                      ),
                      const SizedBox(height: 16.0),
                      Text(
                        "Nama Customer       : " +
                            widget.ListData['nama_customer'],
                        style: TextStyle(fontSize: 14),
                      ),
                      Text(
                        "Ekspedisi                   : " +
                            widget.ListData['ekspedisi'],
                        style: TextStyle(fontSize: 14),
                      ),
                      Text(
                        "Pengirim                    : " + get_supir,
                        style: TextStyle(fontSize: 14),
                      ),
                      Text(
                        "Alamat                       : " +
                            widget.ListData['alamat'],
                        style: TextStyle(fontSize: 14),
                      ),
                      Text(
                        "Notes                         : " +
                            widget.ListData['notes'],
                        style: TextStyle(fontSize: 14),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          Form(
              key: formkey,
              child: Container(
                // height: 500,
                padding: const EdgeInsets.all(16.0),
                child: Column(children: [
                  // SizedBox(height: 16.0),
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.yellow,
                      // shape: RoundedRectangleBorder(
                      //   borderRadius: BorderRadius.circular(12),
                      // ),
                      padding: EdgeInsets.symmetric(
                          horizontal: 24.0, vertical: 12.0),
                    ),
                    onPressed: () {
                      _openCamera();
                    },
                    icon: Icon(Icons.camera_alt), // Ikon pemindai kode QR
                    label: Text('Upload Resi'), // Teks di dalam tombol
                  ),
                  SizedBox(height: 16.0),
                  _image == null
                      ? Text('No Image Selected')
                      : SizedBox(
                          width: 200,
                          height: 200,
                          child: Image.file(
                            _image!,
                            fit: BoxFit.cover, // Contoh penggunaan BoxFit
                          ),
                        ),
                  const SizedBox(height: 16.0),
                  TextFormField(
                    focusNode: _textFieldFocusNode,
                    controller: no_resi,
                    decoration: const InputDecoration(
                        labelText: "No. Resi",
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.all(Radius.circular(10.0)),
                        )),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return "No. Resi tidak boleh kosong";
                      }
                    },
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
                        _update().then((value) {
                          if (value) {
                            // ScaffoldMessenger.of(context).showSnackBar(
                            //     const SnackBar(content: Text("Data berhasil diupdate!")));
                            final snackBar = SnackBar(
                              content: Text('Data berhasil disimpan'),
                              action: SnackBarAction(
                                label: 'Kembali',
                                onPressed: () {
                                  // Tindakan untuk kembali ke screen sebelumnya
                                  // Navigator.pop(context);
                                  Navigator.pushReplacementNamed(
                                      context, "/delivery_status_list");
                                  setState(() {});
                                },
                              ),
                            );

                            // Menampilkan snackbar
                            ScaffoldMessenger.of(context)
                                .showSnackBar(snackBar);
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
                            'Selesai Pengiriman',
                            style: TextStyle(color: Colors.white),
                          ),
                  )
                ]),
              )),
        ]),
      ),
    );
  }
}
