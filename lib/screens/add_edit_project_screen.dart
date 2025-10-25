import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/project_provider.dart';
import '../providers/language_provider.dart';
import '../localization/app_localizations.dart';
import '../models/project_model.dart';

class AddEditProjectScreen extends StatefulWidget {
  final Project? project;

  const AddEditProjectScreen({super.key, this.project});

  @override
  State<AddEditProjectScreen> createState() => _AddEditProjectScreenState();
}

class _AddEditProjectScreenState extends State<AddEditProjectScreen> {
  final _formKey = GlobalKey<FormState>();
  final _projectNameController = TextEditingController();
  final _clientCompanyController = TextEditingController();
  final _contactPersonController = TextEditingController();
  final _contactEmailController = TextEditingController();
  final _contactPhoneController = TextEditingController();
  final _faultDescriptionController = TextEditingController();
  final _suggestedSolutionController = TextEditingController();
  final _estimatedCostController = TextEditingController();

  List<String> _suggestedSolutions = [];
  List<String> _assignedEmployees = [];
  ProjectStatus _selectedStatus = ProjectStatus.pending;
  String _selectedCurrency = 'EGP';
  DateTime? _startDate;
  DateTime? _estimatedCompletion;

  @override
  void initState() {
    super.initState();
    if (widget.project != null) {
      _initializeFormWithProjectData();
    }
  }

  void _initializeFormWithProjectData() {
    final project = widget.project!;
    _projectNameController.text = project.projectName;
    _clientCompanyController.text = project.clientCompany;
    _contactPersonController.text = project.contactPerson;
    _contactEmailController.text = project.contactEmail;
    _contactPhoneController.text = project.contactPhone;
    _faultDescriptionController.text = project.faultDescription;
    _suggestedSolutions = List.from(project.suggestedSolutions);
    _assignedEmployees = List.from(project.assignedEmployees);
    _selectedStatus = project.status;
    _selectedCurrency = project.currency;
    _estimatedCostController.text = project.estimatedCost.toString();
    _startDate = project.startDate;
    _estimatedCompletion = project.estimatedCompletion;
  }

  @override
  void dispose() {
    _projectNameController.dispose();
    _clientCompanyController.dispose();
    _contactPersonController.dispose();
    _contactEmailController.dispose();
    _contactPhoneController.dispose();
    _faultDescriptionController.dispose();
    _suggestedSolutionController.dispose();
    _estimatedCostController.dispose();
    super.dispose();
  }

