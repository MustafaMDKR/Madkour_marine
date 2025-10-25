import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/project_provider.dart';
import '../providers/employee_provider.dart';
import '../providers/language_provider.dart';
import '../localization/app_localizations.dart';
import '../models/project_model.dart';

class AddWorkLogScreen extends StatefulWidget {
  final String projectId;
  final WorkPerformed? existingWork;

  const AddWorkLogScreen({
    super.key,
    required this.projectId,
    this.existingWork,
  });

  @override
  State<AddWorkLogScreen> createState() => _AddWorkLogScreenState();
}

class _AddWorkLogScreenState extends State<AddWorkLogScreen> {
  final _formKey = GlobalKey<FormState>();
  final _descriptionController = TextEditingController();
  final _hoursController = TextEditingController();
  final _notesController = TextEditingController();
  final _materialCostController = TextEditingController();
  final _toolsController = TextEditingController();

  WorkType _selectedWorkType = WorkType.repair;
  String? _selectedEmployeeId;
  DateTime _workDate = DateTime.now();
  List<String> _toolsUsed = [];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<EmployeeProvider>(context, listen: false).fetchEmployees();
      _initializeForm();
    });
  }

  void _initializeForm() {
    if (widget.existingWork != null) {
      final work = widget.existingWork!;
      _descriptionController.text = work.workDescription;
      _hoursController.text = work.hoursWorked.toString();
      _notesController.text = work.notes;
      _materialCostController.text = work.materialCost.toString();
      _selectedWorkType = work.workType;
      _selectedEmployeeId = work.performedById;
      _workDate = work.workDate;
      _toolsUsed = List.from(work.toolsUsed);
    } else {
      _materialCostController.text = '0.00';
    }
  }

  @override
  void dispose() {
    _descriptionController.dispose();
    _hoursController.dispose();
    _notesController.dispose();
    _materialCostController.dispose();
    _toolsController.dispose();
    super.dispose();
  }

  Future<void> _saveWorkLog() async {
    if (_formKey.currentState!.validate()) {
      try {
        final projectProvider = Provider.of<ProjectProvider>(context, listen: false);
        final employeeProvider = Provider.of<EmployeeProvider>(context, listen: false);
        
        final employee = employeeProvider.employees.firstWhere(
          (e) => e.id == _selectedEmployeeId,
        );

        final work = WorkPerformed(
          workDescription: _descriptionController.text.trim(),
          workDate: _workDate,
          performedBy: employee.name,
          performedById: employee.id!,
          hoursWorked: double.parse(_hoursController.text),
          notes: _notesController.text.trim(),
          workType: _selectedWorkType,
          toolsUsed: _toolsUsed,
          materialCost: double.parse(_materialCostController.text),
        );

        if (widget.existingWork != null) {
          await projectProvider.updateWorkPerformed(widget.projectId, work.copyWith(id: widget.existingWork!.id));
        } else {
          await projectProvider.addWorkPerformed(widget.projectId, work);
        }

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(widget.existingWork != null ? 'Work log updated!' : 'Work log added!'),
              backgroundColor: Colors.green,
            ),
          );
          Navigator.pop(context);
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Failed to save work log: $e'),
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
      initialDate: _workDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null && picked != _workDate) {
      setState(() {
        _workDate = picked;
      });
    }
  }

  void _addTool() {
    final tool = _toolsController.text.trim();
    if (tool.isNotEmpty && !_toolsUsed.contains(tool)) {
      setState(() {
        _toolsUsed.add(tool);
        _toolsController.clear();
      });
    }
  }

  void _removeTool(int index) {
    setState(() {
      _toolsUsed.removeAt(index);
    });
  }

  @override
  Widget build(BuildContext context) {
    final employeeProvider = Provider.of<EmployeeProvider>(context);
    final languageProvider = Provider.of<LanguageProvider>(context);
    final localizations = AppLocalizations.of(context)!;

    return Directionality(
      textDirection: languageProvider.isRTL ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        appBar: AppBar(
          title: Text(widget.existingWork != null ? 'Edit Work Log' : 'Add Work Log'),
          backgroundColor: const Color(0xFF0066CC),
          foregroundColor: Colors.white,
          actions: [
            IconButton(
              icon: const Icon(Icons.save),
              onPressed: _saveWorkLog,
            ),
          ],
        ),
        body: Form(
          key: _formKey,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                // Work Type
                _buildSectionHeader('Work Type'),
                DropdownButtonFormField<WorkType>(
                  value: _selectedWorkType,
                  decoration: const InputDecoration(
                    labelText: 'Work Type',
                    border: OutlineInputBorder(),
                  ),
                  items: WorkType.values.map((type) {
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
                      _selectedWorkType = value!;
                    });
                  },
                ),

                const SizedBox(height: 16),

                // Employee
                _buildSectionHeader('Performed By'),
                DropdownButtonFormField<String>(
                  value: _selectedEmployeeId,
                  decoration: const InputDecoration(
                    labelText: 'Select Employee',
                    border: OutlineInputBorder(),
                  ),
                  items: [
                    const DropdownMenuItem(
                      value: null,
                      child: Text('Select an employee'),
                    ),
                    ...employeeProvider.employees.map((employee) {
                      return DropdownMenuItem(
                        value: employee.id,
                        child: Text(employee.name),
                      );
                    }).toList(),
                  ],
                  validator: (value) {
                    if (value == null) {
                      return 'Please select an employee';
                    }
                    return null;
                  },
                  onChanged: (value) {
                    setState(() {
                      _selectedEmployeeId = value;
                    });
                  },
                ),

                const SizedBox(height: 16),

                // Work Date
                ListTile(
                  leading: const Icon(Icons.calendar_today),
                  title: const Text('Work Date'),
                  subtitle: Text(_formatDate(_workDate)),
                  trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                  onTap: () => _selectDate(context),
                ),

                const SizedBox(height: 16),

                // Work Description
                _buildSectionHeader('Work Details'),
                TextFormField(
                  controller: _descriptionController,
                  decoration: const InputDecoration(
                    labelText: 'Work Description',
                    border: OutlineInputBorder(),
                    hintText: 'Describe the work performed...',
                  ),
                  maxLines: 3,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter work description';
                    }
                    return null;
                  },
                ),

                const SizedBox(height: 16),

                // Hours Worked
                TextFormField(
                  controller: _hoursController,
                  decoration: const InputDecoration(
                    labelText: 'Hours Worked',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.access_time),
                  ),
                  keyboardType: TextInputType.number,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter hours worked';
                    }
                    final hours = double.tryParse(value);
                    if (hours == null || hours <= 0) {
                      return 'Please enter a valid number of hours';
                    }
                    return null;
                  },
                ),

                const SizedBox(height: 16),

                // Material Cost
                TextFormField(
                  controller: _materialCostController,
                  decoration: const InputDecoration(
                    labelText: 'Material Cost',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.attach_money),
                  ),
                  keyboardType: TextInputType.number,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter material cost';
                    }
                    final cost = double.tryParse(value);
                    if (cost == null || cost < 0) {
                      return 'Please enter a valid cost';
                    }
                    return null;
                  },
                ),

                const SizedBox(height: 16),

                // Tools Used
                _buildSectionHeader('Tools Used'),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _toolsController,
                        decoration: const InputDecoration(
                          labelText: 'Add Tool',
                          border: OutlineInputBorder(),
                        ),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.add),
                      onPressed: _addTool,
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: _toolsUsed.asMap().entries.map((entry) {
                    final index = entry.key;
                    final tool = entry.value;
                    return Chip(
                      label: Text(tool),
                      onDeleted: () => _removeTool(index),
                    );
                  }).toList(),
                ),

                const SizedBox(height: 16),

                // Notes
                TextFormField(
                  controller: _notesController,
                  decoration: const InputDecoration(
                    labelText: 'Additional Notes',
                    border: OutlineInputBorder(),
                    hintText: 'Any additional notes or observations...',
                  ),
                  maxLines: 3,
                ),

                // Save Button
                const SizedBox(height: 32),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: _saveWorkLog,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF0066CC),
                    ),
                    child: Text(
                      widget.existingWork != null ? 'Update Work Log' : 'Add Work Log',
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
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.bold,
          color: Color(0xFF0066CC),
        ),
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }
}