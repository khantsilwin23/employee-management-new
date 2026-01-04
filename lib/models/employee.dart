class Employee {
  int? id;
  String name;
  String employeeId;
  String phoneNumber;
  String position;
  String department;
  DateTime joinDate;
  double baseSalary;

  Employee({
    this.id,
    required this.name,
    required this.employeeId,
    required this.phoneNumber,
    required this.position,
    required this.department,
    required this.joinDate,
    required this.baseSalary,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'employee_id': employeeId,
      'phone_number': phoneNumber,
      'position': position,
      'department': department,
      'join_date': joinDate.toIso8601String(),
      'base_salary': baseSalary,
    };
  }

  factory Employee.fromMap(Map<String, dynamic> map) {
    return Employee(
      id: map['id'],
      name: map['name'],
      employeeId: map['employee_id'],
      phoneNumber: map['phone_number'],
      position: map['position'],
      department: map['department'],
      joinDate: DateTime.parse(map['join_date']),
      baseSalary: map['base_salary'],
    );
  }
}
