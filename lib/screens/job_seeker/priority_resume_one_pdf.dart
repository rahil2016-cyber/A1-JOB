import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../../models/json_resume.dart';
import '../../utils/resume_pdf_text.dart';

/// Priority Resume (template 14) PDF blocks — shared with [ResumeBuilderScreen] export.
List<pw.Widget> buildPriorityResumeOnePdfBlocks(
  JsonResume r, {
  pw.ImageProvider? headerPhoto,
}) {
  final teal = PdfColor(19 / 255, 106 / 255, 138 / 255);
  const white = PdfColors.white;
  const sidePad = 20.0;

  String priRange(String a, String b) {
    if (a.isEmpty && b.isEmpty) return '';
    if (a.isEmpty) return pdfSafe(b);
    if (b.isEmpty) return pdfSafe(a);
    return '${pdfSafe(a)} - ${pdfSafe(b)}';
  }

  pw.Widget padX(pw.Widget child) =>
      pw.Padding(padding: const pw.EdgeInsets.symmetric(horizontal: sidePad), child: child);

  pw.Widget circ(String glyph) => pw.Container(
        width: 18,
        height: 18,
        decoration: pw.BoxDecoration(color: teal, shape: pw.BoxShape.circle),
        alignment: pw.Alignment.center,
        child: pw.Text(
          glyph,
          style: pw.TextStyle(
            color: white,
            fontSize: 9,
            fontWeight: pw.FontWeight.bold,
          ),
        ),
      );

  pw.Widget sectionRow(String title, String glyph) => pw.Row(
        crossAxisAlignment: pw.CrossAxisAlignment.center,
        children: [
          circ(glyph),
          pw.SizedBox(width: 8),
          pw.Text(
            title.toUpperCase(),
            style: pw.TextStyle(
              color: teal,
              fontSize: 11,
              fontWeight: pw.FontWeight.bold,
              letterSpacing: 0.3,
            ),
          ),
          pw.SizedBox(width: 8),
          pw.Expanded(child: pw.Container(height: 1.2, color: teal)),
        ],
      );

  pw.Widget workBandHeader() => pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.stretch,
        children: [
          pw.Container(height: 1.2, color: teal),
          pw.SizedBox(height: 8),
          sectionRow('Work experience', 'W'),
          pw.SizedBox(height: 8),
          pw.Container(height: 1.2, color: teal),
        ],
      );

  pw.Widget kv(String k, String v) {
    if (v.trim().isEmpty) return pw.SizedBox();
    final vv = pdfSafe(v.trim());
    return pw.Padding(
      padding: const pw.EdgeInsets.only(bottom: 5),
      child: pw.Row(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.SizedBox(
            width: 120,
            child: pw.Text(
              k,
              style: pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold),
            ),
          ),
          pw.Expanded(
            child: pw.Text(
              vv,
              style: const pw.TextStyle(fontSize: 10, height: 1.35),
            ),
          ),
        ],
      ),
    );
  }

  final displayName = pdfSafe(
    r.basics.name.trim().isEmpty ? 'Your name' : r.basics.name.trim(),
  );

  final out = <pw.Widget>[
    pw.Container(
      width: double.infinity,
      color: teal,
      padding: const pw.EdgeInsets.fromLTRB(sidePad, 18, sidePad, 18),
      child: pw.Row(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          if (headerPhoto != null) ...[
            pw.Container(
              width: 56,
              height: 56,
              decoration: pw.BoxDecoration(
                shape: pw.BoxShape.circle,
                border: pw.Border.all(color: white, width: 2),
              ),
              child: pw.ClipOval(
                child: pw.Image(
                  headerPhoto,
                  width: 56,
                  height: 56,
                  fit: pw.BoxFit.cover,
                ),
              ),
            ),
            pw.SizedBox(width: 14),
          ],
          pw.Expanded(
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text(
                  displayName,
                  style: pw.TextStyle(
                    color: white,
                    fontSize: 21,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
                if (r.basics.label.trim().isNotEmpty) ...[
                  pw.SizedBox(height: 4),
                  pw.Text(
                    pdfSafe(r.basics.label),
                    style: pw.TextStyle(color: white, fontSize: 10.5),
                  ),
                ],
                if (r.basics.phone.trim().isNotEmpty ||
                    r.basics.email.trim().isNotEmpty) ...[
                  pw.SizedBox(height: 12),
                  pw.Row(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      if (r.basics.phone.trim().isNotEmpty)
                        pw.Expanded(
                          child: pw.Row(
                            crossAxisAlignment: pw.CrossAxisAlignment.start,
                            children: [
                              pw.Container(
                                width: 22,
                                height: 22,
                                decoration: const pw.BoxDecoration(
                                  color: white,
                                  shape: pw.BoxShape.circle,
                                ),
                                alignment: pw.Alignment.center,
                                child: pw.Text(
                                  'P',
                                  style: pw.TextStyle(
                                    color: teal,
                                    fontSize: 9,
                                    fontWeight: pw.FontWeight.bold,
                                  ),
                                ),
                              ),
                              pw.SizedBox(width: 8),
                              pw.Expanded(
                                child: pw.Text(
                                  pdfSafe(r.basics.phone),
                                  style: const pw.TextStyle(
                                    color: white,
                                    fontSize: 10,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      if (r.basics.phone.trim().isNotEmpty &&
                          r.basics.email.trim().isNotEmpty)
                        pw.SizedBox(width: 16),
                      if (r.basics.email.trim().isNotEmpty)
                        pw.Expanded(
                          child: pw.Row(
                            crossAxisAlignment: pw.CrossAxisAlignment.start,
                            children: [
                              pw.Container(
                                width: 22,
                                height: 22,
                                decoration: const pw.BoxDecoration(
                                  color: white,
                                  shape: pw.BoxShape.circle,
                                ),
                                alignment: pw.Alignment.center,
                                child: pw.Text(
                                  '@',
                                  style: pw.TextStyle(
                                    color: teal,
                                    fontSize: 9,
                                    fontWeight: pw.FontWeight.bold,
                                  ),
                                ),
                              ),
                              pw.SizedBox(width: 8),
                              pw.Expanded(
                                child: pw.Text(
                                  pdfSafe(r.basics.email),
                                  style: const pw.TextStyle(
                                    color: white,
                                    fontSize: 10,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    ),
    pw.SizedBox(height: 14),
  ];

  if (r.basics.summary.trim().isNotEmpty) {
    out.add(padX(sectionRow('Resume summary', 'S')));
    out.add(pw.SizedBox(height: 8));
    out.add(padX(pw.Text(
      pdfSafe(r.basics.summary),
      style: const pw.TextStyle(fontSize: 10.5, height: 1.45),
    )));
    out.add(pw.SizedBox(height: 14));
  }

  final loc = [
    r.basics.location.city,
    r.basics.location.region,
  ].where((x) => x.trim().isNotEmpty).join(', ');
  final hasPersonal = loc.isNotEmpty ||
      r.basics.dateOfBirth.trim().isNotEmpty ||
      r.basics.gender.trim().isNotEmpty;
  if (hasPersonal) {
    out.add(padX(sectionRow('Personal details', 'I')));
    out.add(pw.SizedBox(height: 8));
    if (loc.isNotEmpty) out.add(padX(kv('Current Location', loc)));
    if (r.basics.dateOfBirth.trim().isNotEmpty) {
      out.add(padX(kv('Date of birth', r.basics.dateOfBirth)));
    }
    if (r.basics.gender.trim().isNotEmpty) {
      out.add(padX(kv('Gender', r.basics.gender)));
    }
    out.add(pw.SizedBox(height: 14));
  }

  if (r.education.isNotEmpty) {
    out.add(padX(sectionRow('Education', 'E')));
    out.add(pw.SizedBox(height: 8));
    for (final e in r.education) {
      final label =
          e.studyType.trim().isNotEmpty ? e.studyType.trim() : 'Education';
      final buf = StringBuffer();
      final chunks = <String>[];
      if (e.area.trim().isNotEmpty) chunks.add(e.area.trim());
      if (e.institution.trim().isNotEmpty) chunks.add(e.institution.trim());
      if (chunks.isNotEmpty) buf.write(chunks.join(' — '));
      if (e.score.trim().isNotEmpty) {
        if (buf.isNotEmpty) buf.write(', ');
        buf.write(e.score.trim());
      }
      final dl = priRange(e.startDate, e.endDate);
      if (dl.isNotEmpty) {
        if (buf.isNotEmpty) buf.write(' ');
        buf.write('($dl)');
      }
      final line = buf.toString();
      if (line.isNotEmpty) out.add(padX(kv(label, line)));
    }
    out.add(pw.SizedBox(height: 14));
  }

  final hasIP = r.volunteer.isNotEmpty || r.publications.isNotEmpty;
  if (hasIP) {
    out.add(padX(sectionRow('Internships and projects', 'T')));
    out.add(pw.SizedBox(height: 8));
    if (r.volunteer.isNotEmpty) {
      out.add(padX(pw.Text(
        'Internships',
        style: pw.TextStyle(
          fontWeight: pw.FontWeight.bold,
          fontSize: 10,
          color: teal,
        ),
      )));
      out.add(pw.SizedBox(height: 4));
      for (final v in r.volunteer) {
        final title = v.organization.trim().isNotEmpty
            ? v.organization.trim()
            : v.position.trim();
        final dur = priRange(v.startDate, v.endDate);
        if (title.isNotEmpty || dur.isNotEmpty) {
          out.add(padX(pw.Text(
            '${title.isNotEmpty ? title : 'Internship'}${dur.isNotEmpty ? '  ($dur)' : ''}',
            style: pw.TextStyle(
              fontWeight: pw.FontWeight.bold,
              fontSize: 10,
            ),
          )));
        }
        if (v.position.trim().isNotEmpty &&
            v.organization.trim().isNotEmpty) {
          out.add(padX(pw.Text(
            v.position,
            style: pw.TextStyle(fontSize: 9.5, fontStyle: pw.FontStyle.italic),
          )));
        }
        if (v.summary.trim().isNotEmpty) {
          out.add(padX(pw.Text(
            v.summary,
            style: const pw.TextStyle(fontSize: 10, height: 1.4),
          )));
        }
        out.add(pw.SizedBox(height: 8));
      }
    }
    if (r.publications.isNotEmpty) {
      out.add(padX(pw.Text(
        'Projects',
        style: pw.TextStyle(
          fontWeight: pw.FontWeight.bold,
          fontSize: 10,
          color: teal,
        ),
      )));
      out.add(pw.SizedBox(height: 4));
      for (final p in r.publications) {
        final dur = p.releaseDate.trim();
        final head =
            '${p.name.trim()}${dur.isNotEmpty ? '  (Duration $dur)' : ''}';
        if (head.trim().isNotEmpty) {
          out.add(padX(pw.Text(
            head,
            style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 10),
          )));
        }
        if (p.summary.trim().isNotEmpty) {
          out.add(padX(pw.Text(
            p.summary,
            style: const pw.TextStyle(fontSize: 10, height: 1.4),
          )));
        }
        final sk = p.skillsUsed.trim().isNotEmpty
            ? p.skillsUsed.trim()
            : p.publisher.trim();
        if (sk.isNotEmpty) {
          out.add(padX(pw.Text(
            'Skills used - $sk',
            style: const pw.TextStyle(fontSize: 9.5, height: 1.35),
          )));
        }
        out.add(pw.SizedBox(height: 8));
      }
    }
    out.add(pw.SizedBox(height: 8));
  }

  final skillTokens = <String>{};
  for (final s in r.skills) {
    if (s.name.trim().isNotEmpty) skillTokens.add(s.name.trim());
    for (final k in s.keywords) {
      if (k.trim().isNotEmpty) skillTokens.add(k.trim());
    }
  }
  final skillsStr = skillTokens.join(', ');
  final langStr = r.languages
      .map((l) {
        if (l.language.trim().isEmpty) return l.fluency.trim();
        if (l.fluency.trim().isEmpty) return l.language.trim();
        return '${l.language.trim()} (${l.fluency.trim()})';
      })
      .where((x) => x.isNotEmpty)
      .join(', ');
  final certStr = r.awards
      .map((a) {
        var t = a.title.trim();
        if (a.awarder.trim().isNotEmpty) t = '$t - ${a.awarder.trim()}';
        return t;
      })
      .where((x) => x.isNotEmpty)
      .join(', ');

  if (skillsStr.isNotEmpty || langStr.isNotEmpty || certStr.isNotEmpty) {
    out.add(padX(sectionRow('Skills and achievements', 'K')));
    out.add(pw.SizedBox(height: 8));
    if (skillsStr.isNotEmpty) out.add(padX(kv('Skills', skillsStr)));
    if (langStr.isNotEmpty) out.add(padX(kv('Language', langStr)));
    if (certStr.isNotEmpty) {
      out.add(padX(kv('Certifications', certStr)));
    }
    out.add(pw.SizedBox(height: 14));
  }

  if (r.work.isNotEmpty || r.totalWorkExperience.trim().isNotEmpty) {
    out.add(padX(workBandHeader()));
    out.add(pw.SizedBox(height: 10));
    if (r.totalWorkExperience.trim().isNotEmpty) {
      out.add(padX(kv('Total Experience', r.totalWorkExperience.trim())));
    }
    for (final w in r.work) {
      final comp = w.name.trim().toUpperCase();
      if (comp.isNotEmpty) {
        out.add(padX(kv('Company Name', comp)));
      }
      final dur = priRange(w.startDate, w.endDate);
      if (dur.isNotEmpty) out.add(padX(kv('Duration', dur)));
      if (w.position.trim().isNotEmpty) {
        out.add(padX(kv('Job Profile', w.position.trim())));
      }
      if (w.summary.trim().isNotEmpty) {
        out.add(padX(pw.Padding(
          padding: const pw.EdgeInsets.only(bottom: 4),
          child: pw.Text(
            w.summary,
            style: const pw.TextStyle(fontSize: 10, height: 1.4),
          ),
        )));
      }
      for (final h in w.highlights) {
        if (h.trim().isEmpty) continue;
        out.add(padX(pw.Padding(
          padding: const pw.EdgeInsets.only(left: 8, bottom: 2),
          child: pw.Text('${pdfListPrefix}${pdfSafe(h.trim())}', style: const pw.TextStyle(fontSize: 9.5)),
        )));
      }
      out.add(pw.SizedBox(height: 10));
    }
  }

  final hasAnyBody = r.basics.summary.trim().isNotEmpty ||
      hasPersonal ||
      r.education.isNotEmpty ||
      hasIP ||
      skillsStr.isNotEmpty ||
      langStr.isNotEmpty ||
      certStr.isNotEmpty ||
      r.work.isNotEmpty ||
      r.totalWorkExperience.trim().isNotEmpty;
  if (!hasAnyBody) {
    out.add(padX(pw.Text(
      'Fill in Basics, Experience, Education, Skills, and Extras (internships & projects) in the builder - your content will appear here.',
      style: pw.TextStyle(fontSize: 10, color: PdfColors.grey700, height: 1.4),
    )));
  }

  out.add(pw.SizedBox(height: 24));
  return out;
}
