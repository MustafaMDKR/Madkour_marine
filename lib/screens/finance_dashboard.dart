import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/finance_provider.dart';
import '../providers/language_provider.dart';
import '../providers/project_provider.dart';
import '../localization/app_localizations.dart';
import '../models/finance_model.dart';
import 'bank_accounts_screen.dart';
import 'transactions_screen.dart';
import 'add_transaction_screen.dart';

class FinanceDashboard extends StatefulWidget {
  const FinanceDashboard({super.key});

  @override
  State<FinanceDashboard> createState() => _FinanceDashboardState();
}

class _FinanceDashboardState extends State<FinanceDashboard> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  DateTime _selectedStartDate = DateTime.now().subtract(const Duration(days: 30));
  DateTime _selectedEndDate = DateTime.now();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<FinanceProvider>(context, listen: false).fetchBankAccounts();
      Provider.of<FinanceProvider>(context, listen: false).fetchTransactions(_selectedStartDate, _selectedEndDate);
      Provider.of<ProjectProvider>(context, listen: false).fetchProjects();
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _selectDateRange(BuildContext context) async {
    final DateTimeRange? picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      initialDateRange: DateTimeRange(start: _selectedStartDate, end: _selectedEndDate),
    );
    
    if (picked != null) {
      setState(() {
        _selectedStartDate = picked.start;
        _selectedEndDate = picked.end;
      });
      Provider.of<FinanceProvider>(context, listen: false).fetchTransactions(_selectedStartDate, _selectedEndDate);
    }
  }

  @override
  Widget build(BuildContext context) {
    final financeProvider = Provider.of<FinanceProvider>(context);
    final languageProvider = Provider.of<LanguageProvider>(context);
    final localizations = AppLocalizations.of(context)!;

    final summary = financeProvider.getFinancialSummary(_selectedStartDate, _selectedEndDate);
    final incomeBreakdown = financeProvider.getCategoryBreakdown(_selectedStartDate, _selectedEndDate, TransactionType.income);
    final expenseBreakdown = financeProvider.getCategoryBreakdown(_selectedStartDate, _selectedEndDate, TransactionType.expense);

    return Directionality(
      textDirection: languageProvider.isRTL ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        appBar: AppBar(
          title: Text(localizations.translate('finance')),
          backgroundColor: const Color(0xFF0066CC),
          foregroundColor: Colors.white,
          actions: [
            IconButton(
              icon: const Icon(Icons.calendar_today),
              onPressed: () => _selectDateRange(context),
              tooltip: 'Select Date Range',
            ),
            IconButton(
              icon: const Icon(Icons.add),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const AddTransactionScreen()),
                );
              },
            ),
          ],
          bottom: TabBar(
            controller: _tabController,
            labelColor: Colors.white,
            tabAlignment: TabAlignment.center,
            tabs: const [
              Tab(text: 'Overview'),
              Tab(text: 'Accounts'),
              Tab(text: 'Transactions'),
            ],
          ),
        ),
        body: TabBarView(
          controller: _tabController,
          
          children: [
            _buildOverviewTab(financeProvider, summary, incomeBreakdown, expenseBreakdown, localizations),
            const BankAccountsScreen(),
            TransactionsScreen(startDate: _selectedStartDate, endDate: _selectedEndDate),
          ],
        ),
      ),
    );
  }

  Widget _buildOverviewTab(FinanceProvider financeProvider, FinancialSummary summary, 
      Map<TransactionCategory, double> incomeBreakdown, Map<TransactionCategory, double> expenseBreakdown, 
      AppLocalizations localizations) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Date Range Header
          _buildDateRangeHeader(localizations),
          
          const SizedBox(height: 24),

          // Financial Summary
          _buildFinancialSummary(summary),

          const SizedBox(height: 24),

          // Bank Accounts Summary
          _buildBankAccountsSummary(financeProvider),

          const SizedBox(height: 24),

          // Income Breakdown
          if (incomeBreakdown.isNotEmpty) ...[
            _buildCategoryBreakdown('Income Breakdown', incomeBreakdown, TransactionType.income),
            const SizedBox(height: 24),
          ],

          // Expense Breakdown
          if (expenseBreakdown.isNotEmpty) ...[
            _buildCategoryBreakdown('Expense Breakdown', expenseBreakdown, TransactionType.expense),
            const SizedBox(height: 24),
          ],

          // Quick Actions
          _buildQuickActions(),

          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _buildDateRangeHeader(AppLocalizations localizations) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            const Icon(Icons.date_range, color: Color(0xFF0066CC)),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Financial Overview',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF0066CC),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${_formatDate(_selectedStartDate)} - ${_formatDate(_selectedEndDate)}',
                    style: TextStyle(
                      color: Colors.grey.shade600,
                    ),
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.blue.shade50,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Colors.blue),
              ),
              child: const Text(
                'Custom Range',
                style: TextStyle(
                  color: Colors.blue,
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

  Widget _buildFinancialSummary(FinancialSummary summary) {
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 3,
      crossAxisSpacing: 12,
      mainAxisSpacing: 12,
      children: [
        _buildSummaryItem(
          'Total Income',
          '${summary.currency} ${summary.totalIncome.toStringAsFixed(2)}',
          Icons.arrow_downward,
          Colors.green,
        ),
        _buildSummaryItem(
          'Total Expenses',
          '${summary.currency} ${summary.totalExpenses.toStringAsFixed(2)}',
          Icons.arrow_upward,
          Colors.red,
        ),
        _buildSummaryItem(
          'Net Profit',
          '${summary.currency} ${summary.netProfit.toStringAsFixed(2)}',
          Icons.trending_up,
          summary.netProfit >= 0 ? Colors.green : Colors.red,
        ),
      ],
    );
  }

  Widget _buildSummaryItem(String title, String value, IconData icon, Color color) {
    return Card(
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 24),
            const SizedBox(height: 8),
            Text(
              value,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: color,
              ),
              textAlign: TextAlign.center,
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

  Widget _buildBankAccountsSummary(FinanceProvider financeProvider) {
    final accounts = financeProvider.bankAccounts;
    final totalBalance = financeProvider.getTotalBalance();

    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Icon(Icons.account_balance, color: Color(0xFF0066CC)),
                SizedBox(width: 8),
                Text(
                  'Bank Accounts',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF0066CC),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              'Total Balance: EGP ${totalBalance.toStringAsFixed(2)}',
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.green,
              ),
            ),
            const SizedBox(height: 12),
            ...accounts.map((account) => _buildAccountItem(account)).toList(),
          ],
        ),
      ),
    );
  }

  Widget _buildAccountItem(BankAccount account) {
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
              color: const Color(0xFF0066CC).withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.account_balance_wallet, color: Color(0xFF0066CC)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  account.accountName,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
                Text(
                  '${account.bankName} • ${account.accountNumber}',
                  style: TextStyle(
                    color: Colors.grey.shade600,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '${account.currency} ${account.currentBalance.toStringAsFixed(2)}',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                  color: Colors.green,
                ),
              ),
              Text(
                account.currency,
                style: TextStyle(
                  color: Colors.grey.shade600,
                  fontSize: 10,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryBreakdown(String title, Map<TransactionCategory, double> breakdown, TransactionType type) {
    final total = breakdown.values.fold(0.0, (sum, amount) => sum + amount);

    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(type.icon, color: type.color),
                const SizedBox(width: 8),
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: type.color,
                  ),
                ),
                const Spacer(),
                Text(
                  'EGP ${total.toStringAsFixed(2)}',
                  style: TextStyle(
                    color: type.color,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            ...breakdown.entries.map((entry) {
              final category = entry.key;
              final amount = entry.value;
              final percentage = (amount / total * 100);

              return Column(
                children: [
                  Row(
                    children: [
                      Container(
                        width: 12,
                        height: 12,
                        decoration: BoxDecoration(
                          color: category.color,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          category.displayName,
                          style: const TextStyle(fontSize: 14),
                        ),
                      ),
                      Text(
                        'EGP ${amount.toStringAsFixed(2)}',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: type.color,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '${percentage.toStringAsFixed(1)}%',
                        style: TextStyle(
                          color: Colors.grey.shade600,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  LinearProgressIndicator(
                    value: percentage / 100,
                    backgroundColor: Colors.grey.shade200,
                    valueColor: AlwaysStoppedAnimation<Color>(category.color),
                  ),
                  const SizedBox(height: 12),
                ],
              );
            }).toList(),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickActions() {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Quick Actions',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Color(0xFF0066CC),
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                _buildQuickActionButton(
                  Icons.add,
                  'New Transaction',
                  const Color(0xFF0066CC),
                  () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const AddTransactionScreen()),
                    );
                  },
                ),
                _buildQuickActionButton(
                  Icons.account_balance,
                  'Manage Accounts',
                  const Color(0xFF4CAF50),
                  () {
                    _tabController.animateTo(1); // Switch to Accounts tab
                  },
                ),
                _buildQuickActionButton(
                  Icons.receipt,
                  'View All Transactions',
                  const Color(0xFFFF9800),
                  () {
                    _tabController.animateTo(2); // Switch to Transactions tab
                  },
                ),
                _buildQuickActionButton(
                  Icons.bar_chart,
                  'Generate Report',
                  const Color(0xFF9C27B0),
                  () {
                    // TODO: Implement report generation
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Report generation coming soon!')),
                    );
                  },
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickActionButton(IconData icon, String label, Color color, VoidCallback onPressed) {
    return ActionChip(
      avatar: Icon(icon, color: Colors.white, size: 18),
      label: Text(
        label,
        style: const TextStyle(color: Colors.white, fontSize: 12),
      ),
      backgroundColor: color,
      onPressed: onPressed,
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }
}