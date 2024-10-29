import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:http/http.dart' as http;
import 'package:url_launcher/url_launcher.dart';
import 'main.dart';
import 'inbound_todo_list.dart';
import 'detail_inbound.dart';
import 'package:flutter_barcode_scanner/flutter_barcode_scanner.dart';
import 'package:image_picker/image_picker.dart';

class EditDelivery extends StatefulWidget {
  final Map ListData;
  const EditDelivery({Key? key, required this.ListData}) : super(key: key);

  @override
  State<EditDelivery> createState() => _EditDeliveryState();
}

class _EditDeliveryState extends State<EditDelivery> {
  final formkey = GlobalKey<FormState>();

  FocusNode? _textFieldFocusNode;

  bool _isButtonDisabled = false;

  String? _selectedOptionDriver;
  String? _selectedOptionEkspedisi;

  File? _image;
  String? _imageUrl;
  String url_hayami = "https://hayami.id/apps/testing/";

  @override
  void initState() {
    super.initState();
    _getDriver();
    _getEkspedisi();
    // _textFieldFocusNode = FocusNode();
    // Memfokuskan TextFormField saat inisialisasi
    // WidgetsBinding.instance.addPostFrameCallback((_) {
    //   FocusScope.of(context).requestFocus(_textFieldFocusNode);
    // });
  }

  TextEditingController no_sj = TextEditingController();
  TextEditingController nama_customer = TextEditingController();
  TextEditingController pengirim = TextEditingController();
  TextEditingController alamat = TextEditingController();
  TextEditingController notes = TextEditingController();
  TextEditingController ekspedisi = TextEditingController();
  TextEditingController no_resi = TextEditingController();
  TextEditingController foto_resi = TextEditingController();

  String get_ekspedisi = "";
  String get_pengirim = "";
  String get_alamat = "";
  String get_notes = "";

  Future getDetailPengiriman() async {
    final uri = Uri.http(
        'hayami.id',
        '/apps/erp/api-hayami-dev/get_detail_pengiriman.php',
        {"no_sj": widget.ListData['no_sj']});
    final response =
        await http.get(uri, headers: {"Access-Control-Allow-Origin": "*"});

    final result = json.decode(response.body);

    setState(() {
      get_supir = result['nama'];
    });
  }

  List<String> _items_ekspedisi = [];
  List<String> _items = [];

  Future<void> _getDriver() async {
    final response = await http.get(
        Uri.parse('https://hayami.id/apps/erp/api-hayami-dev/get_driver.php'));

    if (response.statusCode == 200) {
      List<dynamic> data = json.decode(response.body);
      List<String> items = data.map((item) => item['nama'].toString()).toList();

      setState(() {
        _items = items;
      });
    } else {
      throw Exception('Failed to load data');
    }
  }

  Future<void> _getEkspedisi() async {
    final response = await http.get(Uri.parse(
        'https://hayami.id/apps/erp/api-hayami-dev/get_ekspedisi.php'));

    if (response.statusCode == 200) {
      List<dynamic> data = json.decode(response.body);
      List<String> items =
          data.map((item) => item['nm_ekspedisi'].toString()).toList();

      setState(() {
        _items_ekspedisi = items;
      });
    } else {
      throw Exception('Failed to load data');
    }
  }

