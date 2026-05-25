import 'package:sqflite/sqflite.dart';
import '../models/bill_collection.dart';

class CollectionService {
  static final CollectionService _instance = CollectionService._internal();
  Database? _db;

  factory CollectionService() => _instance;
  CollectionService._internal();

  Future<Database> get database async {
    _db ??= await _initDatabase();
    return _db!;
  }

  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = '${dbPath}bill_collection.db';

    return openDatabase(
      path,
      version: 1,
      onCreate: _onCreate,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE bill_collections (
        id TEXT PRIMARY KEY,
        denomination REAL,
        currency TEXT,
        country TEXT,
        year_issued INTEGER,
        serial_number TEXT,
        condition TEXT,
        notes TEXT,
        image_path TEXT,
        acquisition_date TEXT,
        estimated_value REAL,
        rare BOOLEAN DEFAULT 0,
        created_at TEXT,
        updated_at TEXT
      )
    ''');
  }

  /// Agregar billete a colección
  Future<String> addToCollection(BillCollection bill) async {
    final db = await database;
    await db.insert('bill_collections', bill.toMap());
    return bill.id;
  }

  /// Obtener todos los billetes
  Future<List<BillCollection>> getAllBills() async {
    final db = await database;
    final maps = await db.query('bill_collections',
        orderBy: 'created_at DESC');
    return maps.map((m) => BillCollection.fromMap(m)).toList();
  }

  /// Buscar billete por serie
  Future<BillCollection?> getBillBySerial(String serial) async {
    final db = await database;
    final result = await db.query(
      'bill_collections',
      where: 'serial_number = ?',
      whereArgs: [serial],
    );
    return result.isNotEmpty ? BillCollection.fromMap(result.first) : null;
  }

  /// Actualizar billete
  Future<int> updateBill(BillCollection bill) async {
    final db = await database;
    return db.update(
      'bill_collections',
      bill.toMap(),
      where: 'id = ?',
      whereArgs: [bill.id],
    );
  }

  /// Eliminar billete
  Future<int> deleteBill(String id) async {
    final db = await database;
    return db.delete(
      'bill_collections',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  /// Obtener estadísticas de colección
  Future<Map<String, dynamic>> getCollectionStats() async {
    final db = await database;
    final bills = await getAllBills();

    double totalValue = 0;
    int rareCount = 0;
    final currencies = <String>{};

    for (final bill in bills) {
      totalValue += bill.estimatedValue ?? 0;
      if (bill.rare) rareCount++;
      currencies.add(bill.currency);
    }

    return {
      'totalBills': bills.length,
      'totalValue': totalValue,
      'rareBills': rareCount,
      'currencies': currencies.length,
      'averageValue': bills.isEmpty ? 0 : totalValue / bills.length,
    };
  }

  /// Buscar billetes raros
  Future<List<BillCollection>> getRareBills() async {
    final db = await database;
    final maps = await db.query(
      'bill_collections',
      where: 'rare = ?',
      whereArgs: [1],
      orderBy: 'estimated_value DESC',
    );
    return maps.map((m) => BillCollection.fromMap(m)).toList();
  }

  Future<void> close() async {
    await _db?.close();
  }
}