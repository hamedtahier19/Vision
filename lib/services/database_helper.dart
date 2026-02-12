import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/models.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('attendance.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(path, version: 1, onCreate: _createDB);
  }

  Future _createDB(Database db, int version) async {
    const idType = 'TEXT PRIMARY KEY';
    const textType = 'TEXT NOT NULL';
    const integerType = 'INTEGER NOT NULL';

    await db.execute('''
CREATE TABLE subjects (
  id $idType,
  teacherId $textType,
  name $textType
)
''');

    await db.execute('''
CREATE TABLE sections (
  id $idType,
  subjectId $textType,
  name $textType
)
''');

    await db.execute('''
CREATE TABLE students (
  id $idType,
  fullName $textType,
  studentNumber $textType,
  sectionId $textType
)
''');

    await db.execute('''
CREATE TABLE attendance (
  id $idType,
  sessionId $textType,
  studentId $textType,
  status $integerType,
  note TEXT,
  timestamp $textType
)
''');
  }

  // Generic CRUD helpers
  Future<void> insertSubject(Subject subject) async {
    final db = await instance.database;
    await db.insert(
      'subjects',
      subject.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<Subject>> getSubjects() async {
    final db = await instance.database;
    final result = await db.query('subjects');
    return result.map((json) => Subject.fromMap(json)).toList();
  }

  Future<void> insertSection(Section section) async {
    final db = await instance.database;
    await db.insert(
      'sections',
      section.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<Section>> getSections(String subjectId) async {
    final db = await instance.database;
    final result = await db.query(
      'sections',
      where: 'subjectId = ?',
      whereArgs: [subjectId],
    );
    return result.map((json) => Section.fromMap(json)).toList();
  }

  Future<void> insertStudent(Student student) async {
    final db = await instance.database;
    await db.insert(
      'students',
      student.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<Student>> getStudents(String sectionId) async {
    final db = await instance.database;
    final result = await db.query(
      'students',
      where: 'sectionId = ?',
      whereArgs: [sectionId],
    );
    return result.map((json) => Student.fromMap(json)).toList();
  }

  Future<void> insertAttendance(AttendanceRecord record) async {
    final db = await instance.database;
    await db.insert(
      'attendance',
      record.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<AttendanceRecord>> getAttendanceForStudent(
    String studentId,
  ) async {
    final db = await instance.database;
    final result = await db.query(
      'attendance',
      where: 'studentId = ?',
      whereArgs: [studentId],
    );
    return result.map((json) => AttendanceRecord.fromMap(json)).toList();
  }

  Future<void> clearAll() async {
    final db = await instance.database;
    await db.delete('subjects');
    await db.delete('sections');
    await db.delete('students');
    await db.delete('attendance');
  }
}
