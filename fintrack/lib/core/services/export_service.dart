// FinTrack - Export Service (Excel & PDF)
import 'dart:io';
import 'package:excel/excel.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:intl/intl.dart';
import '../services/local_database.dart';

// ============================================
// Excel Export
// ============================================

class ExcelExportService {
  /// Export transactions to Excel file
  static Future<String> exportTransactions(
    List<LocalTransaction> transactions, {
    String? title,
    List<LocalAccount>? accounts,
  }) async {
    final excel = Excel.createExcel();
    final sheetName = 'المعاملات';

    // Rename default sheet
    excel.rename('Sheet1', sheetName);
    final sheet = excel[sheetName];

    // Header style
    final headerStyle = CellStyle(
      bold: true,
      fontColorHex: '#FFFFFF',
      horizontalAlign: HorizontalAlign.Center,
      backgroundColorHex: '#1976D2',
    );

    // Headers
    final headers = [
      'التاريخ',
      'الوقت',
      'النوع',
      'المبلغ (ج.م)',
      'الوصف',
      'المزود',
      'المرجع',
      'المصدر',
      'الحالة',
    ];

    for (int i = 0; i < headers.length; i++) {
      sheet.cell(CellIndex.indexByColumnRow(columnIndex: i, rowIndex: 0)).value =
          TextCellValue(headers[i]);
      sheet.cell(CellIndex.indexByColumnRow(columnIndex: i, rowIndex: 0)).cellStyle =
          headerStyle;
    }

    // Data rows
    for (int i = 0; i < transactions.length; i++) {
      final tx = transactions[i];
      final row = i + 1;

      sheet.cell(CellIndex.indexByColumnRow(columnIndex: 0, rowIndex: row)).value =
          TextCellValue(DateFormat('yyyy/MM/dd').format(tx.transactionDate));
      sheet.cell(CellIndex.indexByColumnRow(columnIndex: 1, rowIndex: row)).value =
          TextCellValue(DateFormat('HH:mm').format(tx.transactionDate));
      sheet.cell(CellIndex.indexByColumnRow(columnIndex: 2, rowIndex: row)).value =
          TextCellValue(_getTypeAr(tx.type));
      sheet.cell(CellIndex.indexByColumnRow(columnIndex: 3, rowIndex: row)).value =
          NumericCellValue(tx.amount);
      sheet.cell(CellIndex.indexByColumnRow(columnIndex: 4, rowIndex: row)).value =
          TextCellValue(tx.description ?? '');
      sheet.cell(CellIndex.indexByColumnRow(columnIndex: 5, rowIndex: row)).value =
          TextCellValue(tx.providerId ?? '');
      sheet.cell(CellIndex.indexByColumnRow(columnIndex: 6, rowIndex: row)).value =
          TextCellValue(tx.referenceNumber ?? '');
      sheet.cell(CellIndex.indexByColumnRow(columnIndex: 7, rowIndex: row)).value =
          TextCellValue(_getSourceAr(tx.source));
      sheet.cell(CellIndex.indexByColumnRow(columnIndex: 8, rowIndex: row)).value =
          TextCellValue(_getStatusAr(tx.status));
    }

    // Summary sheet
    if (accounts != null && accounts.isNotEmpty) {
      final accountsSheet = excel['الحسابات'];
      accountsSheet.cell(CellIndex.indexByColumnRow(columnIndex: 0, rowIndex: 0)).value =
          const TextCellValue('اسم الحساب');
      accountsSheet.cell(CellIndex.indexByColumnRow(columnIndex: 1, rowIndex: 0)).value =
          const TextCellValue('النوع');
      accountsSheet.cell(CellIndex.indexByColumnRow(columnIndex: 2, rowIndex: 0)).value =
          const TextCellValue('المزود');
      accountsSheet.cell(CellIndex.indexByColumnRow(columnIndex: 3, rowIndex: 0)).value =
          const TextCellValue('الرصيد');

      for (int i = 0; i < accounts.length; i++) {
        final acc = accounts[i];
        final row = i + 1;
        accountsSheet
            .cell(CellIndex.indexByColumnRow(columnIndex: 0, rowIndex: row))
            .value = TextCellValue(acc.accountName);
        accountsSheet
            .cell(CellIndex.indexByColumnRow(columnIndex: 1, rowIndex: row))
            .value = TextCellValue(acc.accountType);
        accountsSheet
            .cell(CellIndex.indexByColumnRow(columnIndex: 2, rowIndex: row))
            .value = TextCellValue(acc.providerId);
        accountsSheet
            .cell(CellIndex.indexByColumnRow(columnIndex: 3, rowIndex: row))
            .value = NumericCellValue(acc.currentBalance);
      }
    }

    // Save file
    final bytes = excel.encode();
    final dir = await getApplicationDocumentsDirectory();
    final timestamp = DateFormat('yyyyMMdd_HHmmss').format(DateTime.now());
    final filePath = '${dir.path}/FinTrack_Report_$timestamp.xlsx';
    final file = File(filePath);
    await file.writeAsBytes(bytes!);

    return filePath;
  }

