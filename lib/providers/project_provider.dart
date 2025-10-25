import 'package:flutter/foundation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/project_model.dart';

class ProjectProvider with ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  List<Project> _projects = [];
  bool _isLoading = false;
  String? _error;

  List<Project> get projects => _projects;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> fetchProjects() async {
    try {
      _isLoading = true;
      notifyListeners();

      final querySnapshot = await _firestore
          .collection('projects')
          .orderBy('createdAt', descending: true)
          .get();

      _projects = querySnapshot.docs.map((doc) {
        return Project.fromMap(doc.data(), doc.id);
      }).toList();

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      _error = 'Failed to fetch projects: $e';
      notifyListeners();
    }
  }

  Stream<List<Project>> getProjectsStream() {
    return _firestore
        .collection('projects')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        return Project.fromMap(doc.data(), doc.id);
      }).toList();
    });
  }

  Future<String> createProject(Project project) async {
    try {
      final docRef = await _firestore.collection('projects').add(project.toMap());
      await fetchProjects(); // Refresh the list
      return docRef.id;
    } catch (e) {
      throw Exception('Failed to create project: $e');
    }
  }

  Future<void> updateProject(Project project) async {
    try {
      if (project.id == null) throw Exception('Project ID is null');
      
      await _firestore
          .collection('projects')
          .doc(project.id)
          .update(project.toMap());
      
      await fetchProjects(); // Refresh the list
    } catch (e) {
      throw Exception('Failed to update project: $e');
    }
  }

  Future<void> deleteProject(String projectId) async {
    try {
      await _firestore.collection('projects').doc(projectId).delete();
      await fetchProjects(); // Refresh the list
    } catch (e) {
      throw Exception('Failed to delete project: $e');
    }
  }

  // Enhanced Work Performed Methods
  Future<void> addWorkPerformed(String projectId, WorkPerformed work) async {
    try {
      final project = _projects.firstWhere((p) => p.id == projectId);
      final updatedWork = [...project.workPerformed, work];
      
      // Calculate new progress based on work added
      final newProgress = _calculateProgress(project, updatedWork);
      
      final updatedProject = project.copyWith(
        workPerformed: updatedWork,
        progress: newProgress,
      );
      
      await updateProject(updatedProject);
    } catch (e) {
      throw Exception('Failed to add work performed: $e');
    }
  }

  Future<void> updateWorkPerformed(String projectId, WorkPerformed work) async {
    try {
      final project = _projects.firstWhere((p) => p.id == projectId);
      final updatedWork = project.workPerformed.map((w) => w.id == work.id ? work : w).toList();
      
      final updatedProject = project.copyWith(workPerformed: updatedWork);
      await updateProject(updatedProject);
    } catch (e) {
      throw Exception('Failed to update work performed: $e');
    }
  }

  Future<void> removeWorkPerformed(String projectId, String workId) async {
    try {
      final project = _projects.firstWhere((p) => p.id == projectId);
      final updatedWork = project.workPerformed.where((w) => w.id != workId).toList();
      
      final updatedProject = project.copyWith(workPerformed: updatedWork);
      await updateProject(updatedProject);
    } catch (e) {
      throw Exception('Failed to remove work performed: $e');
    }
  }

  // Enhanced Spare Parts Methods
  Future<void> addSparePart(String projectId, SparePart sparePart) async {
    try {
      final project = _projects.firstWhere((p) => p.id == projectId);
      final updatedSpareParts = [...project.sparePartsUsed, sparePart];
      
      // Update actual cost
      final newActualCost = project.actualCost + sparePart.totalCost;
      
      final updatedProject = project.copyWith(
        sparePartsUsed: updatedSpareParts,
        actualCost: newActualCost,
      );
      
      await updateProject(updatedProject);
    } catch (e) {
      throw Exception('Failed to add spare part: $e');
    }
  }

  Future<void> updateSparePart(String projectId, SparePart sparePart) async {
    try {
      final project = _projects.firstWhere((p) => p.id == projectId);
      final updatedSpareParts = project.sparePartsUsed.map((sp) => sp.id == sparePart.id ? sparePart : sp).toList();
      
      // Recalculate actual cost
      final newActualCost = updatedSpareParts.fold(0.0, (sum, part) => sum + part.totalCost);
      
      final updatedProject = project.copyWith(
        sparePartsUsed: updatedSpareParts,
        actualCost: newActualCost,
      );
      
      await updateProject(updatedProject);
    } catch (e) {
      throw Exception('Failed to update spare part: $e');
    }
  }

  Future<void> removeSparePart(String projectId, String partId) async {
    try {
      final project = _projects.firstWhere((p) => p.id == projectId);
      final partToRemove = project.sparePartsUsed.firstWhere((sp) => sp.id == partId);
      final updatedSpareParts = project.sparePartsUsed.where((sp) => sp.id != partId).toList();
      
      // Update actual cost
      final newActualCost = project.actualCost - partToRemove.totalCost;
      
      final updatedProject = project.copyWith(
        sparePartsUsed: updatedSpareParts,
        actualCost: newActualCost,
      );
      
      await updateProject(updatedProject);
    } catch (e) {
      throw Exception('Failed to remove spare part: $e');
    }
  }

  // Project Status Management
  Future<void> updateProjectStatus(String projectId, ProjectStatus newStatus) async {
    try {
      final project = _projects.firstWhere((p) => p.id == projectId);
      
      Project updatedProject;
      if (newStatus == ProjectStatus.completed) {
        updatedProject = project.copyWith(
          status: newStatus,
          actualCompletion: DateTime.now(),
          progress: 1.0,
        );
      } else if (newStatus == ProjectStatus.inProgress && project.startDate == null) {
        updatedProject = project.copyWith(
          status: newStatus,
          startDate: DateTime.now(),
        );
      } else {
        updatedProject = project.copyWith(status: newStatus);
      }
      
      await updateProject(updatedProject);
    } catch (e) {
      throw Exception('Failed to update project status: $e');
    }
  }

  // Progress Management
  Future<void> updateProjectProgress(String projectId, double progress) async {
    try {
      final project = _projects.firstWhere((p) => p.id == projectId);
      final updatedProject = project.copyWith(progress: progress.clamp(0.0, 1.0));
      await updateProject(updatedProject);
    } catch (e) {
      throw Exception('Failed to update project progress: $e');
    }
  }

  // Employee Assignment
  Future<void> assignEmployeeToProject(String projectId, String employeeId, String employeeName) async {
    try {
      final project = _projects.firstWhere((p) => p.id == projectId);
      final updatedEmployees = [...project.assignedEmployees, employeeId];
      final updatedProject = project.copyWith(assignedEmployees: updatedEmployees);
      await updateProject(updatedProject);
    } catch (e) {
      throw Exception('Failed to assign employee to project: $e');
    }
  }

  Future<void> removeEmployeeFromProject(String projectId, String employeeId) async {
    try {
      final project = _projects.firstWhere((p) => p.id == projectId);
      final updatedEmployees = project.assignedEmployees.where((id) => id != employeeId).toList();
      final updatedProject = project.copyWith(assignedEmployees: updatedEmployees);
      await updateProject(updatedProject);
    } catch (e) {
      throw Exception('Failed to remove employee from project: $e');
    }
  }

  // Analytics and Reporting
  List<Project> getProjectsByStatus(ProjectStatus status) {
    return _projects.where((project) => project.status == status).toList();
  }

  List<Project> getOverdueProjects() {
    return _projects.where((project) => project.isOverdue).toList();
  }

  List<Project> getProjectsByEmployee(String employeeId) {
    return _projects.where((project) => project.assignedEmployees.contains(employeeId)).toList();
  }

  double getTotalProjectValue() {
    return _projects.fold(0, (sum, project) => sum + project.estimatedCost);
  }

  double getTotalCompletedValue() {
    return _projects
        .where((project) => project.status == ProjectStatus.completed)
        .fold(0, (sum, project) => sum + project.actualCost);
  }

  Map<ProjectStatus, int> getProjectStatusDistribution() {
    final distribution = <ProjectStatus, int>{};
    for (final status in ProjectStatus.values) {
      distribution[status] = getProjectsByStatus(status).length;
    }
    return distribution;
  }

  // Helper Methods
  double _calculateProgress(Project project, List<WorkPerformed> workList) {
    if (workList.isEmpty) return 0.0;
    
    // Simple progress calculation based on work items
    // You can enhance this with more complex logic
    final baseProgress = workList.length / 10.0; // Assuming 10 work items = 100%
    return baseProgress.clamp(0.0, 1.0);
  }

  List<WorkPerformed> getWorkPerformedByEmployee(String employeeId, DateTime startDate, DateTime endDate) {
    final allWork = _projects.expand((project) => project.workPerformed).toList();
    return allWork.where((work) {
      return work.performedById == employeeId &&
             work.workDate.isAfter(startDate.subtract(const Duration(days: 1))) &&
             work.workDate.isBefore(endDate.add(const Duration(days: 1)));
    }).toList();
  }

  double getTotalWorkHoursByEmployee(String employeeId, DateTime startDate, DateTime endDate) {
    final work = getWorkPerformedByEmployee(employeeId, startDate, endDate);
    return work.fold(0.0, (sum, work) => sum + work.hoursWorked);
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}