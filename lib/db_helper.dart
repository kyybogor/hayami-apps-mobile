import 'package:flutter/material.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DBHelper {
  static final DBHelper _instance = DBHelper._internal();
  static Database? _database;

  factory DBHelper() {
    return _instance;
  }

  DBHelper._internal();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB();
    return _database!;
  }

  Future<Database> _initDB() async {
    String path = join(await getDatabasesPath(), 'data.db');
    return await openDatabase(
      path,
      version: 1,
      onCreate: _onCreate,
    );
  }

  Future _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE data_outbound_pick (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        no_outbound TEXT NOT NULL,
        title TEXT NOT NULL,
        body TEXT NOT NULL,
        isPicked INTEGER NOT NULL DEFAULT 0
      )
    ''');
    await db.execute('''
      CREATE TABLE data_outbound_check (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        no_outbound TEXT NOT NULL,
        sku TEXT NOT NULL,
        barcode TEXT NOT NULL,
        location TEXT NOT NULL,
        qty TEXT NOT NULL,
        qty_check TEXT NOT NULL,
        qty_check_time TEXT NULL,
        isChecked INTEGER NOT NULL DEFAULT 0
      )
    ''');
    await db.execute('''
      CREATE TABLE data_purchase_order (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        id_po TEXT NOT NULL,
        sku TEXT NOT NULL,
        barcode TEXT NOT NULL,
        qty_available TEXT NOT NULL,
        qty_order TEXT NOT NULL,
        price TEXT NOT NULL,
        total TEXT NOT NULL
      )
    ''');
  }

  Future<int> insertData(String table, Map<String, dynamic> data) async {
    final db = await database;
    return await db.insert(table, data);
  }

  Future<List<Map<String, dynamic>>> getData(
      String table, String no_outbound) async {
    final db = await database;
    return await db.query(table,
        where: 'no_outbound = ?',
        whereArgs: [no_outbound],
        orderBy: 'qty_check_time DESC');
  }

  Future<List<Map<String, dynamic>>> getDataPick(
      String table, String no_outbound) async {
    final db = await database;
    return await db
        .query(table, where: 'no_outbound = ?', whereArgs: [no_outbound]);
  }

  Map<String, dynamic> parseBarcode(String barcode) {
    String cleanBarcode = barcode.replaceAll(RegExp(r'[^\d]'), '').trim();
    if (cleanBarcode.isEmpty) {
      return {'code': barcode, 'qty': 1.0};
    }
    String code;
    double qty;
    if (cleanBarcode.length >= 8) {
      code = cleanBarcode.substring(0, cleanBarcode.length - 2);
      double parsedQty = double.tryParse(cleanBarcode.substring(cleanBarcode.length - 2)) ?? 1.0;
      qty = parsedQty > 0 ? parsedQty : 1.0;
    } else if (cleanBarcode.length == 7) {
      code = cleanBarcode.substring(0, 6);
      double parsedQty = double.tryParse(cleanBarcode.substring(6)) ?? 1.0;
      qty = parsedQty > 0 ? parsedQty : 1.0;
    } else {
      code = cleanBarcode;
      qty = 1.0;
    }
    return {'code': code, 'qty': qty};
  }

  Future<List<Map<String, dynamic>>> getDataCheck(
      String table, String no_outbound, String barcode) async {
    final db = await database;
    final parsed = parseBarcode(barcode);
    String code = parsed['code'];
    return await db.query(table,
        where: 'no_outbound = ? AND barcode LIKE ?',
        whereArgs: [no_outbound, '%$code%']);
  }

  Future<int> updateData(
      String table, int id, Map<String, dynamic> data) async {
    final db = await database;
    return await db.update(table, data, where: 'id = ?', whereArgs: [id]);
  }

  final now = DateTime.now();

  Future<void> getCheckQty(String table, String no_outbound, String barcode,
      String qty_check_time) async {
    final db = await database;

    String cleanBarcode = barcode.replaceAll(RegExp(r'[^\d]'), '').trim();
    if (cleanBarcode.isEmpty) return;

    final parsed = parseBarcode(cleanBarcode);
    String code = parsed['code'];
    double get_pcs_code = parsed['qty'];

    List<Map<String, dynamic>> result = await db.query(
      table,
      columns: ['qty', 'qty_check', 'barcode'],
      where: 'no_outbound = ? AND (barcode = ? OR barcode LIKE ? OR ? LIKE "%" || barcode || "%")',
      whereArgs: [no_outbound, code, '%$code%', cleanBarcode],
    );

    if (result.isNotEmpty) {
      double currentQty = double.tryParse(result.first['qty'].toString()) ?? 0.0;
      double currentQtyCheck = double.tryParse(result.first['qty_check'].toString()) ?? 0.0;
      if (currentQtyCheck < 0) currentQtyCheck = 0.0;

      double newQty = currentQtyCheck + get_pcs_code;

      print("DEBUG SCAN -> Scanned: '$cleanBarcode', Code: '$code', Adding PCS: +$get_pcs_code, Current QtyCheck: $currentQtyCheck, Target NewQty: $newQty, Max Qty: $currentQty");

      if (newQty > currentQty) {
        print("qty melebihi! newQty: $newQty, currentQty: $currentQty");
        throw Exception('Qty sudah melebihi!');
      } else {
        print("qty bertambah +$get_pcs_code, total baru: $newQty");
        String matchedBarcode = result.first['barcode']?.toString() ?? code;
        await db.update(
          table,
          {
            'qty_check': (newQty % 1 == 0) ? newQty.toInt().toString() : newQty.toStringAsFixed(2),
            'qty_check_time': qty_check_time
          },
          where: 'no_outbound = ? AND barcode = ?',
          whereArgs: [no_outbound, matchedBarcode],
        );
      }
    } else {
      print("barcode scan else : " + cleanBarcode);
      throw Exception('SKU ini tidak ada di Outbound ini!');
    }
  }

  Future<int> deleteData(String table, String id) async {
    final db = await database;
    return await db.delete(table, where: 'no_outbound = ?', whereArgs: [id]);
  }

  Future<void> deleteDB() async {
    String path = join(await getDatabasesPath(), 'data.db');
    await deleteDatabase(path);
  }

  Future<bool> dataExists(String table, String no_outbound) async {
    final db = await database;
    var res = await db.query(
      table,
      where: 'no_outbound = ?',
      whereArgs: [no_outbound],
    );
    return res.isNotEmpty;
  }

  Future<List<Map<String, dynamic>>> getDataPo(
      String table, String id_po) async {
    final db = await database;
    return await db.query(table,
        where: 'id_po = ?', whereArgs: [id_po], orderBy: 'id DESC');
    // where: 'id_po = ?', whereArgs: [id_po]);
  }

  Future<bool> dataExistsSku(String table, String barcode) async {
    final db = await database;

    final parsed = parseBarcode(barcode);
    String code = parsed['code'];

    print("barcode sku insert : " + code);

    var res = await db.query(
      table,
      where: 'barcode = ?',
      whereArgs: [code],
    );
    return res.isNotEmpty;
  }

  Future<int> deleteDataPo(String table, String id) async {
    final db = await database;
    return await db.delete(table, where: 'id_po = ?', whereArgs: [id]);
  }

  Future<int> deleteDataPoSku(String table, int id) async {
    final db = await database;
    return await db.delete(table, where: 'id = ?', whereArgs: [id]);
  }

  Future<int> updateDataPo(
      String table, int id, Map<String, dynamic> data) async {
    final db = await database;
    return await db.update(table, data, where: 'id = ?', whereArgs: [id]);
  }

  Future<int> updateQtySkuExistPo(
      String table, String barcode) async {
    final db = await database;

    final parsed = parseBarcode(barcode);
    String code = parsed['code'];
    double get_pcs_code = parsed['qty'];

    print("barcode sku update : " + code);

    // Mendapatkan qty saat ini
    List<Map<String, dynamic>> result = await db.query(
      table,
      columns: ['qty_order','qty_available'],
      where: 'barcode = ?',
      whereArgs: [code],
    );

    double qty_order_update = double.parse(result.first['qty_order']) + get_pcs_code;

    if(qty_order_update > double.parse(result.first['qty_available'])){
      print("qty order melebihi qty available");
      throw Exception('Qty order melebihi qty available!');
    }

    String qtyStr = (qty_order_update % 1 == 0)
        ? qty_order_update.toInt().toString()
        : qty_order_update.toString();

    return await db.update(table, {'qty_order': qtyStr},
        where: 'barcode = ?', whereArgs: [code]);
  }

  // AlertDialog _showAlertDialog(String title, String message) {
  //   // showDialog(
  //   //   context: context,
  //   //   builder: (BuildContext context) {
  //   return AlertDialog(
  //     title: Text(title),
  //     content: Text(message),
  //     actions: <Widget>[
  //       TextButton(
  //         onPressed: () {
  //           Navigator.of(context as BuildContext).pop();
  //         },
  //         child: Text('OK'),
  //       ),
  //     ],
  //   );
  // }
  // );
  // }
}
