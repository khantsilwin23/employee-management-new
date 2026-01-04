import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../providers/riverpod_providers.dart';
import '../models/payroll.dart';
import '../models/employee.dart';

class PayrollScreen extends ConsumerStatefulWidget {
  const PayrollScreen({super.key});

  @override
  ConsumerState<PayrollScreen> createState() => _PayrollScreenState();
}

class _PayrollScreenState extends ConsumerState<PayrollScreen> {
  @override
  void initState() {
    super.initState();
    // Refresh payrolls when screen loads
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(payrollNotifierProvider.notifier).loadPayrolls();
    });
  }

  @override
  Widget build(BuildContext context) {
    final payrollsAsync = ref.watch(payrollNotifierProvider);
    final employeesAsync = ref.watch(employeesProvider);

    return Scaffold(
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    'Payroll Management',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.blue[800],
                    ),
                  ),
                ),
                ElevatedButton.icon(
                  onPressed: () => _showGeneratePayrollDialog(
                      context, employeesAsync.value ?? []),
                  icon: const Icon(Icons.add),
                  label: const Text('Generate Payroll'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue,
                    foregroundColor: Colors.white,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: payrollsAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, stack) => Center(child: Text('Error: $error')),
              data: (payrolls) {
                if (payrolls.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.payments, size: 64, color: Colors.grey[300]),
                        const SizedBox(height: 16),
                        const Text(
                          'No payroll records',
                          style: TextStyle(fontSize: 18, color: Colors.grey),
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'Generate payroll to get started',
                          style: TextStyle(color: Colors.grey),
                        ),
                      ],
                    ),
                  );
                }

                return RefreshIndicator(
                  onRefresh: () async {
                    await ref
                        .read(payrollNotifierProvider.notifier)
                        .loadPayrolls();
                  },
                  child: ListView.builder(
                    itemCount: payrolls.length,
                    itemBuilder: (context, index) {
                      final payroll = payrolls[index];
                      return _buildPayrollCard(context, payroll);
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPayrollCard(BuildContext context, Payroll payroll) {
    final paidColor = payroll.status == 'Paid' ? Colors.green : Colors.orange;
    final paidIcon =
        payroll.status == 'Paid' ? Icons.check_circle : Icons.pending;

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.all(16),
        leading: Container(
          width: 50,
          height: 50,
          decoration: BoxDecoration(
            color: paidColor.withAlpha(51),
            shape: BoxShape.circle,
          ),
          child: Icon(
            paidIcon,
            color: paidColor,
          ),
        ),
        title: Text(
          payroll.employeeName,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Text('Month: ${DateFormat('MMMM yyyy').format(payroll.monthYear)}'),
            const SizedBox(height: 2),
            Text('Present Days: ${payroll.presentDays}'),
            const SizedBox(height: 2),
            Text(
              'Salary: \$${payroll.totalSalary.toStringAsFixed(2)}',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ],
        ),
        trailing: payroll.status == 'Unpaid'
            ? ElevatedButton(
                onPressed: () => _markAsPaid(payroll.id!),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  foregroundColor: Colors.white,
                ),
                child: const Text('Pay'),
              )
            : Chip(
                label: const Text('Paid'),
                backgroundColor: Colors.green.withAlpha(51),
                labelStyle: const TextStyle(
                  color: Colors.green,
                  fontWeight: FontWeight.bold,
                ),
              ),
        onTap: () => _showPayrollDetails(context, payroll),
      ),
    );
  }

  void _markAsPaid(int payrollId) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Mark as Paid'),
        content:
            const Text('Are you sure you want to mark this payroll as paid?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              try {
                await ref
                    .read(payrollNotifierProvider.notifier)
                    .updatePayrollStatus(payrollId, 'Paid');
                if (mounted) {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Payroll marked as paid'),
                      backgroundColor: Colors.green,
                    ),
                  );
                }
              } catch (e) {
                if (mounted) {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Error: $e'),
                      backgroundColor: Colors.red,
                    ),
                  );
                }
              }
            },
            child: const Text('Confirm', style: TextStyle(color: Colors.green)),
          ),
        ],
      ),
    );
  }

  void _showPayrollDetails(BuildContext context, Payroll payroll) {
    // Calculate days in month
    final monthYear = payroll.monthYear;
    final lastDayOfMonth = DateTime(monthYear.year, monthYear.month + 1, 0);
    final daysInMonth = lastDayOfMonth.day;

    final dailySalary = payroll.baseSalary / daysInMonth;

    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Container(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Center(
              child: Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color: payroll.status == 'Paid'
                      ? Colors.green.withAlpha(51)
                      : Colors.orange.withAlpha(51),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  payroll.status == 'Paid' ? Icons.check_circle : Icons.pending,
                  color:
                      payroll.status == 'Paid' ? Colors.green : Colors.orange,
                  size: 32,
                ),
              ),
            ),
            const SizedBox(height: 20),
            const Center(
              child: Text(
                'Payroll Details',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(height: 20),
            _buildDetailRow('Employee', payroll.employeeName),
            _buildDetailRow(
                'Month', DateFormat('MMMM yyyy').format(payroll.monthYear)),
            _buildDetailRow(
                'Base Salary', '\$${payroll.baseSalary.toStringAsFixed(2)}'),
            _buildDetailRow('Present Days', payroll.presentDays.toString()),
            _buildDetailRow('Days in Month', daysInMonth.toString()),
            _buildDetailRow(
                'Daily Salary', '\$${dailySalary.toStringAsFixed(2)}'),
            const Divider(height: 30),
            _buildDetailRow(
              'Total Salary',
              '\$${payroll.totalSalary.toStringAsFixed(2)}',
              isBold: true,
              color: Colors.green,
            ),
            _buildDetailRow('Status', payroll.status),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => Navigator.pop(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: const Text('Close'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showGeneratePayrollDialog(
      BuildContext context, List<Employee> employees) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Generate Payroll'),
        content: SizedBox(
          width: double.maxFinite,
          child: PayrollGenerationForm(
            employees: employees,
            onPayrollGenerated: () {
              // Refresh the payroll list
              ref.read(payrollNotifierProvider.notifier).loadPayrolls();
              // Also refresh dashboard stats
              ref.invalidate(dashboardStatsProvider);
            },
          ),
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value,
      {bool isBold = false, Color? color}) {
    return Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          children: [
            SizedBox(
              width: 120,
              child: Text(
                '$label:',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
            Expanded(
              child: Text(
                value,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
                  color: color,
                ),
              ),
            ),
          ],
        ));
  }
}

class PayrollGenerationForm extends ConsumerStatefulWidget {
  final List<Employee> employees;
  final VoidCallback onPayrollGenerated;

  const PayrollGenerationForm({
    super.key,
    required this.employees,
    required this.onPayrollGenerated,
  });

  @override
  ConsumerState<PayrollGenerationForm> createState() =>
      _PayrollGenerationFormState();
}

class _PayrollGenerationFormState extends ConsumerState<PayrollGenerationForm> {
  final _formKey = GlobalKey<FormState>();
  final _presentDaysController = TextEditingController();
  Employee? _selectedEmployee;
  DateTime _monthYear = DateTime.now();

  Future<void> _selectMonth(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _monthYear,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      initialDatePickerMode: DatePickerMode.year,
    );
    if (picked != null && picked != _monthYear) {
      setState(() {
        _monthYear = DateTime(picked.year, picked.month, 1);
      });
    }
  }

  double _calculateSalary() {
    if (_selectedEmployee == null) return 0.0;

    final baseSalary = _selectedEmployee!.baseSalary;
    final presentDays = int.tryParse(_presentDaysController.text) ?? 0;

    // Calculate days in month
    final lastDayOfMonth = DateTime(_monthYear.year, _monthYear.month + 1, 0);
    final daysInMonth = lastDayOfMonth.day;

    final dailySalary = baseSalary / daysInMonth;
    return dailySalary * presentDays;
  }

  Future<void> _generatePayroll(BuildContext context) async {
    if (_formKey.currentState!.validate() && _selectedEmployee != null) {
      final presentDays = int.parse(_presentDaysController.text);

      // Calculate days in month
      final lastDayOfMonth = DateTime(_monthYear.year, _monthYear.month + 1, 0);
      final daysInMonth = lastDayOfMonth.day;

      if (presentDays > daysInMonth) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Present days cannot exceed $daysInMonth'),
              backgroundColor: Colors.red,
            ),
          );
        }
        return;
      }

      final dailySalary = _selectedEmployee!.baseSalary / daysInMonth;
      final totalSalary = dailySalary * presentDays;

      try {
        final payroll = Payroll(
          employeeId: _selectedEmployee!.id!,
          employeeName: _selectedEmployee!.name,
          monthYear: _monthYear,
          baseSalary: _selectedEmployee!.baseSalary,
          presentDays: presentDays,
          totalSalary: totalSalary,
        );

        // Add payroll using the notifier
        await ref.read(payrollNotifierProvider.notifier).addPayroll(payroll);

        // Call the callback to refresh data
        widget.onPayrollGenerated();

        // Close dialog
        if (context.mounted) {
          Navigator.pop(context);
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Payroll generated successfully!'),
              backgroundColor: Colors.green,
            ),
          );
        }
      } catch (e) {
        if (context.mounted) {
          Navigator.pop(context);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Error: $e'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final calculatedSalary = _calculateSalary();

    return Form(
      key: _formKey,
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            DropdownButtonFormField<Employee>(
              initialValue: _selectedEmployee,
              decoration: const InputDecoration(
                labelText: 'Select Employee *',
                border: OutlineInputBorder(),
                filled: true,
                fillColor: Colors.white,
              ),
              items: widget.employees.map((employee) {
                return DropdownMenuItem(
                  value: employee,
                  child: Text(employee.name),
                );
              }).toList(),
              onChanged: (value) {
                setState(() {
                  _selectedEmployee = value;
                });
              },
              validator: (value) {
                if (value == null) {
                  return 'Please select an employee';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            InkWell(
              onTap: () => _selectMonth(context),
              child: InputDecorator(
                decoration: const InputDecoration(
                  labelText: 'Select Month *',
                  border: OutlineInputBorder(),
                  filled: true,
                  fillColor: Colors.white,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(DateFormat('MMMM yyyy').format(_monthYear)),
                    const Icon(Icons.calendar_month, color: Colors.grey),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _presentDaysController,
              decoration: const InputDecoration(
                labelText: 'Present Days *',
                border: OutlineInputBorder(),
                filled: true,
                fillColor: Colors.white,
                suffixText: 'days',
              ),
              keyboardType: TextInputType.number,
              onChanged: (value) {
                setState(() {});
              },
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Please enter present days';
                }
                final days = int.tryParse(value);
                if (days == null) {
                  return 'Please enter valid number';
                }
                if (days <= 0) {
                  return 'Days must be greater than 0';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            if (_selectedEmployee != null) ...[
              Card(
                color: const Color.fromARGB(255, 229, 242, 255),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Salary Calculation',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('Base Salary:'),
                          Text(
                            '\$${_selectedEmployee!.baseSalary.toStringAsFixed(2)}',
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      if (_presentDaysController.text.isNotEmpty) ...[
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text('Present Days:'),
                            Text(
                              _presentDaysController.text,
                              style:
                                  const TextStyle(fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        const Divider(),
                        const SizedBox(height: 8),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text('Calculated Salary:'),
                            Text(
                              '\$${calculatedSalary.toStringAsFixed(2)}',
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Colors.green,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
            ],
            ElevatedButton(
              onPressed: () => _generatePayroll(context),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue,
                minimumSize: const Size(double.infinity, 50),
              ),
              child: const Text(
                'Generate Payroll',
                style: TextStyle(fontSize: 16, color: Colors.white),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
