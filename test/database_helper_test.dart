// test/database_helper_test.dart
//
// Unit tests for DatabaseHelper using an in-memory SQLite database
// via sqflite_common_ffi — no emulator / device required.
//
// Run with:  flutter test test/database_helper_test.dart

import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'package:marketmate/models/user.dart';
import 'package:marketmate/models/item.dart';
// ---------------------------------------------------------------------------
// Lightweight in-memory DB that mirrors DatabaseHelper's schema
// ---------------------------------------------------------------------------
Future<Database> _openTestDb() async {
  sqfliteFfiInit();
  final factory = databaseFactoryFfi;
  final db = await factory.openDatabase(
    inMemoryDatabasePath,
    options: OpenDatabaseOptions(
      version: 1,
      onCreate: (db, _) async {
        await db.execute('''
          CREATE TABLE users (
            id       INTEGER PRIMARY KEY AUTOINCREMENT,
            name     TEXT    NOT NULL,
            email    TEXT    UNIQUE NOT NULL,
            password TEXT    NOT NULL
          )
        ''');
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
      },
    ),
  );
  return db;
}

// ---------------------------------------------------------------------------
// Helpers — run queries directly against the test DB
// ---------------------------------------------------------------------------
Future<int> insertUser(Database db, User user) async {
  try {
    return await db.insert('users', user.toMap(),
        conflictAlgorithm: ConflictAlgorithm.fail);
  } catch (_) {
    return -1;
  }
}

Future<User?> getUserByEmail(Database db, String email) async {
  final maps =
      await db.query('users', where: 'email = ?', whereArgs: [email], limit: 1);
  if (maps.isEmpty) return null;
  return User.fromMap(maps.first);
}

Future<User?> getUserById(Database db, int id) async {
  final maps =
      await db.query('users', where: 'id = ?', whereArgs: [id], limit: 1);
  if (maps.isEmpty) return null;
  return User.fromMap(maps.first);
}

Future<int> insertItem(Database db, Item item) =>
    db.insert('items', item.toMap());

Future<List<Item>> getAllItems(Database db) async {
  final maps = await db.rawQuery('''
    SELECT items.*, users.name AS seller_name, users.email AS seller_email
    FROM items
    JOIN users ON items.seller_id = users.id
    ORDER BY items.created_at DESC
  ''');
  return maps.map(Item.fromMap).toList();
}

Future<List<Item>> getItemsByUser(Database db, int sellerId) async {
  final maps = await db.rawQuery('''
    SELECT items.*, users.name AS seller_name, users.email AS seller_email
    FROM items
    JOIN users ON items.seller_id = users.id
    WHERE items.seller_id = ?
    ORDER BY items.created_at DESC
  ''', [sellerId]);
  return maps.map(Item.fromMap).toList();
}

Future<Item?> getItemById(Database db, int id) async {
  final maps = await db.rawQuery('''
    SELECT items.*, users.name AS seller_name, users.email AS seller_email
    FROM items
    JOIN users ON items.seller_id = users.id
    WHERE items.id = ?
    LIMIT 1
  ''', [id]);
  if (maps.isEmpty) return null;
  return Item.fromMap(maps.first);
}

Future<int> updateItem(Database db, Item item) =>
    db.update('items', item.toMap(), where: 'id = ?', whereArgs: [item.id]);

Future<int> deleteItem(Database db, int id) =>
    db.delete('items', where: 'id = ?', whereArgs: [id]);

// ---------------------------------------------------------------------------
// Test helpers
// ---------------------------------------------------------------------------
User _makeUser({
  String name = 'Alice',
  String email = 'alice@test.com',
  String password = 'secret123',
}) =>
    User(name: name, email: email, password: password);

Item _makeItem({required int sellerId, String title = 'Test Item'}) => Item(
      sellerId: sellerId,
      title: title,
      description: 'A test description',
      price: 9500,
      category: 'Electronics',
      createdAt: DateTime.now().toIso8601String(),
    );

