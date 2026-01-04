import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/employee.dart';
import '../models/leave.dart';
import '../models/payroll.dart';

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
    String path = join(await getDatabasesPath(), 'employee_management.db');
    return await openDatabase(
      path,
      version: 1,
      onCreate: _onCreate,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    // Create employees table
    await db.execute('''
      CREATE TABLE employees(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        employee_id TEXT UNIQUE NOT NULL,
        phone_number TEXT NOT NULL,
        position TEXT NOT NULL,
        department TEXT NOT NULL,
        join_date TEXT NOT NULL,
        base_salary REAL NOT NULL
      )
    ''');

    // Create leaves table
    await db.execute('''
      CREATE TABLE leaves(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        employee_id INTEGER NOT NULL,
        employee_name TEXT NOT NULL,
        reason TEXT NOT NULL,
        start_date TEXT NOT NULL,
        end_date TEXT NOT NULL,
        status TEXT NOT NULL
      )
    ''');

    // Create payrolls table
    await db.execute('''
      CREATE TABLE payrolls(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        employee_id INTEGER NOT NULL,
        employee_name TEXT NOT NULL,
        month_year TEXT NOT NULL,
        base_salary REAL NOT NULL,
        present_days INTEGER NOT NULL,
        total_salary REAL NOT NULL,
        status TEXT NOT NULL
      )
    ''');
  }

  // Employee CRUD operations
  Future<int> insertEmployee(Employee employee) async {
    Database db = await database;
    return await db.insert('employees', employee.toMap());
  }

  Future<List<Employee>> getEmployees() async {
    Database db = await database;
    final List<Map<String, dynamic>> maps = await db.query('employees');
    return List.generate(maps.length, (i) => Employee.fromMap(maps[i]));
  }

  Future<List<Employee>> searchEmployees(String query) async {
    Database db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'employees',
      where: 'name LIKE ? OR department LIKE ?',
      whereArgs: ['%$query%', '%$query%'],
    );
    return List.generate(maps.length, (i) => Employee.fromMap(maps[i]));
  }

  Future<Employee?> getEmployeeById(int id) async {
    Database db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'employees',
      where: 'id = ?',
      whereArgs: [id],
    );
    if (maps.isNotEmpty) {
      return Employee.fromMap(maps.first);
    }
    return null;
  }

  Future<int> updateEmployee(Employee employee) async {
    Database db = await database;
    return await db.update(
      'employees',
      employee.toMap(),
      where: 'id = ?',
      whereArgs: [employee.id],
    );
  }

  Future<int> deleteEmployee(int id) async {
    Database db = await database;
    return await db.delete(
      'employees',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // Leave CRUD operations
  Future<int> insertLeave(Leave leave) async {
    Database db = await database;
    return await db.insert('leaves', leave.toMap());
  }

  Future<List<Leave>> getLeaves() async {
    Database db = await database;
    final List<Map<String, dynamic>> maps = await db.query('leaves');
    return List.generate(maps.length, (i) => Leave.fromMap(maps[i]));
  }

  Future<List<Leave>> getEmployeeLeaves(int employeeId) async {
    Database db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'leaves',
      where: 'employee_id = ?',
      whereArgs: [employeeId],
    );
    return List.generate(maps.length, (i) => Leave.fromMap(maps[i]));
  }

  Future<int> updateLeaveStatus(int id, String status) async {
    Database db = await database;
    return await db.update(
      'leaves',
      {'status': status},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> deleteLeave(int id) async {
    Database db = await database;
    return await db.delete(
      'leaves',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // Payroll CRUD operations
  Future<int> insertPayroll(Payroll payroll) async {
    Database db = await database;
    return await db.insert('payrolls', payroll.toMap());
  }

  Future<List<Payroll>> getPayrolls() async {
    Database db = await database;
    final List<Map<String, dynamic>> maps = await db.query('payrolls');
    return List.generate(maps.length, (i) => Payroll.fromMap(maps[i]));
  }

  Future<int> updatePayrollStatus(int id, String status) async {
    Database db = await database;
    return await db.update(
      'payrolls',
      {'status': status},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> deletePayroll(int id) async {
    Database db = await database;
    return await db.delete(
      'payrolls',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // Statistics
  Future<int> getEmployeeCount() async {
    Database db = await database;
    final count = Sqflite.firstIntValue(
        await db.rawQuery('SELECT COUNT(*) FROM employees'));
    return count ?? 0;
  }

  Future<int> getPendingLeavesCount() async {
    Database db = await database;
    final count = Sqflite.firstIntValue(await db
        .rawQuery("SELECT COUNT(*) FROM leaves WHERE status = 'Pending'"));
    return count ?? 0;
  }

  Future<double> getTotalSalaryPaid() async {
    Database db = await database;
    final result = await db.rawQuery(
        "SELECT SUM(total_salary) as total FROM payrolls WHERE status = 'Paid'");
    return result.first['total'] as double? ?? 0.0;
  }

  Future<int> getUnpaidPayrollsCount() async {
    Database db = await database;
    final count = Sqflite.firstIntValue(await db
        .rawQuery("SELECT COUNT(*) FROM payrolls WHERE status = 'Unpaid'"));
    return count ?? 0;
  }

  Future<void> close() async {
    if (_database != null) {
      await _database!.close();
    }
  }
}
