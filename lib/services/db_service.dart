import 'dart:async';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import '../models/product.dart';

class DBService {
  final Database db;
  DBService._(this.db);

  static Future<DBService> create() async {
    final documentsDirectory = await getApplicationDocumentsDirectory();
    final path = join(documentsDirectory.path, 'fitscan.db');
    final db = await openDatabase(path, version: 1, onCreate: (db, v) async {
      await db.execute('''
        CREATE TABLE products (
          barcode TEXT PRIMARY KEY,
          productName TEXT,
          servingSizeGrams REAL,
          caloriesPer100g REAL,
          proteinPer100g REAL,
          fatPer100g REAL,
          carbsPer100g REAL,
          scannedAt INTEGER
        )
      ''');
      await db.execute('''
        CREATE TABLE consumed (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          barcode TEXT,
          grams REAL,
          addedAt INTEGER
        )
      ''');
    });
    return DBService._(db);
  }

  Future<void> insertOrReplaceProduct(Product p) async {
    await db.insert('products', p.toMap(), conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<Product?> getProductByBarcode(String barcode) async {
    final maps = await db.query('products', where: 'barcode = ?', whereArgs: [barcode]);
    if (maps.isEmpty) return null;
    return Product.fromMap(maps.first);
  }

  Future<int> addConsumed(String barcode, double grams) async {
    return await db.insert('consumed', {
      'barcode': barcode,
      'grams': grams,
      'addedAt': DateTime.now().millisecondsSinceEpoch,
    });
  }

  Future<List<Map<String, dynamic>>> consumedForDate(DateTime date) async {
    final start = DateTime(date.year, date.month, date.day).millisecondsSinceEpoch;
    final end = DateTime(date.year, date.month, date.day, 23, 59, 59).millisecondsSinceEpoch;
    return await db.query('consumed', where: 'addedAt BETWEEN ? AND ?', whereArgs: [start, end], orderBy: 'addedAt DESC');
  }
}
