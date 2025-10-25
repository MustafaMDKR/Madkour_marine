import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/employee_provider.dart';
import '../providers/language_provider.dart';
import '../localization/app_localizations.dart';
import '../models/employee_model.dart';
import 'employee_detail_screen.dart';
import 'add_edit_employee_screen.dart';

class EmployeesListScreen extends StatefulWidget {
  const EmployeesListScreen({super.key});

  @override
  State<EmployeesListScreen> createState() => _EmployeesListScreenState();
}

class _EmployeesListScreenState extends State<EmployeesListScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  bool _initialDataLoaded = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: EmployeeType.values.length, vsync: this);
    
    // Load employees after the frame is built
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadEmployees();
    });
  }

  Future<void> _loadEmployees() async {
    try {
      await Provider.of<EmployeeProvider>(context, listen: false).fetchEmployees();
      setState(() {
        _initialDataLoaded = true;
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to load employees: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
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
          title: Text(localizations.translate('employees')),
          backgroundColor: const Color(0xFF0066CC),
          foregroundColor: Colors.white,
          actions: [
            IconButton(
              icon: const Icon(Icons.add),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const AddEditEmployeeScreen(),
                  ),
                );
              },
            ),
            IconButton(
              icon: const Icon(Icons.refresh),
              onPressed: _loadEmployees,
            ),
          ],
          bottom: TabBar(
            controller: _tabController,
            isScrollable: true,
            tabAlignment: TabAlignment.center,
            labelColor: Colors.white,
            tabs: EmployeeType.values.map((type) {
              return Tab(
                text: type.displayName,
              );
            }).toList(),
          ),
        ),
        body: _buildBody(employeeProvider, localizations),
      ),
    );
  }

  Widget _buildBody(EmployeeProvider employeeProvider, AppLocalizations localizations) {
    // Show initial loading
    if (!_initialDataLoaded && employeeProvider.employees.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    // Show error if any
    if (employeeProvider.error != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline,
              size: 64,
              color: Colors.red.shade400,
            ),
            const SizedBox(height: 16),
            Text(
              'Error Loading Employees',
              style: TextStyle(
                fontSize: 18,
                color: Colors.red.shade600,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              employeeProvider.error!,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.grey.shade600,
              ),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _loadEmployees,
              child: const Text('Retry'),
            ),
          ],
        ),
      );
    }

    // Show tab content
    return TabBarView(
      controller: _tabController,
      children: EmployeeType.values.map((type) {
        return _buildEmployeeList(employeeProvider, type, localizations);
      }).toList(),
    );
  }

  Widget _buildEmployeeList(EmployeeProvider employeeProvider, EmployeeType type, AppLocalizations localizations) {
    final filteredEmployees = employeeProvider.getEmployeesByType(type);

    if (employeeProvider.isLoading && filteredEmployees.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    if (filteredEmployees.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.people_outline,
              size: 64,
              color: Colors.grey.shade400,
            ),
            const SizedBox(height: 16),
            Text(
              'No ${type.displayName}s Found',
              style: TextStyle(
                fontSize: 18,
                color: Colors.grey.shade600,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Add new ${type.displayName.toLowerCase()} to get started',
              style: TextStyle(
                color: Colors.grey.shade500,
              ),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const AddEditEmployeeScreen(),
                  ),
                );
              },
              child: Text('Add ${type.displayName}'),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadEmployees,
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: filteredEmployees.length,
        itemBuilder: (context, index) {
          final employee = filteredEmployees[index];
          return _buildEmployeeCard(employee, localizations);
        },
      ),
    );
  }

  Widget _buildEmployeeCard(Employee employee, AppLocalizations localizations) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      child: ListTile(
        contentPadding: const EdgeInsets.all(16),
        leading: Container(
          width: 50,
          height: 50,
          decoration: BoxDecoration(
            color: employee.type.color.withOpacity(0.1),
            shape: BoxShape.circle,
          ),
          child: employee.profileImageUrl != null
              ? CircleAvatar(
                  backgroundImage: NetworkImage(employee.profileImageUrl!),
                )
              : Icon(
                  Icons.person,
                  color: employee.type.color,
                  size: 24,
                ),
        ),
        title: Text(
          employee.name,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 16,
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Text(
              employee.position,
              style: TextStyle(
                color: Colors.grey.shade600,
              ),
            ),
            const SizedBox(height: 4),
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: employee.type.color.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    employee.type.displayName,
                    style: TextStyle(
                      color: employee.type.color,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const Spacer(),
                Text(
                  '${employee.currency} ${employee.salary.toStringAsFixed(2)}',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF0066CC),
                  ),
                ),
              ],
            ),
          ],
        ),
        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => EmployeeDetailScreen(employee: employee),
            ),
          );
        },
      ),
    );
  }
}