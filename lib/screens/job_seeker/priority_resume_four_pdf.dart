import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../../models/json_resume.dart';
import '../../utils/resume_pdf_text.dart';

/// Slate + amber minimal ATS layout (template 18). Single column, light rules, no heavy graphics.
final PdfColor _p4Slate = PdfColor(55 / 255, 71 / 255, 79 / 255);
final PdfColor _p4Amber = PdfColor(245 / 255, 124 / 255, 0 / 255);

List<pw.Widget> buildPriorityResumeFourPdf(
  JsonResume r, {
  pw.ImageProvider? headerPhoto,
}) {
  const black = PdfColors.black;
  const grey = PdfColors.grey700;
  const sidePad = 22.0;
  final body = pw.TextStyle(fontSize: 10, height: 1.45, color: black);

  String ps(String s) => pdfSafe(s);

  String priRange(String a, String b) {
    if (a.isEmpty && b.isEmpty) return '';
    if (a.isEmpty) return ps(b);
    if (b.isEmpty) return ps(a);
    return '${ps(a)} - ${ps(b)}';
  }

  pw.Widget pad(pw.Widget child) =>
      pw.Padding(padding: const pw.EdgeInsets.symmetric(horizontal: sidePad), child: child);

  pw.Widget sectionTitle(String title) => pw.Padding(
        padding: const pw.EdgeInsets.only(top: 11, bottom: 7),
        child: pw.Row(
          crossAxisAlignment: pw.CrossAxisAlignment.center,
          children: [
            pw.Container(width: 3, height: 11, color: _p4Amber),
            pw.SizedBox(width: 10),
            pw.Text(
              title.toUpperCase(),
              style: pw.TextStyle(
                fontSize: 9.5,
                fontWeight: pw.FontWeight.bold,
                color: _p4Slate,
                letterSpacing: 0.8,
              ),
            ),
            pw.SizedBox(width: 10),
            pw.Expanded(child: pw.Container(height: 0.8, color: PdfColors.grey400)),
          ],
        ),
      );

  pw.Widget kv(String k, String v) {
    if (v.trim().isEmpty) return pw.SizedBox();
    final vv = ps(v.trim());
    return pw.Padding(
      padding: const pw.EdgeInsets.only(bottom: 5),
      child: pw.Row(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.SizedBox(
            width: 118,
            child: pw.Text(
              k,
              style: pw.TextStyle(fontSize: 9.5, fontWeight: pw.FontWeight.bold, color: _p4Slate),
            ),
          ),
          pw.Expanded(
            child: pw.Text(vv, style: body),
          ),
        ],
      ),
    );
  }

  final displayName =
      r.basics.name.trim().isEmpty ? 'Your name' : ps(r.basics.name.trim());

  final contactBits = <String>[];
  if (r.basics.phone.trim().isNotEmpty) contactBits.add(ps(r.basics.phone.trim()));
  if (r.basics.email.trim().isNotEmpty) contactBits.add(ps(r.basics.email.trim()));
  final loc = [
    r.basics.location.city,
    r.basics.location.region,
  ].where((x) => x.trim().isNotEmpty).map(ps).join(', ');
  if (loc.isNotEmpty) contactBits.add(loc);

  final out = <pw.Widget>[
    pw.SizedBox(height: 18),
    pad(
      pw.Row(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          if (headerPhoto != null) ...[
            pw.Container(
              width: 48,
              height: 48,
              decoration: pw.BoxDecoration(
                border: pw.Border.all(color: _p4Amber, width: 1.5),
              ),
              child: pw.Image(headerPhoto, width: 48, height: 48, fit: pw.BoxFit.cover),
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
                    fontSize: 20,
                    fontWeight: pw.FontWeight.bold,
                    color: _p4Slate,
                    letterSpacing: -0.2,
                  ),
                ),
                if (r.basics.label.trim().isNotEmpty) ...[
                  pw.SizedBox(height: 3),
                  pw.Text(
                    ps(r.basics.label.trim()),
                    style: pw.TextStyle(fontSize: 10, color: grey, height: 1.2),
                  ),
                ],
                if (contactBits.isNotEmpty) ...[
                  pw.SizedBox(height: 8),
                  pw.Text(
                    contactBits.join('  |  '),
                    style: pw.TextStyle(fontSize: 9.5, color: black, height: 1.35),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    ),
    pw.SizedBox(height: 6),
    pad(pw.Container(height: 1.2, color: _p4Amber)),
    pw.SizedBox(height: 4),
  ];

  if (r.basics.summary.trim().isNotEmpty) {
    out.add(pad(sectionTitle('Professional summary')));
    out.add(pad(pw.Text(ps(r.basics.summary.trim()), style: body)));
  }

  final hasPersonal = loc.isNotEmpty ||
      r.basics.dateOfBirth.trim().isNotEmpty ||
      r.basics.gender.trim().isNotEmpty;
  if (hasPersonal) {
    out.add(pad(sectionTitle('Personal details')));
    if (loc.isNotEmpty) out.add(pad(kv('Location', loc)));
    if (r.basics.dateOfBirth.trim().isNotEmpty) {
      out.add(pad(kv('Date of birth', r.basics.dateOfBirth.trim())));
    }
    if (r.basics.gender.trim().isNotEmpty) {
      out.add(pad(kv('Gender', r.basics.gender.trim())));
    }
  }

  if (r.education.isNotEmpty) {
    out.add(pad(sectionTitle('Education')));
    for (final e in r.education) {
      final label =
          e.studyType.trim().isNotEmpty ? ps(e.studyType.trim()) : 'Program';
      final buf = StringBuffer();
      final chunks = <String>[];
      if (e.area.trim().isNotEmpty) chunks.add(ps(e.area.trim()));
      if (e.institution.trim().isNotEmpty) chunks.add(ps(e.institution.trim()));
      if (chunks.isNotEmpty) buf.write(chunks.join(' - '));
      if (e.score.trim().isNotEmpty) {
        if (buf.isNotEmpty) buf.write(', ');
        buf.write(ps(e.score.trim()));
      }
      final dl = priRange(e.startDate, e.endDate);
      if (dl.isNotEmpty) {
        if (buf.isNotEmpty) buf.write(' ');
        buf.write('($dl)');
      }
      final line = buf.toString();
      if (line.isNotEmpty) out.add(pad(kv(label, line)));
    }
  }

  final skillTokens = <String>{};
  for (final s in r.skills) {
    if (s.name.trim().isNotEmpty) skillTokens.add(ps(s.name.trim()));
    for (final k in s.keywords) {
      if (k.trim().isNotEmpty) skillTokens.add(ps(k.trim()));
    }
  }
  final skillsStr = skillTokens.join(', ');
  final langStr = r.languages
      .map((l) {
        if (l.language.trim().isEmpty) return ps(l.fluency.trim());
        if (l.fluency.trim().isEmpty) return ps(l.language.trim());
        return '${ps(l.language.trim())} (${ps(l.fluency.trim())})';
      })
      .where((x) => x.isNotEmpty)
      .join(', ');
  final certStr = r.awards
      .map((a) {
        var t = ps(a.title.trim());
        if (a.awarder.trim().isNotEmpty) t = '$t - ${ps(a.awarder.trim())}';
        return t;
      })
      .where((x) => x.isNotEmpty)
      .join(', ');

  if (skillsStr.isNotEmpty || langStr.isNotEmpty || certStr.isNotEmpty) {
    out.add(pad(sectionTitle('Core skills')));
    if (skillsStr.isNotEmpty) out.add(pad(kv('Skills', skillsStr)));
    if (langStr.isNotEmpty) out.add(pad(kv('Languages', langStr)));
    if (certStr.isNotEmpty) out.add(pad(kv('Certifications', certStr)));
  }

  if (r.volunteer.isNotEmpty) {
    out.add(pad(sectionTitle('Internships')));
    for (final v in r.volunteer) {
      final title = v.organization.trim().isNotEmpty
          ? ps(v.organization.trim())
          : ps(v.position.trim());
      final dur = priRange(v.startDate, v.endDate);
      if (title.isNotEmpty || dur.isNotEmpty) {
        out.add(pad(pw.Text(
          '${title.isNotEmpty ? title : 'Role'}${dur.isNotEmpty ? '  ($dur)' : ''}',
          style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 10, color: black),
        )));
      }
      if (v.position.trim().isNotEmpty && v.organization.trim().isNotEmpty) {
        out.add(pad(pw.Text(
          ps(v.position.trim()),
          style: pw.TextStyle(fontSize: 9.5, fontStyle: pw.FontStyle.italic, color: grey),
        )));
      }
      if (v.summary.trim().isNotEmpty) {
        out.add(pad(pw.Text(ps(v.summary.trim()), style: body)));
      }
      out.add(pw.SizedBox(height: 6));
    }
  }

  if (r.publications.isNotEmpty) {
    out.add(pad(sectionTitle('Projects')));
    for (final p in r.publications) {
      final dur = p.releaseDate.trim();
      final head =
          '${ps(p.name.trim())}${dur.isNotEmpty ? '  ($dur)' : ''}';
      if (head.trim().isNotEmpty) {
        out.add(pad(pw.Text(
          head,
          style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 10, color: black),
        )));
      }
      if (p.summary.trim().isNotEmpty) {
        out.add(pad(pw.Text(ps(p.summary.trim()), style: body)));
      }
      if (p.skillsUsed.trim().isNotEmpty) {
        out.add(pad(pw.Text(
          'Highlights: ${ps(p.skillsUsed.trim())}',
          style: const pw.TextStyle(fontSize: 9.5, height: 1.35),
        )));
      }
      out.add(pw.SizedBox(height: 6));
    }
  }

  if (r.work.isNotEmpty || r.totalWorkExperience.trim().isNotEmpty) {
    out.add(pad(sectionTitle('Work experience')));
    if (r.totalWorkExperience.trim().isNotEmpty) {
      out.add(pad(kv('Total experience', r.totalWorkExperience.trim())));
    }
    for (final w in r.work) {
      final comp = ps(w.name.trim());
      if (comp.isNotEmpty) {
        out.add(pad(pw.Text(
          comp.toUpperCase(),
          style: pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold, color: _p4Slate),
        )));
      }
      final dur = priRange(w.startDate, w.endDate);
      if (dur.isNotEmpty) out.add(pad(kv('Duration', dur)));
      if (w.position.trim().isNotEmpty) {
        out.add(pad(kv('Role', w.position.trim())));
      }
      if (w.summary.trim().isNotEmpty) {
        out.add(pad(pw.Text(ps(w.summary.trim()), style: body)));
      }
      for (final h in w.highlights) {
        if (h.trim().isEmpty) continue;
        out.add(pad(pw.Padding(
          padding: const pw.EdgeInsets.only(left: 6, bottom: 2),
          child: pw.Text('- ${ps(h.trim())}', style: const pw.TextStyle(fontSize: 9.5, height: 1.35)),
        )));
      }
      out.add(pw.SizedBox(height: 8));
    }
  }

  final hasAny = r.basics.summary.trim().isNotEmpty ||
      hasPersonal ||
      r.education.isNotEmpty ||
      skillsStr.isNotEmpty ||
      langStr.isNotEmpty ||
      certStr.isNotEmpty ||
      r.volunteer.isNotEmpty ||
      r.publications.isNotEmpty ||
      r.work.isNotEmpty ||
      r.totalWorkExperience.trim().isNotEmpty;
  if (!hasAny) {
    out.add(pad(sectionTitle('Get started')));
    out.add(pad(pw.Text(
      'Add your summary, experience, education, and skills in the resume builder. This layout stays plain for ATS scanners.',
      style: pw.TextStyle(fontSize: 10, color: grey, height: 1.4),
    )));
  }

  out.add(pw.SizedBox(height: 22));
  return out;
}
