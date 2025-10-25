import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class Project {
  final String? id;
  final String projectName;
  final String clientCompany;
  final String contactPerson;
  final String contactEmail;
  final String contactPhone;
  final String faultDescription;
  final List<String> suggestedSolutions;
  final List<WorkPerformed> workPerformed;
  final List<SparePart> sparePartsUsed;
  final ProjectStatus status;
  final List<String> assignedEmployees;
  final DateTime createdAt;
  final DateTime? startDate;
  final DateTime? estimatedCompletion;
  final DateTime? actualCompletion;
  final double estimatedCost;
  final double actualCost;
  final String currency;
  final String? projectLocation;
  final String? vesselName;
  final String? vesselType;
  final String? imoNumber;
  final String? projectManager;
  final double progress; // 0.0 to 1.0

  Project({
    this.id,
    required this.projectName,
    required this.clientCompany,
    required this.contactPerson,
    required this.contactEmail,
    required this.contactPhone,
    required this.faultDescription,
    required this.suggestedSolutions,
    required this.workPerformed,
    required this.sparePartsUsed,
    required this.status,
    required this.assignedEmployees,
    required this.createdAt,
    this.startDate,
    this.estimatedCompletion,
    this.actualCompletion,
    required this.estimatedCost,
    required this.actualCost,
    required this.currency,
    this.projectLocation,
    this.vesselName,
    this.vesselType,
    this.imoNumber,
    this.projectManager,
    this.progress = 0.0,
  });

  Map<String, dynamic> toMap() {
    return {
      'projectName': projectName,
      'clientCompany': clientCompany,
      'contactPerson': contactPerson,
      'contactEmail': contactEmail,
      'contactPhone': contactPhone,
      'faultDescription': faultDescription,
      'suggestedSolutions': suggestedSolutions,
      'workPerformed': workPerformed.map((wp) => wp.toMap()).toList(),
      'sparePartsUsed': sparePartsUsed.map((sp) => sp.toMap()).toList(),
      'status': status.toString().split('.').last,
      'assignedEmployees': assignedEmployees,
      'createdAt': Timestamp.fromDate(createdAt),
      'startDate': startDate != null ? Timestamp.fromDate(startDate!) : null,
      'estimatedCompletion': estimatedCompletion != null ? Timestamp.fromDate(estimatedCompletion!) : null,
      'actualCompletion': actualCompletion != null ? Timestamp.fromDate(actualCompletion!) : null,
      'estimatedCost': estimatedCost,
      'actualCost': actualCost,
      'currency': currency,
      'projectLocation': projectLocation,
      'vesselName': vesselName,
      'vesselType': vesselType,
      'imoNumber': imoNumber,
      'projectManager': projectManager,
      'progress': progress,
    };
  }

  static Project fromMap(Map<String, dynamic> map, String id) {
    return Project(
      id: id,
      projectName: map['projectName'] ?? '',
      clientCompany: map['clientCompany'] ?? '',
      contactPerson: map['contactPerson'] ?? '',
      contactEmail: map['contactEmail'] ?? '',
      contactPhone: map['contactPhone'] ?? '',
      faultDescription: map['faultDescription'] ?? '',
      suggestedSolutions: List<String>.from(map['suggestedSolutions'] ?? []),
      workPerformed: List<Map<String, dynamic>>.from(map['workPerformed'] ?? [])
          .map((wpMap) => WorkPerformed.fromMap(wpMap))
          .toList(),
      sparePartsUsed: List<Map<String, dynamic>>.from(map['sparePartsUsed'] ?? [])
          .map((spMap) => SparePart.fromMap(spMap))
          .toList(),
      status: ProjectStatus.values.firstWhere(
        (e) => e.toString().split('.').last == map['status'],
        orElse: () => ProjectStatus.pending,
      ),
      assignedEmployees: List<String>.from(map['assignedEmployees'] ?? []),
      createdAt: (map['createdAt'] as Timestamp).toDate(),
      startDate: map['startDate'] != null ? (map['startDate'] as Timestamp).toDate() : null,
      estimatedCompletion: map['estimatedCompletion'] != null ? (map['estimatedCompletion'] as Timestamp).toDate() : null,
      actualCompletion: map['actualCompletion'] != null ? (map['actualCompletion'] as Timestamp).toDate() : null,
      estimatedCost: (map['estimatedCost'] ?? 0).toDouble(),
      actualCost: (map['actualCost'] ?? 0).toDouble(),
      currency: map['currency'] ?? 'EGP',
      projectLocation: map['projectLocation'],
      vesselName: map['vesselName'],
      vesselType: map['vesselType'],
      imoNumber: map['imoNumber'],
      projectManager: map['projectManager'],
      progress: (map['progress'] ?? 0.0).toDouble(),
    );
  }

  Project copyWith({
    String? projectName,
    String? clientCompany,
    String? contactPerson,
    String? contactEmail,
    String? contactPhone,
    String? faultDescription,
    List<String>? suggestedSolutions,
    List<WorkPerformed>? workPerformed,
    List<SparePart>? sparePartsUsed,
    ProjectStatus? status,
    List<String>? assignedEmployees,
    DateTime? startDate,
    DateTime? estimatedCompletion,
    DateTime? actualCompletion,
    double? estimatedCost,
    double? actualCost,
    String? currency,
    String? projectLocation,
    String? vesselName,
    String? vesselType,
    String? imoNumber,
    String? projectManager,
    double? progress, String? id,
  }) {
    return Project(
      id: id,
      projectName: projectName ?? this.projectName,
      clientCompany: clientCompany ?? this.clientCompany,
      contactPerson: contactPerson ?? this.contactPerson,
      contactEmail: contactEmail ?? this.contactEmail,
      contactPhone: contactPhone ?? this.contactPhone,
      faultDescription: faultDescription ?? this.faultDescription,
      suggestedSolutions: suggestedSolutions ?? this.suggestedSolutions,
      workPerformed: workPerformed ?? this.workPerformed,
      sparePartsUsed: sparePartsUsed ?? this.sparePartsUsed,
      status: status ?? this.status,
      assignedEmployees: assignedEmployees ?? this.assignedEmployees,
      createdAt: createdAt,
      startDate: startDate ?? this.startDate,
      estimatedCompletion: estimatedCompletion ?? this.estimatedCompletion,
      actualCompletion: actualCompletion ?? this.actualCompletion,
      estimatedCost: estimatedCost ?? this.estimatedCost,
      actualCost: actualCost ?? this.actualCost,
      currency: currency ?? this.currency,
      projectLocation: projectLocation ?? this.projectLocation,
      vesselName: vesselName ?? this.vesselName,
      vesselType: vesselType ?? this.vesselType,
      imoNumber: imoNumber ?? this.imoNumber,
      projectManager: projectManager ?? this.projectManager,
      progress: progress ?? this.progress,
    );
  }

  // Helper methods
  double get totalSparePartsCost {
    return sparePartsUsed.fold(0.0, (sum, part) => sum + part.totalCost);
  }

  double get totalWorkHours {
    return workPerformed.fold(0.0, (sum, work) => sum + work.hoursWorked);
  }

  bool get isOverdue {
    if (estimatedCompletion == null) return false;
    return DateTime.now().isAfter(estimatedCompletion!) && status != ProjectStatus.completed;
  }

  int get daysRemaining {
    if (estimatedCompletion == null) return 0;
    final now = DateTime.now();
    final difference = estimatedCompletion!.difference(now);
    return difference.inDays;
  }
}