  /// Share Excel file
  static Future<void> shareFile(String filePath) async {
    await Share.shareXFiles([XFile(filePath)], text: 'تقرير FinTrack');
  }

  static String _getTypeAr(String type) {
    switch (type) {
      case 'credit':
        return 'وارد';
      case 'debit':
        return 'صادر';
      case 'transfer':
        return 'تحويل';
      default:
        return type;
    }
  }

  static String _getSourceAr(String source) {
    switch (source) {
      case 'notification':
        return 'إشعار';
      case 'sms':
        return 'رسالة نصية';
      case 'manual':
        return 'إدخال يدوي';
      default:
        return source;
    }
  }

  static String _getStatusAr(String status) {
    switch (status) {
      case 'pending':
        return 'قيد الانتظار';
      case 'confirmed':
        return 'مؤكد';
      case 'rejected':
        return 'مرفوض';
      default:
        return status;
    }
  }
}

// ============================================
// PDF Export
// ============================================

class PDFExportService {
  /// Export transactions to PDF
  static Future<String> exportTransactionsPDF(
    List<LocalTransaction> transactions, {
    String title = 'تقرير المعاملات',
    double? totalCredits,
    double? totalDebits,
  }) async {
    final pdf = pw.Document();

    // Calculate totals if not provided
    final credits = totalCredits ??
        transactions
            .where((t) => t.type == 'credit')
            .fold(0.0, (sum, t) => sum + t.amount);
    final debits = totalDebits ??
        transactions
            .where((t) => t.type == 'debit')
            .fold(0.0, (sum, t) => sum + t.amount);

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        build: (context) => [
          // Header
          pw.Header(
            level: 0,
            text: title,
          ),

          // Date
          pw.Paragraph(
            text: 'تاريخ التقرير: ${DateFormat('yyyy/MM/dd').format(DateTime.now())}',
          ),

          pw.SizedBox(height: 20),

          // Summary
          pw.Container(
            padding: const pw.EdgeInsets.all(16),
            decoration: pw.BoxDecoration(
              border: pw.Border.all(),
              borderRadius: const pw.BorderRadius.all(pw.Radius.circular(8)),
            ),
            child: pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceAround,
              children: [
                _summaryBox('إجمالي الوارد', credits.toStringAsFixed(2), PdfColors.green),
                _summaryBox('إجمالي الصادر', debits.toStringAsFixed(2), PdfColors.red),
                _summaryBox('الصافي', (credits - debits).toStringAsFixed(2), PdfColors.blue),
              ],
            ),
          ),

          pw.SizedBox(height: 20),

          // Transactions Table
          pw.TableHelper.fromTextArray(
            headerDirection: TextDirection.rtl,
            cellDirection: TextDirection.rtl,
            headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold, color: PdfColors.white),
            headerDecoration: const pw.BoxDecoration(color: PdfColors.blue800),
            cellStyle: const pw.TextStyle(fontSize: 10),
            cellAlignment: pw.Alignment.centerRight,
            headers: ['الحالة', 'المصدر', 'المرجع', 'الوصف', 'المبلغ', 'النوع', 'التاريخ'],
            data: transactions.map((tx) {
              return [
                _getStatusAr(tx.status),
                _getSourceAr(tx.source),
                tx.referenceNumber ?? '-',
                tx.description ?? '-',
                '${tx.amount.toStringAsFixed(2)} ج.م',
                _getTypeAr(tx.type),
                DateFormat('yyyy/MM/dd').format(tx.transactionDate),
              ];
            }).toList(),
          ),

          pw.SizedBox(height: 20),

