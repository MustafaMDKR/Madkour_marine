import 'dart:io';
import 'package:mailer/mailer.dart';
import 'package:mailer/smtp_server.dart';

class EmailService {
  static final String _smtpServer = 'smtp.gmail.com';
  static final int _smtpPort = 587;
  static final bool _smtpSsl = false;

  // Configuration method to set email credentials
  static void configure({required String username, required String password}) {
    _username = username;
    _password = password;
  }

  static String _username = 'your-email@gmail.com'; // Default, should be configured
  static String _password = 'your-app-password'; // Default, should be configured

  static Future<bool> sendEmail({
    required String to,
    required String subject,
    required String body,
    String? from,
    List<String>? attachments,
    bool isHTML = false,
  }) async {
    try {
      // Check if credentials are configured
      if (_username == 'your-email@gmail.com' || _password == 'your-app-password') {
        throw Exception('Email credentials not configured. Please set up your email account in settings.');
      }

      final smtpServer = SmtpServer(
        _smtpServer,
        port: _smtpPort,
        ssl: _smtpSsl,
        username: _username,
        password: _password,
      );

      final fromEmail = from ?? 'Marine Engineering Solutions <$_username>';

      final message = Message()
        ..from = Address(fromEmail)
        ..recipients.add(to)
        ..subject = subject
        ..text = isHTML ? null : body
        ..html = isHTML ? body : null;

      // Add attachments if any
      if (attachments != null && attachments.isNotEmpty) {
        for (final attachmentPath in attachments) {
          final file = File(attachmentPath);
          if (await file.exists()) {
            message.attachments.add(FileAttachment(file));
          } else {
            print('Attachment file not found: $attachmentPath');
          }
        }
      }

      final sendReport = await send(message, smtpServer);
      print('Email sent successfully: $sendReport');
      return true;
    } catch (e) {
      print('Failed to send email: $e');
      throw Exception('Failed to send email: $e');
    }
  }

  static Future<bool> sendProjectUpdate({
    required String to,
    required String projectName,
    required String updateMessage,
    required String clientName,
    List<String>? attachments,
  }) async {
    final subject = 'Project Update: $projectName';
    
    final body = '''
Dear $clientName,

We wanted to provide you with an update regarding your project "$projectName".

$updateMessage

If you have any questions or concerns, please don't hesitate to contact us.

Best regards,
Marine Engineering Solutions Team
Alexandria, Egypt
Phone: +20 123 456 7890
Email: $_username
''';

    return await sendEmail(
      to: to,
      subject: subject,
      body: body,
      attachments: attachments,
    );
  }

  static Future<bool> sendInvoice({
    required String to,
    required String clientName,
    required String projectName,
    required double amount,
    required String currency,
    required String invoiceNumber,
    List<String>? attachments,
  }) async {
    final subject = 'Invoice #$invoiceNumber - $projectName';
    
    final body = '''
Dear $clientName,

Please find attached the invoice for project "$projectName".

Invoice Details:
- Project: $projectName
- Amount: $currency ${amount.toStringAsFixed(2)}
- Invoice Number: $invoiceNumber
- Due Date: ${_getDueDate()}

Payment can be made via bank transfer or cash. Please see attached invoice for payment details.

Thank you for your business.

Best regards,
Marine Engineering Solutions Team
Alexandria, Egypt
Phone: +20 123 456 7890
Email: $_username
''';

    return await sendEmail(
      to: to,
      subject: subject,
      body: body,
      attachments: attachments,
    );
  }

  static Future<bool> sendReport({
    required String to,
    required String reportType,
    required String period,
    List<String>? attachments,
  }) async {
    final subject = '$reportType Report - $period';
    
    final body = '''
Dear Recipient,

Please find attached the $reportType report for the period $period.

This report contains important information about our operations and performance during this period.

If you have any questions about the report contents, please don't hesitate to contact us.

Best regards,
Marine Engineering Solutions Team
Alexandria, Egypt
Phone: +20 123 456 7890
Email: $_username
''';

    return await sendEmail(
      to: to,
      subject: subject,
      body: body,
      attachments: attachments,
    );
  }

