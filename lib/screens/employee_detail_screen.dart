import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/employee_model.dart';
import '../providers/language_provider.dart';
import '../providers/employee_provider.dart';
import 'add_edit_employee_screen.dart';

class EmployeeDetailScreen extends StatelessWidget {
  final Employee employee;

  const EmployeeDetailScreen({super.key, required this.employee});

  @override
  Widget build(BuildContext context) {
    final languageProvider = Provider.of<LanguageProvider>(context);

    return Directionality(
      textDirection: languageProvider.isRTL ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        appBar: AppBar(
          title: Text(employee.name),
          backgroundColor: const Color(0xFF0066CC),
          foregroundColor: Colors.white,
          actions: [
            IconButton(
              icon: const Icon(Icons.edit),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => AddEditEmployeeScreen(employee: employee),
                  ),
                );
              },
            ),
          ],
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Employee Header
              _buildEmployeeHeader(context),
              
              const SizedBox(height: 24),

              // Personal Information
              _buildInfoSection(
                'Personal Information',
                Icons.person,
                [
                  _buildInfoItem('Email', employee.email),
                  _buildInfoItem('Phone', employee.phone),
                  _buildInfoItem('Address', employee.address),
                ],
              ),

              const SizedBox(height: 16),

              // Employment Information
              _buildInfoSection(
                'Employment Information',
                Icons.work,
                [
                  _buildInfoItem('Position', employee.position),
                  _buildInfoItem('Type', employee.type.displayName),
                  _buildInfoItem('Join Date', '${employee.joinDate.day}/${employee.joinDate.month}/${employee.joinDate.year}'),
                  _buildInfoItem('Status', employee.isActive ? 'Active' : 'Inactive'),
                ],
              ),

              const SizedBox(height: 16),

              // Financial Information
              _buildInfoSection(
                'Financial Information',
                Icons.attach_money,
                [
                  _buildInfoItem('Salary', '${employee.currency} ${employee.salary.toStringAsFixed(2)}'),
                ],
              ),

              const SizedBox(height: 16),

              // Emergency Contact
              _buildInfoSection(
                'Emergency Contact',
                Icons.contact_emergency,
                [
                  _buildInfoItem('Contact Name', employee.emergencyContact),
                  _buildInfoItem('Phone', employee.emergencyPhone),
                ],
              ),

              const SizedBox(height: 16),

              // Skills
              _buildInfoSection(
                'Skills',
                Icons.settings,
                employee.skills.map((skill) => _buildInfoItem('Skill', skill)).toList(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEmployeeHeader(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: employee.type.color.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: employee.profileImageUrl != null
                  ? CircleAvatar(
                      backgroundImage: NetworkImage(employee.profileImageUrl!),
                      radius: 40,
                    )
                  : Icon(
                      Icons.person,
                      size: 40,
                      color: employee.type.color,
                    ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    employee.name,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    employee.position,
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.grey.shade600,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: employee.type.color.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      employee.type.displayName,
                      style: TextStyle(
                        color: employee.type.color,
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoSection(String title, IconData icon, List<Widget> children) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: const Color(0xFF0066CC)),
                const SizedBox(width: 8),
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            ...children,
          ],
        ),
      ),
    );
  }

  Widget _buildInfoItem(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              '$label:',
              style: TextStyle(
                fontWeight: FontWeight.w500,
                color: Colors.grey.shade700,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value.isEmpty ? 'Not specified' : value,
              style: const TextStyle(
                fontWeight: FontWeight.w400,
              ),
            ),
          ),
        ],
      ),
    );
  }
}