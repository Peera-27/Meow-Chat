import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class LocalDB {
  static final LocalDB instance = LocalDB._init();
  static Database? _database;

  LocalDB._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB(
      'my_park_v2.db',
    ); // ✨ เปลี่ยนชื่อ DB เพื่อบังคับสร้างใหม่ (ง่ายกว่า Migration)
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);
    return await openDatabase(path, version: 1, onCreate: _createDB);
  }

  Future _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE notes (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id TEXT NOT NULL, 
        content TEXT NOT NULL,
        created_at TEXT NOT NULL
      )
    ''');
  }

  // --- แก้ไขฟังก์ชันให้รับ userId ---

  // เพิ่มข้อมูล (ต้องระบุว่าของใคร)
  Future<int> addNote(String userId, String content) async {
    final db = await instance.database;
    final row = {
      'user_id': userId, // ✨ บันทึก ID เจ้าของ
      'content': content,
      'created_at': DateTime.now().toIso8601String(),
    };
    return await db.insert('notes', row);
  }

  // ดึงข้อมูล (ดึงเฉพาะของคนนี้)
  Future<List<Map<String, dynamic>>> getNotesByUser(String userId) async {
    final db = await instance.database;
    // ✨ WHERE user_id = ? คือคำสั่งกรอง
    return await db.query(
      'notes',
      where: 'user_id = ?',
      whereArgs: [userId],
      orderBy: 'created_at DESC',
    );
  }

  // ลบข้อมูล
  Future<int> deleteNote(int id) async {
    final db = await instance.database;
    return await db.delete('notes', where: 'id = ?', whereArgs: [id]);
  }
}
