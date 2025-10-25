import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/project_provider.dart';
import '../providers/employee_provider.dart';
import '../providers/finance_provider.dart';
import '../providers/language_provider.dart';
import '../localization/app_localizations.dart';
import '../services/pdf_report_service.dart';

class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key});

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  DateTime _selectedStartDate = DateTime.now().subtract(const Duration(days: 30));
  DateTime _selectedEndDate = DateTime.now();
  DateTime _selectedAttendanceDate = DateTime.now();
  String? _selectedProjectId;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<ProjectProvider>(context, listen: false).fetchProjects();
      Provider.of<EmployeeProvider>(context, listen: false).fetchEmployees();
      Provider.of<FinanceProvider>(context, listen: false).fetchBankAccounts();
    });
  }

  Future<void> _selectDate(BuildContext context, bool isStartDate) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: isStartDate ? _selectedStartDate : _selectedEndDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null) {
      setState(() {
        if (isStartDate) {
          _selectedStartDate = picked;
        } else {
          _selectedEndDate = picked;
        }
      });
    }
  }

  Future<void> _selectAttendanceDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedAttendanceDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null) {
      setState(() {
        _selectedAttendanceDate = picked;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final projectProvider = Provider.of<ProjectProvider>(context);
    final employeeProvider = Provider.of<EmployeeProvider>(context);
    final financeProvider = Provider.of<FinanceProvider>(context);
    final languageProvider = Provider.of<LanguageProvider>(context);
    final localizations = AppLocalizations.of(context)!;

    return Directionality(
      textDirection: languageProvider.isRTL ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        appBar: AppBar(
          title: Text(localizations.translate('reports')),
          backgroundColor: const Color(0xFF0066CC),
          foregroundColor: Colors.white,
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Project Reports Section
              _buildSectionHeader('Project Reports', Icons.assignment),
              _buildProjectReportsSection(projectProvider),
              
              const SizedBox(height: 24),

              // Financial Reports Section
              _buildSectionHeader('Financial Reports', Icons.attach_money),
              _buildFinancialReportsSection(financeProvider),
              
              const SizedBox(height: 24),

              // Attendance Reports Section
              _buildSectionHeader('Attendance Reports', Icons.assignment_ind),
              _buildAttendanceReportsSection(employeeProvider),
              
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title, IconData icon) {
    return Row(
      children: [
        Icon(icon, color: const Color(0xFF0066CC)),
        const SizedBox(width: 8),
        Text(
          title,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Color(0xFF0066CC),
          ),
        ),
      ],
    );
  }

  Widget _buildProjectReportsSection(ProjectProvider projectProvider) {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Generate Project Report',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              value: _selectedProjectId,
              decoration: const InputDecoration(
                labelText: 'Select Project',
                border: OutlineInputBorder(),
              ),
              items: [
                const DropdownMenuItem(
                  value: null,
                  child: Text('Select a project'),
                ),
                ...projectProvider.projects.map((project) {
                  return DropdownMenuItem(
                    value: project.id,
                    child: Text(project.projectName),
                  );
                }).toList(),
              ],
              onChanged: (value) {
                setState(() {
                  _selectedProjectId = value;
                });
              },
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              height: 45,
              child: ElevatedButton(
                onPressed: _selectedProjectId == null
                    ? null
                    : () => _generateProjectReport(projectProvider),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF0066CC),
                ),
                child: const Text(
                  'Generate Project PDF Report',
                  style: TextStyle(fontSize: 14),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFinancialReportsSection(FinanceProvider financeProvider) {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Generate Financial Report',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: ListTile(
                    title: const Text('Start Date'),
                    subtitle: Text(_formatDate(_selectedStartDate)),
                    trailing: const Icon(Icons.calendar_today),
                    onTap: () => _selectDate(context, true),
                  ),
                ),
                Expanded(
                  child: ListTile(
                    title: const Text('End Date'),
                    subtitle: Text(_formatDate(_selectedEndDate)),
                    trailing: const Icon(Icons.calendar_today),
                    onTap: () => _selectDate(context, false),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              height: 45,
              child: ElevatedButton(
                onPressed: () => _generateFinancialReport(financeProvider),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF4CAF50),
                ),
                child: const Text(
                  'Generate Financial PDF Report',
                  style: TextStyle(fontSize: 14),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAttendanceReportsSection(EmployeeProvider employeeProvider) {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Generate Attendance Report',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            ListTile(
              title: const Text('Report Date'),
              subtitle: Text(_formatDate(_selectedAttendanceDate)),
              trailing: const Icon(Icons.calendar_today),
              onTap: () => _selectAttendanceDate(context),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              height: 45,
              child: ElevatedButton(
                onPressed: () => _generateAttendanceReport(employeeProvider),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF9C27B0),
                ),
                child: const Text(
                  'Generate Attendance PDF Report',
                  style: TextStyle(fontSize: 14),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _generateProjectReport(ProjectProvider projectProvider) async {
    if (_selectedProjectId == null) return;

    try {
      final project = projectProvider.projects.firstWhere(
        (p) => p.id == _selectedProjectId,
      );

      await PdfReportService.generateProjectReport(project);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Project report generated successfully!'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to generate project report: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _generateFinancialReport(FinanceProvider financeProvider) async {
    try {
      await financeProvider.fetchTransactions(_selectedStartDate, _selectedEndDate);
      
      final summary = financeProvider.getFinancialSummary(_selectedStartDate, _selectedEndDate);
      final transactions = financeProvider.transactions;

      await PdfReportService.generateFinancialReport(
        summary,
        transactions,
        _selectedStartDate,
        _selectedEndDate,
      );

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Financial report generated successfully!'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to generate financial report: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _generateAttendanceReport(EmployeeProvider employeeProvider) async {
    try {
      await employeeProvider.fetchAttendanceRecords(_selectedAttendanceDate);
      
      final attendance = employeeProvider.attendanceRecords;
      final employees = employeeProvider.employees;

      await PdfReportService.generateAttendanceReport(
        attendance,
        _selectedAttendanceDate,
        employees,
      );

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Attendance report generated successfully!'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to generate attendance report: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }
}