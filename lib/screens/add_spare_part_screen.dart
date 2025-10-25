import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/project_provider.dart';
import '../providers/language_provider.dart';
import '../localization/app_localizations.dart';
import '../models/project_model.dart';

class AddSparePartScreen extends StatefulWidget {
  final String projectId;
  final SparePart? existingPart;

  const AddSparePartScreen({
    super.key,
    required this.projectId,
    this.existingPart,
  });

  @override
  State<AddSparePartScreen> createState() => _AddSparePartScreenState();
}

class _AddSparePartScreenState extends State<AddSparePartScreen> {
  final _formKey = GlobalKey<FormState>();
  final _partNameController = TextEditingController();
  final _partNumberController = TextEditingController();
  final _manufacturerController = TextEditingController();
  final _supplierController = TextEditingController();
  final _quantityController = TextEditingController();
  final _unitPriceController = TextEditingController();
  final _serialNumberController = TextEditingController();
  final _warrantyController = TextEditingController();
  final _installationNotesController = TextEditingController();

  PartStatus _selectedStatus = PartStatus.used;
  DateTime _dateUsed = DateTime.now();

  @override
  void initState() {
    super.initState();
    _initializeForm();
  }

  void _initializeForm() {
    if (widget.existingPart != null) {
      final part = widget.existingPart!;
      _partNameController.text = part.partName;
      _partNumberController.text = part.partNumber;
      _manufacturerController.text = part.manufacturer;
      _supplierController.text = part.supplier;
      _quantityController.text = part.quantity.toString();
      _unitPriceController.text = part.unitPrice.toString();
      _serialNumberController.text = part.serialNumber ?? '';
      _warrantyController.text = part.warrantyInfo ?? '';
      _installationNotesController.text = part.installationNotes ?? '';
      _selectedStatus = part.status;
      _dateUsed = part.dateUsed;
    } else {
      _quantityController.text = '1';
      _unitPriceController.text = '0.00';
    }
  }

  @override
  void dispose() {
    _partNameController.dispose();
    _partNumberController.dispose();
    _manufacturerController.dispose();
    _supplierController.dispose();
    _quantityController.dispose();
    _unitPriceController.dispose();
    _serialNumberController.dispose();
    _warrantyController.dispose();
    _installationNotesController.dispose();
    super.dispose();
  }

