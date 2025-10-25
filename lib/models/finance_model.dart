import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class BankAccount {
  final String? id;
  final String accountName;
  final String bankName;
  final String accountNumber;
  final String currency;
  final double currentBalance;
  final DateTime createdAt;
  final bool isActive;

  BankAccount({
    this.id,
    required this.accountName,
    required this.bankName,
    required this.accountNumber,
    required this.currency,
    required this.currentBalance,
    required this.createdAt,
    required this.isActive,
  });

  Map<String, dynamic> toMap() {
    return {
      'accountName': accountName,
      'bankName': bankName,
      'accountNumber': accountNumber,
      'currency': currency,
      'currentBalance': currentBalance,
      'createdAt': Timestamp.fromDate(createdAt),
      'isActive': isActive,
    };
  }

  static BankAccount fromMap(Map<String, dynamic> map, String id) {
    return BankAccount(
      id: id,
      accountName: map['accountName'] ?? '',
      bankName: map['bankName'] ?? '',
      accountNumber: map['accountNumber'] ?? '',
      currency: map['currency'] ?? 'EGP',
      currentBalance: (map['currentBalance'] ?? 0).toDouble(),
      createdAt: (map['createdAt'] as Timestamp).toDate(),
      isActive: map['isActive'] ?? true,
    );
  }

  BankAccount copyWith({
    String? accountName,
    String? bankName,
    String? accountNumber,
    String? currency,
    double? currentBalance,
    bool? isActive, String? id,
  }) {
    return BankAccount(
      id: id,
      accountName: accountName ?? this.accountName,
      bankName: bankName ?? this.bankName,
      accountNumber: accountNumber ?? this.accountNumber,
      currency: currency ?? this.currency,
      currentBalance: currentBalance ?? this.currentBalance,
      createdAt: createdAt,
      isActive: isActive ?? this.isActive,
    );
  }
}

class FinancialTransaction {
  final String? id;
  final String description;
  final double amount;
  final String currency;
  final TransactionType type;
  final TransactionCategory category;
  final DateTime date;
  final String? bankAccountId;
  final String? bankAccountName;
  final String? projectId;
  final String? projectName;
  final String? referenceNumber;
  final String? notes;
  final String createdBy;

  FinancialTransaction({
    this.id,
    required this.description,
    required this.amount,
    required this.currency,
    required this.type,
    required this.category,
    required this.date,
    this.bankAccountId,
    this.bankAccountName,
    this.projectId,
    this.projectName,
    this.referenceNumber,
    this.notes,
    required this.createdBy,
  });

  Map<String, dynamic> toMap() {
    return {
      'description': description,
      'amount': amount,
      'currency': currency,
      'type': type.toString().split('.').last,
      'category': category.toString().split('.').last,
      'date': Timestamp.fromDate(date),
      'bankAccountId': bankAccountId,
      'bankAccountName': bankAccountName,
      'projectId': projectId,
      'projectName': projectName,
      'referenceNumber': referenceNumber,
      'notes': notes,
      'createdBy': createdBy,
    };
  }

  static FinancialTransaction fromMap(Map<String, dynamic> map, String id) {
    return FinancialTransaction(
      id: id,
      description: map['description'] ?? '',
      amount: (map['amount'] ?? 0).toDouble(),
      currency: map['currency'] ?? 'EGP',
      type: TransactionType.values.firstWhere(
        (e) => e.toString().split('.').last == map['type'],
        orElse: () => TransactionType.income,
      ),
      category: TransactionCategory.values.firstWhere(
        (e) => e.toString().split('.').last == map['category'],
        orElse: () => TransactionCategory.other,
      ),
      date: (map['date'] as Timestamp).toDate(),
      bankAccountId: map['bankAccountId'],
      bankAccountName: map['bankAccountName'],
      projectId: map['projectId'],
      projectName: map['projectName'],
      referenceNumber: map['referenceNumber'],
      notes: map['notes'],
      createdBy: map['createdBy'] ?? '',
    );
  }
}

class FinancialSummary {
  final double totalIncome;
  final double totalExpenses;
  final double netProfit;
  final String currency;
  final DateTime periodStart;
  final DateTime periodEnd;

