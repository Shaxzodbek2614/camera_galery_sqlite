import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/photo_note.dart';

class DatabaseService {

  // Database obeykti bitta bo'lishini ta'minlaydi
  static final DatabaseService _instance = DatabaseService._internal();
  factory DatabaseService() => _instance;
  DatabaseService._internal();

  Database? _db;

  // DB ni ochish yoki yaratish
  Future<Database> get database async {
    if (_db != null) return _db!;
    _db = await _initDatabase();
    return _db!;
  }

  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'photo_notes.db');

    return openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE photo_notes (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            imagePath TEXT NOT NULL,
            caption TEXT NOT NULL,
            createdAt TEXT NOT NULL
          )
        ''');
      },
    );
  }

  // Yangi yozuv qo'shish
  Future<int> insertNote(PhotoNote note) async {
    final db = await database;
    return await db.insert(
      'photo_notes',
      note.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,  // qachonki bir xil id dagi qiymat kelganda yangisi eskini o'rniga qo'yadi
    );
  }

  // Barcha yozuvlarni olish (yangilaridan eskiga)
  Future<List<PhotoNote>> getAllNotes() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'photo_notes',
      orderBy: 'createdAt DESC',  // eng oxirgisi bo'yicha olib keladi agar ASC o'sish tartibida oladi
    );
    return maps.map((map) => PhotoNote.fromMap(map)).toList();
  }

  //Bitta yozuvni olish
  Future<PhotoNote?> getNoteById(int id) async {
    final db = await database;
    final maps = await db.query(
      'photo_notes',
      where: 'id = ?', // id bo'yicha qidiradi
      whereArgs: [id], // ? ga qiymatni beradi
    );
    if (maps.isEmpty) return null;
    return PhotoNote.fromMap(maps.first);
  }

  // ✏️ Yozuvni yangilash
  Future<int> updateNote(PhotoNote note) async {
    final db = await database;
    return await db.update(
      'photo_notes',
      note.toMap(),
      where: 'id = ?',
      whereArgs: [note.id],
    );
  }

  // 🗑️ Yozuvni o'chirish
  Future<int> deleteNote(int id) async {
    final db = await database;
    return await db.delete(
      'photo_notes',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // 🔍 Izoh bo'yicha qidirish
  Future<List<PhotoNote>> searchNotes(String query) async {
    final db = await database;
    final maps = await db.query(
      'photo_notes',
      where: 'caption LIKE ?',
      whereArgs: ['%$query%'],
      orderBy: 'createdAt DESC',
    );
    return maps.map((map) => PhotoNote.fromMap(map)).toList();
  }
}