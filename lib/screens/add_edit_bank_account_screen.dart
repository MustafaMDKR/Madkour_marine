import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/finance_provider.dart';
import '../providers/language_provider.dart';
import '../localization/app_localizations.dart';
import '../models/finance_model.dart';

class AddEditBankAccountScreen extends StatefulWidget {
  final BankAccount? account;

  const AddEditBankAccountScreen({super.key, this.account});

  @override
  State<AddEditBankAccountScreen> createState() => _AddEditBankAccountScreenState();
}

class _AddEditBankAccountScreenState extends State<AddEditBankAccountScreen> {
  final _formKey = GlobalKey<FormState>();
  final _accountNameController = TextEditingController();
  final _bankNameController = TextEditingController();
  final _accountNumberController = TextEditingController();
  final _initialBalanceController = TextEditingController();

  String _selectedCurrency = 'EGP';
  bool _isActive = true;

  @override
  void initState() {
    super.initState();
    if (widget.account != null) {
      _initializeFormWithAccountData();
    } else {
      _initialBalanceController.text = '0.00';
    }
  }

  void _initializeFormWithAccountData() {
    final account = widget.account!;
    _accountNameController.text = account.accountName;
    _bankNameController.text = account.bankName;
    _accountNumberController.text = account.accountNumber;
    _initialBalanceController.text = account.currentBalance.toString();
    _selectedCurrency = account.currency;
    _isActive = account.isActive;
  }

  @override
  void dispose() {
    _accountNameController.dispose();
    _bankNameController.dispose();
    _accountNumberController.dispose();
    _initialBalanceController.dispose();
    super.dispose();
  }

  Future<void> _saveAccount() async {
    if (_formKey.currentState!.validate()) {
      try {
        final financeProvider = Provider.of<FinanceProvider>(context, listen: false);
        
        final account = BankAccount(
          accountName: _accountNameController.text.trim(),
          bankName: _bankNameController.text.trim(),
          accountNumber: _accountNumberController.text.trim(),
          currency: _selectedCurrency,
          currentBalance: double.parse(_initialBalanceController.text),
          createdAt: widget.account?.createdAt ?? DateTime.now(),
          isActive: _isActive,
        );

        if (widget.account != null) {
          // Update existing account
          final updatedAccount = account.copyWith(id: widget.account!.id);
          await financeProvider.updateBankAccount(updatedAccount);
        } else {
          // Create new account
          await financeProvider.createBankAccount(account);
        }

        if (mounted) {
          Navigator.pop(context);
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Failed to save account: $e'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final languageProvider = Provider.of<LanguageProvider>(context);
    final localizations = AppLocalizations.of(context)!;

    return Directionality(
      textDirection: languageProvider.isRTL ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            widget.account != null ? 'Edit Bank Account' : 'Add Bank Account',
          ),
          backgroundColor: const Color(0xFF0066CC),
          foregroundColor: Colors.white,
          actions: [
            IconButton(
              icon: const Icon(Icons.save),
              onPressed: _saveAccount,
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
                // Account Information
                _buildSectionHeader('Account Information'),
                _buildTextFormField(
                  controller: _accountNameController,
                  label: 'Account Name',
                  icon: Icons.account_balance,
                  isRequired: true,
                  hintText: 'e.g., Main Business Account',
                ),
                _buildTextFormField(
                  controller: _bankNameController,
                  label: 'Bank Name',
                  icon: Icons.business,
                  isRequired: true,
                  hintText: 'e.g., National Bank of Egypt',
                ),
                _buildTextFormField(
                  controller: _accountNumberController,
                  label: 'Account Number',
                  icon: Icons.numbers,
                  isRequired: true,
                  keyboardType: TextInputType.number,
                  hintText: 'e.g., 1234567890',
                ),

                const SizedBox(height: 16),

                // Currency and Balance
                Row(
                  children: [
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
                    const SizedBox(width: 16),
                    Expanded(
                      flex: 1,
                      child: _buildTextFormField(
                        controller: _initialBalanceController,
                        label: 'Initial Balance',
                        icon: Icons.attach_money,
                        keyboardType: TextInputType.number,
                        isRequired: true,
                      ),
                    ),
                  ],
                ),

                // Status (only for editing)
                if (widget.account != null) ...[
                  const SizedBox(height: 16),
                  _buildSectionHeader('Account Status'),
                  SwitchListTile(
                    title: const Text('Account Active'),
                    subtitle: const Text('Deactivate to hide from lists'),
                    value: _isActive,
                    onChanged: (value) {
                      setState(() {
                        _isActive = value;
                      });
                    },
                  ),
                ],

                // Save Button
                const SizedBox(height: 32),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: _saveAccount,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF0066CC),
                    ),
                    child: Text(
                      widget.account != null ? 'Update Account' : 'Create Account',
                      style: const TextStyle(fontSize: 16),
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
        validator: (value) {
          if (isRequired && (value == null || value.isEmpty)) {
            return 'This field is required';
          }
          if (keyboardType == TextInputType.number && value != null) {
            final number = double.tryParse(value);
            if (number == null) {
              return 'Please enter a valid number';
            }
          }
          return null;
        },
      ),
    );
  }
}