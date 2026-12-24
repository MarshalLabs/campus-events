import 'package:flutter/services.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../../../core/config/brand.dart';
import '../../../core/format/dates.dart';
import '../../events/domain/event.dart';
import '../domain/organizer.dart';

/// The attendance list for the club, in Arabic, with the students who came.
/// It helps fill in the paper list; it does not replace it.
Future<Uint8List> buildAttendancePdf(Event e, List<Attendee> rows) async {
  final font = pw.Font.ttf(await rootBundle.load('assets/fonts/IBMPlexSansArabic-Regular.ttf'));
  final bold = pw.Font.ttf(await rootBundle.load('assets/fonts/IBMPlexSansArabic-SemiBold.ttf'));
  const d = Dates('ar');
  final came = rows.where((r) => r.checkedInAt != null).toList();
  final doc = pw.Document(theme: pw.ThemeData.withFont(base: font, bold: bold));
  pw.Widget cell(String t, {bool head = false, bool ltr = false}) => pw.Padding(
      padding: const pw.EdgeInsets.all(5),
      child: pw.Text(t, textDirection: ltr ? pw.TextDirection.ltr : pw.TextDirection.rtl, textAlign: pw.TextAlign.right, style: pw.TextStyle(fontSize: 10, fontWeight: head ? pw.FontWeight.bold : null)));
  doc.addPage(pw.MultiPage(
    pageFormat: PdfPageFormat.a4, textDirection: pw.TextDirection.rtl, margin: const pw.EdgeInsets.all(36),
    footer: (c) => pw.Text('${c.pageNumber} / ${c.pagesCount}', textDirection: pw.TextDirection.ltr, style: const pw.TextStyle(fontSize: 9)),
    build: (_) => [
      pw.Text(Brand.universityAr, style: const pw.TextStyle(fontSize: 11)),
      pw.Text('كشف الحضور', style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold)),
      pw.SizedBox(height: 8),
      for (final line in ['النشاط: ${e.titleAr}', 'النادي: ${e.club.nameAr}', if (e.faculty != null) 'الكلية: ${e.faculty!.nameAr}', 'التاريخ: ${d.fullDate(e.startsAt)}', 'عدد الحضور: ${came.length}'])
        pw.Text(line, style: const pw.TextStyle(fontSize: 11)),
      pw.SizedBox(height: 12),
      pw.Table(
        border: pw.TableBorder.all(width: .5),
        // The first column is on the left, so the order is reversed for Arabic.
        columnWidths: const {0: pw.FlexColumnWidth(2), 1: pw.FlexColumnWidth(2), 2: pw.FlexColumnWidth(4), 3: pw.FixedColumnWidth(34)},
        children: [
          pw.TableRow(repeat: true, children: [cell('وقت الحضور', head: true), cell('الرقم الجامعي', head: true), cell('الاسم', head: true), cell('م', head: true)]),
          for (final (i, r) in came.indexed) pw.TableRow(children: [cell(d.time(r.checkedInAt!)), cell(r.studentNumber, ltr: true), cell(r.name), cell('${i + 1}', ltr: true)]),
        ],
      ),
      pw.SizedBox(height: 12),
      pw.Text('سجّل التطبيق هذه البيانات للمساعدة في تعبئة الكشف الورقي، ولا تُعد كشفاً رسمياً.', style: const pw.TextStyle(fontSize: 9)),
    ],
  ));
  return doc.save();
}
