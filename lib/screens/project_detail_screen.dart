import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/project_model.dart';
import '../providers/language_provider.dart';
import '../providers/project_provider.dart';
import '../services/pdf_report_service.dart'; // Add this import
import 'add_edit_project_screen.dart';

class ProjectDetailScreen extends StatelessWidget {
  final Project project;

  const ProjectDetailScreen({super.key, required this.project});

  // Add the export method as a separate function within the class
  void _exportProjectToPdf(BuildContext context, Project project) async {
    try {
      await PdfReportService.generateProjectReport(project);
      
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Project report exported successfully!'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to export project: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final languageProvider = Provider.of<LanguageProvider>(context);

    return Directionality(
      textDirection: languageProvider.isRTL ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        appBar: AppBar(
          title: Text(project.projectName),
          backgroundColor: const Color(0xFF0066CC),
          foregroundColor: Colors.white,
          actions: [
            // Add PDF export button
            IconButton(
              icon: const Icon(Icons.picture_as_pdf),
              onPressed: () => _exportProjectToPdf(context, project),
              tooltip: 'Export to PDF',
            ),
            IconButton(
              icon: const Icon(Icons.edit),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => AddEditProjectScreen(project: project),
                  ),
                );
              },
            ),
          ],
        ),
        body: DefaultTabController(
          length: 4,
          child: Column(
            children: [
              Container(
                color: Colors.grey.shade50,
                child: TabBar(
                  labelColor: const Color(0xFF0066CC),
                  unselectedLabelColor: Colors.grey,
                  indicatorColor: const Color(0xFF0066CC),
                  tabs: const [
                    Tab(text: 'Overview'),
                    Tab(text: 'Work'),
                    Tab(text: 'Parts'),
                    Tab(text: 'Timeline'),
                  ],
                ),
              ),
              Expanded(
                child: TabBarView(
                  children: [
                    _buildOverviewTab(context),
                    _buildWorkTab(context),
                    _buildPartsTab(context),
                    _buildTimelineTab(context),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ... Rest of the existing methods remain exactly the same ...
  // _buildOverviewTab, _buildWorkTab, _buildPartsTab, _buildTimelineTab
  // _buildInfoSection, _buildInfoItem, _buildTimelineEvent, etc.

  Widget _buildOverviewTab(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Project Status Card
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Container(
                    width: 60,
                    height: 60,
                    decoration: BoxDecoration(
                      color: project.status.color.withOpacity(0.1),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.engineering,
                      color: project.status.color,
                      size: 30,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          project.status.displayName,
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: project.status.color,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Project Status',
                          style: TextStyle(
                            color: Colors.grey.shade600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 16),

          // Client Information
          _buildInfoSection(
            'Client Information',
            Icons.business,
            [
              _buildInfoItem('Company', project.clientCompany),
              _buildInfoItem('Contact Person', project.contactPerson),
              _buildInfoItem('Email', project.contactEmail),
              _buildInfoItem('Phone', project.contactPhone),
            ],
          ),

          const SizedBox(height: 16),

          // Financial Information
          _buildInfoSection(
            'Financial Information',
            Icons.attach_money,
            [
              _buildInfoItem('Estimated Cost', '${project.currency} ${project.estimatedCost.toStringAsFixed(2)}'),
              _buildInfoItem('Actual Cost', '${project.currency} ${project.actualCost.toStringAsFixed(2)}'),
              _buildInfoItem('Variance', '${project.currency} ${(project.actualCost - project.estimatedCost).toStringAsFixed(2)}'),
            ],
          ),

          const SizedBox(height: 16),

          // Dates Information
          _buildInfoSection(
            'Dates',
            Icons.calendar_today,
            [
              _buildInfoItem(
                'Start Date',
                project.startDate != null
                    ? '${project.startDate!.day}/${project.startDate!.month}/${project.startDate!.year}'
                    : 'Not set',
              ),
              _buildInfoItem(
                'Estimated Completion',
                project.estimatedCompletion != null
                    ? '${project.estimatedCompletion!.day}/${project.estimatedCompletion!.month}/${project.estimatedCompletion!.year}'
                    : 'Not set',
              ),
              _buildInfoItem(
                'Actual Completion',
                project.actualCompletion != null
                    ? '${project.actualCompletion!.day}/${project.actualCompletion!.month}/${project.actualCompletion!.year}'
                    : 'Not completed',
              ),
            ],
          ),

          const SizedBox(height: 16),

          // Fault Description
          _buildInfoSection(
            'Fault Description',
            Icons.description,
            [
              _buildInfoItem('Description', project.faultDescription),
            ],
          ),

          const SizedBox(height: 16),

          // Suggested Solutions
          _buildInfoSection(
            'Suggested Solutions',
            Icons.lightbulb,
            project.suggestedSolutions.map((solution) => _buildInfoItem('Solution', solution)).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildWorkTab(BuildContext context) {
    return project.workPerformed.isEmpty
        ? const Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.work, size: 64, color: Colors.grey),
                SizedBox(height: 16),
                Text(
                  'No work recorded yet',
                  style: TextStyle(color: Colors.grey),
                ),
              ],
            ),
          )
        : ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: project.workPerformed.length,
            itemBuilder: (context, index) {
              final work = project.workPerformed[index];
              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.work, color: Colors.blue.shade600),
                          const SizedBox(width: 8),
                          Text(
                            'Work Performed',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                          const Spacer(),
                          Text(
                            '${work.hoursWorked} hrs',
                            style: TextStyle(
                              color: Colors.green.shade600,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        work.workDescription,
                        style: const TextStyle(fontSize: 14),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Icon(Icons.person, size: 16, color: Colors.grey),
                          const SizedBox(width: 4),
                          Text(
                            work.performedBy,
                            style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
                          ),
                          const Spacer(),
                          Icon(Icons.calendar_today, size: 16, color: Colors.grey),
                          const SizedBox(width: 4),
                          Text(
                            '${work.workDate.day}/${work.workDate.month}/${work.workDate.year}',
                            style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
                          ),
                        ],
                      ),
                      if (work.notes.isNotEmpty) ...[
                        const SizedBox(height: 8),
                        Text(
                          'Notes: ${work.notes}',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey.shade700,
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              );
            },
          );
  }

  Widget _buildPartsTab(BuildContext context) {
    return project.sparePartsUsed.isEmpty
        ? const Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.inventory, size: 64, color: Colors.grey),
                SizedBox(height: 16),
                Text(
                  'No spare parts used yet',
                  style: TextStyle(color: Colors.grey),
                ),
              ],
            ),
          )
        : ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: project.sparePartsUsed.length,
            itemBuilder: (context, index) {
              final part = project.sparePartsUsed[index];
              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.inventory, color: Colors.orange.shade600),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              part.partName,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                          ),
                          Text(
                            '${project.currency} ${part.totalCost.toStringAsFixed(2)}',
                            style: TextStyle(
                              color: Colors.green.shade600,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Icon(Icons.confirmation_number, size: 16, color: Colors.grey),
                          const SizedBox(width: 4),
                          Text(
                            'Part #: ${part.partNumber}',
                            style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
                          ),
                          const Spacer(),
                          Icon(Icons.format_list_numbered, size: 16, color: Colors.grey),
                          const SizedBox(width: 4),
                          Text(
                            'Qty: ${part.quantity}',
                            style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Icon(Icons.calendar_today, size: 16, color: Colors.grey),
                          const SizedBox(width: 4),
                          Text(
                            'Used: ${part.dateUsed.day}/${part.dateUsed.month}/${part.dateUsed.year}',
                            style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
                          ),
                          const Spacer(),
                          Text(
                            'Unit: ${project.currency} ${part.unitPrice.toStringAsFixed(2)}',
                            style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          );
  }

  Widget _buildTimelineTab(BuildContext context) {
    final events = <TimelineEvent>[];

    // Add creation event
    events.add(TimelineEvent(
      date: project.createdAt,
      title: 'Project Created',
      description: 'Project was created in the system',
      icon: Icons.add,
      color: Colors.blue,
    ));

    // Add start date event if exists
    if (project.startDate != null) {
      events.add(TimelineEvent(
        date: project.startDate!,
        title: 'Project Started',
        description: 'Work commenced on the project',
        icon: Icons.play_arrow,
        color: Colors.green,
      ));
    }

    // Add work performed events
    for (final work in project.workPerformed) {
      events.add(TimelineEvent(
        date: work.workDate,
        title: 'Work Performed',
        description: '${work.workDescription} (${work.hoursWorked} hrs)',
        icon: Icons.work,
        color: Colors.orange,
      ));
    }

    // Add completion event if exists
    if (project.actualCompletion != null) {
      events.add(TimelineEvent(
        date: project.actualCompletion!,
        title: 'Project Completed',
        description: 'Project was marked as completed',
        icon: Icons.check_circle,
        color: Colors.green,
      ));
    }

    // Sort events by date
    events.sort((a, b) => a.date.compareTo(b.date));

    return events.isEmpty
        ? const Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.timeline, size: 64, color: Colors.grey),
                SizedBox(height: 16),
                Text(
                  'No timeline events yet',
                  style: TextStyle(color: Colors.grey),
                ),
              ],
            ),
          )
        : ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: events.length,
            itemBuilder: (context, index) {
              final event = events[index];
              return _buildTimelineEvent(event, index, events.length);
            },
          );
  }

  Widget _buildTimelineEvent(TimelineEvent event, int index, int totalEvents) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Timeline line
        Column(
          children: [
            Container(
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                color: event.color,
                shape: BoxShape.circle,
              ),
              child: Icon(
                event.icon,
                color: Colors.white,
                size: 16,
              ),
            ),
            if (index < totalEvents - 1)
              Container(
                width: 2,
                height: 40,
                color: Colors.grey.shade300,
              ),
          ],
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    event.title,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    event.description,
                    style: TextStyle(
                      color: Colors.grey.shade600,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Icon(Icons.calendar_today, size: 14, color: Colors.grey),
                      const SizedBox(width: 4),
                      Text(
                        '${event.date.day}/${event.date.month}/${event.date.year}',
                        style: TextStyle(
                          color: Colors.grey.shade600,
                          fontSize: 12,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Icon(Icons.access_time, size: 14, color: Colors.grey),
                      const SizedBox(width: 4),
                      Text(
                        '${event.date.hour.toString().padLeft(2, '0')}:${event.date.minute.toString().padLeft(2, '0')}',
                        style: TextStyle(
                          color: Colors.grey.shade600,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildInfoSection(String title, IconData icon, List<Widget> children) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: const Color(0xFF0066CC)),
                const SizedBox(width: 8),
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            ...children,
          ],
        ),
      ),
    );
  }

  Widget _buildInfoItem(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              '$label:',
              style: TextStyle(
                fontWeight: FontWeight.w500,
                color: Colors.grey.shade700,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value.isEmpty ? 'Not specified' : value,
              style: const TextStyle(
                fontWeight: FontWeight.w400,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class TimelineEvent {
  final DateTime date;
  final String title;
  final String description;
  final IconData icon;
  final Color color;

  TimelineEvent({
    required this.date,
    required this.title,
    required this.description,
    required this.icon,
    required this.color,
  });
}