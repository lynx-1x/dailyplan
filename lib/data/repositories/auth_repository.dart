import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:sqflite/sqflite.dart';
import 'package:uuid/uuid.dart';

import '../db/database_helper.dart';
import '../models/user.dart';

class AuthRepository {
  final DatabaseHelper _db = DatabaseHelper.instance;
  final Uuid _uuid = const Uuid();

  String _hash(String input) {
    return sha256.convert(utf8.encode(input)).toString();
  }

  Future<User?> findByUsername(String username) async {
    final db = await _db.database;
    final rows = await db.query('users', where: 'username = ?', whereArgs: [username]);
    if (rows.isEmpty) return null;
    return User.fromMap(rows.first);
  }

  Future<User?> register(String username, String password) async {
    final db = await _db.database;
    final existing = await findByUsername(username);
    if (existing != null) return null;
    final now = DateTime.now().toIso8601String();
    final user = User(
      username: username,
      passwordHash: _hash(password),
      createdAt: now,
    );
    final id = await db.insert('users', user.toMap());
    return User(id: id, username: username, passwordHash: user.passwordHash, createdAt: now);
  }

  Future<User?> login(String username, String password) async {
    final user = await findByUsername(username);
    if (user == null) return null;
    if (user.passwordHash != _hash(password)) return null;
    return user;
  }
}
