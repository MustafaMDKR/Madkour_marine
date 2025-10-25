import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class Employee {
  final String? id;
  final String name;
  final String email;
  final String phone;
  final String position;
  final EmployeeType type;
  final double salary;
  final String currency;
  final DateTime joinDate;
  final String address;
  final String emergencyContact;
  final String emergencyPhone;
  final bool isActive;
  final List<String> skills;
  final String? profileImageUrl;

  Employee({
    this.id,
    required this.name,
    required this.email,
    required this.phone,
    required this.position,
    required this.type,
    required this.salary,
    required this.currency,
    required this.joinDate,
    required this.address,
    required this.emergencyContact,
    required this.emergencyPhone,
    required this.isActive,
    required this.skills,
    this.profileImageUrl,
  });

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'email': email,
      'phone': phone,
      'position': position,
      'type': type.toString().split('.').last,
      'salary': salary,
      'currency': currency,
      'joinDate': Timestamp.fromDate(joinDate),
      'address': address,
      'emergencyContact': emergencyContact,
      'emergencyPhone': emergencyPhone,
      'isActive': isActive,
      'skills': skills,
      'profileImageUrl': profileImageUrl,
    };
  }

  static Employee fromMap(Map<String, dynamic> map, String id) {
    return Employee(
      id: id,
      name: map['name'] ?? '',
      email: map['email'] ?? '',
      phone: map['phone'] ?? '',
      position: map['position'] ?? '',
      type: EmployeeType.values.firstWhere(
        (e) => e.toString().split('.').last == map['type'],
        orElse: () => EmployeeType.technician,
      ),
      salary: (map['salary'] ?? 0).toDouble(),
      currency: map['currency'] ?? 'EGP',
      joinDate: (map['joinDate'] as Timestamp).toDate(),
      address: map['address'] ?? '',
      emergencyContact: map['emergencyContact'] ?? '',
      emergencyPhone: map['emergencyPhone'] ?? '',
      isActive: map['isActive'] ?? true,
      skills: List<String>.from(map['skills'] ?? []),
      profileImageUrl: map['profileImageUrl'],
    );
  }

  Employee copyWith({
    String? name,
    String? email,
    String? phone,
    String? position,
    EmployeeType? type,
    double? salary,
    String? currency,
    DateTime? joinDate,
    String? address,
    String? emergencyContact,
    String? emergencyPhone,
    bool? isActive,
    List<String>? skills,
    String? profileImageUrl, String? id,
  }) {
    return Employee(
      id: id,
      name: name ?? this.name,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      position: position ?? this.position,
      type: type ?? this.type,
      salary: salary ?? this.salary,
      currency: currency ?? this.currency,
      joinDate: joinDate ?? this.joinDate,
      address: address ?? this.address,
      emergencyContact: emergencyContact ?? this.emergencyContact,
      emergencyPhone: emergencyPhone ?? this.emergencyPhone,
      isActive: isActive ?? this.isActive,
      skills: skills ?? this.skills,
      profileImageUrl: profileImageUrl ?? this.profileImageUrl,
    );
  }
}

class AttendanceRecord {
  final String? id;
  final String employeeId;
  final String employeeName;
  final DateTime date;
  final DateTime? checkIn;
  final DateTime? checkOut;
  final WorkLocation location;
  final String? notes;
  final double totalHours;

  AttendanceRecord({
    this.id,
    required this.employeeId,
    required this.employeeName,
    required this.date,
    this.checkIn,
    this.checkOut,
    required this.location,
    this.notes,
    required this.totalHours,
  });

  Map<String, dynamic> toMap() {
    return {
      'employeeId': employeeId,
      'employeeName': employeeName,
      'date': Timestamp.fromDate(date),
      'checkIn': checkIn != null ? Timestamp.fromDate(checkIn!) : null,
      'checkOut': checkOut != null ? Timestamp.fromDate(checkOut!) : null,
      'location': location.toString().split('.').last,
      'notes': notes,
      'totalHours': totalHours,
    };
  }

  static AttendanceRecord fromMap(Map<String, dynamic> map, String id) {
    return AttendanceRecord(
      id: id,
      employeeId: map['employeeId'] ?? '',
      employeeName: map['employeeName'] ?? '',
      date: (map['date'] as Timestamp).toDate(),
      checkIn: map['checkIn'] != null ? (map['checkIn'] as Timestamp).toDate() : null,
      checkOut: map['checkOut'] != null ? (map['checkOut'] as Timestamp).toDate() : null,
      location: WorkLocation.values.firstWhere(
        (e) => e.toString().split('.').last == map['location'],
        orElse: () => WorkLocation.workshop,
      ),
      notes: map['notes'],
      totalHours: (map['totalHours'] ?? 0).toDouble(),
    );
  }

  bool get isCheckedIn => checkIn != null;
  bool get isCheckedOut => checkOut != null;
  bool get isActive => isCheckedIn && !isCheckedOut;
}

enum EmployeeType {
  engineer,
  technician,
  supervisor,
  admin,
  manager,
}

enum WorkLocation {
  workshop,
  site,
  remote,
  office,
}

extension EmployeeTypeExtension on EmployeeType {
  String get displayName {
    switch (this) {
      case EmployeeType.engineer:
        return 'Engineer';
      case EmployeeType.technician:
        return 'Technician';
      case EmployeeType.supervisor:
        return 'Supervisor';
      case EmployeeType.admin:
        return 'Administrator';
      case EmployeeType.manager:
        return 'Manager';
    }
  }

  Color get color {
    switch (this) {
      case EmployeeType.engineer:
        return Colors.blue;
      case EmployeeType.technician:
        return Colors.green;
      case EmployeeType.supervisor:
        return Colors.orange;
      case EmployeeType.admin:
        return Colors.purple;
      case EmployeeType.manager:
        return Colors.red;
    }
  }
}

extension WorkLocationExtension on WorkLocation {
  String get displayName {
    switch (this) {
      case WorkLocation.workshop:
        return 'Workshop';
      case WorkLocation.site:
        return 'Site';
      case WorkLocation.remote:
        return 'Remote';
      case WorkLocation.office:
        return 'Office';
    }
  }

  Color get color {
    switch (this) {
      case WorkLocation.workshop:
        return Colors.blue;
      case WorkLocation.site:
        return Colors.green;
      case WorkLocation.remote:
        return Colors.orange;
      case WorkLocation.office:
        return Colors.purple;
    }
  }

  IconData get icon {
    switch (this) {
      case WorkLocation.workshop:
        return Icons.build;
      case WorkLocation.site:
        return Icons.construction;
      case WorkLocation.remote:
        return Icons.home;
      case WorkLocation.office:
        return Icons.work;
    }
  }
}