class WorkPerformed {
  final String? id;
  final String workDescription;
  final DateTime workDate;
  final String performedBy;
  final String performedById;
  final double hoursWorked;
  final String notes;
  final WorkType workType;
  final List<String> toolsUsed;
  final double materialCost;

  WorkPerformed({
    this.id,
    required this.workDescription,
    required this.workDate,
    required this.performedBy,
    required this.performedById,
    required this.hoursWorked,
    required this.notes,
    required this.workType,
    required this.toolsUsed,
    required this.materialCost,
  });

  Map<String, dynamic> toMap() {
    return {
      'workDescription': workDescription,
      'workDate': Timestamp.fromDate(workDate),
      'performedBy': performedBy,
      'performedById': performedById,
      'hoursWorked': hoursWorked,
      'notes': notes,
      'workType': workType.toString().split('.').last,
      'toolsUsed': toolsUsed,
      'materialCost': materialCost,
    };
  }

  static WorkPerformed fromMap(Map<String, dynamic> map) {
    return WorkPerformed(
      workDescription: map['workDescription'] ?? '',
      workDate: (map['workDate'] as Timestamp).toDate(),
      performedBy: map['performedBy'] ?? '',
      performedById: map['performedById'] ?? '',
      hoursWorked: (map['hoursWorked'] ?? 0).toDouble(),
      notes: map['notes'] ?? '',
      workType: WorkType.values.firstWhere(
        (e) => e.toString().split('.').last == map['workType'],
        orElse: () => WorkType.repair,
      ),
      toolsUsed: List<String>.from(map['toolsUsed'] ?? []),
      materialCost: (map['materialCost'] ?? 0).toDouble(),
    );
  }