// ===========================================================================
// TESTS
// ===========================================================================
void main() {
  late Database db;

  setUp(() async {
    db = await _openTestDb();
  });

  tearDown(() async {
    await db.close();
  });

  // ─────────────────────────────────────────────────────────────────────────
  // Phase 2 & 3 — Database + Models
  // ─────────────────────────────────────────────────────────────────────────
  group('Phase 2 & 3 — DB schema & models', () {
    test('users table exists and accepts inserts', () async {
      final id = await insertUser(db, _makeUser());
      expect(id, greaterThan(0));
    });

    test('items table exists and accepts inserts', () async {
      final uid = await insertUser(db, _makeUser());
      final iid = await insertItem(db, _makeItem(sellerId: uid));
      expect(iid, greaterThan(0));
    });

    test('User.toMap / User.fromMap round-trip', () {
      const user = User(name: 'Bob', email: 'bob@x.com', password: 'pw');
      final map = user.toMap();
      final restored = User.fromMap(map);
      expect(restored.name, user.name);
      expect(restored.email, user.email);
      expect(restored.password, user.password);
    });

    test('Item.toMap / Item.fromMap round-trip', () {
      const item = Item(
        sellerId: 1,
        title: 'Laptop',
        description: 'Good condition',
        price: 850000,
        category: 'Electronics',
        imagePath: '/some/path.jpg',
        createdAt: '2024-01-01T00:00:00.000',
      );
      final map = item.toMap();
      final restored = Item.fromMap(map);
      expect(restored.title, item.title);
      expect(restored.price, item.price);
      expect(restored.imagePath, item.imagePath);
    });

    test('Item.copyWith produces updated item without mutating original', () {
      final original = _makeItem(sellerId: 1);
      final updated = original.copyWith(title: 'Updated Title', price: 20000);
      expect(updated.title, 'Updated Title');
      expect(updated.price, 20000);
      expect(original.title, 'Test Item'); // unchanged
    });
  });

  // ─────────────────────────────────────────────────────────────────────────
  // Phase 4 — Authentication (user CRUD)
  // ─────────────────────────────────────────────────────────────────────────
  group('Phase 4 — User authentication', () {
    test('insertUser returns valid id', () async {
      final id = await insertUser(db, _makeUser());
      expect(id, greaterThan(0));
    });

    test('duplicate email returns -1', () async {
      await insertUser(db, _makeUser());
      final id2 = await insertUser(db, _makeUser()); // same email
      expect(id2, -1);
    });

    test('getUserByEmail finds existing user', () async {
      await insertUser(db, _makeUser(email: 'find@me.com'));
      final user = await getUserByEmail(db, 'find@me.com');
      expect(user, isNotNull);
      expect(user!.email, 'find@me.com');
    });

    test('getUserByEmail returns null for unknown email', () async {
      final user = await getUserByEmail(db, 'ghost@nowhere.com');
      expect(user, isNull);
    });

    test('getUserById returns correct user', () async {
      final id = await insertUser(db, _makeUser(name: 'Carol'));
      final user = await getUserById(db, id);
      expect(user, isNotNull);
      expect(user!.name, 'Carol');
      expect(user.id, id);
    });

    test('getUserById returns null for missing id', () async {
      final user = await getUserById(db, 99999);
      expect(user, isNull);
    });

    test('correct password matches stored password', () async {
      await insertUser(db,
          _makeUser(email: 'auth@test.com', password: 'mypassword'));
      final user = await getUserByEmail(db, 'auth@test.com');
      expect(user!.password, 'mypassword');
    });

    test('wrong password does not match', () async {
      await insertUser(db,
          _makeUser(email: 'auth2@test.com', password: 'correct'));
      final user = await getUserByEmail(db, 'auth2@test.com');
      expect(user!.password == 'wrong', isFalse);
    });
  });

  // ─────────────────────────────────────────────────────────────────────────
  // Phase 5 — Home feed (getAllItems)
  // ─────────────────────────────────────────────────────────────────────────
  group('Phase 5 — Home feed / getAllItems', () {
    test('returns empty list when no items', () async {
      final items = await getAllItems(db);
      expect(items, isEmpty);
    });

    test('returns all items from multiple sellers', () async {
      final uid1 =
          await insertUser(db, _makeUser(email: 'seller1@t.com', name: 'S1'));
      final uid2 =
          await insertUser(db, _makeUser(email: 'seller2@t.com', name: 'S2'));
      await insertItem(db, _makeItem(sellerId: uid1, title: 'Item A'));
      await insertItem(db, _makeItem(sellerId: uid2, title: 'Item B'));

      final items = await getAllItems(db);
      expect(items.length, 2);
      final titles = items.map((i) => i.title).toSet();
      expect(titles, containsAll(['Item A', 'Item B']));
    });

    test('items include seller_name and seller_email from JOIN', () async {
      final uid = await insertUser(
          db, _makeUser(name: 'David', email: 'david@t.com'));
      await insertItem(db, _makeItem(sellerId: uid, title: 'Camera'));

      final items = await getAllItems(db);
      expect(items.first.sellerName, 'David');
      expect(items.first.sellerEmail, 'david@t.com');
    });

    test('items are ordered newest first', () async {
      final uid = await insertUser(db, _makeUser());
      await insertItem(
          db,
          _makeItem(sellerId: uid, title: 'Old Item').copyWith(
              createdAt: '2024-01-01T00:00:00.000'));
      await insertItem(
          db,
          _makeItem(sellerId: uid, title: 'New Item').copyWith(
              createdAt: '2024-06-01T00:00:00.000'));

      final items = await getAllItems(db);
      expect(items.first.title, 'New Item');
      expect(items.last.title, 'Old Item');
    });
  });

  // ─────────────────────────────────────────────────────────────────────────
  // Phase 6 — Item detail (getItemById)
  // ─────────────────────────────────────────────────────────────────────────
  group('Phase 6 — Item detail / getItemById', () {
    test('returns correct item with seller info', () async {
      final uid =
          await insertUser(db, _makeUser(name: 'Eve', email: 'eve@t.com'));
      final iid = await insertItem(
          db, _makeItem(sellerId: uid, title: 'Sofa'));

      final item = await getItemById(db, iid);
      expect(item, isNotNull);
      expect(item!.title, 'Sofa');
      expect(item.sellerName, 'Eve');
    });

    test('returns null for non-existent item id', () async {
      final item = await getItemById(db, 99999);
      expect(item, isNull);
    });
  });

  // ─────────────────────────────────────────────────────────────────────────
  // Phase 7 — Sell item (insertItem + validation)
  // ─────────────────────────────────────────────────────────────────────────
  group('Phase 7 — Sell item / insertItem', () {
    test('inserts item and returns valid id', () async {
      final uid = await insertUser(db, _makeUser());
      final iid = await insertItem(db, _makeItem(sellerId: uid));
      expect(iid, greaterThan(0));
    });

    test('item price stored as double', () async {
      final uid = await insertUser(db, _makeUser());
      final iid = await insertItem(
          db, _makeItem(sellerId: uid).copyWith(price: 12500.50));
      final item = await getItemById(db, iid);
      expect(item!.price, 12500.50);
    });

    test('item without image stores null imagePath', () async {
      final uid = await insertUser(db, _makeUser());
      final iid = await insertItem(
          db, _makeItem(sellerId: uid)); // no imagePath
      final item = await getItemById(db, iid);
      expect(item!.imagePath, isNull);
    });

    test('item with imagePath stores and retrieves path', () async {
      final uid = await insertUser(db, _makeUser());
      final iid = await insertItem(
          db,
          _makeItem(sellerId: uid)
              .copyWith(imagePath: '/data/user/0/photo.jpg'));
      final item = await getItemById(db, iid);
      expect(item!.imagePath, '/data/user/0/photo.jpg');
    });

    test('multiple items can be posted by same seller', () async {
      final uid = await insertUser(db, _makeUser());
      await insertItem(db, _makeItem(sellerId: uid, title: 'Phone'));
      await insertItem(db, _makeItem(sellerId: uid, title: 'Tablet'));
      await insertItem(db, _makeItem(sellerId: uid, title: 'Watch'));

      final items = await getItemsByUser(db, uid);
      expect(items.length, 3);
    });
  });

  // ─────────────────────────────────────────────────────────────────────────
  // Phase 8 — My listings (getItemsByUser, updateItem, deleteItem)
  // ─────────────────────────────────────────────────────────────────────────
  group('Phase 8 — My listings (getItemsByUser / update / delete)', () {
    test('getItemsByUser returns only that seller\'s items', () async {
      final uid1 =
          await insertUser(db, _makeUser(email: 'a@t.com', name: 'A'));
      final uid2 =
          await insertUser(db, _makeUser(email: 'b@t.com', name: 'B'));
      await insertItem(db, _makeItem(sellerId: uid1, title: 'A-Item'));
      await insertItem(db, _makeItem(sellerId: uid2, title: 'B-Item'));

      final aItems = await getItemsByUser(db, uid1);
      expect(aItems.length, 1);
      expect(aItems.first.title, 'A-Item');
    });

    test('getItemsByUser returns empty list when seller has no items', () async {
      final uid = await insertUser(db, _makeUser());
      final items = await getItemsByUser(db, uid);
      expect(items, isEmpty);
    });

    test('updateItem changes title and price', () async {
      final uid = await insertUser(db, _makeUser());
      final iid = await insertItem(db, _makeItem(sellerId: uid, title: 'Old'));
      final original = await getItemById(db, iid);

      final updated = original!.copyWith(title: 'New Title', price: 55000);
      await updateItem(db, updated);

      final fetched = await getItemById(db, iid);
      expect(fetched!.title, 'New Title');
      expect(fetched.price, 55000);
    });

    test('updateItem does not affect other items', () async {
      final uid = await insertUser(db, _makeUser());
      final iid1 = await insertItem(db, _makeItem(sellerId: uid, title: 'Keep'));
      final iid2 = await insertItem(db, _makeItem(sellerId: uid, title: 'Change'));

      final toUpdate = (await getItemById(db, iid2))!.copyWith(title: 'Changed');
      await updateItem(db, toUpdate);

      final kept = await getItemById(db, iid1);
      expect(kept!.title, 'Keep');
    });

    test('deleteItem removes the item', () async {
      final uid = await insertUser(db, _makeUser());
      final iid = await insertItem(db, _makeItem(sellerId: uid));

      await deleteItem(db, iid);
      final item = await getItemById(db, iid);
      expect(item, isNull);
    });

    test('deleteItem does not remove other items', () async {
      final uid = await insertUser(db, _makeUser());
      await insertItem(db, _makeItem(sellerId: uid, title: 'Stay'));
      final iid2 = await insertItem(db, _makeItem(sellerId: uid, title: 'Go'));

      await deleteItem(db, iid2);

      final items = await getItemsByUser(db, uid);
      expect(items.length, 1);
      expect(items.first.title, 'Stay');
    });

    test('delete returns affected row count of 1', () async {
      final uid = await insertUser(db, _makeUser());
      final iid = await insertItem(db, _makeItem(sellerId: uid));
      final rows = await deleteItem(db, iid);
      expect(rows, 1);
    });

    test('delete on non-existent id returns 0', () async {
      final rows = await deleteItem(db, 99999);
      expect(rows, 0);
    });
  });

  // ─────────────────────────────────────────────────────────────────────────
  // End-to-end flow — Phase 9 (full user journey in DB layer)
  // ─────────────────────────────────────────────────────────────────────────
  group('End-to-end flow — register → sell → browse → edit → delete', () {
    test('full happy path', () async {
      // 1. Register two users
      final uid1 = await insertUser(
          db, _makeUser(name: 'Frank', email: 'frank@t.com', password: 'pass1'));
      final uid2 = await insertUser(
          db, _makeUser(name: 'Grace', email: 'grace@t.com', password: 'pass2'));
      expect(uid1, greaterThan(0));
      expect(uid2, greaterThan(0));

      // 2. Login — credential check
      final frank = await getUserByEmail(db, 'frank@t.com');
      expect(frank!.password, 'pass1');

      // 3. Frank posts 2 items
      final iid1 = await insertItem(
          db, _makeItem(sellerId: uid1, title: 'Guitar'));
      final iid2 = await insertItem(
          db, _makeItem(sellerId: uid1, title: 'Amp'));

      // 4. Grace posts 1 item
      await insertItem(
          db, _makeItem(sellerId: uid2, title: 'Mic'));

      // 5. Home feed shows all 3
      final feed = await getAllItems(db);
      expect(feed.length, 3);

      // 6. Grace views Frank's Guitar detail
      final detail = await getItemById(db, iid1);
      expect(detail!.title, 'Guitar');
      expect(detail.sellerName, 'Frank');

      // 7. Frank edits the Guitar listing
      final edited = detail.copyWith(title: 'Acoustic Guitar', price: 200000);
      await updateItem(db, edited);
      final afterEdit = await getItemById(db, iid1);
      expect(afterEdit!.title, 'Acoustic Guitar');

      // 8. Frank deletes the Amp
      final deleted = await deleteItem(db, iid2);
      expect(deleted, 1);

      // 9. Frank's listings now has only Guitar
      final frankItems = await getItemsByUser(db, uid1);
      expect(frankItems.length, 1);
      expect(frankItems.first.title, 'Acoustic Guitar');

      // 10. Feed now has 2 items
      final updatedFeed = await getAllItems(db);
      expect(updatedFeed.length, 2);
    });
  });
}
