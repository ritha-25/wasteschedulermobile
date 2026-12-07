import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

Future<void> sharePdf(String fileName, String title, List<String> lines) async {
  final doc = pw.Document();
  doc.addPage(
    pw.Page(
      build: (_) => pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(title, style: pw.TextStyle(fontSize: 22, fontWeight: pw.FontWeight.bold)),
          pw.SizedBox(height: 16),
          for (final line in lines)
            pw.Padding(
              padding: const pw.EdgeInsets.only(bottom: 6),
              child: pw.Text(line, style: const pw.TextStyle(fontSize: 13)),
            ),
        ],
      ),
    ),
  );
  await Printing.sharePdf(bytes: await doc.save(), filename: fileName);
}
