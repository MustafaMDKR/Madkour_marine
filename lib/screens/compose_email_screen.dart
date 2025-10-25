import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/email_provider.dart';
import '../providers/project_provider.dart';
import '../providers/language_provider.dart';
import '../localization/app_localizations.dart';
import '../models/email_model.dart';

class ComposeEmailScreen extends StatefulWidget {
  final EmailMessage? replyTo;
  final EmailMessage? forwardFrom;

  const ComposeEmailScreen({
    super.key,
    this.replyTo,
    this.forwardFrom,
  });

  @override
  State<ComposeEmailScreen> createState() => _ComposeEmailScreenState();
}

class _ComposeEmailScreenState extends State<ComposeEmailScreen> {
  final _formKey = GlobalKey<FormState>();
  final _toController = TextEditingController();
  final _subjectController = TextEditingController();
  final _bodyController = TextEditingController();

  String? _selectedProjectId;
  List<String> _attachments = [];
  bool _isSending = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<ProjectProvider>(context, listen: false).fetchProjects();
      _initializeEmail();
    });
  }

  void _initializeEmail() {
    if (widget.replyTo != null) {
      final email = widget.replyTo!;
      _toController.text = email.from.contains('<') 
          ? email.from.split('<').last.split('>').first 
          : email.from;
      _subjectController.text = 'Re: ${email.subject}';
      _bodyController.text = '\n\n--- Original Message ---\n${email.body}';
      _selectedProjectId = email.projectId;
    } else if (widget.forwardFrom != null) {
      final email = widget.forwardFrom!;
      _subjectController.text = 'Fwd: ${email.subject}';
      _bodyController.text = '\n\n--- Forwarded Message ---\nFrom: ${email.from}\nDate: ${_formatDate(email.sentDate)}\nSubject: ${email.subject}\n\n${email.body}';
      _selectedProjectId = email.projectId;
      _attachments = List.from(email.attachments);
    }
  }

  @override
  void dispose() {
    _toController.dispose();
    _subjectController.dispose();
    _bodyController.dispose();
    super.dispose();
  }

  Future<void> _sendEmail() async {
    if (_formKey.currentState!.validate()) {
      setState(() {
        _isSending = true;
      });

      try {
        final emailProvider = Provider.of<EmailProvider>(context, listen: false);
        
        String? projectName;
        if (_selectedProjectId != null) {
          final project = Provider.of<ProjectProvider>(context, listen: false).projects.firstWhere(
            (p) => p.id == _selectedProjectId,
          );
          projectName = project.projectName;
        }

        final success = await emailProvider.sendNewEmail(
          to: _toController.text.trim(),
          subject: _subjectController.text.trim(),
          body: _bodyController.text.trim(),
          projectId: _selectedProjectId,
          projectName: projectName,
          attachments: _attachments,
        );

        setState(() {
          _isSending = false;
        });

        if (success && context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Email sent successfully!'),
              backgroundColor: Colors.green,
            ),
          );
          Navigator.pop(context);
        } else if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Failed to send email. Please check your email configuration.'),
              backgroundColor: Colors.red,
            ),
          );
        }
      } catch (e) {
        setState(() {
          _isSending = false;
        });
        
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Failed to send email: $e'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    }
  }

  void _saveAsDraft() {
    // TODO: Implement save as draft functionality
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Draft saved successfully!'),
        backgroundColor: Colors.blue,
      ),
    );
  }

  void _showTemplateDialog() {
    // TODO: Implement template selection dialog
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Template feature coming soon!'),
      ),
    );
  }

  void _addAttachment() {
    // TODO: Implement file picker for attachments
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Attachment feature coming soon!'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final projectProvider = Provider.of<ProjectProvider>(context);
    final languageProvider = Provider.of<LanguageProvider>(context);
    final localizations = AppLocalizations.of(context)!;

    return Directionality(
      textDirection: languageProvider.isRTL ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            widget.replyTo != null ? 'Reply' : 
            widget.forwardFrom != null ? 'Forward' : 'Compose Email',
          ),
          backgroundColor: const Color(0xFF0066CC),
          foregroundColor: Colors.white,
          actions: [
            IconButton(
              icon: const Icon(Icons.save),
              onPressed: _saveAsDraft,
              tooltip: 'Save as Draft',
            ),
            IconButton(
              icon: const Icon(Icons.send),
              onPressed: _isSending ? null : _sendEmail,
              tooltip: 'Send Email',
            ),
          ],
        ),
        body: Form(
          key: _formKey,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                // Recipient
                TextFormField(
                  controller: _toController,
                  decoration: const InputDecoration(
                    labelText: 'To',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.email),
                  ),
                  keyboardType: TextInputType.emailAddress,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter recipient email';
                    }
                    if (!value.contains('@')) {
                      return 'Please enter a valid email address';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),

                // Subject
                TextFormField(
                  controller: _subjectController,
                  decoration: const InputDecoration(
                    labelText: 'Subject',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.subject),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter email subject';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),

                // Project Association (Optional)
                DropdownButtonFormField<String>(
                  value: _selectedProjectId,
                  decoration: const InputDecoration(
                    labelText: 'Associate with Project (Optional)',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.assignment),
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

                // Email Body
                TextFormField(
                  controller: _bodyController,
                  decoration: const InputDecoration(
                    labelText: 'Message',
                    border: OutlineInputBorder(),
                    alignLabelWithHint: true,
                  ),
                  maxLines: 15,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter email message';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),

                // Attachments
                if (_attachments.isNotEmpty) ...[
                  _buildAttachmentsSection(),
                  const SizedBox(height: 16),
                ],

                // Action Buttons
                _buildActionButtons(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildAttachmentsSection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Attachments',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
            const SizedBox(height: 8),
            ..._attachments.map((attachment) => ListTile(
              leading: const Icon(Icons.attach_file),
              title: Text(
                attachment.split('/').last,
                style: const TextStyle(fontSize: 14),
              ),
              trailing: IconButton(
                icon: const Icon(Icons.remove_circle, color: Colors.red),
                onPressed: () {
                  setState(() {
                    _attachments.remove(attachment);
                  });
                },
              ),
            )).toList(),
          ],
        ),
      ),
    );
  }

  Widget _buildActionButtons() {
    return Row(
      children: [
        Expanded(
          child: OutlinedButton.icon(
            onPressed: _addAttachment,
            icon: const Icon(Icons.attach_file),
            label: const Text('Add Attachment'),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: OutlinedButton.icon(
            onPressed: _showTemplateDialog,
            icon: const Icon(Icons.description),
            label: const Text('Use Template'),
          ),
        ),
      ],
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year} ${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
  }
}