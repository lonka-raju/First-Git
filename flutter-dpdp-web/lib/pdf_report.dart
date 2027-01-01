import 'package:flutter/services.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import 'models.dart';
import 'store.dart';
import 'theme.dart';

Future<List<int>> buildScorecardPdf(AppStore store, Business business) async {
  final regular = pw.Font.ttf(await rootBundle.load('assets/fonts/NotoSans-Regular.ttf'));
  final bold = pw.Font.ttf(await rootBundle.load('assets/fonts/NotoSans-Bold.ttf'));
  final hindi = pw.Font.ttf(await rootBundle.load('assets/fonts/NotoSansDevanagari-Regular.ttf'));
  final consents = store.consentsFor(business.id);
  final reqs = store.requestsFor(business.id);
  final open = reqs.where((r) => r.isOpen).length;
  final closed = reqs.where((r) => !r.isOpen).length;
  final overdue = reqs.where((r) => r.isOpen && r.dueAt.isBefore(DateTime.now())).length;
  final score = store.scoreFor(business);
  final doc = pw.Document();
  doc.addPage(
    pw.MultiPage(
      pageTheme: pw.PageTheme(
        margin: const pw.EdgeInsets.all(36),
        theme: pw.ThemeData.withFont(base: regular, bold: bold),
      ),
      build: (context) => [
        pw.Text('DPDP compliance scorecard', style: pw.TextStyle(font: bold, fontSize: 22)),
        pw.SizedBox(height: 6),
        pw.Text(business.name, style: pw.TextStyle(font: bold, fontSize: 16)),
        pw.Text('Generated ${formatWhen(DateTime.now())}'),
        pw.SizedBox(height: 12),
        pw.Text('Score: $score / 100', style: pw.TextStyle(font: bold, fontSize: 18)),
        pw.SizedBox(height: 12),
        _row('Privacy notice published', business.noticePublished ? 'Yes' : 'No'),
        _row('Notice languages', business.languages.contains('hi') ? 'English and Hindi' : 'English'),
        _row('Widget snippet copied', business.widgetCopied ? 'Yes' : 'No'),
        _row('Widget detected on a page', store.widgetDetected(business) ? 'Yes' : 'Not yet'),
        _row('Consent records in the vault', '${consents.length}'),
        _row('Open requests', '$open'),
        _row('Closed requests', '$closed'),
        _row('Overdue open requests', '$overdue'),
        _row('Breach checklist', '${business.breachDoneCount} / ${business.breachChecklist.length}'),
        _row('Open incidents', '${business.incidents.where((i) => !i.closed).length}'),
        pw.SizedBox(height: 16),
        pw.Text('Hindi notice title', style: pw.TextStyle(font: bold)),
        pw.Text(
          business.publishedNotice?.hindi.split('\n').first ?? 'सूचना अभी प्रकाशित नहीं है।',
          style: pw.TextStyle(font: hindi, fontSize: 12),
        ),
        pw.SizedBox(height: 16),
        pw.Text(
          'This scorecard is a working summary for a client or auditor. It is not legal advice.',
          style: const pw.TextStyle(fontSize: 10, color: PdfColors.grey700),
        ),
      ],
    ),
  );
  return doc.save();
}

pw.Widget _row(String label, String value) {
  return pw.Padding(
    padding: const pw.EdgeInsets.symmetric(vertical: 3),
    child: pw.Row(
      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
      children: [pw.Text(label), pw.Text(value)],
    ),
  );
}
