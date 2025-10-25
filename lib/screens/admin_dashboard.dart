import 'package:flutter/material.dart';
import 'package:madkour_marine/models/email_model.dart';
import 'package:madkour_marine/models/project_model.dart';
import 'package:madkour_marine/providers/service_request_provider.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../providers/language_provider.dart';
import '../providers/project_provider.dart';
import '../providers/employee_provider.dart';
import '../providers/finance_provider.dart';
import '../providers/email_provider.dart';
import '../localization/app_localizations.dart';
import 'projects_list_screen.dart';
import 'employees_list_screen.dart';
import 'attendance_screen.dart';
import 'finance_dashboard.dart';
import 'reports_screen.dart';
import 'email_inbox_screen.dart';

class AdminDashboard extends StatefulWidget {
  const AdminDashboard({super.key});

  @override
  State<AdminDashboard> createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard> {
  @override
  void initState() {
    super.initState();
    // Load initial data when dashboard opens
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<ProjectProvider>(context, listen: false).fetchProjects();
      Provider.of<EmployeeProvider>(context, listen: false).fetchEmployees();
      Provider.of<FinanceProvider>(context, listen: false).fetchBankAccounts();
      Provider.of<EmailProvider>(context, listen: false).fetchEmails();
      Provider.of<ServiceRequestProvider>(context, listen: false).getServiceRequests();
    });
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final languageProvider = Provider.of<LanguageProvider>(context);
    final projectProvider = Provider.of<ProjectProvider>(context);
    final employeeProvider = Provider.of<EmployeeProvider>(context);
    final financeProvider = Provider.of<FinanceProvider>(context);
    final emailProvider = Provider.of<EmailProvider>(context);
    final requestsProvider = Provider.of<ServiceRequestProvider>(context);
    final localizations = AppLocalizations.of(context)!;

    return Directionality(
      textDirection: languageProvider.isRTL ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        appBar: AppBar(
          title: Text(localizations.translate('dashboard')),
          backgroundColor: const Color(0xFF0066CC),
          foregroundColor: Colors.white,
          actions: [
            // Email notification badge
            Stack(
              children: [
                IconButton(
                  icon: const Icon(Icons.email),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const EmailInboxScreen()),
                    );
                  },
                  tooltip: 'Email',
                ),
                if (emailProvider.getUnreadEmails().isNotEmpty)
                  Positioned(
                    right: 8,
                    top: 8,
                    child: Container(
                      padding: const EdgeInsets.all(2),
                      decoration: BoxDecoration(
                        color: Colors.red,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      constraints: const BoxConstraints(
                        minWidth: 12,
                        minHeight: 12,
                      ),
                      child: Text(
                        emailProvider.getUnreadEmails().length.toString(),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 8,
                          fontWeight: FontWeight.bold,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
              ],
            ),
            IconButton(
              icon: const Icon(Icons.logout),
              onPressed: () {
                _showLogoutConfirmation(context, authProvider, localizations);
              },
              tooltip: localizations.translate('logout'),
            ),
          ],
        ),
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Welcome Message
                _buildWelcomeCard(context),
                
                const SizedBox(height: 24),

                // Quick Stats
                Text(
                  'Quick Overview',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    color: const Color(0xFF0066CC),
                  ),
                ),
                const SizedBox(height: 16),

                // Stats Grid
                _buildStatsGrid(projectProvider, employeeProvider, financeProvider, emailProvider, context),

                const SizedBox(height: 24),

                // Quick Actions
                Text(
                  'Quick Actions',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    color: const Color(0xFF0066CC),
                  ),
                ),
                const SizedBox(height: 16),

                // Action Buttons
                _buildActionButtons(context, localizations),

                const SizedBox(height: 24),

                // Recent Activity
                _buildRecentActivity(context, emailProvider),

