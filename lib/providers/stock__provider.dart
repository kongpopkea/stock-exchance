// lib/providers/transaction_provider.dart
import 'package:flutter/foundation.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import '../models/stock_item.dart';
import 'dart:convert';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';  // ✅ ทำให้ Share ใช้งานได้
import 'package:cross_file/cross_file.dart';  // ✅ ทำให้ XFile รู้จัก (บางเวอร์ชันต้องใส่)




class StockProvider with ChangeNotifier {
  static const String _dbName = 'stocks.db';
  static const String _tableName = 'stocks';
  Database? _db;

  List<StockItem> _items = [];
  List<StockItem> get items => _items;

  // -------- Search/Filter/Sort --------
  String _keyword = '';
  bool _onlyFavorites = false;
  String _sortKey = 'symbol'; // symbol | lastPrice | changePercent | updatedAt
  bool _sortAsc = true;

  String get keyword => _keyword;
  bool get onlyFavorites => _onlyFavorites;
  String get sortKey => _sortKey;
  bool get sortAsc => _sortAsc;

  set keyword(String v) { _keyword = v; fetchAndSet(); }
  set onlyFavorites(bool v) { _onlyFavorites = v; fetchAndSet(); }
  void setSort({required String key, required bool asc}) {
    _sortKey = key; _sortAsc = asc; fetchAndSet();
  }

  Future<void> _initDb() async {
    if (_db != null) return;
    final dbPath = await getDatabasesPath();
    _db = await openDatabase(
      join(dbPath, _dbName),
      version: 2,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE $_tableName (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            symbol TEXT NOT NULL,
            companyName TEXT NOT NULL,
            market TEXT NOT NULL,
            sector TEXT NOT NULL,
            lastPrice REAL NOT NULL,
            changePercent REAL NOT NULL,
            volume INTEGER NOT NULL,
            updatedAt TEXT NOT NULL,
            note TEXT,
            isFavorite INTEGER NOT NULL DEFAULT 0
          )
        ''');
      },
      onUpgrade: (db, oldV, newV) async {
        if (oldV < 2) {
          await db.execute('ALTER TABLE $_tableName ADD COLUMN isFavorite INTEGER NOT NULL DEFAULT 0');
        }
      },
    );
  }

  StockProvider() {
    fetchAndSet();
  }

  Future<void> fetchAndSet() async {
    await _initDb();

    // WHERE
    final whereBuf = <String>[];
    final args = <Object?>[];
    if (_keyword.isNotEmpty) {
      whereBuf.add('(symbol LIKE ? OR companyName LIKE ? OR sector LIKE ? OR market LIKE ?)');
      args.addAll(List.filled(4, '%$_keyword%'));
    }
    if (_onlyFavorites) {
      whereBuf.add('isFavorite = 1');
    }
    final whereSql = whereBuf.isEmpty ? '' : 'WHERE ${whereBuf.join(' AND ')}';

    // ORDER BY
    final key = switch (_sortKey) {
      'lastPrice' => 'lastPrice',
      'changePercent' => 'changePercent',
      'updatedAt' => 'updatedAt',
      _ => 'symbol',
    };
    final dir = _sortAsc ? 'ASC' : 'DESC';

    final List<Map<String, dynamic>> data = await _db!.rawQuery(
      'SELECT * FROM $_tableName $whereSql ORDER BY $key $dir',
      args,
    );
    _items = data.map((e) => StockItem.fromMap(e)).toList();
    notifyListeners();
  }

  Future<void> insert(StockItem s) async {
    await _initDb();
    await _db!.insert(_tableName, s.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace);
    await fetchAndSet();
  }

  Future<void> update(StockItem s) async {
    await _initDb();
    await _db!.update(_tableName, s.toMap(),
        where: 'id = ?', whereArgs: [s.id],
        conflictAlgorithm: ConflictAlgorithm.replace);
    await fetchAndSet();
  }

  Future<void> delete(int id) async {
    await _initDb();
    await _db!.delete(_tableName, where: 'id = ?', whereArgs: [id]);
    await fetchAndSet();
  }

  Future<void> toggleFavorite(int id, bool value) async {
    await _initDb();
    await _db!.update(_tableName, {'isFavorite': value ? 1 : 0},
        where: 'id = ?', whereArgs: [id]);
    await fetchAndSet();
  }

  // -------- summaries --------
  Future<Map<String, int>> countBySector() async {
    await _initDb();
    final res = await _db!.rawQuery(
        'SELECT sector, COUNT(*) c FROM $_tableName GROUP BY sector ORDER BY c DESC');
    return { for (final r in res) r['sector'] as String : (r['c'] as int) };
  }

  Future<Map<String, int>> countByMarket() async {
    await _initDb();
    final res = await _db!.rawQuery(
        'SELECT market, COUNT(*) c FROM $_tableName GROUP BY market ORDER BY c DESC');
    return { for (final r in res) r['market'] as String : (r['c'] as int) };
  }

  // -------- CSV export/share --------
  String _csvEscape(String s) {
    final needQuote = s.contains(',') || s.contains('"') || s.contains('\n');
    var out = s;
    if (s.contains('"')) out = s.replaceAll('"', '""');
    return needQuote ? '"$out"' : out;
  }

  String generateCsv() {
    final headers = [
      'id','symbol','companyName','market','sector','lastPrice',
      'changePercent','volume','updatedAt','note','isFavorite'
    ];
    final rows = <String>[];
    rows.add(headers.join(','));
    for (final it in _items) {
      rows.add([
        it.id?.toString() ?? '',
        _csvEscape(it.symbol),
        _csvEscape(it.companyName),
        it.market,
        it.sector,
        it.lastPrice.toString(),
        it.changePercent.toString(),
        it.volume.toString(),
        it.updatedAt.toIso8601String(),
        _csvEscape(it.note ?? ''),
        it.isFavorite ? '1' : '0'
      ].join(','));
    }
    return rows.join('\n');
  }

  /// บันทึกไฟล์ CSV ลงโฟลเดอร์เอกสารของแอป แล้วเปิด Share sheet
  Future<String> exportCsvAndShare() async {
    await _initDb();
    await fetchAndSet();
    final csv = generateCsv();
    final dir = await getApplicationDocumentsDirectory();
    final f = File(join(dir.path, 'stocks_export.csv'));
    await f.writeAsString(csv, encoding: utf8);
    await Share.shareXFiles([XFile(f.path)], text: 'Stocks export');
    return f.path;
  }
}
