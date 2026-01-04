import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../database/database_helper.dart';
import '../models/employee.dart';
import '../models/leave.dart';
import '../models/payroll.dart';

// Database Provider
final databaseProvider = Provider<DatabaseHelper>((ref) => DatabaseHelper());

// Employee Providers
final employeesProvider = FutureProvider<List<Employee>>((ref) async {
  final db = ref.read(databaseProvider);
  return await db.getEmployees();
});

final employeeCountProvider = FutureProvider<int>((ref) async {
  final db = ref.read(databaseProvider);
  return await db.getEmployeeCount();
});

// Leave Providers with refresh capability
final leavesProvider = FutureProvider<List<Leave>>((ref) async {
  final db = ref.read(databaseProvider);
  return await db.getLeaves();
});

final pendingLeavesCountProvider = FutureProvider<int>((ref) async {
  final db = ref.read(databaseProvider);
  return await db.getPendingLeavesCount();
});

// Payroll Providers with refresh capability
final payrollsProvider = FutureProvider<List<Payroll>>((ref) async {
  final db = ref.read(databaseProvider);
  return await db.getPayrolls();
});

final unpaidPayrollsCountProvider = FutureProvider<int>((ref) async {
  final db = ref.read(databaseProvider);
  return await db.getUnpaidPayrollsCount();
});

final totalSalaryPaidProvider = FutureProvider<double>((ref) async {
  final db = ref.read(databaseProvider);
  return await db.getTotalSalaryPaid();
});

// Dashboard Statistics Provider - Fixed to get actual data
final dashboardStatsProvider =
    FutureProvider<Map<String, dynamic>>((ref) async {
  final db = ref.read(databaseProvider);

  try {
    final employeeCount = await db.getEmployeeCount();
    final pendingLeaves = await db.getPendingLeavesCount();
    final unpaidPayrolls = await db.getUnpaidPayrollsCount();
    final totalSalaryPaid = await db.getTotalSalaryPaid();

    return {
      'employeeCount': employeeCount,
      'pendingLeaves': pendingLeaves,
      'unpaidPayrolls': unpaidPayrolls,
      'totalSalaryPaid': totalSalaryPaid,
    };
  } catch (e) {
    return {
      'employeeCount': 0,
      'pendingLeaves': 0,
      'unpaidPayrolls': 0,
      'totalSalaryPaid': 0.0,
    };
  }
});

// Employee Notifier
class EmployeeNotifier extends StateNotifier<AsyncValue<List<Employee>>> {
  final DatabaseHelper _db;

  EmployeeNotifier(this._db) : super(const AsyncValue.loading()) {
    loadEmployees();
  }

  Future<void> loadEmployees() async {
    state = const AsyncValue.loading();
    try {
      final employees = await _db.getEmployees();
      state = AsyncValue.data(employees);
    } catch (e) {
      state = AsyncValue.error(e, StackTrace.current);
    }
  }

  Future<void> addEmployee(Employee employee) async {
    try {
      await _db.insertEmployee(employee);
      await loadEmployees();
    } catch (e) {
      rethrow;
    }
  }

  Future<void> updateEmployee(Employee employee) async {
    try {
      await _db.updateEmployee(employee);
      await loadEmployees();
    } catch (e) {
      rethrow;
    }
  }

  Future<void> deleteEmployee(int id) async {
    try {
      await _db.deleteEmployee(id);
      await loadEmployees();
    } catch (e) {
      rethrow;
    }
  }

  Future<List<Employee>> searchEmployees(String query) async {
    return await _db.searchEmployees(query);
  }
}

final employeeNotifierProvider =
    StateNotifierProvider<EmployeeNotifier, AsyncValue<List<Employee>>>((ref) {
  final db = ref.read(databaseProvider);
  return EmployeeNotifier(db);
});

// Leave Notifier
class LeaveNotifier extends StateNotifier<AsyncValue<List<Leave>>> {
  final DatabaseHelper _db;

  LeaveNotifier(this._db) : super(const AsyncValue.loading()) {
    loadLeaves();
  }

  Future<void> loadLeaves() async {
    state = const AsyncValue.loading();
    try {
      final leaves = await _db.getLeaves();
      state = AsyncValue.data(leaves);
    } catch (e) {
      state = AsyncValue.error(e, StackTrace.current);
    }
  }

  Future<void> addLeave(Leave leave) async {
    try {
      await _db.insertLeave(leave);
      await loadLeaves();
    } catch (e) {
      rethrow;
    }
  }

  Future<void> updateLeaveStatus(int id, String status) async {
    try {
      await _db.updateLeaveStatus(id, status);
      await loadLeaves();
    } catch (e) {
      rethrow;
    }
  }

  Future<void> deleteLeave(int id) async {
    try {
      await _db.deleteLeave(id);
      await loadLeaves();
    } catch (e) {
      rethrow;
    }
  }
}

final leaveNotifierProvider =
    StateNotifierProvider<LeaveNotifier, AsyncValue<List<Leave>>>((ref) {
  final db = ref.read(databaseProvider);
  return LeaveNotifier(db);
});

// Payroll Notifier
class PayrollNotifier extends StateNotifier<AsyncValue<List<Payroll>>> {
  final DatabaseHelper _db;

  PayrollNotifier(this._db) : super(const AsyncValue.loading()) {
    loadPayrolls();
  }

  Future<void> loadPayrolls() async {
    state = const AsyncValue.loading();
    try {
      final payrolls = await _db.getPayrolls();
      state = AsyncValue.data(payrolls);
    } catch (e) {
      state = AsyncValue.error(e, StackTrace.current);
    }
  }

  Future<void> addPayroll(Payroll payroll) async {
    try {
      await _db.insertPayroll(payroll);
      await loadPayrolls();
    } catch (e) {
      rethrow;
    }
  }

  Future<void> updatePayrollStatus(int id, String status) async {
    try {
      await _db.updatePayrollStatus(id, status);
      await loadPayrolls();
    } catch (e) {
      rethrow;
    }
  }

  Future<void> deletePayroll(int id) async {
    try {
      await _db.deletePayroll(id);
      await loadPayrolls();
    } catch (e) {
      rethrow;
    }
  }
}

final payrollNotifierProvider =
    StateNotifierProvider<PayrollNotifier, AsyncValue<List<Payroll>>>((ref) {
  final db = ref.read(databaseProvider);
  return PayrollNotifier(db);
});