                const SizedBox(height: 24), // Add extra space at the bottom
              ],
            ),
          ),
        ),
        floatingActionButton: FloatingActionButton(
          onPressed: () {
            _showQuickActionsMenu(context);
          },
          backgroundColor: const Color(0xFF0066CC),
          child: const Icon(Icons.add, color: Colors.white),
        ),
      ),
    );
  }

  Widget _buildWelcomeCard(BuildContext context) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          children: [
            const CircleAvatar(
              radius: 30,
              backgroundColor: Color(0xFF0066CC),
              child: Icon(
                Icons.anchor,
                color: Colors.white,
                size: 30,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Welcome Back!',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      color: const Color(0xFF0066CC),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Madkour Marine Engineering Solutions - Alexandria',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Colors.grey.shade600,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Today: ${_formatDate(DateTime.now())}',
                    style: TextStyle(
                      color: Colors.grey.shade600,
                      fontSize: 12,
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

  Widget _buildStatsGrid(ProjectProvider projectProvider, EmployeeProvider employeeProvider, 
      FinanceProvider financeProvider, EmailProvider emailProvider, BuildContext context) {
    final totalProjects = projectProvider.projects.length;
    final activeProjects = projectProvider.getProjectsByStatus(ProjectStatus.inProgress).length;
    final totalEmployees = employeeProvider.employees.length;
    final totalRevenue = projectProvider.projects.fold(0.0, (sum, project) => sum + project.estimatedCost);
    final unreadEmails = emailProvider.getUnreadEmails().length;

    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 2,
      crossAxisSpacing: 12,
      mainAxisSpacing: 12,
      children: [
        _buildStatCard(
          context,
          Icons.assignment,
          'Total Projects',
          '$totalProjects',
          const Color(0xFF0066CC),
          Icons.trending_up,
        ),
        _buildStatCard(
          context,
          Icons.engineering,
          'Active Projects',
          '$activeProjects',
          const Color(0xFF00A8E8),
          Icons.play_arrow,
        ),
        _buildStatCard(
          context,
          Icons.people,
          'Employees',
          '$totalEmployees',
          const Color(0xFF4CAF50),
          Icons.group,
        ),
        _buildStatCard(
          context,
          Icons.attach_money,
          'Total Revenue',
          'EGP ${totalRevenue.toStringAsFixed(0)}',
          const Color(0xFFF44336),
          Icons.monetization_on,
        ),
        _buildStatCard(
          context,
          Icons.email,
          'Unread Emails',
          '$unreadEmails',
          const Color(0xFF9C27B0),
          Icons.mark_email_unread,
        ),
        _buildStatCard(
          context,
          Icons.account_balance,
          'Bank Accounts',
          financeProvider.bankAccounts.length.toString(),
          const Color(0xFFFF9800),
          Icons.account_balance_wallet,
        ),
      ],
    );
  }

  Widget _buildStatCard(BuildContext context, IconData icon, String title, String value, Color color, IconData trendIcon) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(icon, color: color, size: 24),
                ),
                Icon(trendIcon, color: Colors.grey.shade400, size: 16),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              title,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Colors.grey.shade600,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              value,
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                color: color,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionButtons(BuildContext context, AppLocalizations localizations) {
    return Wrap(
      spacing: 12,
      runSpacing: 12,
      children: [
        _buildActionChip(
          Icons.add,
          'New Project',
          const Color(0xFF0066CC),
          () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => const ProjectsListScreen(),
              ),
            );
          },
        ),
        _buildActionChip(
          Icons.list_alt,
          'View Projects',
          const Color(0xFF00A8E8),
          () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const ProjectsListScreen()),
            );
          },
        ),
        _buildActionChip(
          Icons.people,
          'Manage Employees',
          const Color(0xFF4CAF50),
          () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const EmployeesListScreen()),
            );
          },
        ),
        _buildActionChip(
          Icons.assignment_ind,
          'Attendance',
          const Color(0xFF9C27B0),
          () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const AttendanceScreen()),
            );
          },
        ),
        _buildActionChip(
          Icons.attach_money,
          'Finance',
          const Color(0xFFFF9800),
          () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const FinanceDashboard()),
            );
          },
        ),
        _buildActionChip(
          Icons.email,
          'Email',
          const Color(0xFF2196F3),
          () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const EmailInboxScreen()),
            );
          },
        ),
        _buildActionChip(
          Icons.bar_chart,
          'Reports',
          const Color(0xFF795548),
          () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const ReportsScreen()),
            );
          },
        ),
      ],
    );
  }

  Widget _buildActionChip(IconData icon, String label, Color color, VoidCallback onPressed) {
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

  Widget _buildRecentActivity(BuildContext context, EmailProvider emailProvider) {
    final recentEmails = emailProvider.emails.take(3).toList();
    final recentProjects = Provider.of<ProjectProvider>(context).projects.take(2).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Recent Activity',
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
            color: const Color(0xFF0066CC),
          ),
        ),
        const SizedBox(height: 16),
        Card(
          elevation: 4,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                if (recentEmails.isNotEmpty) ...[
                  ...recentEmails.map((email) => _buildActivityItem(
                    email.type.icon,
                    '${email.type == EmailType.incoming ? 'Received from' : 'Sent to'}: ${email.type == EmailType.incoming ? email.from : email.to}',
                    _formatTimeAgo(email.sentDate),
                    email.type.color,
                  )),
                  if (recentProjects.isNotEmpty) const Divider(height: 16),
                ],
                if (recentProjects.isNotEmpty) ...[
                  ...recentProjects.map((project) => _buildActivityItem(
                    Icons.engineering,
                    'Project: ${project.projectName}',
                    'Status: ${project.status.displayName}',
                    project.status.color,
                  )),
                ],
                if (recentEmails.isEmpty && recentProjects.isEmpty)
                  const Padding(
                    padding: EdgeInsets.all(16.0),
                    child: Text(
                      'No recent activity',
                      style: TextStyle(color: Colors.grey),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildActivityItem(IconData icon, String title, String time, Color color) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          shape: BoxShape.circle,
        ),
        child: Icon(icon, color: color, size: 20),
      ),
      title: Text(
        title,
        style: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w500,
        ),
      ),
      subtitle: Text(
        time,
        style: TextStyle(
          fontSize: 12,
          color: Colors.grey.shade600,
        ),
      ),
      trailing: Icon(
        Icons.arrow_forward_ios,
        size: 14,
        color: Colors.grey.shade400,
      ),
      onTap: () {
        // Handle activity item tap
      },
    );
  }

  void _showLogoutConfirmation(BuildContext context, AuthProvider authProvider, AppLocalizations localizations) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Row(
            children: [
              Icon(Icons.logout, color: Colors.red),
              SizedBox(width: 8),
              Text('Confirm Logout'),
            ],
          ),
          content: const Text('Are you sure you want to logout?'),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                authProvider.logout();
              },
              child: const Text(
                'Logout',
                style: TextStyle(color: Colors.red),
              ),
            ),
          ],
        );
      },
    );
  }

  void _showQuickActionsMenu(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 8),
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Quick Actions',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  color: const Color(0xFF0066CC),
                ),
              ),
              const SizedBox(height: 16),
              GridView.count(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisCount: 3,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
                children: [
                  _buildQuickActionItem(
                    context,
                    Icons.add,
                    'New Project',
                    const Color(0xFF0066CC),
                    () {
                      Navigator.pop(context);
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const ProjectsListScreen(),
                        ),
                      );
                    },
                  ),
                  _buildQuickActionItem(
                    context,
                    Icons.person_add,
                    'Add Employee',
                    const Color(0xFF4CAF50),
                    () {
                      Navigator.pop(context);
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => const EmployeesListScreen()),
                      );
                    },
                  ),
                  _buildQuickActionItem(
                    context,
                    Icons.email,
                    'Compose Email',
                    const Color(0xFF2196F3),
                    () {
                      Navigator.pop(context);
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => const EmailInboxScreen()),
                      );
                    },
                  ),
                  _buildQuickActionItem(
                    context,
                    Icons.receipt,
                    'New Transaction',
                    const Color(0xFFFF9800),
                    () {
                      Navigator.pop(context);
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => const FinanceDashboard()),
                      );
                    },
                  ),
                  _buildQuickActionItem(
                    context,
                    Icons.report,
                    'Generate Report',
                    const Color(0xFF795548),
                    () {
                      Navigator.pop(context);
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => const ReportsScreen()),
                      );
                    },
                  ),
                  _buildQuickActionItem(
                    context,
                    Icons.settings,
                    'Settings',
                    const Color(0xFF607D8B),
                    () {
                      Navigator.pop(context);
                      _showComingSoon(context);
                    },
                  ),
                ],
              ),
              const SizedBox(height: 16),
            ],
          ),
        );
      },
    );
  }

  Widget _buildQuickActionItem(BuildContext context, IconData icon, String label, Color color, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey.shade700,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  void _showComingSoon(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('This feature is coming soon!'),
        duration: Duration(seconds: 2),
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }

  String _formatTimeAgo(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);

    if (difference.inMinutes < 1) {
      return 'Just now';
    } else if (difference.inHours < 1) {
      return '${difference.inMinutes}m ago';
    } else if (difference.inDays < 1) {
      return '${difference.inHours}h ago';
    } else if (difference.inDays < 7) {
      return '${difference.inDays}d ago';
    } else {
      return _formatDate(date);
    }
  }
}