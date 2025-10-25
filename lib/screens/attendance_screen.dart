import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/employee_provider.dart';
import '../providers/language_provider.dart';
import '../localization/app_localizations.dart';
import '../models/employee_model.dart';

class AttendanceScreen extends StatefulWidget {
  const AttendanceScreen({super.key});

  @override
  State<AttendanceScreen> createState() => _AttendanceScreenState();
}

class _AttendanceScreenState extends State<AttendanceScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  DateTime _selectedDate = DateTime.now();
  WorkLocation _selectedLocation = WorkLocation.workshop;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<EmployeeProvider>(context, listen: false).fetchEmployees();
      Provider.of<EmployeeProvider>(context, listen: false).fetchAttendanceRecords(_selectedDate);
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 30)),
    );
    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
      });
      Provider.of<EmployeeProvider>(context, listen: false).fetchAttendanceRecords(_selectedDate);
    }
  }

  @override
  Widget build(BuildContext context) {
    final employeeProvider = Provider.of<EmployeeProvider>(context);
    final languageProvider = Provider.of<LanguageProvider>(context);
    final localizations = AppLocalizations.of(context)!;

    return Directionality(
      textDirection: languageProvider.isRTL ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        appBar: AppBar(
          title: Text(localizations.translate('attendance')),
          backgroundColor: const Color(0xFF0066CC),
          foregroundColor: Colors.white,
          actions: [
            IconButton(
              icon: const Icon(Icons.calendar_today),
              onPressed: () => _selectDate(context),
              tooltip: 'Select Date',
            ),
          ],
          bottom: TabBar(
            controller: _tabController,
            tabs: [
              Tab(text: 'Daily View'),
              Tab(text: 'Records'),
            ],
          ),
        ),
        body: TabBarView(
          controller: _tabController,
          children: [
            _buildDailyView(employeeProvider, localizations),
            _buildRecordsView(employeeProvider, localizations),
          ],
        ),
      ),
    );
  }

  Widget _buildDailyView(EmployeeProvider employeeProvider, AppLocalizations localizations) {
    final todayRecords = employeeProvider.attendanceRecords;
    final checkedInEmployees = todayRecords.where((record) => record.isActive).toList();
    final checkedOutEmployees = todayRecords.where((record) => record.isCheckedOut).toList();
    final notCheckedInEmployees = employeeProvider.employees.where((employee) {
      return !todayRecords.any((record) => record.employeeId == employee.id);
    }).toList();

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Date Header
          _buildDateHeader(localizations),
          
          const SizedBox(height: 24),

          // Quick Stats
          _buildAttendanceStats(checkedInEmployees, checkedOutEmployees, notCheckedInEmployees),

          const SizedBox(height: 24),

          // Check In Section
          _buildCheckInSection(employeeProvider, localizations),

          const SizedBox(height: 24),

          // Currently Checked In
          if (checkedInEmployees.isNotEmpty) ...[
            _buildEmployeeSection(
              'Currently Working (${checkedInEmployees.length})',
              Icons.work,
              Colors.green,
              checkedInEmployees,
              employeeProvider,
              true,
            ),
            const SizedBox(height: 16),
          ],

          // Checked Out Today
          if (checkedOutEmployees.isNotEmpty) ...[
            _buildEmployeeSection(
              'Completed Work (${checkedOutEmployees.length})',
              Icons.check_circle,
              Colors.blue,
              checkedOutEmployees,
              employeeProvider,
              false,
            ),
            const SizedBox(height: 16),
          ],

          // Not Checked In
          if (notCheckedInEmployees.isNotEmpty) ...[
            _buildEmployeeSection(
              'Not Checked In (${notCheckedInEmployees.length})',
              Icons.schedule,
              Colors.orange,
              notCheckedInEmployees,
              employeeProvider,
              false,
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildDateHeader(AppLocalizations localizations) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            const Icon(Icons.calendar_today, color: Color(0xFF0066CC)),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Attendance for',
                    style: TextStyle(
                      color: Colors.grey.shade600,
                      fontSize: 14,
                    ),
                  ),
                  Text(
                    _formatDate(_selectedDate),
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF0066CC),
                    ),
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: _selectedDate.day == DateTime.now().day ? Colors.green.shade50 : Colors.blue.shade50,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: _selectedDate.day == DateTime.now().day ? Colors.green : Colors.blue,
                ),
              ),
              child: Text(
                _selectedDate.day == DateTime.now().day ? 'Today' : 'Selected',
                style: TextStyle(
                  color: _selectedDate.day == DateTime.now().day ? Colors.green : Colors.blue,
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAttendanceStats(List<AttendanceRecord> checkedIn, List<AttendanceRecord> checkedOut, List<Employee> notCheckedIn) {
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 3,
      crossAxisSpacing: 12,
      mainAxisSpacing: 12,
      children: [
        _buildStatItem(
          Icons.work,
          'Working',
          checkedIn.length.toString(),
          Colors.green,
        ),
        _buildStatItem(
          Icons.check_circle,
          'Completed',
          checkedOut.length.toString(),
          Colors.blue,
        ),
        _buildStatItem(
          Icons.person_outline,
          'Absent',
          notCheckedIn.length.toString(),
          Colors.orange,
        ),
      ],
    );
  }

  Widget _buildStatItem(IconData icon, String title, String value, Color color) {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 24),
            const SizedBox(height: 8),
            Text(
              value,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 12,
                color: Colors.grey,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCheckInSection(EmployeeProvider employeeProvider, AppLocalizations localizations) {
    return Card(
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.login, color: Color(0xFF0066CC)),
                const SizedBox(width: 8),
                const Text(
                  'Quick Check-In',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF0066CC),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<WorkLocation>(
              value: _selectedLocation,
              decoration: const InputDecoration(
                labelText: 'Work Location',
                border: OutlineInputBorder(),
                contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              ),
              items: WorkLocation.values.map((location) {
                return DropdownMenuItem(
                  value: location,
                  child: Row(
                    children: [
                      Icon(location.icon, color: location.color, size: 16),
                      const SizedBox(width: 8),
                      Text(location.displayName),
                    ],
                  ),
                );
              }).toList(),
              onChanged: (value) {
                setState(() {
                  _selectedLocation = value!;
                });
              },
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: () {
                  _showEmployeeSelectionDialog(employeeProvider);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF0066CC),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.login, size: 20),
                    SizedBox(width: 8),
                    Text(
                      'Check In Employee',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmployeeSection(
    String title,
    IconData icon,
    Color color,
    List<dynamic> employees,
    EmployeeProvider employeeProvider,
    bool showCheckOut,
  ) {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: color),
                const SizedBox(width: 8),
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            ...employees.map((item) {
              if (item is Employee) {
                return _buildEmployeeTile(item, null, employeeProvider, showCheckOut);
              } else if (item is AttendanceRecord) {
                final employee = employeeProvider.employees.firstWhere(
                  (e) => e.id == item.employeeId,
                  orElse: () => Employee(
                    id: item.employeeId,
                    name: item.employeeName,
                    email: '',
                    phone: '',
                    position: '',
                    type: EmployeeType.technician,
                    salary: 0,
                    currency: 'EGP',
                    joinDate: DateTime.now(),
                    address: '',
                    emergencyContact: '',
                    emergencyPhone: '',
                    isActive: true,
                    skills: [],
                  ),
                );
                return _buildEmployeeTile(employee, item, employeeProvider, showCheckOut);
              }
              return const SizedBox();
            }).toList(),
          ],
        ),
      ),
    );
  }

  Widget _buildEmployeeTile(Employee employee, AttendanceRecord? record, EmployeeProvider employeeProvider, bool showCheckOut) {
    final isCheckedIn = record != null && record.isActive;
    final isCheckedOut = record != null && record.isCheckedOut;

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: employee.type.color.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.person,
              color: employee.type.color,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  employee.name,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
                Text(
                  employee.position,
                  style: TextStyle(
                    color: Colors.grey.shade600,
                    fontSize: 12,
                  ),
                ),
                if (record != null && record.checkIn != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    'In: ${_formatTime(record.checkIn!)}',
                    style: TextStyle(
                      color: Colors.grey.shade600,
                      fontSize: 11,
                    ),
                  ),
                ],
                if (record != null && record.checkOut != null) ...[
                  Text(
                    'Out: ${_formatTime(record.checkOut!)} | ${record.totalHours.toStringAsFixed(1)}h',
                    style: TextStyle(
                      color: Colors.grey.shade600,
                      fontSize: 11,
                    ),
                  ),
                ],
                if (record != null && record.location != null) ...[
                  const SizedBox(height: 4),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: record.location.color.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(record.location.icon, size: 12, color: record.location.color),
                        const SizedBox(width: 4),
                        Text(
                          record.location.displayName,
                          style: TextStyle(
                            color: record.location.color,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (showCheckOut && isCheckedIn)
            IconButton(
              icon: const Icon(Icons.logout, color: Colors.red),
              onPressed: () => _checkOutEmployee(employeeProvider, employee.id!),
              tooltip: 'Check Out',
            ),
          if (!isCheckedIn && !isCheckedOut)
            IconButton(
              icon: const Icon(Icons.login, color: Colors.green),
              onPressed: () => _checkInEmployee(employeeProvider, employee, _selectedLocation),
              tooltip: 'Check In',
            ),
        ],
      ),
    );
  }

  Widget _buildRecordsView(EmployeeProvider employeeProvider, AppLocalizations localizations) {
    final allRecords = employeeProvider.attendanceRecords;

    if (allRecords.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.assignment,
              size: 64,
              color: Colors.grey.shade400,
            ),
            const SizedBox(height: 16),
            Text(
              'No attendance records for ${_formatDate(_selectedDate)}',
              style: TextStyle(
                color: Colors.grey.shade600,
              ),
            ),
          ],
        ),
      );
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  const Icon(Icons.list_alt, color: Color(0xFF0066CC)),
                  const SizedBox(width: 12),
                  Text(
                    'Attendance Records - ${_formatDate(_selectedDate)}',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF0066CC),
                    ),
                  ),
                  const Spacer(),
                  Text(
                    'Total: ${allRecords.length}',
                    style: TextStyle(
                      color: Colors.grey.shade600,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          ...allRecords.map((record) => _buildAttendanceRecordCard(record, employeeProvider)),
        ],
      ),
    );
  }

  Widget _buildAttendanceRecordCard(AttendanceRecord record, EmployeeProvider employeeProvider) {
    final employee = employeeProvider.employees.firstWhere(
      (e) => e.id == record.employeeId,
      orElse: () => Employee(
        id: record.employeeId,
        name: record.employeeName,
        email: '',
        phone: '',
        position: '',
        type: EmployeeType.technician,
        salary: 0,
        currency: 'EGP',
        joinDate: DateTime.now(),
        address: '',
        emergencyContact: '',
        emergencyPhone: '',
        isActive: true,
        skills: [],
      ),
    );

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: employee.type.color.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(Icons.person, color: employee.type.color),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        employee.name,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      Text(
                        employee.position,
                        style: TextStyle(
                          color: Colors.grey.shade600,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: record.isActive ? Colors.green.shade50 : Colors.blue.shade50,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: record.isActive ? Colors.green : Colors.blue,
                    ),
                  ),
                  child: Text(
                    record.isActive ? 'Working' : 'Completed',
                    style: TextStyle(
                      color: record.isActive ? Colors.green : Colors.blue,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                _buildTimeInfo('Check In', record.checkIn, Icons.login, Colors.green),
                const SizedBox(width: 16),
                _buildTimeInfo('Check Out', record.checkOut, Icons.logout, Colors.red),
                const Spacer(),
                _buildTimeInfo('Total Hours', null, Icons.access_time, Colors.orange, 
                  value: '${record.totalHours.toStringAsFixed(1)}h'),
              ],
            ),
            if (record.location != null) ...[
              const SizedBox(height: 8),
              Row(
                children: [
                  Icon(record.location.icon, size: 16, color: record.location.color),
                  const SizedBox(width: 4),
                  Text(
                    record.location.displayName,
                    style: TextStyle(
                      color: record.location.color,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ],
            if (record.notes != null && record.notes!.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                'Notes: ${record.notes!}',
                style: TextStyle(
                  color: Colors.grey.shade600,
                  fontStyle: FontStyle.italic,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildTimeInfo(String label, DateTime? time, IconData icon, Color color, {String? value}) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 16, color: color),
        const SizedBox(width: 4),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: TextStyle(
                color: Colors.grey.shade600,
                fontSize: 10,
              ),
            ),
            Text(
              value ?? (time != null ? _formatTime(time) : '--:--'),
              style: TextStyle(
                color: color,
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ],
    );
  }

  void _showEmployeeSelectionDialog(EmployeeProvider employeeProvider) {
    final notCheckedInEmployees = employeeProvider.employees.where((employee) {
      return !employeeProvider.attendanceRecords.any((record) => 
        record.employeeId == employee.id && record.date.day == _selectedDate.day);
    }).toList();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Select Employee to Check In'),
        content: SizedBox(
          width: double.maxFinite,
          child: ListView.builder(
            shrinkWrap: true,
            itemCount: notCheckedInEmployees.length,
            itemBuilder: (context, index) {
              final employee = notCheckedInEmployees[index];
              return ListTile(
                leading: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: employee.type.color.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(Icons.person, color: employee.type.color),
                ),
                title: Text(employee.name),
                subtitle: Text(employee.position),
                trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                onTap: () {
                  Navigator.pop(context);
                  _checkInEmployee(employeeProvider, employee, _selectedLocation);
                },
              );
            },
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
        ],
      ),
    );
  }

  Future<void> _checkInEmployee(EmployeeProvider employeeProvider, Employee employee, WorkLocation location) async {
    try {
      await employeeProvider.checkIn(employee.id!, employee.name, location, null);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${employee.name} checked in at ${location.displayName}'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to check in: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _checkOutEmployee(EmployeeProvider employeeProvider, String employeeId) async {
    try {
      await employeeProvider.checkOut(employeeId);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Employee checked out successfully'),
          backgroundColor: Colors.blue,
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to check out: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }

  String _formatTime(DateTime time) {
    return '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';
  }
}