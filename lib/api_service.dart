import 'dart:convert';
import 'package:http/http.dart' as http;

class APIService {
  String _formatQtyWithLusin(dynamic rawQty) {
    if (rawQty == null || rawQty.toString().isEmpty) return "0 PCS / 0 Lusin";
    double pcs = double.tryParse(rawQty.toString()) ?? 0.0;
    double lusin = pcs / 12.0;

    String pcsText = (pcs % 1 == 0) ? pcs.toInt().toString() : pcs.toStringAsFixed(2);
    String lusinText = (lusin % 1 == 0) ? lusin.toInt().toString() : lusin.toStringAsFixed(2);

    return "$pcsText PCS / $lusinText Lusin";
  }

  Future<List<Map<String, dynamic>>> fetchData(String no_inbound) async {
    final uri = Uri.parse(
        'https://hayami.id/apps/erp/api-hayami/get_products_outbound.php?no_outbound=$no_inbound&code=');
    final response =
        await http.get(uri, headers: {"Access-Control-Allow-Origin": "*"});

    if (response.statusCode == 200) {
      List<dynamic> jsonData = json.decode(response.body);
      return jsonData
          .map((item) => {
                'no_outbound': no_inbound,
                'title': item['sku'],
                'body':
                    "${item['suggestion']} - ${_formatQtyWithLusin(item['qty'])}",
                'isPicked': 0
              })
          .toList();
    } else {
      throw Exception('Failed to load data');
    }
  }

  Future<List<Map<String, dynamic>>> fetchDataCheck(String no_inbound, String code) async {
    final uri = Uri.parse(
        'https://hayami.id/apps/erp/api-hayami/get_products_outbound.php?no_outbound=$no_inbound&code=$code');
    final response =
        await http.get(uri, headers: {"Access-Control-Allow-Origin": "*"});

    if (response.statusCode == 200) {
      List<dynamic> jsonData = json.decode(response.body);
      return jsonData.map((item) => {
        'no_outbound': no_inbound,
        'sku': item['sku'] ?? '', 
        'barcode': item['barcode'] ?? '', 
        'location': item['suggestion'] ?? '', 
        'qty': item['qty']?.toString() ?? '0',
        'qty_check': (item['qty_check'] == null ||
                item['qty_check'].toString().isEmpty ||
                (double.tryParse(item['qty_check'].toString()) ?? 0) < 0)
            ? '0'
            : item['qty_check'].toString(),
        'isChecked': 0
      }).toList();
    } else {
      throw Exception('Failed to load data');
    }
  }

  Future<List<Map<String, dynamic>>> fetchDataPo(String id_user, String code) async {
    final uri = Uri.parse(
        'https://hayami.id/apps/erp/api-hayami/get_result_scan_po.php?code=$code');
    final response =
        await http.get(uri, headers: {"Access-Control-Allow-Origin": "*"});
    
    String cleanBarcode = code.replaceAll(RegExp(r'[^\d]'), '').trim();
    String barcode;
    if (cleanBarcode.length >= 8) {
      barcode = cleanBarcode.substring(0, cleanBarcode.length - 2);
    } else if (cleanBarcode.length == 7) {
      barcode = cleanBarcode.substring(0, 6);
    } else {
      barcode = cleanBarcode;
    }


    if (response.statusCode == 200) {
      print(response.body);
      List<dynamic> jsonData = json.decode(response.body);
      return jsonData.map((item) => {'sku': item['sku'], 
                                    'barcode': barcode, 
                                    'id_po': id_user, 
                                    'qty_available': item['total_available'],
                                    'qty_order':item['lusin_code'],
                                    'price':item['harga'],
                                    'total':'0'
                                    }).toList();
    } else {
      throw Exception('Failed to load data');
    }
  }

  Future<List<Map<String, dynamic>>> fetchDataPoBySku(String id_user, String sku) async {
    final uri = Uri.parse(
        'https://hayami.id/apps/erp/api-hayami/get_result_search_by_sku_po.php?sku=$sku');
    final response =
        await http.get(uri, headers: {"Access-Control-Allow-Origin": "*"});
    
    if (response.statusCode == 200) {
      print(response.body);
      List<dynamic> jsonData = json.decode(response.body);
      return jsonData.map((item) => {'sku': sku, 
                                    'barcode': item['barcode'], 
                                    'id_po': id_user, 
                                    'qty_available': item['total_available'],
                                    'qty_order':item['lusin_code'],
                                    'price':item['harga'],
                                    'total':'0'
                                    }).toList();
    } else {
      throw Exception('Failed to load data');
    }
  }
}
