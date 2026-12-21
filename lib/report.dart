import 'dart:io';
import 'package:pdf/widgets.dart' as pw;
import 'package:pdf/pdf.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'classifier.dart';
import 'disease_info.dart';

String _pct(double v) => '${(v * 100).toStringAsFixed(1)}%';

/// Builds a PDF report (photo, top result, confidence for ALL classes, warnings)
/// and opens the share sheet so it can be saved or sent.
Future<void> shareReport({required File photo, required Prediction pred, String? loc}) async {
  final r = pred.ranked;
  final top = r.first;
  final info = infoFor(top.key);
  final now = DateTime.now();
  final stamp = now.toString().substring(0, 16);
  final doc = pw.Document();
  final image = pw.MemoryImage(await photo.readAsBytes());

  doc.addPage(pw.MultiPage(
    pageFormat: PdfPageFormat.a4,
    margin: const pw.EdgeInsets.all(32),
    build: (ctx) => [
      pw.Text('CatoCare Screening Report', style: pw.TextStyle(fontSize: 24, fontWeight: pw.FontWeight.bold)),
      pw.Text('Generated: $stamp', style: const pw.TextStyle(fontSize: 10)),
      pw.SizedBox(height: 14),
      pw.Center(child: pw.Container(height: 230, child: pw.Image(image, fit: pw.BoxFit.contain))),
      pw.SizedBox(height: 14),
      pw.Text('Most likely: ${top.key} (${_pct(top.value)})', style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold)),
      if (loc != null) pw.Text('Body location marked by user: $loc (hint only)'),
      pw.SizedBox(height: 10),
      pw.Text('Confidence score for all classes', style: pw.TextStyle(fontSize: 13, fontWeight: pw.FontWeight.bold)),
      pw.SizedBox(height: 4),
      pw.Table(
        border: pw.TableBorder.all(color: PdfColors.grey600),
        columnWidths: {0: const pw.FlexColumnWidth(3), 1: const pw.FlexColumnWidth(1.5)},
        children: [
          pw.TableRow(
            decoration: const pw.BoxDecoration(color: PdfColors.grey300),
            children: [
              pw.Padding(padding: const pw.EdgeInsets.all(6), child: pw.Text('Class', style: pw.TextStyle(fontWeight: pw.FontWeight.bold))),
              pw.Padding(padding: const pw.EdgeInsets.all(6), child: pw.Text('Confidence', style: pw.TextStyle(fontWeight: pw.FontWeight.bold))),
            ],
          ),
          for (final e in r)
            pw.TableRow(children: [
              pw.Padding(padding: const pw.EdgeInsets.all(6), child: pw.Text(e.key)),
              pw.Padding(padding: const pw.EdgeInsets.all(6), child: pw.Text(_pct(e.value))),
            ]),
        ],
      ),
      if (pred.warnings.isNotEmpty) ...[
        pw.SizedBox(height: 10),
        pw.Text('Warnings', style: pw.TextStyle(fontSize: 13, fontWeight: pw.FontWeight.bold)),
        for (final w in pred.warnings) pw.Bullet(text: w),
      ],
      if (info != null) ...[
        pw.SizedBox(height: 10),
        pw.Text('About ${info.name}', style: pw.TextStyle(fontSize: 13, fontWeight: pw.FontWeight.bold)),
        pw.Text(info.about),
        pw.SizedBox(height: 4),
        pw.Text('What to do: ${info.advice}'),
      ],
      pw.SizedBox(height: 16),
      pw.Text(
        'Disclaimer: CatoCare is a decision-support tool based on a YOLOv8n-cls image classifier. '
        'It is not a diagnosis. Please consult a veterinarian for diagnosis and treatment.',
        style: const pw.TextStyle(fontSize: 9),
      ),
    ],
  ));

  final dir = await getTemporaryDirectory();
  final name = 'catocare_report_${now.millisecondsSinceEpoch}.pdf';
  final file = File('${dir.path}/$name');
  await file.writeAsBytes(await doc.save());
  await Share.shareXFiles([XFile(file.path, mimeType: 'application/pdf')], text: 'CatoCare screening report');
}
