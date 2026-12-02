import 'dart:convert';
import 'dart:typed_data';
import 'package:crypto/crypto.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import 'models.dart';

/// The one database object used by every screen.
late final AppDatabase db;

class AppDatabase {
  final Database _db;

  AppDatabase._(this._db);

  static Future<AppDatabase> open([String? path]) async {
    final dbPath = path ?? join(await getDatabasesPath(), 'style_ts.db');
    final database = await openDatabase(
      dbPath,
      version: 1,
      onCreate: (db, version) async {
        // 建立使用者資料表
        await db.execute('''
          CREATE TABLE users(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            email TEXT UNIQUE NOT NULL,
            password TEXT NOT NULL,
            aesthetic TEXT
          )
        ''');
        // 建立穿搭資料表，image 欄位型態為 BLOB
        await db.execute('''
          CREATE TABLE outfits(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            user_id INTEGER NOT NULL,
            category TEXT NOT NULL,
            title TEXT NOT NULL,
            notes TEXT,
            image BLOB NOT NULL,
            created_at TEXT NOT NULL
          )
        ''');
      },
    );
    return AppDatabase._(database);
  }

  Future<void> close() async => _db.close();

  // 使用 SHA-256 將密碼雜湊
  static String _hash(String password) {
    return sha256.convert(utf8.encode(password)).toString();
  }

  // ---- users ----
  Future<User> register(String email, String password) async {
    email = email.trim().toLowerCase();
    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email)) {
      throw AuthException('Please enter a valid email.');
    }
    if (password.length < 6) {
      throw AuthException('Password must be at least 6 characters.');
    }
    final existing = await _db.query('users', where: 'email = ?', whereArgs: [email]);
    if (existing.isNotEmpty) {
      throw AuthException('That email is already registered.');
    }
    
    final id = await _db.insert('users', {
      'email': email,
      'password': _hash(password),
    });
    return User(id, email, null);
  }

  Future<User> login(String email, String password) async {
    email = email.trim().toLowerCase();
    final result = await _db.query('users', where: 'email = ?', whereArgs: [email]);
    if (result.isEmpty) {
      throw AuthException('Wrong email or password.');
    }
    
    final row = result.first;
    if (row['password'] != _hash(password)) {
      throw AuthException('Wrong email or password.');
    }
    return User(row['id'] as int, row['email'] as String, row['aesthetic'] as String?);
  }

  Future<void> setAesthetic(int userId, String aestheticId) async {
    if (aestheticById(aestheticId) == null) {
      throw ArgumentError('Unknown aesthetic $aestheticId');
    }
    await _db.update('users', {'aesthetic': aestheticId}, where: 'id = ?', whereArgs: [userId]);
  }

  // ---- outfits ----
  Future<int> addOutfit({
    required int userId,
    required String category,
    required String title,
    String notes = '',
    required Uint8List image,
  }) async {
    // Uint8List 可以直接傳給 sqflite，它會自動處理成 BLOB
    return await _db.insert('outfits', {
      'user_id': userId,
      'category': category,
      'title': title.trim().isEmpty ? 'Untitled fit' : title.trim(),
      'notes': notes.trim(),
      'image': image,
      'created_at': DateTime.now().toIso8601String(),
    });
  }

  Future<List<Outfit>> outfits(int userId, {String? category}) async {
    String whereClause = 'user_id = ?';
    List<dynamic> whereArgs = [userId];
    
    if (category != null) {
      whereClause += ' AND category = ?';
      whereArgs.add(category);
    }

    final rows = await _db.query(
      'outfits', 
      where: whereClause, 
      whereArgs: whereArgs, 
      orderBy: 'id DESC'
    );
    
    return rows.map((row) => Outfit(
      id: row['id'] as int,
      userId: row['user_id'] as int,
      category: row['category'] as String,
      title: row['title'] as String,
      notes: row['notes'] as String? ?? '',
      image: row['image'] as Uint8List,
      createdAt: row['created_at'] as String,
    )).toList();
  }

  Future<void> deleteOutfit(int userId, int outfitId) async {
    await _db.delete('outfits', where: 'id = ? AND user_id = ?', whereArgs: [outfitId, userId]);
  }
}