  static Future<bool> sendServiceRequestConfirmation({
    required String to,
    required String clientName,
    required String serviceType,
    required String requestId,
  }) async {
    final subject = 'Service Request Received - #$requestId';
    
    final body = '''
Dear $clientName,

Thank you for your service request. We have received your request for $serviceType and it has been assigned reference number #$requestId.

Our team will review your request and contact you within 24 hours to discuss the next steps.

Request Details:
- Service Type: $serviceType
- Request ID: #$requestId
- Received: ${_formatDate(DateTime.now())}

If you have any urgent questions, please don't hesitate to contact us directly.

Best regards,
Marine Engineering Solutions Team
Alexandria, Egypt
Phone: +20 123 456 7890
Email: $_username
''';

    return await sendEmail(
      to: to,
      subject: subject,
      body: body,
    );
  }

  // Template-based email sending
  static Future<bool> sendTemplatedEmail({
    required String to,
    required String templateName,
    required Map<String, String> variables,
    List<String>? attachments,
  }) async {
    final templates = {
      'project_completion': {
        'subject': 'Project Completed: {project_name}',
        'body': '''
Dear {client_name},

We are pleased to inform you that your project "{project_name}" has been successfully completed.

Project Details:
- Completion Date: {completion_date}
- Final Amount: {currency} {amount}
- Project ID: {project_id}

All work has been completed according to the specifications and has passed our quality control checks.

Thank you for choosing Marine Engineering Solutions. We look forward to serving you in the future.

Best regards,
Marine Engineering Solutions Team
Alexandria, Egypt
Phone: +20 123 456 7890
Email: $_username
'''
      },
      'maintenance_reminder': {
        'subject': 'Maintenance Reminder for {equipment_name}',
        'body': '''
Dear {client_name},

This is a friendly reminder that your {equipment_name} is due for maintenance.

Maintenance Details:
- Equipment: {equipment_name}
- Last Service: {last_service_date}
- Recommended Service: {recommended_service}

Please contact us to schedule a maintenance appointment at your earliest convenience.

Best regards,
Marine Engineering Solutions Team
Alexandria, Egypt
Phone: +20 123 456 7890
Email: $_username
'''
      },
      'service_quotation': {
        'subject': 'Service Quotation for {service_type}',
        'body': '''
Dear {client_name},

Thank you for your inquiry about {service_type}. Please find our quotation attached.

Quotation Details:
- Service Type: {service_type}
- Estimated Cost: {currency} {amount}
- Validity: {validity_days} days
- Quotation ID: {quotation_id}

We are confident that we can provide the high-quality service you expect from Marine Engineering Solutions.

Best regards,
Marine Engineering Solutions Team
Alexandria, Egypt
Phone: +20 123 456 7890
Email: $_username
'''
      },
    };

    final template = templates[templateName];
    if (template == null) {
      throw Exception('Template not found: $templateName');
    }

    String subject = template['subject']!;
    String body = template['body']!;

    // Replace variables in template
    variables.forEach((key, value) {
      subject = subject.replaceAll('{$key}', value);
      body = body.replaceAll('{$key}', value);
    });

    return await sendEmail(
      to: to,
      subject: subject,
      body: body,
      attachments: attachments,
    );
  }

  static String _getDueDate() {
    final dueDate = DateTime.now().add(const Duration(days: 30));
    return '${dueDate.day}/${dueDate.month}/${dueDate.year}';
  }

  static String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }

  // Test email configuration
  static Future<bool> testConfiguration({
    required String username,
    required String password,
    String testRecipient = 'test@example.com',
  }) async {
    final originalUsername = _username;
    final originalPassword = _password;

    try {
      _username = username;
      _password = password;

      final success = await sendEmail(
        to: testRecipient,
        subject: 'Test Email - Marine Engineering Solutions',
        body: '''
This is a test email from Marine Engineering Solutions application.

If you are receiving this email, your email configuration is working correctly.

Best regards,
Marine Engineering Solutions Team
Alexandria, Egypt
''',
      );

      return success;
    } catch (e) {
      // Restore original credentials
      _username = originalUsername;
      _password = originalPassword;
      rethrow;
    }
  }
}