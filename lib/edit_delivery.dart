import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:url_launcher/url_launcher.dart';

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
  String ekspedisi_selected = "";
  String pengirim_selected = "";

  File? _image;
  String? _imageUrl;
  String url_hayami = "https://hayami.id/apps/erp/api-hayami/";

  @override
  void initState() {
    super.initState();
    _getDriver();
    _getEkspedisi();
    no_sj.text = (widget.ListData['no_sj'] ?? '').toString();
    nama_customer.text = (widget.ListData['nama_customer'] ?? '').toString();
    ekspedisi.text = (widget.ListData['ekspedisi'] ?? '').toString();
    no_resi.text = (widget.ListData['no_resi'] ?? '').toString();
    foto_resi.text = (widget.ListData['foto_resi'] ?? '').toString();
    pengirim.text = (widget.ListData['deliver_by'] ?? '').toString();
    alamat.text = (widget.ListData['alamat'] ?? '').toString();
    notes.text = (widget.ListData['notes'] ?? '').toString();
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
        'hayami.id/apps/erp',
        '/api-hayami/get_detail_pengiriman.php',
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
    try {
      final response = await http.get(
          Uri.parse('https://hayami.id/apps/erp/api-hayami/get_driver.php'));

      if (response.statusCode == 200) {
        dynamic decoded = json.decode(response.body);
        List<String> items = [];
        if (decoded is List) {
          for (var item in decoded) {
            if (item != null) {
              String name = (item['nama'] ?? item['nama_supir'] ?? item['nm_supir'] ?? item['id_supir'] ?? '').toString();
              if (name.isNotEmpty) {
                items.add(name);
              }
            }
          }
        }
        setState(() {
          _items = items;
        });
      }
    } catch (e) {
      print("Error loading driver: $e");
    }
  }

  Future<void> _getEkspedisi() async {
    final response = await http.get(Uri.parse(
        'https://hayami.id/apps/erp/api-hayami/get_ekspedisi.php'));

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
      _isButtonDisabled = true;
    });

    final uri = Uri.parse(
        'https://hayami.id/apps/erp/api-hayami/edit_delivery.php');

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
        _isButtonDisabled = false;
      });
      print('Image Uploaded');
      return true;
    } else {
      print('Image Not Uploaded');
    }

    return false;
  }

  Future _update_ekspedisi() async {
    final response = await http.post(
        Uri.parse(
            "https://hayami.id/apps/erp/api-hayami/edit_ekspedisi_delivery.php"),
        body: {
          'no_sj': no_sj.text,
          'ekspedisi': _selectedOptionEkspedisi,
        });
    if (response.statusCode == 200) {
      print(json.decode(response.body));
      return true;
    }

    return false;
  }

  Future _update_pengirim() async {
    await Future.delayed(const Duration(seconds: 2));

    final response = await http.post(
        Uri.parse(
            "https://hayami.id/apps/erp/api-hayami/edit_pengirim_delivery.php"),
        body: {
          'no_sj': no_sj.text,
          'pengirim': _selectedOptionDriver,
        });
    if (response.statusCode == 200) {
      return true;
    }

    return false;
  }

  final picker = ImagePicker();

  Future<void> _openCamera() async {
    final pickedFile =
        await ImagePicker().pickImage(source: ImageSource.gallery);

    if (pickedFile != null) {
      File? compressedImage = await _compressImage(File(pickedFile.path));
      setState(() {
        _image = compressedImage;
      });
    }
  }

  Future<File?> _compressImage(File file) async {
    final filePath = file.absolute.path;

    final lastIndex = filePath.lastIndexOf(RegExp(r'.jp'));
    final outPath;
    if (lastIndex != -1) {
      final splitted = filePath.substring(0, lastIndex);
      outPath = "${splitted}_out${filePath.substring(lastIndex)}";
    } else {
      outPath = "${filePath}_out.jpg";
    }

    final result = await FlutterImageCompress.compressAndGetFile(
      file.absolute.path,
      outPath,
      quality: 50,
    );

    return result == null ? null : File(result.path);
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

  void kirimWhatsApp() async {
    String phoneNumber = '+6285163245085';
    String message = 'Halo, ini pesan dari Flutter!';
    String encodedMessage = Uri.encodeComponent(message);
    Uri uri = Uri.parse('https://wa.me/$phoneNumber/?text=$encodedMessage');

    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    } else {
      throw 'Tidak dapat membuka WhatsApp';
    }
  }

  launchWhatsappWithMobileNumber() async {
    String mobileNumber = '6285163245085';
    String message = 'Halo, ini pesan dari Flutter!';
    final url = "whatsapp://send?phone=$mobileNumber&text=$message";
    if (await canLaunchUrl(Uri.parse(Uri.encodeFull(url)))) {
      await launchUrl(Uri.parse(Uri.encodeFull(url)));
    } else {
      throw 'Could not launch $url';
    }
  }

  void _showSnackbarAndRedirect(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Sukses, Data berhasil diupdate!'),
        duration: Duration(seconds: 2),
      ),
    );

    Future.delayed(const Duration(seconds: 2), () {
      Navigator.pushReplacementNamed(context, "/delivery_status_list");
    });
  }

  @override
  Widget build(BuildContext context) {
    _imageUrl = url_hayami + (widget.ListData['foto_resi'] ?? '').toString();

    final keyboardHeight = MediaQuery.of(context).viewInsets.bottom;

    String ekspedisiText = (widget.ListData['ekspedisi'] == "" || widget.ListData['ekspedisi'] == null)
        ? (ekspedisi_selected.isNotEmpty ? ekspedisi_selected : "-")
        : (ekspedisi_selected.isNotEmpty ? ekspedisi_selected : widget.ListData['ekspedisi']);

    String pengirimText = (widget.ListData['deliver_by'] == "" || widget.ListData['deliver_by'] == null)
        ? (pengirim_selected.isNotEmpty ? pengirim_selected : "-")
        : (pengirim_selected.isNotEmpty ? pengirim_selected : widget.ListData['deliver_by']);

    return Scaffold(
      backgroundColor: const Color(0xFFFAF7F2),
      resizeToAvoidBottomInset: false,
      appBar: AppBar(
        title: const Text(
          "Detail Delivery",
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
        padding: EdgeInsets.only(
            left: 16.0, right: 16.0, top: 16.0, bottom: keyboardHeight + 16.0),
        child: Column(
          children: [
            // Customer & Delivery Info Card
            Container(
              width: double.infinity,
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
                  Text(
                    widget.ListData['nama_customer'],
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF73461A),
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Divider(height: 1, color: Color(0xFFF0E5D8)),
                  const SizedBox(height: 12),

                  // Detail Rows
                  _buildDetailRow(
                    label: "Ekspedisi",
                    value: ekspedisiText,
                    showEdit: widget.ListData['foto_resi'] == "",
                    onEdit: () {
                      String? currentEkspedisi = (widget.ListData['ekspedisi'] == "" || widget.ListData['ekspedisi'] == null)
                          ? (ekspedisi_selected.isNotEmpty ? ekspedisi_selected : null)
                          : (ekspedisi_selected.isNotEmpty ? ekspedisi_selected : widget.ListData['ekspedisi']);
                      if (currentEkspedisi != null && _items_ekspedisi.contains(currentEkspedisi)) {
                        _selectedOptionEkspedisi = currentEkspedisi;
                      } else {
                        _selectedOptionEkspedisi = null;
                      }

                      showDialog(
                        context: context,
                        builder: (BuildContext context) {
                          return StatefulBuilder(
                            builder: (context, setDialogState) {
                              return AlertDialog(
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                                title: const Text(
                                  'Edit Ekspedisi',
                                  style: TextStyle(color: Color(0xFF73461A), fontWeight: FontWeight.bold),
                                ),
                                content: DropdownButtonFormField<String>(
                                  isExpanded: true,
                                  style: const TextStyle(fontSize: 14.0, color: Colors.black),
                                  hint: const Text('-- Pilih Ekspedisi --'),
                                  value: _selectedOptionEkspedisi,
                                  onChanged: (String? newValue) {
                                    setDialogState(() {
                                      _selectedOptionEkspedisi = newValue;
                                    });
                                    setState(() {
                                      if (newValue != null) {
                                        ekspedisi_selected = newValue;
                                        ekspedisi.text = newValue;
                                      }
                                    });
                                  },
                                  items: _items_ekspedisi.map<DropdownMenuItem<String>>((String value) {
                                    return DropdownMenuItem<String>(
                                      value: value,
                                      child: Text(
                                        value.replaceAll('/', ' '),
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    );
                                  }).toList(),
                                ),
                                actions: <Widget>[
                                  TextButton(
                                    onPressed: () async {
                                      _update_ekspedisi().then((value) {
                                        if (value) {
                                          const snackBar = SnackBar(
                                            content: Text('Data ekspedisi berhasil disimpan'),
                                          );
                                          Navigator.of(context).pop();
                                          ScaffoldMessenger.of(context).showSnackBar(snackBar);
                                        } else {
                                          ScaffoldMessenger.of(context).showSnackBar(
                                            const SnackBar(content: Text("Data gagal disimpan")),
                                          );
                                        }
                                      });
                                    },
                                    child: const Text('OK', style: TextStyle(color: Color(0xFF73461A), fontWeight: FontWeight.bold)),
                                  ),
                                ],
                              );
                            },
                          );
                        },
                      );
                    },
                  ),
                  const SizedBox(height: 10),

                  _buildDetailRow(
                    label: "Pengirim",
                    value: pengirimText,
                    showEdit: widget.ListData['foto_resi'] == "",
                    onEdit: () async {
                      if (_items.isEmpty) {
                        await _getDriver();
                      }
                      String? currentPengirim = (widget.ListData['deliver_by'] == "" || widget.ListData['deliver_by'] == null)
                          ? (pengirim_selected.isNotEmpty ? pengirim_selected : null)
                          : (pengirim_selected.isNotEmpty ? pengirim_selected : widget.ListData['deliver_by']);
                      if (currentPengirim != null && _items.contains(currentPengirim)) {
                        _selectedOptionDriver = currentPengirim;
                      } else {
                        _selectedOptionDriver = null;
                      }

                      showDialog(
                        context: context,
                        builder: (BuildContext context) {
                          return StatefulBuilder(
                            builder: (context, setDialogState) {
                              return AlertDialog(
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                                title: const Text(
                                  'Edit Pengirim',
                                  style: TextStyle(color: Color(0xFF73461A), fontWeight: FontWeight.bold),
                                ),
                                content: DropdownButtonFormField<String>(
                                  isExpanded: true,
                                  hint: const Text('-- Pilih Driver --'),
                                  value: _selectedOptionDriver,
                                  onChanged: (String? newValue) {
                                    setDialogState(() {
                                      _selectedOptionDriver = newValue;
                                    });
                                    setState(() {
                                      if (newValue != null) {
                                        pengirim_selected = newValue;
                                        pengirim.text = newValue;
                                      }
                                    });
                                  },
                                  items: _items.map<DropdownMenuItem<String>>((String value) {
                                    return DropdownMenuItem<String>(
                                      value: value,
                                      child: Text(
                                        value.replaceAll('/', ' '),
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    );
                                  }).toList(),
                                ),
                                actions: <Widget>[
                                  TextButton(
                                    onPressed: () {
                                      _update_pengirim().then((value) {
                                        if (value) {
                                          const snackBar = SnackBar(
                                            content: Text('Data Pengirim berhasil disimpan'),
                                          );
                                          Navigator.of(context).pop();
                                          ScaffoldMessenger.of(context).showSnackBar(snackBar);
                                        } else {
                                          ScaffoldMessenger.of(context).showSnackBar(
                                            const SnackBar(content: Text("Data gagal disimpan")),
                                          );
                                        }
                                      });
                                    },
                                    child: const Text('OK', style: TextStyle(color: Color(0xFF73461A), fontWeight: FontWeight.bold)),
                                  ),
                                ],
                              );
                            },
                          );
                        },
                      );
                    },
                  ),
                  const SizedBox(height: 10),

                  _buildDetailRow(label: "Alamat", value: widget.ListData['alamat']),
                  const SizedBox(height: 10),

                  _buildDetailRow(label: "Notes", value: widget.ListData['notes']),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // Form Resi & Upload Section
            Form(
              key: formkey,
              child: Container(
                width: double.infinity,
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
                    if (widget.ListData['foto_resi'] == "")
                      SizedBox(
                        width: double.infinity,
                        height: 44,
                        child: ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFCA9B68),
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            elevation: 0,
                          ),
                          onPressed: () {
                            _openCamera();
                          },
                          icon: const Icon(Icons.camera_alt_outlined, size: 18),
                          label: const Text('Upload Foto Resi', style: TextStyle(fontWeight: FontWeight.bold)),
                        ),
                      ),

                    if (_image != null) ...[
                      const SizedBox(height: 12),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Image.file(
                          _image!,
                          height: 180,
                          width: double.infinity,
                          fit: BoxFit.cover,
                        ),
                      ),
                    ] else if (widget.ListData['foto_resi'] != "") ...[
                      const SizedBox(height: 12),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Image.network(
                          _imageUrl!,
                          height: 180,
                          width: double.infinity,
                          fit: BoxFit.cover,
                        ),
                      ),
                    ],

                    const SizedBox(height: 16),

                    if (widget.ListData['no_resi'] == "")
                      TextFormField(
                        controller: no_resi,
                        decoration: InputDecoration(
                          labelText: "No. Resi",
                          labelStyle: const TextStyle(color: Color(0xFF73461A), fontSize: 13),
                          prefixIcon: const Icon(Icons.receipt_long_outlined, color: Color(0xFF73461A)),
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
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return "No. Resi tidak boleh kosong";
                          }
                          return null;
                        },
                      )
                    else
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFAF3EB),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: const Color(0xFFE6D7C3)),
                        ),
                        child: Row(
                          children: [
                            const Text("No. Resi : ", style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Color(0xFF73461A))),
                            Expanded(
                              child: Text(
                                widget.ListData['no_resi'],
                                style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Colors.black87),
                              ),
                            ),
                          ],
                        ),
                      ),

                    const SizedBox(height: 20),

                    if (widget.ListData['foto_resi'] == "")
                      SizedBox(
                        width: double.infinity,
                        height: 48,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF73461A),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                            elevation: 2,
                          ),
                          onPressed: () {
                            if (formkey.currentState!.validate()) {
                              _image == null
                                  ? _showAlertDialog('Info', 'Harap upload foto resi!')
                                  : _update().then((value) {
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
                                  'Selesai Pengiriman',
                                  style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15),
                                ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow({
    required String label,
    required String value,
    bool showEdit = false,
    VoidCallback? onEdit,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 90,
          child: Text(
            label,
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Colors.grey),
          ),
        ),
        const Text(" : ", style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Colors.grey)),
        Expanded(
          child: Text(
            value.isEmpty ? "-" : value,
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Colors.black87),
          ),
        ),
        if (showEdit && onEdit != null) ...[
          const SizedBox(width: 8),
          InkWell(
            onTap: onEdit,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: const Color(0xFFCA9B68),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Text(
                'Edit',
                style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ],
      ],
    );
  }
}
