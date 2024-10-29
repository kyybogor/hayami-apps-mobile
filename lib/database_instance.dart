
import 'dart:io';

import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';

class DatabaseInstance {
  final String _databaseName = 'hayami_inbound_apps';
  final int _databaseVersion = 1;

  // table inbound
  final String tableInbound = 'tb_inbound';

  final String id = '_id';
  final String no_inbound = 'no_inbound';
  final String tgl_inbound = 'tgl_inbound';

  // table product
  final String tableProduct = 'tb_product';
  final String sku = 'sku';
  final String barcode = 'barcode';
  final String barcode_rak = 'barcode_rak';

  Database? _database;
  Future<Database> database() async{
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future _initDatabase() async {
    Directory documentDirectory = await getApplicationDocumentsDirectory();
    String path = join(documentDirectory.path, _databaseName);
    return openDatabase(path, version: _databaseVersion, onCreate: _onCreate);
  }

  Future _onCreate(Database db, int version) async {
    await db.execute(
      'CREATE TABLE $tableInbound ($id INTEGER PRIMARY KEY, name TEXT, value INTEGER, num REAL)');
  }

}