  FinancialSummary({
    required this.totalIncome,
    required this.totalExpenses,
    required this.netProfit,
    required this.currency,
    required this.periodStart,
    required this.periodEnd,
  });
}

enum TransactionType {
  income,
  expense,
}

enum TransactionCategory {
  // Income Categories
  projectRevenue,
  serviceFees,
  equipmentRental,
  consultingFees,
  otherIncome,

  // Expense Categories
  salaries,
  equipmentPurchase,
  maintenance,
  utilities,
  rent,
  transportation,
  marketing,
  officeSupplies,
  professionalFees,
  taxes,
  otherExpenses, other,
}

extension TransactionTypeExtension on TransactionType {
  String get displayName {
    switch (this) {
      case TransactionType.income:
        return 'Income';
      case TransactionType.expense:
        return 'Expense';
    }
  }

  Color get color {
    switch (this) {
      case TransactionType.income:
        return Colors.green;
      case TransactionType.expense:
        return Colors.red;
    }
  }

  IconData get icon {
    switch (this) {
      case TransactionType.income:
        return Icons.arrow_downward;
      case TransactionType.expense:
        return Icons.arrow_upward;
    }
  }
}

extension TransactionCategoryExtension on TransactionCategory {
  String get displayName {
    switch (this) {
      // Income Categories
      case TransactionCategory.projectRevenue:
        return 'Project Revenue';
      case TransactionCategory.serviceFees:
        return 'Service Fees';
      case TransactionCategory.equipmentRental:
        return 'Equipment Rental';
      case TransactionCategory.consultingFees:
        return 'Consulting Fees';
      case TransactionCategory.otherIncome:
        return 'Other Income';

      // Expense Categories
      case TransactionCategory.salaries:
        return 'Salaries';
      case TransactionCategory.equipmentPurchase:
        return 'Equipment Purchase';
      case TransactionCategory.maintenance:
        return 'Maintenance';
      case TransactionCategory.utilities:
        return 'Utilities';
      case TransactionCategory.rent:
        return 'Rent';
      case TransactionCategory.transportation:
        return 'Transportation';
      case TransactionCategory.marketing:
        return 'Marketing';
      case TransactionCategory.officeSupplies:
        return 'Office Supplies';
      case TransactionCategory.professionalFees:
        return 'Professional Fees';
      case TransactionCategory.taxes:
        return 'Taxes';
      case TransactionCategory.otherExpenses:
        return 'Other Expenses';
      case TransactionCategory.other:
        return 'other';
    }
  }

  Color get color {
    switch (this) {
      // Income Categories - shades of green
      case TransactionCategory.projectRevenue:
        return Colors.green.shade700;
      case TransactionCategory.serviceFees:
        return Colors.green.shade600;
      case TransactionCategory.equipmentRental:
        return Colors.green.shade500;
      case TransactionCategory.consultingFees:
        return Colors.green.shade400;
      case TransactionCategory.otherIncome:
        return Colors.green.shade300;

      // Expense Categories - shades of red
      case TransactionCategory.salaries:
        return Colors.red.shade700;
      case TransactionCategory.equipmentPurchase:
        return Colors.red.shade600;
      case TransactionCategory.maintenance:
        return Colors.red.shade500;
      case TransactionCategory.utilities:
        return Colors.red.shade400;
      case TransactionCategory.rent:
        return Colors.red.shade300;
      case TransactionCategory.transportation:
        return Colors.orange.shade600;
      case TransactionCategory.marketing:
        return Colors.orange.shade500;
      case TransactionCategory.officeSupplies:
        return Colors.orange.shade400;
      case TransactionCategory.professionalFees:
        return Colors.orange.shade300;
      case TransactionCategory.taxes:
        return Colors.red.shade800;
      case TransactionCategory.otherExpenses:
        return Colors.red.shade200;
      case TransactionCategory.other:
        return Colors.red.shade200;
    }
  }

  bool get isIncome {
    switch (this) {
      case TransactionCategory.projectRevenue:
      case TransactionCategory.serviceFees:
      case TransactionCategory.equipmentRental:
      case TransactionCategory.consultingFees:
      case TransactionCategory.otherIncome:
        return true;
      default:
        return false;
    }
  }

  bool get isExpense {
    return !isIncome;
  }
}