          // Footer
          pw.Footer(
            leading: pw.Text(
              'FinTrack - تم الإنشاء تلقائياً',
              style: const pw.TextStyle(fontSize: 8, color: PdfColors.grey),
            ),
            trailing: pw.Text(
              'صفحة ${context.pageNumber} من ${context.pagesCount}',
              style: const pw.TextStyle(fontSize: 8),
            ),
          ),
        ],
      ),
    );

    // Save file
    final dir = await getApplicationDocumentsDirectory();
    final timestamp = DateFormat('yyyyMMdd_HHmmss').format(DateTime.now());
    final filePath = '${dir.path}/FinTrack_Report_$timestamp.pdf';
    final file = File(filePath);
    await file.writeAsBytes(await pdf.save());

    return filePath;
  }

  static pw.Widget _summaryBox(String label, String value, PdfColor color) {
    return pw.Column(
      children: [
        pw.Text(label, style: const pw.TextStyle(fontSize: 10)),
        pw.SizedBox(height: 4),
        pw.Text(
          '$value ج.م',
          style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold, color: color),
        ),
      ],
    );
  }

  static String _getTypeAr(String type) {
    switch (type) {
      case 'credit': return 'وارد';
      case 'debit': return 'صادر';
      case 'transfer': return 'تحويل';
      default: return type;
    }
  }

  static String _getSourceAr(String source) {
    switch (source) {
      case 'notification': return 'إشعار';
      case 'sms': return 'رسالة';
      case 'manual': return 'يدوي';
      default: return source;
    }
  }

  static String _getStatusAr(String status) {
    switch (status) {
      case 'pending': return 'انتظار';
      case 'confirmed': return 'مؤكد';
      case 'rejected': return 'مرفوض';
      default: return status;
    }
  }
}

// ============================================
// Manager Report Export
// ============================================

class ManagerReportService {
  /// Export consolidated report for all managed users
  static Future<String> exportManagerReport({
    required Map<String, List<LocalTransaction>> userTransactions,
    required Map<String, String> userNames,
    required Map<String, List<LocalAccount>> userAccounts,
  }) async {
    final pdf = pw.Document();

    // Cover page
    pdf.addPage(
      pw.Page(
        build: (context) => pw.Center(
          child: pw.Column(
            mainAxisAlignment: pw.MainAxisAlignment.center,
            children: [
              pw.Text('FinTrack', style: pw.TextStyle(fontSize: 48, fontWeight: pw.FontWeight.bold)),
              pw.SizedBox(height: 20),
              pw.Text('تقرير المدير الشامل', style: const pw.TextStyle(fontSize: 24)),
              pw.SizedBox(height: 10),
              pw.Text(DateFormat('yyyy/MM/dd').format(DateTime.now())),
              pw.SizedBox(height: 40),
              pw.Text('عدد المستخدمين: ${userTransactions.length}'),
              pw.Text('إجمالي المعاملات: ${userTransactions.values.fold(0, (sum, list) => sum + list.length)}'),
            ],
          ),
        ),
      ),
    );

    // Per-user reports
    for (final entry in userTransactions.entries) {
      final userId = entry.key;
      final transactions = entry.value;
      final userName = userNames[userId] ?? 'مستخدم';

      final credits = transactions
          .where((t) => t.type == 'credit')
          .fold(0.0, (sum, t) => sum + t.amount);
      final debits = transactions
          .where((t) => t.type == 'debit')
          .fold(0.0, (sum, t) => sum + t.amount);

      pdf.addPage(
        pw.MultiPage(
          build: (context) => [
            pw.Header(level: 1, text: 'تقرير: $userName'),
            pw.Paragraph(text: 'عدد المعاملات: ${transactions.length}'),
            pw.Paragraph(text: 'الوارد: ${credits.toStringAsFixed(2)} ج.م'),
            pw.Paragraph(text: 'الصادر: ${debits.toStringAsFixed(2)} ج.م'),
            pw.SizedBox(height: 16),
            pw.TableHelper.fromTextArray(
              headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold, color: PdfColors.white),
              headerDecoration: const pw.BoxDecoration(color: PdfColors.blue800),
              headerDirection: TextDirection.rtl,
              cellDirection: TextDirection.rtl,
              cellStyle: const pw.TextStyle(fontSize: 9),
              headers: ['المبلغ', 'النوع', 'الوصف', 'التاريخ'],
              data: transactions.take(50).map((tx) => [
                '${tx.amount.toStringAsFixed(2)} ج.م',
                tx.type == 'credit' ? 'وارد' : 'صادر',
                tx.description ?? '-',
                DateFormat('MM/dd').format(tx.transactionDate),
              ]).toList(),
            ),
          ],
        ),
      );
    }

    final dir = await getApplicationDocumentsDirectory();
    final timestamp = DateFormat('yyyyMMdd_HHmmss').format(DateTime.now());
    final filePath = '${dir.path}/Manager_Report_$timestamp.pdf';
    final file = File(filePath);
    await file.writeAsBytes(await pdf.save());

    return filePath;
  }
}
