import 'package:cloud_firestore/cloud_firestore.dart';

class ServiceRequest {
  final String? id;
  final String clientName;
  final String company;
  final String email;
  final String phone;
  final String faultDescription;
  final DateTime requestDate;
  final RequestStatus status;

  ServiceRequest({
    this.id,
    required this.clientName,
    required this.company,
    required this.email,
    required this.phone,
    required this.faultDescription,
    required this.requestDate,
    this.status = RequestStatus.pending,
  });

  Map<String, dynamic> toMap() {
    return {
      'clientName': clientName,
      'company': company,
      'email': email,
      'phone': phone,
      'faultDescription': faultDescription,
      'requestDate': Timestamp.fromDate(requestDate),
      'status': status.toString().split('.').last,
    };
  }

  static ServiceRequest fromMap(Map<String, dynamic> map, String id) {
    return ServiceRequest(
      id: id,
      clientName: map['clientName'] ?? '',
      company: map['company'] ?? '',
      email: map['email'] ?? '',
      phone: map['phone'] ?? '',
      faultDescription: map['faultDescription'] ?? '',
      requestDate: (map['requestDate'] as Timestamp).toDate(),
      status: RequestStatus.values.firstWhere(
        (e) => e.toString().split('.').last == map['status'],
        orElse: () => RequestStatus.pending,
      ),
    );
  }
}

enum RequestStatus {
  pending,
  contacted,
  converted,
  cancelled,
}