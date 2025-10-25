import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/employee_provider.dart';
import '../providers/language_provider.dart';
import '../localization/app_localizations.dart';
import '../models/employee_model.dart';

class AddEditEmployeeScreen extends StatefulWidget {
  final Employee? employee;

  const AddEditEmployeeScreen({super.key, this.employee});

  @override
  State<AddEditEmployeeScreen> createState() => _AddEditEmployeeScreenState();
}

class _AddEditEmployeeScreenState extends State<AddEditEmployeeScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _positionController = TextEditingController();
  final _salaryController = TextEditingController();
  final _addressController = TextEditingController();
  final _emergencyContactController = TextEditingController();
  final _emergencyPhoneController = TextEditingController();
  final _skillController = TextEditingController();

  EmployeeType _selectedType = EmployeeType.technician;
  String _selectedCurrency = 'EGP';
  DateTime _joinDate = DateTime.now();
  List<String> _skills = [];
  bool _isActive = true;

  @override
  void initState() {
    super.initState();
    if (widget.employee != null) {
      _initializeFormWithEmployeeData();
    }
  }

  void _initializeFormWithEmployeeData() {
    final employee = widget.employee!;
    _nameController.text = employee.name;
    _emailController.text = employee.email;
    _phoneController.text = employee.phone;
    _positionController.text = employee.position;
    _salaryController.text = employee.salary.toString();
    _addressController.text = employee.address;
    _emergencyContactController.text = employee.emergencyContact;
    _emergencyPhoneController.text = employee.emergencyPhone;
    _selectedType = employee.type;
    _selectedCurrency = employee.currency;
    _joinDate = employee.joinDate;
    _skills = List.from(employee.skills);
    _isActive = employee.isActive;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _positionController.dispose();
    _salaryController.dispose();
    _addressController.dispose();
    _emergencyContactController.dispose();
    _emergencyPhoneController.dispose();
    _skillController.dispose();
    super.dispose();
  }

  Future<void> _saveEmployee() async {
    if (_formKey.currentState!.validate()) {
      try {
        final employeeProvider = Provider.of<EmployeeProvider>(context, listen: false);
        
        final employee = Employee(
          name: _nameController.text.trim(),
          email: _emailController.text.trim(),
          phone: _phoneController.text.trim(),
          position: _positionController.text.trim(),
          type: _selectedType,
          salary: double.parse(_salaryController.text),
          currency: _selectedCurrency,
          joinDate: _joinDate,
          address: _addressController.text.trim(),
          emergencyContact: _emergencyContactController.text.trim(),
          emergencyPhone: _emergencyPhoneController.text.trim(),
          isActive: _isActive,
          skills: _skills,
        );

        if (widget.employee != null) {
          // Update existing employee
          final updatedEmployee = employee.copyWith(id: widget.employee!.id);
          await employeeProvider.updateEmployee(updatedEmployee);
        } else {
          // Create new employee
          await employeeProvider.createEmployee(employee);
        }

        if (mounted) {
          Navigator.pop(context);
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Failed to save employee: $e'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    }
  }

  void _addSkill() {
    final skill = _skillController.text.trim();
    if (skill.isNotEmpty && !_skills.contains(skill)) {
      setState(() {
        _skills.add(skill);
        _skillController.clear();
      });
    }
  }

  void _removeSkill(int index) {
    setState(() {
      _skills.removeAt(index);
    });
  }

  Future<void> _selectJoinDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _joinDate,
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      setState(() {
        _joinDate = picked;
      });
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
            widget.employee != null ? 'Edit Employee' : 'Add New Employee',
          ),
          backgroundColor: const Color(0xFF0066CC),
          foregroundColor: Colors.white,
          actions: [
            IconButton(
              icon: const Icon(Icons.save),
              onPressed: _saveEmployee,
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
                // Personal Information
                _buildSectionHeader('Personal Information'),
                _buildTextFormField(
                  controller: _nameController,
                  label: 'Full Name',
                  icon: Icons.person,
                  isRequired: true,
                ),
                _buildTextFormField(
                  controller: _emailController,
                  label: 'Email',
                  icon: Icons.email,
                  keyboardType: TextInputType.emailAddress,
                  isRequired: true,
                ),
                _buildTextFormField(
                  controller: _phoneController,
                  label: 'Phone',
                  icon: Icons.phone,
                  keyboardType: TextInputType.phone,
                  isRequired: true,
                ),
                _buildTextFormField(
                  controller: _addressController,
                  label: 'Address',
                  icon: Icons.location_on,
                  maxLines: 2,
                ),

                // Employment Information
                _buildSectionHeader('Employment Information'),
                _buildTextFormField(
                  controller: _positionController,
                  label: 'Position',
                  icon: Icons.work,
                  isRequired: true,
                ),
                DropdownButtonFormField<EmployeeType>(
                  value: _selectedType,
                  decoration: const InputDecoration(
                    labelText: 'Employee Type',
                    border: OutlineInputBorder(),
                  ),
                  items: EmployeeType.values.map((type) {
                    return DropdownMenuItem(
                      value: type,
                      child: Row(
                        children: [
                          Container(
                            width: 12,
                            height: 12,
                            decoration: BoxDecoration(
                              color: type.color,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(type.displayName),
                        ],
                      ),
                    );
                  }).toList(),
                  onChanged: (value) {
                    setState(() {
                      _selectedType = value!;
                    });
                  },
                ),
                const SizedBox(height: 16),
                ListTile(
                  leading: const Icon(Icons.calendar_today),
                  title: const Text('Join Date'),
                  subtitle: Text(
                    '${_joinDate.day}/${_joinDate.month}/${_joinDate.year}',
                  ),
                  trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                  onTap: () => _selectJoinDate(context),
                ),

                // Financial Information
                _buildSectionHeader('Financial Information'),
                Row(
                  children: [
                    Expanded(
                      flex: 2,
                      child: _buildTextFormField(
                        controller: _salaryController,
                        label: 'Salary',
                        icon: Icons.attach_money,
                        keyboardType: TextInputType.number,
                        isRequired: true,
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

                // Skills
                _buildSectionHeader('Skills'),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _skillController,
                        decoration: const InputDecoration(
                          labelText: 'Add Skill',
                          border: OutlineInputBorder(),
                        ),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.add),
                      onPressed: _addSkill,
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: _skills.asMap().entries.map((entry) {
                    final index = entry.key;
                    final skill = entry.value;
                    return Chip(
                      label: Text(skill),
                      onDeleted: () => _removeSkill(index),
                    );
                  }).toList(),
                ),

                // Emergency Contact
                _buildSectionHeader('Emergency Contact'),
                _buildTextFormField(
                  controller: _emergencyContactController,
                  label: 'Contact Name',
                  icon: Icons.contact_emergency,
                ),
                _buildTextFormField(
                  controller: _emergencyPhoneController,
                  label: 'Emergency Phone',
                  icon: Icons.phone,
                  keyboardType: TextInputType.phone,
                ),

                // Status
                _buildSectionHeader('Status'),
                SwitchListTile(
                  title: const Text('Active Employee'),
                  subtitle: const Text('Employee is currently active in the system'),
                  value: _isActive,
                  onChanged: (value) {
                    setState(() {
                      _isActive = value;
                    });
                  },
                ),

                // Save Button
                const SizedBox(height: 32),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: _saveEmployee,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF0066CC),
                    ),
                    child: Text(
                      widget.employee != null ? 'Update Employee' : 'Add Employee',
                      style: const TextStyle(fontSize: 16),
                    ),
                  ),
                ),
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
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextFormField(
        controller: controller,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon),
          border: const OutlineInputBorder(),
        ),
        keyboardType: keyboardType,
        maxLines: maxLines,
        validator: (value) {
          if (isRequired && (value == null || value.isEmpty)) {
            return 'This field is required';
          }
          return null;
        },
      ),
    );
  }
}