  Future _update() async {
    setState(() {
      _isButtonDisabled = true; // Menonaktifkan tombol
    });

    final uri = Uri.parse(
        'https://hayami.id/apps/erp/api-hayami-dev/edit_delivery.php');

    var request = http.MultipartRequest('POST', uri);

    request.fields['no_sj'] = no_sj.text;
    request.fields['resi'] = no_resi.text;
    request.fields['deliver_by'] = pengirim.text;

    if (_image != null) {
      var pic = await http.MultipartFile.fromPath("image", _image!.path);
      request.files.add(pic);
    }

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

  Future _update_ekspedisi() async {
    // setState(() {
    //   _isButtonDisabled = true; // Menonaktifkan tombol
    // });

    // Simulasi penyimpanan data dengan delay
    // await Future.delayed(Duration(seconds: 2));

    final response = await http.post(
        Uri.parse(
            "https://hayami.id/apps/erp/api-hayami-dev/edit_ekspedisi_delivery.php"),
        body: {
          'no_sj': no_sj.text,
          'ekspedisi': _selectedOptionEkspedisi,
        });
    if (response.statusCode == 200) {
      print(json.decode(response.body));
      // setState(() {
      //   _isButtonDisabled = false; // Menonaktifkan tombol
      // });
      return true;
    }

    return false;
  }

  Future _update_pengirim() async {
    // setState(() {
    //   _isButtonDisabled = true; // Menonaktifkan tombol
    // });

    // Simulasi penyimpanan data dengan delay
    await Future.delayed(Duration(seconds: 2));

    final response = await http.post(
        Uri.parse(
            "https://hayami.id/apps/erp/api-hayami-dev/edit_pengirim_delivery.php"),
        body: {
          'no_sj': no_sj.text,
          'pengirim': _selectedOptionDriver,
        });
    if (response.statusCode == 200) {
      // setState(() {
      //   _isButtonDisabled = false; // Menonaktifkan tombol
      // });
      return true;
    }

    return false;
  }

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
    final uri = Uri.http('hayami.id', '/apps/erp/api-hayami-dev/get_driver.php',
        {"id_supir": widget.ListData['id_supir']});
    final response =
        await http.get(uri, headers: {"Access-Control-Allow-Origin": "*"});

    final result = json.decode(response.body);

    setState(() {
      get_supir = result['nama'];
    });
  }

