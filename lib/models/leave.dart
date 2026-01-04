class Leave {
  int? id;
  int employeeId;
  String employeeName;
  String reason;
  DateTime startDate;
  DateTime endDate;
  String status;

  Leave({
    this.id,
    required this.employeeId,
    required this.employeeName,
    required this.reason,
    required this.startDate,
    required this.endDate,
    this.status = 'Pending',
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'employee_id': employeeId,
      'employee_name': employeeName,
      'reason': reason,
      'start_date': startDate.toIso8601String(),
      'end_date': endDate.toIso8601String(),
      'status': status,
    };
  }

  factory Leave.fromMap(Map<String, dynamic> map) {
    return Leave(
      id: map['id'],
      employeeId: map['employee_id'],
      employeeName: map['employee_name'],
      reason: map['reason'],
      startDate: DateTime.parse(map['start_date']),
      endDate: DateTime.parse(map['end_date']),
      status: map['status'],
    );
  }
}
