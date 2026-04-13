import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../../models/json_resume.dart';
import '../../utils/resume_pdf_text.dart';

/// Template ID 15: Golden Minimalist
/// Square photo, large name with yellow line, black headers, accent bars for languages.
List<pw.Widget> buildPriorityResumeTwoPdf(
  JsonResume r, {
  pw.ImageProvider? headerPhoto,
}) {
  const black = PdfColors.black;
  final yellow = PdfColor.fromHex('#FFD700'); // Vibrant Yellow/Gold
  const grey = PdfColors.grey700;

  const titleStyle = pw.TextStyle(
    fontSize: 11,
    fontWeight: pw.FontWeight.bold,
    color: black,
  );
  const bodyStyle = pw.TextStyle(
    fontSize: 9.5,
    height: 1.4,
    color: black,
  );
  const sideStyle = pw.TextStyle(
    fontSize: 9,
    height: 1.35,
    color: black,
  );

  pw.Widget leftSectionHeader(String title) => pw.Padding(
        padding: const pw.EdgeInsets.only(top: 20, bottom: 8),
        child: pw.Text(title.toUpperCase(), style: titleStyle),
      );

  pw.Widget rightSectionHeader(String title) => pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.SizedBox(height: 22),
          pw.Text(title.toUpperCase(), style: titleStyle),
          pw.SizedBox(height: 10),
        ],
      );

  pw.Widget languageBar(String level) {
    int bars = 1;
    final l = level.toLowerCase();
    if (l.contains('advanced') || l.contains('expert') || l.contains('native')) {
      bars = 5;
    } else if (l.contains('proficient') || l.contains('fluent')) {
      bars = 4;
    } else if (l.contains('intermediate') || l.contains('good')) {
      bars = 3;
    } else if (l.contains('basic')) {
      bars = 2;
    }

    return pw.Row(
      children: List.generate(5, (index) {
        return pw.Container(
          width: 25,
          height: 4,
          margin: const pw.EdgeInsets.only(right: 2),
          decoration: pw.BoxDecoration(
            color: index < bars ? yellow : PdfColors.grey200,
          ),
        );
      }),
    );
  }

  // --- Left Column Items ---
  final leftContent = <pw.Widget>[
    if (headerPhoto != null)
      pw.Container(
        width: 100,
        height: 100,
        color: PdfColors.grey200,
        child: pw.Image(headerPhoto, fit: pw.BoxFit.cover),
      ),
    leftSectionHeader('CONTACT'),
    pw.Text(pdfSafe(r.basics.location.city), style: sideStyle),
    pw.Text(
      r.basics.phone.isNotEmpty ? 'Mobile: ${pdfSafe(r.basics.phone)}' : '',
      style: sideStyle.copyWith(fontWeight: pw.FontWeight.bold),
    ),
    pw.Text(pdfSafe(r.basics.email), style: sideStyle),
    if (r.skills.isNotEmpty) ...[
      leftSectionHeader('SKILLS'),
      ...r.skills.take(12).map((s) => pw.Padding(
            padding: const pw.EdgeInsets.only(bottom: 4),
            child: pw.Row(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Padding(
                  padding: const pw.EdgeInsets.only(top: 4, right: 6),
                  child: pw.Container(width: 2, height: 2, decoration: const pw.BoxDecoration(color: black, shape: pw.BoxShape.circle)),
                ),
                pw.Expanded(child: pw.Text(pdfSafe(s.name), style: sideStyle)),
              ],
            ),
          )),
    ],
    if (r.education.isNotEmpty) ...[
      leftSectionHeader('EDUCATION'),
      ...r.education.take(2).map((e) => pw.Padding(
            padding: const pw.EdgeInsets.only(bottom: 10),
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text(pdfSafe(e.endDate), style: sideStyle),
                pw.Text(pdfSafe(e.area), style: sideStyle.copyWith(fontWeight: pw.FontWeight.bold)),
                pw.Text(pdfSafe(e.institution), style: sideStyle),
              ],
            ),
          )),
    ],
    if (r.languages.isNotEmpty) ...[
      leftSectionHeader('LANGUAGES'),
      ...r.languages.take(3).map((l) => pw.Padding(
            padding: const pw.EdgeInsets.only(bottom: 8),
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Text(pdfSafe(l.language), style: sideStyle.copyWith(fontWeight: pw.FontWeight.bold)),
                    pw.Text(pdfSafe(l.fluency), style: sideStyle.copyWith(fontSize: 8)),
                  ],
                ),
                pw.SizedBox(height: 4),
                languageBar(l.fluency),
                pw.Text(pdfSafe(l.fluency), style: sideStyle.copyWith(fontSize: 7, color: grey)),
              ],
            ),
          )),
    ],
  ];

  // --- Right Column Items ---
  final rightContent = <pw.Widget>[
    pw.Row(
      children: [
        pw.Expanded(
          child: pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text(
                r.basics.name.toUpperCase(),
                style: pw.TextStyle(
                  fontSize: 26,
                  fontWeight: pw.FontWeight.bold,
                  letterSpacing: 1.2,
                ),
              ),
              pw.SizedBox(height: 6),
              pw.Container(
                width: 45,
                height: 5,
                color: yellow,
              ),
            ],
          ),
        ),
      ],
    ),
    if (r.basics.summary.isNotEmpty) ...[
      rightSectionHeader('PROFESSIONAL SUMMARY'),
      pw.Text(pdfSafe(r.basics.summary), style: bodyStyle, textAlign: pw.TextAlign.justify),
    ],
    if (r.work.isNotEmpty) ...[
      rightSectionHeader('WORK HISTORY'),
      ...r.work.map((w) => pw.Padding(
            padding: const pw.EdgeInsets.only(bottom: 16),
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text(
                  '${pdfSafe(w.startDate)} - ${pdfSafe(w.endDate)}',
                  style: bodyStyle,
                ),
                pw.RichText(
                  text: pw.TextSpan(
                    children: [
                      pw.TextSpan(text: pdfSafe(w.position), style: bodyStyle.copyWith(fontWeight: pw.FontWeight.bold)),
                      pw.TextSpan(text: ', ${pdfSafe(w.name)}', style: bodyStyle.copyWith(fontWeight: pw.FontWeight.bold, fontStyle: pw.FontStyle.italic)),
                      if (r.basics.location.city.isNotEmpty)
                        pw.TextSpan(text: ', ${pdfSafe(r.basics.location.city)}', style: bodyStyle),
                    ],
                  ),
                ),
                pw.SizedBox(height: 6),
                if (w.summary.isNotEmpty)
                  pw.Row(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Padding(
                        padding: const pw.EdgeInsets.only(top: 5, right: 6),
                        child: pw.Container(width: 2, height: 2, decoration: const pw.BoxDecoration(color: black, shape: pw.BoxShape.circle)),
                      ),
                      pw.Expanded(child: pw.Text(pdfSafe(w.summary), style: bodyStyle)),
                    ],
                  ),
                ...w.highlights.map((h) => pw.Row(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        pw.Padding(
                          padding: const pw.EdgeInsets.only(top: 5, right: 6),
                          child: pw.Container(width: 2, height: 2, decoration: const pw.BoxDecoration(color: black, shape: pw.BoxShape.circle)),
                        ),
                        pw.Expanded(child: pw.Text(pdfSafe(h), style: bodyStyle)),
                      ],
                    )),
              ],
            ),
          )),
    ],
    if (r.publications.isNotEmpty) ...[
      rightSectionHeader('PROJECTS'),
      ...r.publications.map((p) => pw.Padding(
            padding: const pw.EdgeInsets.only(bottom: 12),
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text(pdfSafe(p.name), style: bodyStyle.copyWith(fontWeight: pw.FontWeight.bold)),
                pw.Text(pdfSafe(p.releaseDate), style: bodyStyle.copyWith(fontSize: 8, color: grey)),
                pw.Text(pdfSafe(p.summary), style: bodyStyle),
              ],
            ),
          )),
    ],
  ];

  return [
    pw.Partitions(
      children: [
        pw.Partition(
          width: 170,
          child: pw.Padding(
            padding: const pw.EdgeInsets.only(right: 20),
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: leftContent,
            ),
          ),
        ),
        pw.Partition(
          width: 1,
          child: pw.Container(
            height: 1000, // Sufficient for long resumes
            color: PdfColors.black,
          ),
        ),
        pw.Partition(
          child: pw.Padding(
            padding: const pw.EdgeInsets.only(left: 20),
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: rightContent,
            ),
          ),
        ),
      ],
    ),
  ];
}