  WorkPerformed copyWith({
    String? workDescription,
    DateTime? workDate,
    String? performedBy,
    String? performedById,
    double? hoursWorked,
    String? notes,
    WorkType? workType,
    List<String>? toolsUsed,
    double? materialCost, String? id,
  }) {
    return WorkPerformed(
      id: id,
      workDescription: workDescription ?? this.workDescription,
      workDate: workDate ?? this.workDate,
      performedBy: performedBy ?? this.performedBy,
      performedById: performedById ?? this.performedById,
      hoursWorked: hoursWorked ?? this.hoursWorked,
      notes: notes ?? this.notes,
      workType: workType ?? this.workType,
      toolsUsed: toolsUsed ?? this.toolsUsed,
      materialCost: materialCost ?? this.materialCost,
    );
  }
}

class SparePart {
  final String? id;
  final String partName;
  final String partNumber;
  final String manufacturer;
  final String supplier;
  final int quantity;
  final double unitPrice;
  final double totalCost;
  final DateTime dateUsed;
  final String? serialNumber;
  final String? warrantyInfo;
  final String? installationNotes;
  final PartStatus status;

  SparePart({
    this.id,
    required this.partName,
    required this.partNumber,
    required this.manufacturer,
    required this.supplier,
    required this.quantity,
    required this.unitPrice,
    required this.totalCost,
    required this.dateUsed,
    this.serialNumber,
    this.warrantyInfo,
    this.installationNotes,
    required this.status,
  });

  Map<String, dynamic> toMap() {
    return {
      'partName': partName,
      'partNumber': partNumber,
      'manufacturer': manufacturer,
      'supplier': supplier,
      'quantity': quantity,
      'unitPrice': unitPrice,
      'totalCost': totalCost,
      'dateUsed': Timestamp.fromDate(dateUsed),
      'serialNumber': serialNumber,
      'warrantyInfo': warrantyInfo,
      'installationNotes': installationNotes,
      'status': status.toString().split('.').last,
    };
  }

  static SparePart fromMap(Map<String, dynamic> map) {
    return SparePart(
      partName: map['partName'] ?? '',
      partNumber: map['partNumber'] ?? '',
      manufacturer: map['manufacturer'] ?? '',
      supplier: map['supplier'] ?? '',
      quantity: map['quantity'] ?? 0,
      unitPrice: (map['unitPrice'] ?? 0).toDouble(),
      totalCost: (map['totalCost'] ?? 0).toDouble(),
      dateUsed: (map['dateUsed'] as Timestamp).toDate(),
      serialNumber: map['serialNumber'],
      warrantyInfo: map['warrantyInfo'],
      installationNotes: map['installationNotes'],
      status: PartStatus.values.firstWhere(
        (e) => e.toString().split('.').last == map['status'],
        orElse: () => PartStatus.used,
      ),
    );
  }

