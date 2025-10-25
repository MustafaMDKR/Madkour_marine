import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import '../models/project_model.dart';
import '../models/employee_model.dart';
import '../models/finance_model.dart';

class PdfReportService {
  static Future<void> generateProjectReport(Project project) async {
    final pdf = pw.Document();

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        build: (pw.Context context) => [
          _buildHeader('PROJECT REPORT'),
          _buildProjectDetails(project),
          _buildWorkPerformedSection(project.workPerformed),
          _buildSparePartsSection(project.sparePartsUsed),
          _buildFinancialSummary(project),
        ],
      ),
    );

    await Printing.layoutPdf(
      onLayout: (PdfPageFormat format) async => pdf.save(),
    );
  }

  static Future<void> generateFinancialReport(
    FinancialSummary summary,
    List<FinancialTransaction> transactions,
    DateTime startDate,
    DateTime endDate,
  ) async {
    final pdf = pw.Document();

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        build: (pw.Context context) => [
          _buildHeader('FINANCIAL REPORT'),
          _buildDateRange(startDate, endDate),
          _buildFinancialSummarySection(summary),
          _buildTransactionsTable(transactions),
        ],
      ),
    );

    await Printing.layoutPdf(
      onLayout: (PdfPageFormat format) async => pdf.save(),
    );
  }

  static Future<void> generateAttendanceReport(
    List<AttendanceRecord> attendance,
    DateTime date,
    List<Employee> employees,
  ) async {
    final pdf = pw.Document();

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        build: (pw.Context context) => [
          _buildHeader('ATTENDANCE REPORT'),
          _buildDateSection(date),
          _buildAttendanceSummary(attendance, employees),
          _buildAttendanceTable(attendance),
        ],
      ),
    );

    await Printing.layoutPdf(
      onLayout: (PdfPageFormat format) async => pdf.save(),
    );
  }

  static pw.Widget _buildHeader(String title) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Row(
          children: [
            pw.Container(
              width: 40,
              height: 40,
              decoration: const pw.BoxDecoration(
                color: PdfColors.blue,
                shape: pw.BoxShape.circle,
              ),
              child: pw.Center(
                child: pw.Text(
                  'MES',
                  style: pw.TextStyle(
                    color: PdfColors.white,
                    fontWeight: pw.FontWeight.bold,
                    fontSize: 10,
                  ),
                ),
              ),
            ),
            pw.SizedBox(width: 15),
            pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text(
                  'Marine Engineering Solutions',
                  style: pw.TextStyle(
                    fontWeight: pw.FontWeight.bold,
                    fontSize: 16,
                    color: PdfColors.blue,
                  ),
                ),
                pw.Text(
                  'Alexandria, Egypt - Mediterranean Sea Port',
                  style: pw.TextStyle(
                    fontSize: 10,
                    color: PdfColors.grey600,
                  ),
                ),
              ],
            ),
          ],
        ),
        pw.SizedBox(height: 20),
        pw.Text(
          title,
          style: pw.TextStyle(
            fontWeight: pw.FontWeight.bold,
            fontSize: 20,
            color: PdfColors.blue,
          ),
        ),
        pw.Divider(thickness: 2, color: PdfColors.blue),
        pw.SizedBox(height: 20),
      ],
    );
  }

  static pw.Widget _buildProjectDetails(Project project) {
    return pw.Container(
      margin: const pw.EdgeInsets.only(bottom: 20),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(
            'Project Information',
            style: pw.TextStyle(
              fontWeight: pw.FontWeight.bold,
              fontSize: 16,
              color: PdfColors.blue,
            ),
          ),
          pw.SizedBox(height: 10),
          pw.Table(
            border: pw.TableBorder.all(color: PdfColors.grey300),
            children: [
              _buildTableRow('Project Name', project.projectName),
              _buildTableRow('Client Company', project.clientCompany),
              _buildTableRow('Contact Person', project.contactPerson),
              _buildTableRow('Contact Email', project.contactEmail),
              _buildTableRow('Contact Phone', project.contactPhone),
              _buildTableRow('Status', project.status.displayName),
              _buildTableRow('Created Date', _formatDate(project.createdAt)),
              if (project.startDate != null)
                _buildTableRow('Start Date', _formatDate(project.startDate!)),
              if (project.estimatedCompletion != null)
                _buildTableRow('Estimated Completion', _formatDate(project.estimatedCompletion!)),
            ],
          ),
          pw.SizedBox(height: 15),
          pw.Text(
            'Fault Description',
            style: pw.TextStyle(
              fontWeight: pw.FontWeight.bold,
              fontSize: 14,
            ),
          ),
          pw.SizedBox(height: 5),
          pw.Text(
            project.faultDescription,
            style: const pw.TextStyle(fontSize: 12),
          ),
        ],
      ),
    );
  }

  static pw.Widget _buildWorkPerformedSection(List<WorkPerformed> workList) {
    if (workList.isEmpty) {
      return pw.Container(
        margin: const pw.EdgeInsets.only(bottom: 20),
        child: pw.Text(
          'No work performed recorded.',
          style: const pw.TextStyle(fontSize: 12, color: PdfColors.grey),
        ),
      );
    }

    return pw.Container(
      margin: const pw.EdgeInsets.only(bottom: 20),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(
            'Work Performed',
            style: pw.TextStyle(
              fontWeight: pw.FontWeight.bold,
              fontSize: 16,
              color: PdfColors.blue,
            ),
          ),
          pw.SizedBox(height: 10),
          ...workList.map((work) => _buildWorkPerformedItem(work)).toList(),
        ],
      ),
    );
  }

  static pw.Widget _buildWorkPerformedItem(WorkPerformed work) {
    return pw.Container(
      margin: const pw.EdgeInsets.only(bottom: 10),
      padding: const pw.EdgeInsets.all(10),
      decoration: pw.BoxDecoration(
        border: pw.Border.all(color: PdfColors.grey300),
        borderRadius: pw.BorderRadius.circular(5),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(
            work.workDescription,
            style:  pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold),
          ),
          pw.SizedBox(height: 5),
          pw.Row(
            children: [
              pw.Text(
                'Performed by: ${work.performedBy}',
                style: const pw.TextStyle(fontSize: 10),
              ),
              pw.Spacer(),
              pw.Text(
                'Date: ${_formatDate(work.workDate)}',
                style: const pw.TextStyle(fontSize: 10),
              ),
              pw.SizedBox(width: 10),
              pw.Text(
                'Hours: ${work.hoursWorked}',
                style: const pw.TextStyle(fontSize: 10),
              ),
            ],
          ),
          if (work.notes.isNotEmpty) ...[
            pw.SizedBox(height: 5),
            pw.Text(
              'Notes: ${work.notes}',
              style:  pw.TextStyle(fontSize: 10, fontStyle: pw.FontStyle.italic),
            ),
          ],
        ],
      ),
    );
  }

  static pw.Widget _buildSparePartsSection(List<SparePart> parts) {
    if (parts.isEmpty) {
      return pw.Container(
        margin: const pw.EdgeInsets.only(bottom: 20),
        child: pw.Text(
          'No spare parts used.',
          style: const pw.TextStyle(fontSize: 12, color: PdfColors.grey),
        ),
      );
    }

    return pw.Container(
      margin: const pw.EdgeInsets.only(bottom: 20),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(
            'Spare Parts Used',
            style: pw.TextStyle(
              fontWeight: pw.FontWeight.bold,
              fontSize: 16,
              color: PdfColors.blue,
            ),
          ),
          pw.SizedBox(height: 10),
          pw.TableHelper.fromTextArray(
            border: pw.TableBorder.all(color: PdfColors.grey300),
            headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 10),
            cellStyle: const pw.TextStyle(fontSize: 9),
            headerDecoration: const pw.BoxDecoration(color: PdfColors.grey200),
            headers: ['Part Name', 'Part Number', 'Quantity', 'Unit Price', 'Total Cost', 'Date Used'],
            data: parts.map((part) => [
              part.partName,
              part.partNumber,
              part.quantity.toString(),
              '${part.unitPrice.toStringAsFixed(2)}',
              '${part.totalCost.toStringAsFixed(2)}',
              _formatDate(part.dateUsed),
            ]).toList(),
          ),
        ],
      ),
    );
  }

  static pw.Widget _buildFinancialSummary(Project project) {
    return pw.Container(
      margin: const pw.EdgeInsets.only(bottom: 20),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(
            'Financial Summary',
            style: pw.TextStyle(
              fontWeight: pw.FontWeight.bold,
              fontSize: 16,
              color: PdfColors.blue,
            ),
          ),
          pw.SizedBox(height: 10),
          pw.Table(
            border: pw.TableBorder.all(color: PdfColors.grey300),
            columnWidths: {
              0: const pw.FlexColumnWidth(2),
              1: const pw.FlexColumnWidth(1),
            },
            children: [
              _buildTableRow('Estimated Cost', '${project.currency} ${project.estimatedCost.toStringAsFixed(2)}'),
              _buildTableRow('Actual Cost', '${project.currency} ${project.actualCost.toStringAsFixed(2)}'),
              _buildTableRow(
                'Variance',
                '${project.currency} ${(project.actualCost - project.estimatedCost).toStringAsFixed(2)}',
              ),
            ],
          ),
        ],
      ),
    );
  }

  static pw.Widget _buildDateRange(DateTime startDate, DateTime endDate) {
    return pw.Container(
      margin: const pw.EdgeInsets.only(bottom: 20),
      child: pw.Text(
        'Report Period: ${_formatDate(startDate)} to ${_formatDate(endDate)}',
        style: const pw.TextStyle(fontSize: 12),
      ),
    );
  }

  static pw.Widget _buildFinancialSummarySection(FinancialSummary summary) {
    return pw.Container(
      margin: const pw.EdgeInsets.only(bottom: 20),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(
            'Financial Summary',
            style: pw.TextStyle(
              fontWeight: pw.FontWeight.bold,
              fontSize: 16,
              color: PdfColors.blue,
            ),
          ),
          pw.SizedBox(height: 10),
          pw.Table(
            border: pw.TableBorder.all(color: PdfColors.grey300),
            columnWidths: {
              0: const pw.FlexColumnWidth(2),
              1: const pw.FlexColumnWidth(1),
            },
            children: [
              _buildTableRow('Total Income', '${summary.currency} ${summary.totalIncome.toStringAsFixed(2)}'),
              _buildTableRow('Total Expenses', '${summary.currency} ${summary.totalExpenses.toStringAsFixed(2)}'),
              _buildTableRow('Net Profit', '${summary.currency} ${summary.netProfit.toStringAsFixed(2)}'),
            ],
          ),
        ],
      ),
    );
  }

  static pw.Widget _buildTransactionsTable(List<FinancialTransaction> transactions) {
    return pw.Container(
      margin: const pw.EdgeInsets.only(bottom: 20),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(
            'Transactions',
            style: pw.TextStyle(
              fontWeight: pw.FontWeight.bold,
              fontSize: 16,
              color: PdfColors.blue,
            ),
          ),
          pw.SizedBox(height: 10),
          pw.TableHelper.fromTextArray(
            border: pw.TableBorder.all(color: PdfColors.grey300),
            headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 9),
            cellStyle: const pw.TextStyle(fontSize: 8),
            headerDecoration: const pw.BoxDecoration(color: PdfColors.grey200),
            headers: ['Date', 'Description', 'Type', 'Category', 'Amount', 'Account'],
            data: transactions.map((transaction) => [
              _formatDate(transaction.date),
              transaction.description.length > 30 ? '${transaction.description.substring(0, 30)}...' : transaction.description,
              transaction.type.displayName,
              transaction.category.displayName,
              '${transaction.currency} ${transaction.amount.toStringAsFixed(2)}',
              transaction.bankAccountName ?? '-',
            ]).toList(),
          ),
        ],
      ),
    );
  }

  static pw.Widget _buildDateSection(DateTime date) {
    return pw.Container(
      margin: const pw.EdgeInsets.only(bottom: 20),
      child: pw.Text(
        'Attendance for: ${_formatDate(date)}',
        style: const pw.TextStyle(fontSize: 12),
      ),
    );
  }

  static pw.Widget _buildAttendanceSummary(List<AttendanceRecord> attendance, List<Employee> employees) {
    final checkedIn = attendance.where((a) => a.isActive).length;
    final checkedOut = attendance.where((a) => a.isCheckedOut).length;
    final absent = employees.length - (checkedIn + checkedOut);

    return pw.Container(
      margin: const pw.EdgeInsets.only(bottom: 20),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(
            'Attendance Summary',
            style: pw.TextStyle(
              fontWeight: pw.FontWeight.bold,
              fontSize: 16,
              color: PdfColors.blue,
            ),
          ),
          pw.SizedBox(height: 10),
          pw.Table(
            border: pw.TableBorder.all(color: PdfColors.grey300),
            columnWidths: {
              0: const pw.FlexColumnWidth(2),
              1: const pw.FlexColumnWidth(1),
            },
            children: [
              _buildTableRow('Total Employees', employees.length.toString()),
              _buildTableRow('Currently Working', checkedIn.toString()),
              _buildTableRow('Completed Work', checkedOut.toString()),
              _buildTableRow('Absent', absent.toString()),
            ],
          ),
        ],
      ),
    );
  }

  static pw.Widget _buildAttendanceTable(List<AttendanceRecord> attendance) {
    return pw.Container(
      margin: const pw.EdgeInsets.only(bottom: 20),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(
            'Attendance Details',
            style: pw.TextStyle(
              fontWeight: pw.FontWeight.bold,
              fontSize: 16,
              color: PdfColors.blue,
            ),
          ),
          pw.SizedBox(height: 10),
          pw.TableHelper.fromTextArray(
            border: pw.TableBorder.all(color: PdfColors.grey300),
            headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 9),
            cellStyle: const pw.TextStyle(fontSize: 8),
            headerDecoration: const pw.BoxDecoration(color: PdfColors.grey200),
            headers: ['Employee', 'Check In', 'Check Out', 'Total Hours', 'Location', 'Status'],
            data: attendance.map((record) => [
              record.employeeName,
              record.checkIn != null ? _formatTime(record.checkIn!) : '-',
              record.checkOut != null ? _formatTime(record.checkOut!) : '-',
              record.totalHours.toStringAsFixed(1),
              record.location.displayName,
              record.isActive ? 'Working' : 'Completed',
            ]).toList(),
          ),
        ],
      ),
    );
  }

  static pw.TableRow _buildTableRow(String label, String value) {
    return pw.TableRow(
      children: [
        pw.Padding(
          padding: const pw.EdgeInsets.all(8),
          child: pw.Text(
            label,
            style: pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold),
          ),
        ),
        pw.Padding(
          padding: const pw.EdgeInsets.all(8),
          child: pw.Text(
            value,
            style: const pw.TextStyle(fontSize: 10),
          ),
        ),
      ],
    );
  }

  static String _formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
  }

  static String _formatTime(DateTime time) {
    return '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';
  }
}