  Future<void> _saveProject() async {
    if (_formKey.currentState!.validate()) {
      try {
        final projectProvider = Provider.of<ProjectProvider>(context, listen: false);
        
        final project = Project(
          projectName: _projectNameController.text.trim(),
          clientCompany: _clientCompanyController.text.trim(),
          contactPerson: _contactPersonController.text.trim(),
          contactEmail: _contactEmailController.text.trim(),
          contactPhone: _contactPhoneController.text.trim(),
          faultDescription: _faultDescriptionController.text.trim(),
          suggestedSolutions: _suggestedSolutions,
          workPerformed: widget.project?.workPerformed ?? [],
          sparePartsUsed: widget.project?.sparePartsUsed ?? [],
          status: _selectedStatus,
          assignedEmployees: _assignedEmployees,
          createdAt: widget.project?.createdAt ?? DateTime.now(),
          startDate: _startDate,
          estimatedCompletion: _estimatedCompletion,
          estimatedCost: double.parse(_estimatedCostController.text),
          actualCost: widget.project?.actualCost ?? 0,
          currency: _selectedCurrency,
        );

        if (widget.project != null) {
          // Update existing project
          final updatedProject = project.copyWith(id: widget.project!.id);
          await projectProvider.updateProject(updatedProject);
        } else {
          // Create new project
          await projectProvider.createProject(project);
        }

        if (mounted) {
          Navigator.pop(context);
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Failed to save project: $e'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    }
  }

  void _addSuggestedSolution() {
    final solution = _suggestedSolutionController.text.trim();
    if (solution.isNotEmpty && !_suggestedSolutions.contains(solution)) {
      setState(() {
        _suggestedSolutions.add(solution);
        _suggestedSolutionController.clear();
      });
    }
  }

  void _removeSuggestedSolution(int index) {
    setState(() {
      _suggestedSolutions.removeAt(index);
    });
  }

  Future<void> _selectDate(BuildContext context, bool isStartDate) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
    );
    if (picked != null) {
      setState(() {
        if (isStartDate) {
          _startDate = picked;
        } else {
          _estimatedCompletion = picked;
        }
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
            widget.project != null ? 'Edit Project' : 'Create New Project',
          ),
          backgroundColor: const Color(0xFF0066CC),
          foregroundColor: Colors.white,
          actions: [
            IconButton(
              icon: const Icon(Icons.save),
              onPressed: _saveProject,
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
                // Basic Information
                _buildSectionHeader('Basic Information'),
                _buildTextFormField(
                  controller: _projectNameController,
                  label: 'Project Name',
                  icon: Icons.assignment,
                  isRequired: true,
                ),
                _buildTextFormField(
                  controller: _clientCompanyController,
                  label: 'Client Company',
                  icon: Icons.business,
                  isRequired: true,
                ),

                // Contact Information
                _buildSectionHeader('Contact Information'),
                _buildTextFormField(
                  controller: _contactPersonController,
                  label: 'Contact Person',
                  icon: Icons.person,
                ),
                _buildTextFormField(
                  controller: _contactEmailController,
                  label: 'Email',
                  icon: Icons.email,
                  keyboardType: TextInputType.emailAddress,
                ),
                _buildTextFormField(
                  controller: _contactPhoneController,
                  label: 'Phone',
                  icon: Icons.phone,
                  keyboardType: TextInputType.phone,
                ),

                // Project Details
                _buildSectionHeader('Project Details'),
                _buildTextFormField(
                  controller: _faultDescriptionController,
                  label: 'Fault Description',
                  icon: Icons.description,
                  maxLines: 3,
                  isRequired: true,
                ),

                // Suggested Solutions
                _buildSectionHeader('Suggested Solutions'),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _suggestedSolutionController,
                        decoration: const InputDecoration(
                          labelText: 'Add Solution',
                          border: OutlineInputBorder(),
                        ),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.add),
                      onPressed: _addSuggestedSolution,
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                ..._suggestedSolutions.asMap().entries.map((entry) {
                  final index = entry.key;
                  final solution = entry.value;
                  return ListTile(
                    leading: const Icon(Icons.check, color: Colors.green),
                    title: Text(solution),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete, color: Colors.red),
                      onPressed: () => _removeSuggestedSolution(index),
                    ),
                  );
                }),

                // Project Settings
                _buildSectionHeader('Project Settings'),
                DropdownButtonFormField<ProjectStatus>(
                  value: _selectedStatus,
                  decoration: const InputDecoration(
                    labelText: 'Status',
                    border: OutlineInputBorder(),
                  ),
                  items: ProjectStatus.values.map((status) {
                    return DropdownMenuItem(
                      value: status,
                      child: Text(status.displayName),
                    );
                  }).toList(),
                  onChanged: (value) {
                    setState(() {
                      _selectedStatus = value!;
                    });
                  },
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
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
                const SizedBox(height: 16),
                _buildTextFormField(
                  controller: _estimatedCostController,
                  label: 'Estimated Cost',
                  icon: Icons.attach_money,
                  keyboardType: TextInputType.number,
                  isRequired: true,
                ),

                // Dates
                _buildSectionHeader('Dates'),
                ListTile(
                  leading: const Icon(Icons.calendar_today),
                  title: const Text('Start Date'),
                  subtitle: Text(
                    _startDate != null
                        ? '${_startDate!.day}/${_startDate!.month}/${_startDate!.year}'
                        : 'Not set',
                  ),
                  trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                  onTap: () => _selectDate(context, true),
                ),
                ListTile(
                  leading: const Icon(Icons.calendar_today),
                  title: const Text('Estimated Completion'),
                  subtitle: Text(
                    _estimatedCompletion != null
                        ? '${_estimatedCompletion!.day}/${_estimatedCompletion!.month}/${_estimatedCompletion!.year}'
                        : 'Not set',
                  ),
                  trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                  onTap: () => _selectDate(context, false),
                ),

                // Save Button
                const SizedBox(height: 32),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: _saveProject,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF0066CC),
                    ),
                    child: const Text(
                      'Save Project',
                      style: TextStyle(fontSize: 16),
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