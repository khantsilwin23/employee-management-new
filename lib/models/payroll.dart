class Payroll {
  int? id;
  int employeeId;
  String employeeName;
  DateTime monthYear;
  double baseSalary;
  int presentDays;
  double totalSalary;
  String status;

  Payroll({
    this.id,
    required this.employeeId,
    required this.employeeName,
    required this.monthYear,
    required this.baseSalary,
    required this.presentDays,
    required this.totalSalary,
    this.status = 'Unpaid',
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'employee_id': employeeId,
      'employee_name': employeeName,
      'month_year': monthYear.toIso8601String(),
      'base_salary': baseSalary,
      'present_days': presentDays,
      'total_salary': totalSalary,
      'status': status,
    };
  }

  factory Payroll.fromMap(Map<String, dynamic> map) {
    return Payroll(
      id: map['id'],
      employeeId: map['employee_id'],
      employeeName: map['employee_name'],
      monthYear: DateTime.parse(map['month_year']),
      baseSalary: map['base_salary'],
      presentDays: map['present_days'],
      totalSalary: map['total_salary'],
      status: map['status'],
    );
  }
}
