import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class EmailMessage {
  final String? id;
  final String from;
  final String to;
  final String subject;
  final String body;
  final DateTime sentDate;
  final EmailType type;
  final String? projectId;
  final String? projectName;
  final List<String> attachments;
  final bool isRead;
  final bool isImportant;

  EmailMessage({
    this.id,
    required this.from,
    required this.to,
    required this.subject,
    required this.body,
    required this.sentDate,
    required this.type,
    this.projectId,
    this.projectName,
    required this.attachments,
    required this.isRead,
    required this.isImportant,
  });

  Map<String, dynamic> toMap() {
    return {
      'from': from,
      'to': to,
      'subject': subject,
      'body': body,
      'sentDate': Timestamp.fromDate(sentDate),
      'type': type.toString().split('.').last,
      'projectId': projectId,
      'projectName': projectName,
      'attachments': attachments,
      'isRead': isRead,
      'isImportant': isImportant,
    };
  }

  static EmailMessage fromMap(Map<String, dynamic> map, String id) {
    return EmailMessage(
      id: id,
      from: map['from'] ?? '',
      to: map['to'] ?? '',
      subject: map['subject'] ?? '',
      body: map['body'] ?? '',
      sentDate: (map['sentDate'] as Timestamp).toDate(),
      type: EmailType.values.firstWhere(
        (e) => e.toString().split('.').last == map['type'],
        orElse: () => EmailType.sent,
      ),
      projectId: map['projectId'],
      projectName: map['projectName'],
      attachments: List<String>.from(map['attachments'] ?? []),
      isRead: map['isRead'] ?? false,
      isImportant: map['isImportant'] ?? false,
    );
  }

  EmailMessage copyWith({
    String? from,
    String? to,
    String? subject,
    String? body,
    DateTime? sentDate,
    EmailType? type,
    String? projectId,
    String? projectName,
    List<String>? attachments,
    bool? isRead,
    bool? isImportant,
  }) {
    return EmailMessage(
      id: id,
      from: from ?? this.from,
      to: to ?? this.to,
      subject: subject ?? this.subject,
      body: body ?? this.body,
      sentDate: sentDate ?? this.sentDate,
      type: type ?? this.type,
      projectId: projectId ?? this.projectId,
      projectName: projectName ?? this.projectName,
      attachments: attachments ?? this.attachments,
      isRead: isRead ?? this.isRead,
      isImportant: isImportant ?? this.isImportant,
    );
  }
}

class EmailTemplate {
  final String? id;
  final String name;
  final String subject;
  final String body;
  final EmailType type;
  final DateTime createdAt;
  final bool isActive;

  EmailTemplate({
    this.id,
    required this.name,
    required this.subject,
    required this.body,
    required this.type,
    required this.createdAt,
    required this.isActive,
  });

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'subject': subject,
      'body': body,
      'type': type.toString().split('.').last,
      'createdAt': Timestamp.fromDate(createdAt),
      'isActive': isActive,
    };
  }

  static EmailTemplate fromMap(Map<String, dynamic> map, String id) {
    return EmailTemplate(
      id: id,
      name: map['name'] ?? '',
      subject: map['subject'] ?? '',
      body: map['body'] ?? '',
      type: EmailType.values.firstWhere(
        (e) => e.toString().split('.').last == map['type'],
        orElse: () => EmailType.sent,
      ),
      createdAt: (map['createdAt'] as Timestamp).toDate(),
      isActive: map['isActive'] ?? true,
    );
  }
}

enum EmailType {
  incoming,
  sent,
  draft,
  template,
}

extension EmailTypeExtension on EmailType {
  String get displayName {
    switch (this) {
      case EmailType.incoming:
        return 'Incoming';
      case EmailType.sent:
        return 'Sent';
      case EmailType.draft:
        return 'Draft';
      case EmailType.template:
        return 'Template';
    }
  }

  Color get color {
    switch (this) {
      case EmailType.incoming:
        return Colors.blue;
      case EmailType.sent:
        return Colors.green;
      case EmailType.draft:
        return Colors.orange;
      case EmailType.template:
        return Colors.purple;
    }
  }

  IconData get icon {
    switch (this) {
      case EmailType.incoming:
        return Icons.inbox;
      case EmailType.sent:
        return Icons.send;
      case EmailType.draft:
        return Icons.drafts;
      case EmailType.template:
        return Icons.description;
    }
  }
}