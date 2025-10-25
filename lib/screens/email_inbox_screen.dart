import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/email_provider.dart';
import '../providers/language_provider.dart';
import '../localization/app_localizations.dart';
import '../models/email_model.dart';
import 'compose_email_screen.dart';
import 'email_detail_screen.dart';

class EmailInboxScreen extends StatefulWidget {
  const EmailInboxScreen({super.key});

  @override
  State<EmailInboxScreen> createState() => _EmailInboxScreenState();
}

class _EmailInboxScreenState extends State<EmailInboxScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  EmailType _currentFilter = EmailType.incoming;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: EmailType.values.length, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<EmailProvider>(context, listen: false).fetchEmails();
      Provider.of<EmailProvider>(context, listen: false).fetchTemplates();
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final emailProvider = Provider.of<EmailProvider>(context);
    final languageProvider = Provider.of<LanguageProvider>(context);
    final localizations = AppLocalizations.of(context)!;

    return Directionality(
      textDirection: languageProvider.isRTL ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Email System'),
          backgroundColor: const Color(0xFF0066CC),
          foregroundColor: Colors.white,
          actions: [
            IconButton(
              icon: const Icon(Icons.refresh),
              onPressed: () => emailProvider.fetchEmails(),
              tooltip: 'Refresh',
            ),
          ],
          bottom: TabBar(
            controller: _tabController,
            isScrollable: true,
            onTap: (index) {
              setState(() {
                _currentFilter = EmailType.values[index];
              });
            },
            tabs: EmailType.values.map((type) {
              final count = emailProvider.getEmailsByType(type).length;
              return Tab(
                child: Row(
                  children: [
                    Icon(type.icon, size: 18),
                    const SizedBox(width: 4),
                    Text(type.displayName),
                    if (count > 0) ...[
                      const SizedBox(width: 4),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          count.toString(),
                          style: TextStyle(
                            color: type.color,
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              );
            }).toList(),
          ),
        ),
        body: TabBarView(
          controller: _tabController,
          children: EmailType.values.map((type) {
            return _buildEmailList(emailProvider, type, localizations);
          }).toList(),
        ),
        floatingActionButton: FloatingActionButton(
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const ComposeEmailScreen()),
            );
          },
          backgroundColor: const Color(0xFF0066CC),
          child: const Icon(Icons.email, color: Colors.white),
        ),
      ),
    );
  }

  Widget _buildEmailList(EmailProvider emailProvider, EmailType type, AppLocalizations localizations) {
    final emails = emailProvider.getEmailsByType(type);

    if (emailProvider.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (emails.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              type.icon,
              size: 64,
              color: Colors.grey.shade400,
            ),
            const SizedBox(height: 16),
            Text(
              'No ${type.displayName} Emails',
              style: TextStyle(
                fontSize: 18,
                color: Colors.grey.shade600,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              type == EmailType.incoming 
                  ? 'Incoming emails will appear here'
                  : 'Send your first email to get started',
              style: TextStyle(
                color: Colors.grey.shade500,
              ),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: () => emailProvider.fetchEmails(),
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: emails.length,
        itemBuilder: (context, index) {
          final email = emails[index];
          return _buildEmailCard(email, emailProvider);
        },
      ),
    );
  }

  Widget _buildEmailCard(EmailMessage email, EmailProvider emailProvider) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      elevation: email.isRead ? 1 : 2,
      color: email.isRead ? Colors.white : Colors.blue.shade50,
      child: ListTile(
        contentPadding: const EdgeInsets.all(12),
        leading: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: email.type.color.withOpacity(0.1),
            shape: BoxShape.circle,
          ),
          child: Icon(
            email.type.icon,
            color: email.type.color,
          ),
        ),
        title: Row(
          children: [
            Expanded(
              child: Text(
                email.type == EmailType.incoming ? email.from : email.to,
                style: TextStyle(
                  fontWeight: email.isRead ? FontWeight.normal : FontWeight.bold,
                  fontSize: 14,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            if (email.isImportant)
              Icon(Icons.star, color: Colors.orange.shade600, size: 16),
          ],
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              email.subject,
              style: TextStyle(
                fontWeight: email.isRead ? FontWeight.normal : FontWeight.bold,
                fontSize: 12,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 4),
            Text(
              email.body.length > 60 ? '${email.body.substring(0, 60)}...' : email.body,
              style: TextStyle(
                color: Colors.grey.shade600,
                fontSize: 11,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              _formatTime(email.sentDate),
              style: TextStyle(
                color: Colors.grey.shade600,
                fontSize: 10,
              ),
            ),
            if (email.attachments.isNotEmpty)
              Icon(Icons.attach_file, size: 12, color: Colors.grey.shade600),
            if (email.projectName != null)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                decoration: BoxDecoration(
                  color: Colors.blue.shade100,
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  'Project',
                  style: TextStyle(
                    color: Colors.blue.shade800,
                    fontSize: 8,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
          ],
        ),
        onTap: () {
          if (!email.isRead) {
            emailProvider.markAsRead(email.id!);
          }
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => EmailDetailScreen(email: email),
            ),
          );
        },
        onLongPress: () {
          _showEmailOptions(email, emailProvider);
        },
      ),
    );
  }

  void _showEmailOptions(EmailMessage email, EmailProvider emailProvider) {
    showModalBottomSheet(
      context: context,
      builder: (context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: Icon(
                  email.isImportant ? Icons.star_border : Icons.star,
                  color: Colors.orange,
                ),
                title: Text(email.isImportant ? 'Remove from Important' : 'Mark as Important'),
                onTap: () {
                  Navigator.pop(context);
                  emailProvider.markAsImportant(email.id!, !email.isImportant);
                },
              ),
              if (email.type == EmailType.incoming)
                ListTile(
                  leading: const Icon(Icons.reply, color: Colors.blue),
                  title: const Text('Reply'),
                  onTap: () {
                    Navigator.pop(context);
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => ComposeEmailScreen(
                          replyTo: email,
                        ),
                      ),
                    );
                  },
                ),
              ListTile(
                leading: const Icon(Icons.forward, color: Colors.green),
                title: const Text('Forward'),
                onTap: () {
                  Navigator.pop(context);
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => ComposeEmailScreen(
                        forwardFrom: email,
                      ),
                    ),
                  );
                },
              ),
              const Divider(),
              ListTile(
                leading: const Icon(Icons.cancel, color: Colors.red),
                title: const Text('Cancel'),
                onTap: () => Navigator.pop(context),
              ),
            ],
          ),
        );
      },
    );
  }

  String _formatTime(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final emailDate = DateTime(date.year, date.month, date.day);

    if (emailDate == today) {
      return '${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
    } else {
      return '${date.day}/${date.month}';
    }
  }
}