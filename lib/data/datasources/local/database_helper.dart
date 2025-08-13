import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import 'dart:io';

class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  factory DatabaseHelper() => _instance;
  DatabaseHelper._internal();

  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    // Initialize sqflite_ffi for Windows
    if (Platform.isWindows || Platform.isLinux || Platform.isMacOS) {
      sqfliteFfiInit();
      databaseFactory = databaseFactoryFfi;
    }

    String path;
    if (Platform.isWindows || Platform.isLinux || Platform.isMacOS) {
      // For desktop platforms, use documents directory
      final documentsDir = await getApplicationDocumentsDirectory();
      path = join(documentsDir.path, 'odoo_pos.db');
    } else {
      // For mobile platforms, use the default database path
      path = join(await getDatabasesPath(), 'odoo_pos.db');
    }
    
    return await openDatabase(path, version: 1, onCreate: _onCreate);
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE products(
        id INTEGER PRIMARY KEY,
        name TEXT NOT NULL,
        barcode TEXT,
        price REAL NOT NULL,
        cost REAL,
        category_id INTEGER,
        image_url TEXT,
        available_quantity REAL,
        uom TEXT,
        tax_ids TEXT,
        active INTEGER DEFAULT 1,
        synced INTEGER DEFAULT 0,
        last_sync TEXT
      )
    ''');
    await db.execute('''
      CREATE TABLE categories(
        id INTEGER PRIMARY KEY,
        name TEXT NOT NULL,
        parent_id INTEGER,
        sequence INTEGER,
        image_url TEXT
      )
    ''');
    await db.execute('''
      CREATE TABLE customers(
        id INTEGER PRIMARY KEY,
        name TEXT NOT NULL,
        email TEXT,
        phone TEXT,
        street TEXT,
        city TEXT,
        country TEXT,
        vat TEXT,
        barcode TEXT,
        synced INTEGER DEFAULT 0
      )
    ''');
    await db.execute('''
      CREATE TABLE orders(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        odoo_id INTEGER,
        name TEXT NOT NULL,
        customer_id INTEGER,
        date_order TEXT NOT NULL,
        amount_total REAL NOT NULL,
        amount_tax REAL,
        amount_paid REAL,
        state TEXT,
        session_id INTEGER,
        user_id INTEGER,
        synced INTEGER DEFAULT 0,
        offline INTEGER DEFAULT 0,
        FOREIGN KEY (customer_id) REFERENCES customers (id)
      )
    ''');
    await db.execute('''
      CREATE TABLE order_lines(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        order_id INTEGER NOT NULL,
        product_id INTEGER NOT NULL,
        qty REAL NOT NULL,
        price_unit REAL NOT NULL,
        discount REAL DEFAULT 0,
        price_subtotal REAL NOT NULL,
        price_subtotal_incl REAL NOT NULL,
        FOREIGN KEY (order_id) REFERENCES orders (id),
        FOREIGN KEY (product_id) REFERENCES products (id)
      )
    ''');
    await db.execute('''
      CREATE TABLE payments(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        order_id INTEGER NOT NULL,
        amount REAL NOT NULL,
        payment_method TEXT NOT NULL,
        payment_date TEXT NOT NULL,
        FOREIGN KEY (order_id) REFERENCES orders (id)
      )
    ''');
    await db.execute('''
      CREATE TABLE sessions(
        id INTEGER PRIMARY KEY,
        name TEXT NOT NULL,
        pos_config_id TEXT,
        pos_config_name TEXT,
        cash_register_id TEXT,
        cash_register_name TEXT,
        user_id TEXT,
        user_name TEXT,
        user_role TEXT,
        start_at TEXT,
        stop_at TEXT,
        state TEXT DEFAULT 'open',
        cash_register_balance_start REAL,
        cash_register_balance_end REAL
      )
    ''');
    await db.execute('''
      CREATE TABLE sync_queue(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        entity_type TEXT NOT NULL,
        entity_id INTEGER NOT NULL,
        action TEXT NOT NULL,
        data TEXT NOT NULL,
        created_at TEXT NOT NULL,
        synced INTEGER DEFAULT 0
      )
    ''');
  }

  Future<void> clearDatabase() async {
    final db = await database;
    final tables = ['products','categories','customers','orders',
                   'order_lines','payments','sessions','sync_queue'];
    for (final t in tables) {
      await db.delete(t);
    }
  }
}