  void kirimWhatsApp() async {
    // Nomor telepon penerima (ganti dengan nomor Anda atau nomor tujuan)
    String phoneNumber = '+6285163245085';

    // Pesan yang ingin dikirim
    String message = 'Halo, ini pesan dari Flutter!';

    // Encode pesan agar sesuai format URL
    String encodedMessage = Uri.encodeComponent(message);

    // URL WhatsApp dengan nomor dan pesan
    Uri uri = Uri.parse('https://wa.me/$phoneNumber/?text=$encodedMessage');

    // Coba buka URL menggunakan canLaunchUrl
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    } else {
      throw 'Tidak dapat membuka WhatsApp';
    }
  }

  launchWhatsappWithMobileNumber() async {
    // Nomor telepon penerima (ganti dengan nomor Anda atau nomor tujuan)
    String mobileNumber = '6285163245085';

    // Pesan yang ingin dikirim
    String message = 'Halo, ini pesan dari Flutter!';
    final url = "whatsapp://send?phone=$mobileNumber&text=$message";
    if (await canLaunchUrl(Uri.parse(Uri.encodeFull(url)))) {
      await launchUrl(Uri.parse(Uri.encodeFull(url)));
    } else {
      throw 'Could not launch $url';
    }
  }

  void _showSnackbarAndRedirect(BuildContext context) {
    // Tampilkan Snackbar
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Sukses, Data berhasil diupdate!'),
        duration: Duration(seconds: 2), // Snackbar akan tampil selama 2 detik
      ),
    );

    // Tunggu selama 2 detik sebelum melakukan navigasi
    Future.delayed(Duration(seconds: 2), () {
      Navigator.pushReplacementNamed(context, "/delivery_status_list");
    });
  }

  @override
  Widget build(BuildContext context) {
    no_sj.text = widget.ListData['no_sj'];
    nama_customer.text = widget.ListData['nama_customer'];
    ekspedisi.text = widget.ListData['ekspedisi'];
    no_resi.text = widget.ListData['no_resi'];
    foto_resi.text = widget.ListData['foto_resi'];
    // pengirim.text = get_supir;
    pengirim.text = widget.ListData['deliver_by'];
    alamat.text = widget.ListData['alamat'];
    notes.text = widget.ListData['notes'];

    _imageUrl = url_hayami + widget.ListData['foto_resi'];

    return Scaffold(
      resizeToAvoidBottomInset: false,
      appBar: AppBar(
        title: const Text("Delivery"),
      ),
      body: SingleChildScrollView(
        child: Container(
          child: Column(children: [
            const SizedBox(height: 16.0),
            Row(
              children: [
                Expanded(
                  flex: 4,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Text(
                      //   "No. Outbound          : " + widget.ListData['no_sj'],
                      //   style: TextStyle(fontSize: 14),
                      // ),
                      // Text(
                      //   "Time Outbound        : " + widget.ListData['tgl'],
                      //   style: TextStyle(fontSize: 14),
                      // ),
                      Center(
                        child: Text(
                          widget.ListData['nama_customer'],
                          textAlign: TextAlign.justify,
                          style: TextStyle(fontSize: 20),
                        ),
                      ),
                      Card(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Center(
                              child: Text(
                                "Detail Pengiriman",
                                style: TextStyle(
                                    fontSize: 16, fontWeight: FontWeight.bold),
                              ),
                            ),
                            const SizedBox(height: 16.0),
                            Row(
                              children: [
                                Padding(
                                  padding: const EdgeInsets.all(8.0),
                                  child: Text(
                                    "Ekspedisi                  : ",
                                    style: TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.bold),
                                  ),
                                ),
                                Text(
                                  widget.ListData['ekspedisi'],
                                  style: TextStyle(fontSize: 14),
                                ),
                                const SizedBox(width: 10.0),
                                (widget.ListData['foto_resi'] != "")
                                    ? Text("")
                                    : ElevatedButton(
                                        onPressed: () {
                                          // _showAlertDialog('Edit Ekspedisi',
                                          //     widget.ListData['ekspedisi']);
                                          showDialog(
                                            context: context,
                                            builder: (BuildContext context) {
                                              return AlertDialog(
                                                title: Text('Edit'),
                                                // content: TextFormField(
                                                //   controller: ekspedisi,
                                                //   decoration:
                                                //       const InputDecoration(
                                                //           labelText:
                                                //               "Ekspedisi",
                                                //           border:
                                                //               OutlineInputBorder(
                                                //             borderRadius:
                                                //                 BorderRadius
                                                //                     .all(
                                                //               Radius.circular(
                                                //                   10.0),
                                                //             ),
                                                //           )),
                                                //   // readOnly: true,
                                                //   maxLines: null,
                                                // ),
                                                content: DropdownButtonFormField<
                                                        String>(
                                                          style: TextStyle(fontSize: 14.0,color: Colors.black),
                                                  hint: Text(
                                                      '-- Pilih Ekspedisi --'),
                                                  value: _selectedOptionEkspedisi,
                                                  onChanged:
                                                      (String? newValue) async {
                                                    _selectedOptionEkspedisi =
                                                        newValue;
                                                    print("ekspedisi : " +
                                                        newValue!);
                                                    //   _update_pengirim()
                                                    //     .then((newValue) {
                                                    //   if (newValue) {
                                                    //     Navigator
                                                    //         .pushReplacementNamed(
                                                    //             context,
                                                    //             "/delivery_status_list");
                                                    //     // ScaffoldMessenger.of(context).showSnackBar(
                                                    //     //     const SnackBar(content: Text("Data berhasil diupdate!")));
                                                    //     // final snackBar =
                                                    //     //     SnackBar(
                                                    //     //   content: Text(
                                                    //     //       'Data berhasil disimpan'),
                                                    //     //   action:
                                                    //     //       SnackBarAction(
                                                    //     //     label: 'Kembali',
                                                    //     //     onPressed: () {
                                                    //     //       // Tindakan untuk kembali ke screen sebelumnya
                                                    //     //       // Navigator.pop(context);
                                                    //     //       Navigator
                                                    //     //           .pushReplacementNamed(
                                                    //     //               context,
                                                    //     //               "/delivery_status_list");
                                                    //     //       setState(() {});
                                                    //     //     },
                                                    //     //   ),
                                                    //     // );

                                                    //     // Navigator.of(context)
                                                    //     //     .pop();

                                                    //     // // Menampilkan snackbar
                                                    //     // ScaffoldMessenger.of(
                                                    //     //         context)
                                                    //     //     .showSnackBar(
                                                    //     //         snackBar);
                                                    //   } else {
                                                    //     ScaffoldMessenger.of(
                                                    //             context)
                                                    //         .showSnackBar(
                                                    //             const SnackBar(
                                                    //                 content: Text(
                                                    //                     "Data gagal disimpan")));
                                                    //   }
                                                    // });
                                                  },
                                                  items: _items_ekspedisi.map<
                                                          DropdownMenuItem<
                                                              String>>(
                                                      (String value) {
                                                    return DropdownMenuItem<
                                                        String>(
                                                      value: value,
                                                      child: Text(
                                                          value.replaceAll(
                                                              '/', ' ')),
                                                    );
                                                  }).toList(),
                                                ),
                                                actions: <Widget>[
                                                  TextButton(
                                                    onPressed: () async {
                                                      // _update_ekspedisi();
                                                      // Navigator.pushReplacementNamed(
                                                      //     context,
                                                      //     "/delivery_status_list");
                                                      // setState(() {});

                                                      _update_ekspedisi()
                                                          .then((value) {
                                                        if (value) {
                                                          // kirimWhatsApp();
                                                          // launchWhatsappWithMobileNumber();
                                                          Navigator
                                                              .pushReplacementNamed(
                                                                  context,
                                                                  "/delivery_status_list");
                                                          // ScaffoldMessenger.of(context).showSnackBar(
                                                          //     const SnackBar(content: Text("Data berhasil diupdate!")));
                                                          // final snackBar =
                                                          //     SnackBar(
                                                          //   content: Text(
                                                          //       'Data berhasil disimpan'),
                                                          //   action:
                                                          //       SnackBarAction(
                                                          //     label: 'Kembali',
                                                          //     onPressed:
                                                          //         () async {
                                                          //       // Tindakan untuk kembali ke screen sebelumnya
                                                          //       // Navigator.pop(context);
                                                          //       Navigator
                                                          //           .pushReplacementNamed(
                                                          //               context,
                                                          //               "/delivery_status_list");
                                                          //       setState(() {});
                                                          //     },
                                                          //   ),
                                                          // );

                                                          // Navigator.of(context)
                                                          //     .pop();

                                                          // // Menampilkan snackbar
                                                          // ScaffoldMessenger.of(
                                                          //         context)
                                                          //     .showSnackBar(
                                                          //         snackBar);
                                                        } else {
                                                          ScaffoldMessenger.of(
                                                                  context)
                                                              .showSnackBar(
                                                                  const SnackBar(
                                                                      content: Text(
                                                                          "Data gagal disimpan")));
                                                        }
                                                      });
                                                      // Navigator.of(context).pop();
                                                    },
                                                    child: Text('Edit'),
                                                  ),
                                                ],
                                              );
                                            },
                                          );
                                        },
                                        child: Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          children: [
                                            Text(
                                              'Edit',
                                              style: TextStyle(fontSize: 14),
                                            ),
                                          ],
                                        ),
                                        style: ElevatedButton.styleFrom(
                                            shape: RoundedRectangleBorder(
                                              borderRadius: BorderRadius
                                                  .zero, // Membuat tombol berbentuk kotak
                                            ),
                                            foregroundColor: Colors.black,
                                            backgroundColor:
                                                Colors.yellow, // Text color
                                            minimumSize: Size(10, 30)),
                                      ),
                              ],
                            ),
                            Row(
                              children: [
                                Padding(
                                  padding: const EdgeInsets.all(8.0),
                                  child: Text(
                                    "Pengirim                   : ",
                                    style: TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.bold),
                                  ),
                                ),
                                Text(
                                  widget.ListData['deliver_by'],
                                  style: TextStyle(fontSize: 14),
                                ),
                                const SizedBox(width: 10.0),
                                (widget.ListData['foto_resi'] != "")
                                    ? Text("")
                                    : ElevatedButton(
                                        onPressed: () {
                                          // _showAlertDialog('Edit Pengirim',
                                          //     widget.ListData['deliver_by']);
                                          showDialog(
                                            context: context,
                                            builder: (BuildContext context) {
                                              return AlertDialog(
                                                title: Text('Edit'),
                                                content:
                                                    DropdownButtonFormField<
                                                        String>(
                                                  hint: Text(
                                                      '-- Pilih Driver --'),
                                                  value: _selectedOptionDriver,
                                                  onChanged:
                                                      (String? newValue) async {
                                                    _selectedOptionDriver =
                                                        newValue;
                                                    print("driver : " +
                                                        newValue!);
                                                    //   _update_pengirim()
                                                    //     .then((newValue) {
                                                    //   if (newValue) {
                                                    //     Navigator
                                                    //         .pushReplacementNamed(
                                                    //             context,
                                                    //             "/delivery_status_list");
                                                    //     // ScaffoldMessenger.of(context).showSnackBar(
                                                    //     //     const SnackBar(content: Text("Data berhasil diupdate!")));
                                                    //     // final snackBar =
                                                    //     //     SnackBar(
                                                    //     //   content: Text(
                                                    //     //       'Data berhasil disimpan'),
                                                    //     //   action:
                                                    //     //       SnackBarAction(
                                                    //     //     label: 'Kembali',
                                                    //     //     onPressed: () {
                                                    //     //       // Tindakan untuk kembali ke screen sebelumnya
                                                    //     //       // Navigator.pop(context);
                                                    //     //       Navigator
                                                    //     //           .pushReplacementNamed(
                                                    //     //               context,
                                                    //     //               "/delivery_status_list");
                                                    //     //       setState(() {});
                                                    //     //     },
                                                    //     //   ),
                                                    //     // );

                                                    //     // Navigator.of(context)
                                                    //     //     .pop();

                                                    //     // // Menampilkan snackbar
                                                    //     // ScaffoldMessenger.of(
                                                    //     //         context)
                                                    //     //     .showSnackBar(
                                                    //     //         snackBar);
                                                    //   } else {
                                                    //     ScaffoldMessenger.of(
                                                    //             context)
                                                    //         .showSnackBar(
                                                    //             const SnackBar(
                                                    //                 content: Text(
                                                    //                     "Data gagal disimpan")));
                                                    //   }
                                                    // });
                                                  },
                                                  items: _items.map<
                                                          DropdownMenuItem<
                                                              String>>(
                                                      (String value) {
                                                    return DropdownMenuItem<
                                                        String>(
                                                      value: value,
                                                      child: Text(
                                                          value.replaceAll(
                                                              '/', ' ')),
                                                    );
                                                  }).toList(),
                                                ),
                                                actions: <Widget>[
                                                  TextButton(
                                                    onPressed: () {
                                                      // _update_pengirim();
                                                      // Navigator.of(context).pop();

                                                      _update_pengirim()
                                                          .then((value) {
                                                        if (value) {
                                                          Navigator
                                                              .pushReplacementNamed(
                                                                  context,
                                                                  "/delivery_status_list");
                                                          // ScaffoldMessenger.of(context).showSnackBar(
                                                          //     const SnackBar(content: Text("Data berhasil diupdate!")));
                                                          // final snackBar =
                                                          //     SnackBar(
                                                          //   content: Text(
                                                          //       'Data berhasil disimpan'),
                                                          //   action:
                                                          //       SnackBarAction(
                                                          //     label: 'Kembali',
                                                          //     onPressed: () {
                                                          //       // Tindakan untuk kembali ke screen sebelumnya
                                                          //       // Navigator.pop(context);
                                                          //       Navigator
                                                          //           .pushReplacementNamed(
                                                          //               context,
                                                          //               "/delivery_status_list");
                                                          //       setState(() {});
                                                          //     },
                                                          //   ),
                                                          // );

                                                          // Navigator.of(context)
                                                          //     .pop();

                                                          // // Menampilkan snackbar
                                                          // ScaffoldMessenger.of(
                                                          //         context)
                                                          //     .showSnackBar(
                                                          //         snackBar);
                                                        } else {
                                                          ScaffoldMessenger.of(
                                                                  context)
                                                              .showSnackBar(
                                                                  const SnackBar(
                                                                      content: Text(
                                                                          "Data gagal disimpan")));
                                                        }
                                                      });
                                                    },
                                                    child: Text('Edit'),
                                                  ),
                                                ],
                                              );
                                            },
                                          );
                                        },
                                        child: Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          children: [
                                            Text(
                                              'Edit',
                                              style: TextStyle(fontSize: 14),
                                            ),
                                          ],
                                        ),
                                        style: ElevatedButton.styleFrom(
                                            shape: RoundedRectangleBorder(
                                              borderRadius: BorderRadius
                                                  .zero, // Membuat tombol berbentuk kotak
                                            ),
                                            foregroundColor: Colors.black,
                                            backgroundColor:
                                                Colors.yellow, // Text color
                                            minimumSize: Size(10, 30)),
                                      ),
                                // ),
                              ],
                            ),
                            Row(
                              children: [
                                Padding(
                                  padding: const EdgeInsets.all(8.0),
                                  child: Text(
                                    "Alamat                       : ",
                                    style: TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.bold),
                                  ),
                                ),
                                Expanded(
                                  child: Text(
                                    widget.ListData['alamat'],
                                    style: TextStyle(fontSize: 14),
                                  ),
                                ),
                              ],
                            ),
                            Row(
                              children: [
                                Padding(
                                  padding: const EdgeInsets.all(8.0),
                                  child: Text(
                                    "Notes                         : ",
                                    style: TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.bold),
                                  ),
                                ),
                                Text(
                                  widget.ListData['notes'],
                                  style: TextStyle(fontSize: 14),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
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
                    (widget.ListData['foto_resi'] != "")
                        ? Text("")
                        : ElevatedButton.icon(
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
                            icon:
                                Icon(Icons.camera_alt), // Ikon pemindai kode QR
                            label: Text('Upload Resi'), // Teks di dalam tombol
                          ),
                    SizedBox(height: 16.0),
                    _image == null
                        ? Text('')
                        : SizedBox(
                            // width: 200,
                            height: 200,
                            child: Image.file(
                              _image!,
                              // fit: BoxFit.cover, // Contoh penggunaan BoxFit
                            ),
                          ),
                    _image != null || widget.ListData['foto_resi'] == ""
                        ? Text('')
                        : Image.network(
                            _imageUrl!,
                            // width: 200.0,
                            height: 200.0,
                            // fit: BoxFit.cover,
                          ),
                    const SizedBox(height: 16.0),
                    // TextFormField(
                    //   focusNode: _textFieldFocusNode,
                    //   controller: no_resi,
                    //   decoration: const InputDecoration(
                    //       labelText: "No. Resi",
                    //       border: OutlineInputBorder(
                    //         borderRadius:
                    //             BorderRadius.all(Radius.circular(10.0)),
                    //       )),
                    //   // validator: (value) {
                    //   //   if (value == null || value.isEmpty) {
                    //   //     return "No. Resi tidak boleh kosong";
                    //   //   }
                    //   // },
                    // ),
                    SizedBox(height: 16.0),
                    (widget.ListData['foto_resi'] != "")
                        ? Text("")
                        : ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.blue,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              minimumSize: Size(400, 40),
                            ),
                            onPressed: () {
                              if (formkey.currentState!.validate()) {
                                _image == null
                                    ? _showAlertDialog(
                                        'Info', 'Harap upload ulang foto resi!')
                                    : _update().then((value) {
                                        if (value) {
                                          _showSnackbarAndRedirect(context);
                                          // ScaffoldMessenger.of(context).showSnackBar(
                                          //     const SnackBar(content: Text("Data berhasil diupdate!")));
                                          // final snackBar = SnackBar(
                                          //   content:
                                          //       Text('Data berhasil disimpan'),
                                          //   action: SnackBarAction(
                                          //     label: 'Kembali',
                                          //     onPressed: () {
                                          //       // Tindakan untuk kembali ke screen sebelumnya
                                          //       // Navigator.pop(context);
                                          //       Navigator.pushReplacementNamed(
                                          //           context,
                                          //           "/delivery_status_list");
                                          //       setState(() {});
                                          //     },
                                          //   ),
                                          // );

                                          // // Menampilkan snackbar
                                          // ScaffoldMessenger.of(context)
                                          //     .showSnackBar(snackBar);
                                        } else {
                                          ScaffoldMessenger.of(context)
                                              .showSnackBar(const SnackBar(
                                                  content: Text(
                                                      "Data gagal disimpan")));
                                        }
                                      });
                              }
                            },
                            child: _isButtonDisabled
                                ? CircularProgressIndicator(
                                    color: Colors
                                        .white) // Menampilkan indikator proses
                                : Text(
                                    'Selesai Pengiriman',
                                    style: TextStyle(color: Colors.white),
                                  ),
                          )
                  ]),
                )),
          ]),
        ),
      ),
    );
  }
}