  SparePart copyWith({
    String? partName,
    String? partNumber,
    String? manufacturer,
    String? supplier,
    int? quantity,
    double? unitPrice,
    double? totalCost,
    DateTime? dateUsed,
    String? serialNumber,
    String? warrantyInfo,
    String? installationNotes,
    PartStatus? status, String? id,
  }) {
    return SparePart(
      id: id,
      partName: partName ?? this.partName,
      partNumber: partNumber ?? this.partNumber,
      manufacturer: manufacturer ?? this.manufacturer,
      supplier: supplier ?? this.supplier,
      quantity: quantity ?? this.quantity,
      unitPrice: unitPrice ?? this.unitPrice,
      totalCost: totalCost ?? this.totalCost,
      dateUsed: dateUsed ?? this.dateUsed,
      serialNumber: serialNumber ?? this.serialNumber,
      warrantyInfo: warrantyInfo ?? this.warrantyInfo,
      installationNotes: installationNotes ?? this.installationNotes,
      status: status ?? this.status,
    );
  }
}

enum ProjectStatus {
  pending,
  planning,
  inProgress,
  onHold,
  completed,
  cancelled,
  delayed,
}

enum WorkType {
  inspection,
  repair,
  maintenance,
  installation,
  testing,
  calibration,
  troubleshooting,
  other,
}

enum PartStatus {
  ordered,
  received,
  used,
  returned,
  damaged,
}

extension ProjectStatusExtension on ProjectStatus {
  String get displayName {
    switch (this) {
      case ProjectStatus.pending:
        return 'Pending';
      case ProjectStatus.planning:
        return 'Planning';
      case ProjectStatus.inProgress:
        return 'In Progress';
      case ProjectStatus.onHold:
        return 'On Hold';
      case ProjectStatus.completed:
        return 'Completed';
      case ProjectStatus.cancelled:
        return 'Cancelled';
      case ProjectStatus.delayed:
        return 'Delayed';
    }
  }

  Color get color {
    switch (this) {
      case ProjectStatus.pending:
        return Colors.orange;
      case ProjectStatus.planning:
        return Colors.blue;
      case ProjectStatus.inProgress:
        return Colors.green;
      case ProjectStatus.onHold:
        return Colors.red;
      case ProjectStatus.completed:
        return Colors.green.shade700;
      case ProjectStatus.cancelled:
        return Colors.grey;
      case ProjectStatus.delayed:
        return Colors.orange.shade800;
    }
  }

  IconData get icon {
    switch (this) {
      case ProjectStatus.pending:
        return Icons.schedule;
      case ProjectStatus.planning:
        return Icons.assignment;
      case ProjectStatus.inProgress:
        return Icons.play_arrow;
      case ProjectStatus.onHold:
        return Icons.pause;
      case ProjectStatus.completed:
        return Icons.check_circle;
      case ProjectStatus.cancelled:
        return Icons.cancel;
      case ProjectStatus.delayed:
        return Icons.warning;
    }
  }
}

extension WorkTypeExtension on WorkType {
  String get displayName {
    switch (this) {
      case WorkType.inspection:
        return 'Inspection';
      case WorkType.repair:
        return 'Repair';
      case WorkType.maintenance:
        return 'Maintenance';
      case WorkType.installation:
        return 'Installation';
      case WorkType.testing:
        return 'Testing';
      case WorkType.calibration:
        return 'Calibration';
      case WorkType.troubleshooting:
        return 'Troubleshooting';
      case WorkType.other:
        return 'Other';
    }
  }

  Color get color {
    switch (this) {
      case WorkType.inspection:
        return Colors.blue;
      case WorkType.repair:
        return Colors.orange;
      case WorkType.maintenance:
        return Colors.green;
      case WorkType.installation:
        return Colors.purple;
      case WorkType.testing:
        return Colors.teal;
      case WorkType.calibration:
        return Colors.indigo;
      case WorkType.troubleshooting:
        return Colors.red;
      case WorkType.other:
        return Colors.grey;
    }
  }
}

extension PartStatusExtension on PartStatus {
  String get displayName {
    switch (this) {
      case PartStatus.ordered:
        return 'Ordered';
      case PartStatus.received:
        return 'Received';
      case PartStatus.used:
        return 'Used';
      case PartStatus.returned:
        return 'Returned';
      case PartStatus.damaged:
        return 'Damaged';
    }
  }

  Color get color {
    switch (this) {
      case PartStatus.ordered:
        return Colors.orange;
      case PartStatus.received:
        return Colors.blue;
      case PartStatus.used:
        return Colors.green;
      case PartStatus.returned:
        return Colors.purple;
      case PartStatus.damaged:
        return Colors.red;
    }
  }
}