  Future<void> _saveSparePart() async {
    if (_formKey.currentState!.validate()) {
      try {
        final projectProvider = Provider.of<ProjectProvider>(context, listen: false);
        
        final quantity = int.parse(_quantityController.text);
        final unitPrice = double.parse(_unitPriceController.text);
        final totalCost = quantity * unitPrice;

        final sparePart = SparePart(
          partName: _partNameController.text.trim(),
          partNumber: _partNumberController.text.trim(),
          manufacturer: _manufacturerController.text.trim(),
          supplier: _supplierController.text.trim(),
          quantity: quantity,
          unitPrice: unitPrice,
          totalCost: totalCost,
          dateUsed: _dateUsed,
          serialNumber: _serialNumberController.text.trim().isEmpty ? null : _serialNumberController.text.trim(),
          warrantyInfo: _warrantyController.text.trim().isEmpty ? null : _warrantyController.text.trim(),
          installationNotes: _installationNotesController.text.trim().isEmpty ? null : _installationNotesController.text.trim(),
          status: _selectedStatus,
        );

        if (widget.existingPart != null) {
          await projectProvider.updateSparePart(widget.projectId, sparePart.copyWith(id: widget.existingPart!.id));
        } else {
          await projectProvider.addSparePart(widget.projectId, sparePart);
        }

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(widget.existingPart != null ? 'Spare part updated!' : 'Spare part added!'),
              backgroundColor: Colors.green,
            ),
          );
          Navigator.pop(context);
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Failed to save spare part: $e'),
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
      initialDate: _dateUsed,
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null && picked != _dateUsed) {
      setState(() {
        _dateUsed = picked;
      });
    }
  }

  void _calculateTotalCost() {
    final quantity = int.tryParse(_quantityController.text) ?? 0;
    final unitPrice = double.tryParse(_unitPriceController.text) ?? 0;
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final languageProvider = Provider.of<LanguageProvider>(context);
    final localizations = AppLocalizations.of(context)!;

    final quantity = int.tryParse(_quantityController.text) ?? 0;
    final unitPrice = double.tryParse(_unitPriceController.text) ?? 0;
    final totalCost = quantity * unitPrice;

    return Directionality(
      textDirection: languageProvider.isRTL ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        appBar: AppBar(
          title: Text(widget.existingPart != null ? 'Edit Spare Part' : 'Add Spare Part'),
          backgroundColor: const Color(0xFF0066CC),
          foregroundColor: Colors.white,
          actions: [
            IconButton(
              icon: const Icon(Icons.save),
              onPressed: _saveSparePart,
            ),
          ],
        ),
        body: Form(
          key: _formKey,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                // Part Information
                _buildSectionHeader('Part Information'),
                TextFormField(
                  controller: _partNameController,
                  decoration: const InputDecoration(
                    labelText: 'Part Name',
                    border: OutlineInputBorder(),
                    hintText: 'e.g., Hydraulic Pump, Marine Gear',
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter part name';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _partNumberController,
                  decoration: const InputDecoration(
                    labelText: 'Part Number',
                    border: OutlineInputBorder(),
                    hintText: 'e.g., HP-1234, MG-5678',
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter part number';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _manufacturerController,
                  decoration: const InputDecoration(
                    labelText: 'Manufacturer',
                    border: OutlineInputBorder(),
                    hintText: 'e.g., Caterpillar, Volvo Penta',
                  ),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _supplierController,
                  decoration: const InputDecoration(
                    labelText: 'Supplier',
                    border: OutlineInputBorder(),
                    hintText: 'e.g., Marine Parts Ltd.',
                  ),
                ),

                const SizedBox(height: 16),

                // Quantity and Pricing
                _buildSectionHeader('Quantity & Pricing'),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _quantityController,
                        decoration: const InputDecoration(
                          labelText: 'Quantity',
                          border: OutlineInputBorder(),
                        ),
                        keyboardType: TextInputType.number,
                        onChanged: (_) => _calculateTotalCost(),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Please enter quantity';
                          }
                          final quantity = int.tryParse(value);
                          if (quantity == null || quantity <= 0) {
                            return 'Please enter valid quantity';
                          }
                          return null;
                        },
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: TextFormField(
                        controller: _unitPriceController,
                        decoration: const InputDecoration(
                          labelText: 'Unit Price',
                          border: OutlineInputBorder(),
                          prefixIcon: Icon(Icons.attach_money),
                        ),
                        keyboardType: TextInputType.number,
                        onChanged: (_) => _calculateTotalCost(),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Please enter unit price';
                          }
                          final price = double.tryParse(value);
                          if (price == null || price < 0) {
                            return 'Please enter valid price';
                          }
                          return null;
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.green.shade50,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.green.shade200),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.calculate, color: Colors.green),
                      const SizedBox(width: 8),
                      const Text(
                        'Total Cost:',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      const Spacer(),
                      Text(
                        'EGP ${totalCost.toStringAsFixed(2)}',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.green,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 16),

                // Status and Date
                _buildSectionHeader('Status & Date'),
                Row(
                  children: [
                    Expanded(
                      child: DropdownButtonFormField<PartStatus>(
                        value: _selectedStatus,
                        decoration: const InputDecoration(
                          labelText: 'Part Status',
                          border: OutlineInputBorder(),
                        ),
                        items: PartStatus.values.map((status) {
                          return DropdownMenuItem(
                            value: status,
                            child: Row(
                              children: [
                                Container(
                                  width: 12,
                                  height: 12,
                                  decoration: BoxDecoration(
                                    color: status.color,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Text(status.displayName),
                              ],
                            ),
                          );
                        }).toList(),
                        onChanged: (value) {
                          setState(() {
                            _selectedStatus = value!;
                          });
                        },
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: ListTile(
                        title: const Text('Date Used'),
                        subtitle: Text(_formatDate(_dateUsed)),
                        trailing: const Icon(Icons.calendar_today),
                        onTap: () => _selectDate(context),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 16),

                // Additional Information
                _buildSectionHeader('Additional Information'),
                TextFormField(
                  controller: _serialNumberController,
                  decoration: const InputDecoration(
                    labelText: 'Serial Number (Optional)',
                    border: OutlineInputBorder(),
                    hintText: 'e.g., SN-123456',
                  ),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _warrantyController,
                  decoration: const InputDecoration(
                    labelText: 'Warranty Information (Optional)',
                    border: OutlineInputBorder(),
                    hintText: 'e.g., 12 months warranty',
                  ),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _installationNotesController,
                  decoration: const InputDecoration(
                    labelText: 'Installation Notes (Optional)',
                    border: OutlineInputBorder(),
                    hintText: 'Any special installation instructions...',
                  ),
                  maxLines: 3,
                ),

                // Save Button
                const SizedBox(height: 32),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: _saveSparePart,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF0066CC),
                    ),
                    child: Text(
                      widget.existingPart != null ? 'Update Spare Part' : 'Add Spare Part',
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