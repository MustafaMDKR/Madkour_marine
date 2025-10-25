import 'package:flutter/foundation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/email_model.dart';
import '../services/email_service.dart';

class EmailProvider with ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  List<EmailMessage> _emails = [];
  List<EmailTemplate> _templates = [];
  bool _isLoading = false;
  String? _error;

  List<EmailMessage> get emails => _emails;
  List<EmailTemplate> get templates => _templates.where((t) => t.isActive).toList();
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> fetchEmails() async {
    try {
      _isLoading = true;
      notifyListeners();

      final querySnapshot = await _firestore
          .collection('emails')
          .orderBy('sentDate', descending: true)
          .get();

      _emails = querySnapshot.docs.map((doc) {
        return EmailMessage.fromMap(doc.data(), doc.id);
      }).toList();

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      _error = 'Failed to fetch emails: $e';
      notifyListeners();
    }
  }

  Future<void> fetchTemplates() async {
    try {
      final querySnapshot = await _firestore
          .collection('email_templates')
          .where('isActive', isEqualTo: true)
          .orderBy('createdAt', descending: true)
          .get();

      _templates = querySnapshot.docs.map((doc) {
        return EmailTemplate.fromMap(doc.data(), doc.id);
      }).toList();

      notifyListeners();
    } catch (e) {
      _error = 'Failed to fetch templates: $e';
      notifyListeners();
    }
  }

  Stream<List<EmailMessage>> getEmailsStream() {
    return _firestore
        .collection('emails')
        .orderBy('sentDate', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        return EmailMessage.fromMap(doc.data(), doc.id);
      }).toList();
    });
  }

  Future<String> saveEmail(EmailMessage email) async {
    try {
      final docRef = await _firestore.collection('emails').add(email.toMap());
      await fetchEmails(); // Refresh the list
      return docRef.id;
    } catch (e) {
      throw Exception('Failed to save email: $e');
    }
  }

  Future<String> saveTemplate(EmailTemplate template) async {
    try {
      final docRef = await _firestore.collection('email_templates').add(template.toMap());
      await fetchTemplates(); // Refresh the list
      return docRef.id;
    } catch (e) {
      throw Exception('Failed to save template: $e');
    }
  }

  Future<void> updateEmail(EmailMessage email) async {
    try {
      if (email.id == null) throw Exception('Email ID is null');
      
      await _firestore
          .collection('emails')
          .doc(email.id)
          .update(email.toMap());
      
      await fetchEmails(); // Refresh the list
    } catch (e) {
      throw Exception('Failed to update email: $e');
    }
  }

  Future<void> markAsRead(String emailId) async {
    try {
      final email = _emails.firstWhere((e) => e.id == emailId);
      final updatedEmail = email.copyWith(isRead: true);
      await updateEmail(updatedEmail);
    } catch (e) {
      throw Exception('Failed to mark email as read: $e');
    }
  }

  Future<void> markAsImportant(String emailId, bool important) async {
    try {
      final email = _emails.firstWhere((e) => e.id == emailId);
      final updatedEmail = email.copyWith(isImportant: important);
      await updateEmail(updatedEmail);
    } catch (e) {
      throw Exception('Failed to mark email as important: $e');
    }
  }

  Future<bool> sendNewEmail({
    required String to,
    required String subject,
    required String body,
    String? projectId,
    String? projectName,
    List<String> attachments = const [],
  }) async {
    try {
      final success = await EmailService.sendEmail(
        to: to,
        subject: subject,
        body: body,
        attachments: attachments,
      );

      if (success) {
        final email = EmailMessage(
          from: 'Marine Engineering Solutions <info@marine-engineering.com>',
          to: to,
          subject: subject,
          body: body,
          sentDate: DateTime.now(),
          type: EmailType.sent,
          projectId: projectId,
          projectName: projectName,
          attachments: attachments,
          isRead: true,
          isImportant: false,
        );

        await saveEmail(email);
      }

      return success;
    } catch (e) {
      throw Exception('Failed to send email: $e');
    }
  }

  Future<bool> sendProjectUpdateEmail({
    required String to,
    required String projectName,
    required String updateMessage,
    required String clientName,
    String? projectId,
    List<String> attachments = const [],
  }) async {
    try {
      final success = await EmailService.sendProjectUpdate(
        to: to,
        projectName: projectName,
        updateMessage: updateMessage,
        clientName: clientName,
        attachments: attachments,
      );

      if (success) {
        final email = EmailMessage(
          from: 'Marine Engineering Solutions <info@marine-engineering.com>',
          to: to,
          subject: 'Project Update: $projectName',
          body: updateMessage,
          sentDate: DateTime.now(),
          type: EmailType.sent,
          projectId: projectId,
          projectName: projectName,
          attachments: attachments,
          isRead: true,
          isImportant: false,
        );

        await saveEmail(email);
      }

      return success;
    } catch (e) {
      throw Exception('Failed to send project update email: $e');
    }
  }

  Future<bool> sendReportEmail({
    required String to,
    required String reportType,
    required String period,
    List<String> attachments = const [],
  }) async {
    try {
      final success = await EmailService.sendReport(
        to: to,
        reportType: reportType,
        period: period,
        attachments: attachments,
      );

      if (success) {
        final email = EmailMessage(
          from: 'Marine Engineering Solutions <info@marine-engineering.com>',
          to: to,
          subject: '$reportType Report - $period',
          body: 'Please find attached the $reportType report for $period.',
          sentDate: DateTime.now(),
          type: EmailType.sent,
          attachments: attachments,
          isRead: true,
          isImportant: false,
        );

        await saveEmail(email);
      }

      return success;
    } catch (e) {
      throw Exception('Failed to send report email: $e');
    }
  }

  List<EmailMessage> getEmailsByType(EmailType type) {
    return _emails.where((email) => email.type == type).toList();
  }

  List<EmailMessage> getEmailsByProject(String projectId) {
    return _emails.where((email) => email.projectId == projectId).toList();
  }

  List<EmailMessage> getUnreadEmails() {
    return _emails.where((email) => !email.isRead).toList();
  }

  List<EmailMessage> getImportantEmails() {
    return _emails.where((email) => email.isImportant).toList();
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}