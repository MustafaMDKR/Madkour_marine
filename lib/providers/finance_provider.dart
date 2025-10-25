import 'package:flutter/foundation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/finance_model.dart';

class FinanceProvider with ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  List<BankAccount> _bankAccounts = [];
  List<FinancialTransaction> _transactions = [];
  bool _isLoading = false;
  String? _error;

  List<BankAccount> get bankAccounts => _bankAccounts.where((account) => account.isActive).toList();
  List<FinancialTransaction> get transactions => _transactions;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> fetchBankAccounts() async {
    try {
      _isLoading = true;
      notifyListeners();

      final querySnapshot = await _firestore
          .collection('bank_accounts')
          // .where('isActive', isEqualTo: true)
          .orderBy('createdAt', descending: true)
          .get();

      _bankAccounts = querySnapshot.docs.map((doc) {
        return BankAccount.fromMap(doc.data(), doc.id);
      }).toList();

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      _error = 'Failed to fetch bank accounts: $e';
      notifyListeners();
    }
  }

  Future<void> fetchTransactions(DateTime startDate, DateTime endDate) async {
    try {
      _isLoading = true;
      notifyListeners();

      final querySnapshot = await _firestore
          .collection('financial_transactions')
          .where('date', isGreaterThanOrEqualTo: Timestamp.fromDate(startDate))
          .where('date', isLessThanOrEqualTo: Timestamp.fromDate(endDate))
          .orderBy('date', descending: true)
          .get();

      _transactions = querySnapshot.docs.map((doc) {
        return FinancialTransaction.fromMap(doc.data(), doc.id);
      }).toList();

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      _error = 'Failed to fetch transactions: $e';
      notifyListeners();
    }
  }

  Stream<List<BankAccount>> getBankAccountsStream() {
    return _firestore
        .collection('bank_accounts')
        .where('isActive', isEqualTo: true)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        return BankAccount.fromMap(doc.data(), doc.id);
      }).toList();
    });
  }

  Stream<List<FinancialTransaction>> getTransactionsStream(DateTime startDate, DateTime endDate) {
    return _firestore
        .collection('financial_transactions')
        .where('date', isGreaterThanOrEqualTo: Timestamp.fromDate(startDate))
        .where('date', isLessThanOrEqualTo: Timestamp.fromDate(endDate))
        .orderBy('date', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        return FinancialTransaction.fromMap(doc.data(), doc.id);
      }).toList();
    });
  }

  Future<String> createBankAccount(BankAccount account) async {
    try {
      final docRef = await _firestore.collection('bank_accounts').add(account.toMap());
      await fetchBankAccounts(); // Refresh the list
      return docRef.id;
    } catch (e) {
      throw Exception('Failed to create bank account: $e');
    }
  }

  Future<void> updateBankAccount(BankAccount account) async {
    try {
      if (account.id == null) throw Exception('Bank account ID is null');
      
      await _firestore
          .collection('bank_accounts')
          .doc(account.id)
          .update(account.toMap());
      
      await fetchBankAccounts(); // Refresh the list
    } catch (e) {
      throw Exception('Failed to update bank account: $e');
    }
  }

  Future<void> deleteBankAccount(String accountId) async {
    try {
      await _firestore.collection('bank_accounts').doc(accountId).update({
        'isActive': false,
      });
      await fetchBankAccounts(); // Refresh the list
    } catch (e) {
      throw Exception('Failed to delete bank account: $e');
    }
  }

  Future<String> createTransaction(FinancialTransaction transaction) async {
    try {
      // Update bank account balance if applicable
      if (transaction.bankAccountId != null) {
        final account = _bankAccounts.firstWhere((acc) => acc.id == transaction.bankAccountId);
        double newBalance = account.currentBalance;
        
        if (transaction.type == TransactionType.income) {
          newBalance += transaction.amount;
        } else {
          newBalance -= transaction.amount;
        }

        await _firestore.collection('bank_accounts').doc(account.id).update({
          'currentBalance': newBalance,
        });
      }

      final docRef = await _firestore.collection('financial_transactions').add(transaction.toMap());
      await fetchTransactions(DateTime.now().subtract(const Duration(days: 30)), DateTime.now());
      return docRef.id;
    } catch (e) {
      throw Exception('Failed to create transaction: $e');
    }
  }

  Future<void> updateTransaction(FinancialTransaction transaction) async {
    try {
      if (transaction.id == null) throw Exception('Transaction ID is null');
      
      await _firestore
          .collection('financial_transactions')
          .doc(transaction.id)
          .update(transaction.toMap());
      
      await fetchTransactions(DateTime.now().subtract(const Duration(days: 30)), DateTime.now());
    } catch (e) {
      throw Exception('Failed to update transaction: $e');
    }
  }

  Future<void> deleteTransaction(String transactionId) async {
    try {
      await _firestore.collection('financial_transactions').doc(transactionId).delete();
      await fetchTransactions(DateTime.now().subtract(const Duration(days: 30)), DateTime.now());
    } catch (e) {
      throw Exception('Failed to delete transaction: $e');
    }
  }

  FinancialSummary getFinancialSummary(DateTime startDate, DateTime endDate) {
    final periodTransactions = _transactions.where((transaction) {
      return transaction.date.isAfter(startDate.subtract(const Duration(days: 1))) &&
             transaction.date.isBefore(endDate.add(const Duration(days: 1)));
    }).toList();

    final totalIncome = periodTransactions
        .where((transaction) => transaction.type == TransactionType.income)
        .fold(0.0, (sum, transaction) => sum + transaction.amount);

    final totalExpenses = periodTransactions
        .where((transaction) => transaction.type == TransactionType.expense)
        .fold(0.0, (sum, transaction) => sum + transaction.amount);

    final netProfit = totalIncome - totalExpenses;

    return FinancialSummary(
      totalIncome: totalIncome,
      totalExpenses: totalExpenses,
      netProfit: netProfit,
      currency: 'EGP', // Default currency
      periodStart: startDate,
      periodEnd: endDate,
    );
  }

  Map<TransactionCategory, double> getCategoryBreakdown(DateTime startDate, DateTime endDate, TransactionType type) {
    final periodTransactions = _transactions.where((transaction) {
      return transaction.type == type &&
             transaction.date.isAfter(startDate.subtract(const Duration(days: 1))) &&
             transaction.date.isBefore(endDate.add(const Duration(days: 1)));
    }).toList();

    final breakdown = <TransactionCategory, double>{};
    
    for (final category in TransactionCategory.values) {
      if (type == TransactionType.income ? category.isIncome : category.isExpense) {
        final categoryTotal = periodTransactions
            .where((transaction) => transaction.category == category)
            .fold(0.0, (sum, transaction) => sum + transaction.amount);
        
        if (categoryTotal > 0) {
          breakdown[category] = categoryTotal;
        }
      }
    }

    return breakdown;
  }

  double getTotalBalance() {
    return _bankAccounts.fold(0.0, (sum, account) => sum + account.currentBalance);
  }

  double getAccountBalance(String accountId) {
    final account = _bankAccounts.firstWhere((acc) => acc.id == accountId);
    return account.currentBalance;
  }

  List<FinancialTransaction> getTransactionsByAccount(String accountId, DateTime startDate, DateTime endDate) {
    return _transactions.where((transaction) {
      return transaction.bankAccountId == accountId &&
             transaction.date.isAfter(startDate.subtract(const Duration(days: 1))) &&
             transaction.date.isBefore(endDate.add(const Duration(days: 1)));
    }).toList();
  }

  List<FinancialTransaction> getTransactionsByProject(String projectId, DateTime startDate, DateTime endDate) {
    return _transactions.where((transaction) {
      return transaction.projectId == projectId &&
             transaction.date.isAfter(startDate.subtract(const Duration(days: 1))) &&
             transaction.date.isBefore(endDate.add(const Duration(days: 1)));
    }).toList();
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}