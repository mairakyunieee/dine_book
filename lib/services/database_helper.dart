import 'dart:async';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

typedef DbRow = Map<String, dynamic>;

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('dinebook.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 1,
      onConfigure: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
      },
      onCreate: _createDB,
    );
  }

  Future<void> _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE users (
        userid INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        email TEXT NOT NULL UNIQUE,
        phone TEXT NOT NULL,
        username TEXT NOT NULL UNIQUE,
        password_hash TEXT NOT NULL,
        created_at TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE admins (
        adminid INTEGER PRIMARY KEY AUTOINCREMENT,
        username TEXT NOT NULL UNIQUE,
        password_hash TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE menu_packages (
        packageid INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        description TEXT NOT NULL,
        price REAL NOT NULL,
        is_available INTEGER NOT NULL DEFAULT 1
      )
    ''');

    await db.execute('''
      CREATE TABLE bookings (
        bookid INTEGER PRIMARY KEY AUTOINCREMENT,
        userid INTEGER NOT NULL,
        book_date TEXT NOT NULL,
        book_time TEXT NOT NULL,
        event_date TEXT NOT NULL,
        event_time TEXT NOT NULL,
        num_guest INTEGER NOT NULL,
        total_price REAL NOT NULL,
        status TEXT NOT NULL DEFAULT 'Pending',
        FOREIGN KEY (userid) REFERENCES users (userid) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE booking_packages (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        bookid INTEGER NOT NULL,
        packageid INTEGER NOT NULL,
        quantity INTEGER NOT NULL DEFAULT 1,
        unit_price REAL NOT NULL,
        FOREIGN KEY (bookid) REFERENCES bookings (bookid) ON DELETE CASCADE,
        FOREIGN KEY (packageid) REFERENCES menu_packages (packageid)
      )
    ''');

    await db.insert('admins', {
      'username': 'admin',
      'password_hash': 'admin123',
    });

    await db.insert('menu_packages', {
      'name': 'Classic Feast',
      'description': 'Starter, main course, dessert, and drinks.',
      'price': 120.0,
      'is_available': 1,
    });

    await db.insert('menu_packages', {
      'name': 'Royal Banquet',
      'description': 'Full multi-course package with priority table setup.',
      'price': 250.0,
      'is_available': 1,
    });
  }

  Future<int> registerUser({
    required String name,
    required String email,
    required String phone,
    required String username,
    required String passwordHash,
  }) async {
    final db = await instance.database;
    return await db.insert('users', {
      'name': name,
      'email': email,
      'phone': phone,
      'username': username,
      'password_hash': passwordHash,
      'created_at': DateTime.now().toIso8601String(),
    });
  }

  Future<DbRow?> loginUser(
    String username,
    String passwordHash,
  ) async {
    final db = await instance.database;
    final rows = await db.query(
      'users',
      where: 'username = ? AND password_hash = ?',
      whereArgs: [username, passwordHash],
      limit: 1,
    );
    return rows.isNotEmpty ? rows.first : null;
  }

  Future<int> updateUserProfile({
    required int userid,
    required String name,
    required String email,
    required String phone,
    String? passwordHash,
  }) async {
    final db = await instance.database;
    final data = <String, Object?>{
      'name': name,
      'email': email,
      'phone': phone,
    };
    if (passwordHash != null && passwordHash.isNotEmpty) {
      data['password_hash'] = passwordHash;
    }
    return await db.update(
      'users',
      data,
      where: 'userid = ?',
      whereArgs: [userid],
    );
  }

  Future<List<DbRow>> getMenuPackages() async {
    final db = await instance.database;
    return await db.query(
      'menu_packages',
      where: 'is_available = 1',
      orderBy: 'packageid ASC',
    );
  }

  Future<int> createBookingWithPackages({
    required int userid,
    required String eventDate,
    required String eventTime,
    required int numGuest,
    required List<DbRow> packages,
  }) async {
    final db = await instance.database;
    final now = DateTime.now();
    final bookDate = now.toIso8601String().split('T').first;
    final bookTime = now.toIso8601String().split('T')[1].substring(0, 5);

    double totalPrice = 0;
    for (final p in packages) {
      final qty = (p['quantity'] as int?) ?? 1;
      final price = (p['unit_price'] as num).toDouble();
      totalPrice += qty * price;
    }

    return await db.transaction((txn) async {
      final bookId = await txn.insert('bookings', {
        'userid': userid,
        'book_date': bookDate,
        'book_time': bookTime,
        'event_date': eventDate,
        'event_time': eventTime,
        'num_guest': numGuest,
        'total_price': totalPrice,
        'status': 'Pending',
      });

      for (final p in packages) {
        await txn.insert('booking_packages', {
          'bookid': bookId,
          'packageid': p['packageid'],
          'quantity': (p['quantity'] as int?) ?? 1,
          'unit_price': (p['unit_price'] as num).toDouble(),
        });
      }
      return bookId;
    });
  }

  Future<List<DbRow>> getUserBookings(int userid) async {
    final db = await instance.database;
    return await db.rawQuery('''
      SELECT b.*, GROUP_CONCAT(mp.name || ' x' || bp.quantity, ', ') AS packages_summary
      FROM bookings b
      LEFT JOIN booking_packages bp ON b.bookid = bp.bookid
      LEFT JOIN menu_packages mp ON bp.packageid = mp.packageid
      WHERE b.userid = ?
      GROUP BY b.bookid
      ORDER BY b.bookid DESC
    ''', [userid]);
  }

  Future<int> updateBooking({
    required int bookid,
    required String eventDate,
    required String eventTime,
    required int numGuest,
  }) async {
    final db = await instance.database;
    return await db.update(
      'bookings',
      {
        'event_date': eventDate,
        'event_time': eventTime,
        'num_guest': numGuest,
      },
      where: 'bookid = ?',
      whereArgs: [bookid],
    );
  }

  Future<DbRow?> loginAdmin(
    String username,
    String passwordHash,
  ) async {
    final db = await instance.database;
    final rows = await db.query(
      'admins',
      where: 'username = ? AND password_hash = ?',
      whereArgs: [username, passwordHash],
      limit: 1,
    );
    return rows.isNotEmpty ? rows.first : null;
  }

  Future<List<DbRow>> getAllUsersWithBookings() async {
    final db = await instance.database;
    return await db.rawQuery('''
      SELECT
        u.userid,
        u.name,
        u.email,
        u.phone,
        u.username,
        b.bookid,
        b.book_date,
        b.book_time,
        b.event_date,
        b.event_time,
        b.num_guest,
        b.total_price,
        b.status,
        GROUP_CONCAT(mp.name || ' x' || bp.quantity, ', ') AS packages_summary
      FROM users u
      LEFT JOIN bookings b ON u.userid = b.userid
      LEFT JOIN booking_packages bp ON b.bookid = bp.bookid
      LEFT JOIN menu_packages mp ON bp.packageid = mp.packageid
      GROUP BY u.userid, b.bookid
      ORDER BY u.userid DESC, b.bookid DESC
    ''');
  }

  Future<int> adminUpdateUser({
    required int userid,
    required String name,
    required String email,
    required String phone,
  }) async {
    final db = await instance.database;
    return await db.update(
      'users',
      {'name': name, 'email': email, 'phone': phone},
      where: 'userid = ?',
      whereArgs: [userid],
    );
  }

  Future<int> deleteUser(int userid) async {
    final db = await instance.database;
    return await db.delete('users', where: 'userid = ?', whereArgs: [userid]);
  }

  Future<void> close() async {
    final db = await instance.database;
    await db.close();
    _database = null;
  }
}
