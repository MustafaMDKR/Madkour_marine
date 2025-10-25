import 'package:flutter/material.dart';
import 'package:madkour_marine/providers/auth_provider.dart';
import 'package:provider/provider.dart';
import '../providers/finance_provider.dart';
import '../providers/project_provider.dart';
import '../providers/language_provider.dart';
import '../localization/app_localizations.dart';
import '../models/finance_model.dart';

class AddTransactionScreen extends StatefulWidget {
  const AddTransactionScreen({super.key});

  @override
  State<AddTransactionScreen> createState() => _AddTransactionScreenState();
}

class _AddTransactionScreenState extends State<AddTransactionScreen> {
  final _formKey = GlobalKey<FormState>();
  final _descriptionController = TextEditingController();
  final _amountController = TextEditingController();
  final _referenceNumberController = TextEditingController();
  final _notesController = TextEditingController();

  TransactionType _selectedType = TransactionType.income;
  TransactionCategory _selectedCategory = TransactionCategory.projectRevenue;
  String _selectedCurrency = 'EGP';
  String? _selectedBankAccountId;
  String? _selectedProjectId;
  DateTime _transactionDate = DateTime.now();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<FinanceProvider>(context, listen: false).fetchBankAccounts();
      Provider.of<ProjectProvider>(context, listen: false).fetchProjects();
    });
  }

  @override
  void dispose() {
    _descriptionController.dispose();
    _amountController.dispose();
    _referenceNumberController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _saveTransaction() async {
    if (_formKey.currentState!.validate()) {
      try {
        final financeProvider = Provider.of<FinanceProvider>(context, listen: false);
        final authProvider = Provider.of<AuthProvider>(context, listen: false);
        
        String? bankAccountName;
        if (_selectedBankAccountId != null) {
          final account = financeProvider.bankAccounts.firstWhere(
            (acc) => acc.id == _selectedBankAccountId,
          );
          bankAccountName = account.accountName;
        }

        String? projectName;
        if (_selectedProjectId != null) {
          final project = Provider.of<ProjectProvider>(context, listen: false).projects.firstWhere(
            (proj) => proj.id == _selectedProjectId,
          );
          projectName = project.projectName;
        }

        final transaction = FinancialTransaction(
          description: _descriptionController.text.trim(),
          amount: double.parse(_amountController.text),
          currency: _selectedCurrency,
          type: _selectedType,
          category: _selectedCategory,
          date: _transactionDate,
          bankAccountId: _selectedBankAccountId,
          bankAccountName: bankAccountName,
          projectId: _selectedProjectId,
          projectName: projectName,
          referenceNumber: _referenceNumberController.text.trim().isEmpty ? null : _referenceNumberController.text.trim(),
          notes: _notesController.text.trim().isEmpty ? null : _notesController.text.trim(),
          createdBy: authProvider.user?.email ?? 'Admin',
        );

        await financeProvider.createTransaction(transaction);

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Transaction added successfully'),
              backgroundColor: Colors.green,
            ),
          );
          Navigator.pop(context);
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Failed to add transaction: $e'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    }
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _transactionDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null && picked != _transactionDate) {
      setState(() {
        _transactionDate = picked;
      });
    }
  }

  List<TransactionCategory> get _availableCategories {
    return TransactionCategory.values.where((category) {
      return _selectedType == TransactionType.income ? category.isIncome : category.isExpense;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final financeProvider = Provider.of<FinanceProvider>(context);
    final projectProvider = Provider.of<ProjectProvider>(context);
    final languageProvider = Provider.of<LanguageProvider>(context);
    final localizations = AppLocalizations.of(context)!;

    return Directionality(
      textDirection: languageProvider.isRTL ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Add Transaction'),
          backgroundColor: const Color(0xFF0066CC),
          foregroundColor: Colors.white,
          actions: [
            IconButton(
              icon: const Icon(Icons.save),
              onPressed: _saveTransaction,
            ),
          ],
        ),
        body: Form(
          key: _formKey,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Transaction Type
                _buildSectionHeader('Transaction Type'),
                SegmentedButton<TransactionType>(
                  segments: const [
                    ButtonSegment<TransactionType>(
                      value: TransactionType.income,
                      label: Text('Income'),
                      icon: Icon(Icons.arrow_downward),
                    ),
                    ButtonSegment<TransactionType>(
                      value: TransactionType.expense,
                      label: Text('Expense'),
                      icon: Icon(Icons.arrow_upward),
                    ),
                  ],
                  selected: <TransactionType>{_selectedType},
                  onSelectionChanged: (Set<TransactionType> newSelection) {
                    setState(() {
                      _selectedType = newSelection.single;
                      // Reset category to first available category when type changes
                      _selectedCategory = _availableCategories.first;
                    });
                  },
                ),

                const SizedBox(height: 16),

                // Basic Information
                _buildSectionHeader('Basic Information'),
                _buildTextFormField(
                  controller: _descriptionController,
                  label: 'Description',
                  icon: Icons.description,
                  isRequired: true,
                  hintText: 'e.g., Project payment, Equipment purchase',
                ),
                _buildTextFormField(
                  controller: _amountController,
                  label: 'Amount',
                  icon: Icons.attach_money,
                  keyboardType: TextInputType.number,
                  isRequired: true,
                  hintText: '0.00',
                ),

                const SizedBox(height: 16),

                // Category and Currency
                Row(
                  children: [
                    Expanded(
                      flex: 2,
                      child: DropdownButtonFormField<TransactionCategory>(
                        value: _selectedCategory,
                        decoration: const InputDecoration(
                          labelText: 'Category',
                          border: OutlineInputBorder(),
                        ),
                        items: _availableCategories.map((category) {
                          return DropdownMenuItem(
                            value: category,
                            child: Row(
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
                                Text(category.displayName),
                              ],
                            ),
                          );
                        }).toList(),
                        onChanged: (value) {
                          setState(() {
                            _selectedCategory = value!;
                          });
                        },
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      flex: 1,
                      child: DropdownButtonFormField<String>(
                        value: _selectedCurrency,
                        decoration: const InputDecoration(
                          labelText: 'Currency',
                          border: OutlineInputBorder(),
                        ),
                        items: ['EGP', 'USD'].map((currency) {
                          return DropdownMenuItem(
                            value: currency,
                            child: Text(currency),
                          );
                        }).toList(),
                        onChanged: (value) {
                          setState(() {
                            _selectedCurrency = value!;
                          });
                        },
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 16),

                // Date
                ListTile(
                  leading: const Icon(Icons.calendar_today),
                  title: const Text('Transaction Date'),
                  subtitle: Text(_formatDate(_transactionDate)),
                  trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                  onTap: () => _selectDate(context),
                ),

                const SizedBox(height: 16),

                // Bank Account (Optional)
                _buildSectionHeader('Bank Account (Optional)'),
                DropdownButtonFormField<String>(
                  value: _selectedBankAccountId,
                  decoration: const InputDecoration(
                    labelText: 'Select Bank Account',
                    border: OutlineInputBorder(),
                  ),
                  items: [
                    const DropdownMenuItem(
                      value: null,
                      child: Text('No specific account'),
                    ),
                    ...financeProvider.bankAccounts.map((account) {
                      return DropdownMenuItem(
                        value: account.id,
                        child: Text('${account.accountName} (${account.currency})'),
                      );
                    }).toList(),
                  ],
                  onChanged: (value) {
                    setState(() {
                      _selectedBankAccountId = value;
                    });
                  },
                ),

                const SizedBox(height: 16),

                // Project Association (Optional)
                _buildSectionHeader('Project Association (Optional)'),
                DropdownButtonFormField<String>(
                  value: _selectedProjectId,
                  decoration: const InputDecoration(
                    labelText: 'Link to Project',
                    border: OutlineInputBorder(),
                  ),
                  items: [
                    const DropdownMenuItem(
                      value: null,
                      child: Text('No project association'),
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

                // Additional Information
                _buildSectionHeader('Additional Information'),
                _buildTextFormField(
                  controller: _referenceNumberController,
                  label: 'Reference Number',
                  icon: Icons.confirmation_number,
                  hintText: 'e.g., INV-001, PO-123',
                ),
                _buildTextFormField(
                  controller: _notesController,
                  label: 'Notes',
                  icon: Icons.note,
                  maxLines: 3,
                  hintText: 'Additional notes about this transaction',
                ),

                // Save Button
                const SizedBox(height: 32),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: _saveTransaction,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF0066CC),
                    ),
                    child: const Text(
                      'Add Transaction',
                      style: TextStyle(fontSize: 16),
                    ),
                  ),
                ),

                const SizedBox(height: 16),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.bold,
          color: Color(0xFF0066CC),
        ),
      ),
    );
  }

  Widget _buildTextFormField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    bool isRequired = false,
    TextInputType keyboardType = TextInputType.text,
    int maxLines = 1,
    String? hintText,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextFormField(
        controller: controller,
        decoration: InputDecoration(
          labelText: label,
          hintText: hintText,
          prefixIcon: Icon(icon),
          border: const OutlineInputBorder(),
        ),
        keyboardType: keyboardType,
        maxLines: maxLines,
        validator: (value) {
          if (isRequired && (value == null || value.isEmpty)) {
            return 'This field is required';
          }
          if (isRequired && keyboardType == TextInputType.number && value != null) {
            final number = double.tryParse(value);
            if (number == null) {
              return 'Please enter a valid number';
            }
            if (number <= 0) {
              return 'Amount must be greater than 0';
            }
          }
          return null;
        },
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }
}