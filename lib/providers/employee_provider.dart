import 'package:flutter/foundation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/employee_model.dart';

class EmployeeProvider with ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  List<Employee> _employees = [];
  List<AttendanceRecord> _attendanceRecords = [];
  bool _isLoading = false;
  String? _error;

  List<Employee> get employees => _employees.where((e) => e.isActive).toList();
  List<Employee> get allEmployees => _employees;
  List<AttendanceRecord> get attendanceRecords => _attendanceRecords;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> fetchEmployees() async {
    try {
      _isLoading = true;
      notifyListeners();

      final querySnapshot = await _firestore
          .collection('employees')
          .where('isActive', isEqualTo: true)
          // .orderBy('name')
          .get();

      _employees = querySnapshot.docs.map((doc) {
        return Employee.fromMap(doc.data(), doc.id);
      }).toList();

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      _error = 'Failed to fetch employees: $e';
      notifyListeners();
    }
  }

  Future<void> fetchAttendanceRecords(DateTime date) async {
    try {
      final startOfDay = DateTime(date.year, date.month, date.day);
      final endOfDay = DateTime(date.year, date.month, date.day, 23, 59, 59);

      final querySnapshot = await _firestore
          .collection('attendance')
          .where('date', isGreaterThanOrEqualTo: Timestamp.fromDate(startOfDay))
          .where('date', isLessThanOrEqualTo: Timestamp.fromDate(endOfDay))
          .orderBy('date', descending: true)
          .get();

      _attendanceRecords = querySnapshot.docs.map((doc) {
        return AttendanceRecord.fromMap(doc.data(), doc.id);
      }).toList();

      notifyListeners();
    } catch (e) {
      _error = 'Failed to fetch attendance records: $e';
      notifyListeners();
    }
  }

  Stream<List<Employee>> getEmployeesStream() {
    return _firestore
        .collection('employees')
        .where('isActive', isEqualTo: true)
        // .orderBy('name')
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        return Employee.fromMap(doc.data(), doc.id);
      }).toList();
    });
  }

  Stream<List<AttendanceRecord>> getAttendanceStream(DateTime date) {
    final startOfDay = DateTime(date.year, date.month, date.day);
    final endOfDay = DateTime(date.year, date.month, date.day, 23, 59, 59);

    return _firestore
        .collection('attendance')
        .where('date', isGreaterThanOrEqualTo: Timestamp.fromDate(startOfDay))
        .where('date', isLessThanOrEqualTo: Timestamp.fromDate(endOfDay))
        .orderBy('date', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        return AttendanceRecord.fromMap(doc.data(), doc.id);
      }).toList();
    });
  }

  Future<String> createEmployee(Employee employee) async {
    try {
      final docRef = await _firestore.collection('employees').add(employee.toMap());
      await fetchEmployees(); // Refresh the list
      return docRef.id;
    } catch (e) {
      throw Exception('Failed to create employee: $e');
    }
  }

  Future<void> updateEmployee(Employee employee) async {
    try {
      if (employee.id == null) throw Exception('Employee ID is null');
      
      await _firestore
          .collection('employees')
          .doc(employee.id)
          .update(employee.toMap());
      
      await fetchEmployees(); // Refresh the list
    } catch (e) {
      throw Exception('Failed to update employee: $e');
    }
  }

  Future<void> deleteEmployee(String employeeId) async {
    try {
      await _firestore.collection('employees').doc(employeeId).update({
        'isActive': false,
      });
      await fetchEmployees(); // Refresh the list
    } catch (e) {
      throw Exception('Failed to delete employee: $e');
    }
  }

  Future<void> checkIn(String employeeId, String employeeName, WorkLocation location, String? notes) async {
    try {
      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);

      // Check if already checked in today
      final existingRecord = _attendanceRecords.firstWhere(
        (record) => record.employeeId == employeeId && record.date.isAtSameMomentAs(today),
        orElse: () => AttendanceRecord(
          employeeId: '',
          employeeName: '',
          date: DateTime.now(),
          location: WorkLocation.workshop,
          totalHours: 0,
        ),
      );

      if (existingRecord.id != null && existingRecord.isCheckedIn && !existingRecord.isCheckedOut) {
        throw Exception('Employee is already checked in today');
      }

      final attendanceRecord = AttendanceRecord(
        employeeId: employeeId,
        employeeName: employeeName,
        date: today,
        checkIn: now,
        location: location,
        notes: notes,
        totalHours: 0,
      );

      await _firestore.collection('attendance').add(attendanceRecord.toMap());
      await fetchAttendanceRecords(today);
    } catch (e) {
      throw Exception('Failed to check in: $e');
    }
  }

  Future<void> checkOut(String employeeId) async {
    try {
      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);

      // Find today's attendance record
      final todayRecords = _attendanceRecords.where(
        (record) => record.employeeId == employeeId && record.date.isAtSameMomentAs(today),
      ).toList();

      if (todayRecords.isEmpty) {
        throw Exception('No check-in record found for today');
      }

      final record = todayRecords.first;
      if (record.isCheckedOut) {
        throw Exception('Employee is already checked out today');
      }

      if (record.checkIn == null) {
        throw Exception('No check-in time recorded');
      }

      // Calculate total hours
      final duration = now.difference(record.checkIn!);
      final totalHours = duration.inMinutes / 60.0;

      // Update the record
      await _firestore.collection('attendance').doc(record.id).update({
        'checkOut': Timestamp.fromDate(now),
        'totalHours': totalHours,
      });

      await fetchAttendanceRecords(today);
    } catch (e) {
      throw Exception('Failed to check out: $e');
    }
  }

  List<AttendanceRecord> getAttendanceForEmployee(String employeeId, DateTime date) {
    return _attendanceRecords.where((record) {
      return record.employeeId == employeeId && 
             record.date.year == date.year &&
             record.date.month == date.month &&
             record.date.day == date.day;
    }).toList();
  }

  List<AttendanceRecord> getAttendanceForPeriod(DateTime startDate, DateTime endDate) {
    return _attendanceRecords.where((record) {
      return record.date.isAfter(startDate.subtract(const Duration(days: 1))) &&
             record.date.isBefore(endDate.add(const Duration(days: 1)));
    }).toList();
  }

  double getTotalWorkHoursForEmployee(String employeeId, DateTime startDate, DateTime endDate) {
    final records = getAttendanceForPeriod(startDate, endDate)
        .where((record) => record.employeeId == employeeId && record.isCheckedOut)
        .toList();
    
    return records.fold(0, (sum, record) => sum + record.totalHours);
  }

  List<Employee> getEmployeesByType(EmployeeType type) {
    return _employees.where((employee) => employee.type == type).toList();
  }

  Employee getEmployeeById(String employeeId) {
    return _employees.firstWhere((employee) => employee.id == employeeId);
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}