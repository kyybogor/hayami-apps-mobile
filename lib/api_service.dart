import 'dart:convert';
import 'package:http/http.dart' as http;

class APIService {
  Future<List<Map<String, dynamic>>> fetchData(String no_inbound) async {
    // var url = 'https://hayami.id/apps/erp/api-hayami-dev/get_outbound.php';
    // var response = await http.get(Uri.parse(url));
    // final response = await http.get(Uri.parse('https://jsonplaceholder.typicode.com/posts'));
    final uri = Uri.http(
        'hayami.id',
        '/apps/erp/api-hayami-dev/get_products_outbound.php',
        {"no_outbound": no_inbound, "code": ''});
    final response =
        await http.get(uri, headers: {"Access-Control-Allow-Origin": "*"});

    if (response.statusCode == 200) {
      List<dynamic> jsonData = json.decode(response.body);
      return jsonData.map((item) => {'no_outbound': no_inbound,'title': item['sku'], 'body': item['suggestion'] + " - " + item['qty'] + " Lusin",'isPicked': 0}).toList();
    } else {
      throw Exception('Failed to load data');
    }
  }

  Future<List<Map<String, dynamic>>> fetchDataCheck(String no_inbound, String code) async {
    // var url = 'https://hayami.id/apps/erp/api-hayami-dev/get_outbound.php';
    // var response = await http.get(Uri.parse(url));
    // final response = await http.get(Uri.parse('https://jsonplaceholder.typicode.com/posts'));
    final uri = Uri.http(
        'hayami.id',
        '/apps/erp/api-hayami-dev/get_products_outbound.php',
        {"no_outbound": no_inbound, "code": code});
    final response =
        await http.get(uri, headers: {"Access-Control-Allow-Origin": "*"});

    if (response.statusCode == 200) {
      List<dynamic> jsonData = json.decode(response.body);
      return jsonData.map((item) => {'no_outbound': no_inbound,
                                    'sku': item['sku'], 
                                    'barcode': item['barcode'], 
                                    'location': item['suggestion'], 
                                    'qty': item['qty'],
                                    'qty_check': item['qty_check'],
                                    'isChecked': 0}).toList();
    } else {
      throw Exception('Failed to load data');
    }
  }

  Future<List<Map<String, dynamic>>> fetchDataPo(String id_user, String code) async {
    final uri = Uri.http(
        'hayami.id',
        '/apps/erp/api-hayami-dev/get_result_scan_po.php',
        {"code": code});
    final response =
        await http.get(uri, headers: {"Access-Control-Allow-Origin": "*"});
    
    String barcode = code.substring(0, code.length - 2);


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
}
