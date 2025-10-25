import 'package:flutter/foundation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class ServiceRequest with ChangeNotifier {
  final String? id;
  final String name;
  final String email;
  final String phone;
  final String company;
  final String serviceType;
  final String message;
  final DateTime createdAt;
  final String status;

  ServiceRequest({
    this.id,
    required this.name,
    required this.email,
    required this.phone,
    required this.company,
    required this.serviceType,
    required this.message,
    required this.createdAt,
    required this.status,
  });

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'email': email,
      'phone': phone,
      'company': company,
      'serviceType': serviceType,
      'message': message,
      'createdAt': Timestamp.fromDate(createdAt),
      'status': status,
    };
  }

  static ServiceRequest fromMap(Map<String, dynamic> map, String id) {
    return ServiceRequest(
      id: id,
      name: map['name'] ?? '',
      email: map['email'] ?? '',
      phone: map['phone'] ?? '',
      company: map['company'] ?? '',
      serviceType: map['serviceType'] ?? '',
      message: map['message'] ?? '',
      createdAt: (map['createdAt'] as Timestamp).toDate(),
      status: map['status'] ?? 'pending',
    );
  }
}

class ServiceRequestProvider with ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  bool _isLoading = false;
  String? _errorMessage;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<bool> submitServiceRequest(ServiceRequest request) async {
    try {
      _isLoading = true;
      _errorMessage = null;
      notifyListeners();

      await _firestore.collection('service_requests').add(request.toMap());

      _isLoading = false;
      notifyListeners();
      return true;
    } catch (error) {
      _isLoading = false;
      _errorMessage = 'Failed to submit request: $error';
      notifyListeners();
      return false;
    }
  }

  Stream<List<ServiceRequest>> getServiceRequests() {
    return _firestore
        .collection('service_requests')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        return ServiceRequest.fromMap(doc.data(), doc.id);
      }).toList();
    });
  }

  Future<void> updateRequestStatus(String requestId, String status) async {
    try {
      await _firestore.collection('service_requests').doc(requestId).update({
        'status': status,
      });
    } catch (error) {
      throw Exception('Failed to update request status: $error');
    }
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}