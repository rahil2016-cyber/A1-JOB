import 'dart:convert';
import 'dart:typed_data';

import 'package:http/http.dart' as http;
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../models/json_resume.dart';
import '../screens/job_seeker/priority_resume_four_pdf.dart';
import '../screens/job_seeker/priority_resume_one_pdf.dart';
import '../screens/job_seeker/priority_resume_three_pdf.dart';
import '../screens/job_seeker/priority_resume_two_pdf.dart';
import '../utils/media_url.dart';

Future<Uint8List?> _loadResumeImageBytes(String raw) async {
  final t = raw.trim();
  if (t.isEmpty) return null;
  if (t.startsWith('data:image')) {
    final i = t.indexOf(',');
    if (i < 0 || i >= t.length - 1) return null;
    try {
      return base64Decode(t.substring(i + 1));
    } catch (_) {
      return null;
    }
  }
  final url = MediaUrl.resolve(t);
  if (url == null) return null;
  try {
    final res = await http.get(Uri.parse(url));
    if (res.statusCode == 200 && res.bodyBytes.isNotEmpty) {
      return res.bodyBytes;
    }
  } catch (_) {}
  return null;
}

/// Builds a PDF for Priority templates (14, 15, 17, 18). Other ids use layout 14.
Future<Uint8List> exportResumePdfForTemplate(JsonResume r, int templateId) async {
  final pdf = pw.Document();
  pw.ImageProvider? headerPhoto;
  final imgBytes = await _loadResumeImageBytes(r.basics.image);
  if (imgBytes != null && imgBytes.isNotEmpty) {
    try {
      headerPhoto = pw.MemoryImage(imgBytes);
    } catch (_) {}
  }

  if (templateId == 15) {
    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(26),
        build: (ctx) => buildPriorityResumeTwoPdf(r, headerPhoto: headerPhoto),
      ),
    );
  } else if (templateId == 17) {
    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(26),
        build: (ctx) => buildPriorityResumeThreePdf(r, headerPhoto: headerPhoto),
      ),
    );
  } else if (templateId == 18) {
    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: pw.EdgeInsets.zero,
        build: (ctx) => buildPriorityResumeFourPdf(r, headerPhoto: headerPhoto),
      ),
    );
  } else {
    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: pw.EdgeInsets.zero,
        build: (ctx) => buildPriorityResumeOnePdfBlocks(r, headerPhoto: headerPhoto),
      ),
    );
  }

  return Uint8List.fromList(await pdf.save());
}
