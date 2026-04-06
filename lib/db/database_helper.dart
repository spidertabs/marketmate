// lib/db/database_helper.dart
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/user.dart';
import '../models/item.dart';

class DatabaseHelper {
  // Singleton pattern
  DatabaseHelper._internal();
  static final DatabaseHelper instance = DatabaseHelper._internal();
  factory DatabaseHelper() => instance;

  static Database? _database;

  Future<Database> get database async {
    _database ??= await _initDatabase();
    return _database!;
  }

  // ---------------------------------------------------------------------------
  // Initialise
  // ---------------------------------------------------------------------------
  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'marketmate.db');

    return openDatabase(
      path,
      version: 1,
      onCreate: _onCreate,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    // Users table
    await db.execute('''
      CREATE TABLE users (
        id       INTEGER PRIMARY KEY AUTOINCREMENT,
        name     TEXT    NOT NULL,
        email    TEXT    UNIQUE NOT NULL,
        password TEXT    NOT NULL
      )
    ''');

    // Items table
    await db.execute('''
      CREATE TABLE items (
        id          INTEGER PRIMARY KEY AUTOINCREMENT,
        seller_id   INTEGER NOT NULL,
        title       TEXT    NOT NULL,
        description TEXT,
        price       REAL    NOT NULL,
        category    TEXT,
        image_path  TEXT,
        created_at  TEXT    DEFAULT CURRENT_TIMESTAMP,
        FOREIGN KEY (seller_id) REFERENCES users(id)
      )
    ''');
  }

  // ---------------------------------------------------------------------------
  // USER operations
  // ---------------------------------------------------------------------------

  /// Insert a new user. Returns the new row id, or -1 if email already exists.
  Future<int> insertUser(User user) async {
    final db = await database;
    try {
      return await db.insert('users', user.toMap(),
          conflictAlgorithm: ConflictAlgorithm.fail);
    } catch (_) {
      return -1; // email duplicate
    }
  }

  /// Find user by email (returns null if not found).
  Future<User?> getUserByEmail(String email) async {
    final db = await database;
    final maps = await db.query(
      'users',
      where: 'email = ?',
      whereArgs: [email],
      limit: 1,
    );
    if (maps.isEmpty) return null;
    return User.fromMap(maps.first);
  }

  /// Find user by id.
  Future<User?> getUserById(int id) async {
    final db = await database;
    final maps = await db.query(
      'users',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (maps.isEmpty) return null;
    return User.fromMap(maps.first);
  }

  // ---------------------------------------------------------------------------
  // ITEM operations
  // ---------------------------------------------------------------------------

  /// Insert a new listing. Returns the new row id.
  Future<int> insertItem(Item item) async {
    final db = await database;
    return db.insert('items', item.toMap());
  }

  /// Fetch all items joined with seller name & email, newest first.
  Future<List<Item>> getAllItems() async {
    final db = await database;
    final maps = await db.rawQuery('''
      SELECT items.*,
             users.name  AS seller_name,
             users.email AS seller_email
      FROM items
      JOIN users ON items.seller_id = users.id
      ORDER BY items.created_at DESC
    ''');
    return maps.map(Item.fromMap).toList();
  }

  /// Fetch only the items posted by a specific seller.
  Future<List<Item>> getItemsByUser(int sellerId) async {
    final db = await database;
    final maps = await db.rawQuery('''
      SELECT items.*,
             users.name  AS seller_name,
             users.email AS seller_email
      FROM items
      JOIN users ON items.seller_id = users.id
      WHERE items.seller_id = ?
      ORDER BY items.created_at DESC
    ''', [sellerId]);
    return maps.map(Item.fromMap).toList();
  }

  /// Fetch a single item by id (with seller info).
  Future<Item?> getItemById(int id) async {
    final db = await database;
    final maps = await db.rawQuery('''
      SELECT items.*,
             users.name  AS seller_name,
             users.email AS seller_email
      FROM items
      JOIN users ON items.seller_id = users.id
      WHERE items.id = ?
      LIMIT 1
    ''', [id]);
    if (maps.isEmpty) return null;
    return Item.fromMap(maps.first);
  }

  /// Update an existing item.
  Future<int> updateItem(Item item) async {
    final db = await database;
    return db.update(
      'items',
      item.toMap(),
      where: 'id = ?',
      whereArgs: [item.id],
    );
  }

  /// Delete an item by id.
  Future<int> deleteItem(int id) async {
    final db = await database;
    return db.delete('items', where: 'id = ?', whereArgs: [id]);
  }
}
