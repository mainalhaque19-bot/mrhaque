import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._internal();
  static Database? _database;

  DatabaseHelper._internal();

  Future<Database> get database async {
    _database ??= await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'staff_khata.db');

    return await openDatabase(
      path,
      version: 1,
      onCreate: _createTables,
      onUpgrade: _upgradeTables,
    );
  }

  Future<void> _createTables(Database db, int version) async {
    // Workers Table
    await db.execute('''
      CREATE TABLE workers (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        phone TEXT,
        daily_wage REAL DEFAULT 0,
        joining_date TEXT,
        photo_path TEXT,
        is_active INTEGER DEFAULT 1,
        created_at TEXT DEFAULT CURRENT_TIMESTAMP
      )
    ''');

    // Attendance Table
    await db.execute('''
      CREATE TABLE attendance (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        worker_id INTEGER NOT NULL,
        date TEXT NOT NULL,
        status TEXT,
        ot_hours REAL DEFAULT 0,
        FOREIGN KEY (worker_id) REFERENCES workers(id),
        UNIQUE(worker_id, date)
      )
    ''');

    // Payments Table
    await db.execute('''
      CREATE TABLE payments (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        worker_id INTEGER NOT NULL,
        amount REAL NOT NULL,
        note TEXT,
        date TEXT NOT NULL,
        sms_sent INTEGER DEFAULT 0,
        sms_timestamp TEXT,
        created_at TEXT DEFAULT CURRENT_TIMESTAMP,
        FOREIGN KEY (worker_id) REFERENCES workers(id)
      )
    ''');

    // Cashbook Table
    await db.execute('''
      CREATE TABLE cashbook (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        type TEXT NOT NULL,
        amount REAL NOT NULL,
        note TEXT,
        category TEXT DEFAULT 'Other',
        date TEXT NOT NULL,
        timestamp INTEGER,
        created_at TEXT DEFAULT CURRENT_TIMESTAMP
      )
    ''');

    // Notes Table
    await db.execute('''
      CREATE TABLE notes (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT,
        content TEXT NOT NULL,
        date TEXT NOT NULL,
        timestamp INTEGER,
        created_at TEXT DEFAULT CURRENT_TIMESTAMP
      )
    ''');

    // Insert sample workers
    await db.execute('''
      INSERT INTO workers (name, phone, daily_wage, joining_date) VALUES
      ('Ramesh Kumar', '9876543210', 500, '2026-01-01'),
      ('Suresh Yadav', '9876543211', 450, '2026-01-15'),
      ('Mahesh Singh', '9876543212', 550, '2026-02-01')
    ''');
  }

  Future<void> _upgradeTables(Database db, int oldVersion, int newVersion) async {
    // Handle future migrations
  }

  // ============ WORKER CRUD ============

  Future<int> insertWorker(Map<String, dynamic> worker) async {
    final db = await database;
    return await db.insert('workers', worker);
  }

  Future<List<Map<String, dynamic>>> getWorkers({bool activeOnly = true}) async {
    final db = await database;
    if (activeOnly) {
      return await db.query('workers', where: 'is_active = 1', orderBy: 'name ASC');
    }
    return await db.query('workers', orderBy: 'name ASC');
  }

  Future<Map<String, dynamic>?> getWorker(int id) async {
    final db = await database;
    final results = await db.query('workers', where: 'id = ?', whereArgs: [id]);
    return results.isNotEmpty ? results.first : null;
  }

  Future<int> updateWorker(int id, Map<String, dynamic> worker) async {
    final db = await database;
    return await db.update('workers', worker, where: 'id = ?', whereArgs: [id]);
  }

  Future<int> softDeleteWorker(int id) async {
    final db = await database;
    return await db.update('workers', {'is_active': 0}, where: 'id = ?', whereArgs: [id]);
  }

  // ============ ATTENDANCE CRUD ============

  Future<void> upsertAttendance(Map<String, dynamic> attendance) async {
    final db = await database;
    await db.insert(
      'attendance',
      attendance,
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<Map<String, dynamic>>> getAttendanceByDate(String date) async {
    final db = await database;
    return await db.rawQuery('''
      SELECT a.*, w.name, w.photo_path, w.daily_wage
      FROM attendance a
      JOIN workers w ON a.worker_id = w.id
      WHERE a.date = ? AND w.is_active = 1
      ORDER BY w.name ASC
    ''', [date]);
  }

  Future<List<Map<String, dynamic>>> getWorkerAttendance(int workerId, String month) async {
    final db = await database;
    return await db.query(
      'attendance',
      where: 'worker_id = ? AND date LIKE ?',
      whereArgs: [workerId, '$month%'],
      orderBy: 'date ASC',
    );
  }

  Future<Map<String, dynamic>> getAttendanceSummary(int workerId, String month) async {
    final db = await database;
    final result = await db.rawQuery('''
      SELECT 
        COUNT(CASE WHEN status = 'P' THEN 1 END) as present_days,
        COUNT(CASE WHEN status = 'A' THEN 1 END) as absent_days,
        COUNT(CASE WHEN status = 'OT' THEN 1 END) as ot_days,
        SUM(ot_hours) as total_ot_hours
      FROM attendance
      WHERE worker_id = ? AND date LIKE ?
    ''', [workerId, '$month%']);
    return result.first;
  }

  Future<List<Map<String, dynamic>>> getTodayAttendanceSummary(String date) async {
    final db = await database;
    final result = await db.rawQuery('''
      SELECT 
        COUNT(CASE WHEN a.status = 'P' THEN 1 END) as present_count,
        COUNT(CASE WHEN a.status = 'A' THEN 1 END) as absent_count,
        COUNT(CASE WHEN a.status = 'OT' THEN 1 END) as ot_count
      FROM workers w
      LEFT JOIN attendance a ON w.id = a.worker_id AND a.date = ?
      WHERE w.is_active = 1
    ''', [date]);
    return result;
  }

  // ============ PAYMENT CRUD ============

  Future<int> insertPayment(Map<String, dynamic> payment) async {
    final db = await database;
    return await db.insert('payments', payment);
  }

  Future<List<Map<String, dynamic>>> getWorkerPayments(int workerId) async {
    final db = await database;
    return await db.query(
      'payments',
      where: 'worker_id = ?',
      whereArgs: [workerId],
      orderBy: 'date DESC',
    );
  }

  Future<double> getWorkerTotalPaid(int workerId) async {
    final db = await database;
    final result = await db.rawQuery(
      'SELECT SUM(amount) as total FROM payments WHERE worker_id = ?',
      [workerId],
    );
    return (result.first['total'] as double?) ?? 0.0;
  }

  Future<int> updatePaymentSms(int id, String timestamp) async {
    final db = await database;
    return await db.update(
      'payments',
      {'sms_sent': 1, 'sms_timestamp': timestamp},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // ============ CASHBOOK CRUD ============

  Future<int> insertTransaction(Map<String, dynamic> transaction) async {
    final db = await database;
    return await db.insert('cashbook', transaction);
  }

  Future<List<Map<String, dynamic>>> getTransactions({
    String? startDate,
    String? endDate,
    String? type,
  }) async {
    final db = await database;
    String where = '1=1';
    List<dynamic> whereArgs = [];

    if (startDate != null) {
      where += ' AND date >= ?';
      whereArgs.add(startDate);
    }
    if (endDate != null) {
      where += ' AND date <= ?';
      whereArgs.add(endDate);
    }
    if (type != null) {
      where += ' AND type = ?';
      whereArgs.add(type);
    }

    return await db.query(
      'cashbook',
      where: where,
      whereArgs: whereArgs.isEmpty ? null : whereArgs,
      orderBy: 'timestamp DESC',
    );
  }

  Future<Map<String, dynamic>> getCashbookSummary(String month) async {
    final db = await database;
    final result = await db.rawQuery('''
      SELECT 
        SUM(CASE WHEN type = 'INCOME' THEN amount ELSE 0 END) as total_income,
        SUM(CASE WHEN type = 'EXPENSE' THEN amount ELSE 0 END) as total_expense
      FROM cashbook
      WHERE date LIKE ?
    ''', ['$month%']);
    return result.first;
  }

  Future<int> updateTransaction(int id, Map<String, dynamic> data) async {
    final db = await database;
    return await db.update('cashbook', data, where: 'id = ?', whereArgs: [id]);
  }

  Future<int> deleteTransaction(int id) async {
    final db = await database;
    return await db.delete('cashbook', where: 'id = ?', whereArgs: [id]);
  }

  // ============ NOTES CRUD ============

  Future<int> insertNote(Map<String, dynamic> note) async {
    final db = await database;
    return await db.insert('notes', note);
  }

  Future<List<Map<String, dynamic>>> getNotes() async {
    final db = await database;
    return await db.query('notes', orderBy: 'timestamp DESC');
  }

  Future<int> updateNote(int id, Map<String, dynamic> note) async {
    final db = await database;
    return await db.update('notes', note, where: 'id = ?', whereArgs: [id]);
  }

  Future<int> deleteNote(int id) async {
    final db = await database;
    return await db.delete('notes', where: 'id = ?', whereArgs: [id]);
  }
}
