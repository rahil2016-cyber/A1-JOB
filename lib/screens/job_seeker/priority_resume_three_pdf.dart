import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../../models/json_resume.dart';
import '../../utils/resume_pdf_text.dart';

/// Royal blue header bar (classic royal ~#4169E1).
final PdfColor _pr3Blue = PdfColor(65 / 255, 105 / 255, 225 / 255);
final PdfColor _pr3BorderGrey = PdfColor(0.62, 0.64, 0.67);
final PdfColor _pr3LabelGray = PdfColor(0.32, 0.33, 0.36);
final PdfColor _pr3ValueGray = PdfColor(0.38, 0.39, 0.42);

/// Priority Resume 3 (template 17): royal-blue top bar + square photo + name;
/// sidebar (black titles, rule below); main column (black rule above each section).
List<pw.Widget> buildPriorityResumeThreePdf(
  JsonResume r, {
  pw.ImageProvider? headerPhoto,
}) {
  const black = PdfColors.black;
  const white = PdfColors.white;
  final bodyStyle = pw.TextStyle(fontSize: 10, height: 1.45, color: black);
  final sideSmall = pw.TextStyle(fontSize: 9.5, height: 1.35, color: _pr3ValueGray);

  String ps(String s) => pdfSafe(s);

  String priRange(String a, String b) {
    if (a.isEmpty && b.isEmpty) return '';
    if (a.isEmpty) return ps(b);
    if (b.isEmpty) return ps(a);
    return '${ps(a)} - ${ps(b)}';
  }

  bool edIs12(Education e) {
    final t = '${e.studyType} ${e.area} ${e.institution}'.toLowerCase();
    return t.contains('xii') ||
        t.contains('12th') ||
        t.contains('class 12') ||
        t.contains('intermediate') ||
        t.contains('+2') ||
        t.contains('higher secondary');
  }

  bool edIs10(Education e) {
    if (edIs12(e)) return false;
    final t = '${e.studyType} ${e.area} ${e.institution}'.toLowerCase();
    return t.contains('10th') ||
        t.contains('class 10') ||
        t.contains('sslc') ||
        t.contains('matric') ||
        t.contains('ssc');
  }

  final graduations = r.education.where((e) => !edIs12(e) && !edIs10(e)).toList();
  Education? xii;
  Education? x;
  for (final e in r.education) {
    if (edIs12(e) && xii == null) xii = e;
    if (edIs10(e) && x == null) x = e;
  }

  final displayName = r.basics.name.trim().isEmpty
      ? 'Your name'
      : ps(r.basics.name.trim());

  String initials() {
    final p = displayName.split(RegExp(r'\s+')).where((w) => w.isNotEmpty).toList();
    if (p.isEmpty) return '?';
    if (p.length == 1) return p[0].substring(0, 1).toUpperCase();
    return '${p[0].substring(0, 1)}${p[1].substring(0, 1)}'.toUpperCase();
  }

  /// Sidebar: title, then line below.
  pw.Widget sidebarHead(String title) => pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.stretch,
        children: [
          pw.SizedBox(height: 11),
          pw.Text(
            title.toUpperCase(),
            style: pw.TextStyle(
              color: black,
              fontSize: 10,
              fontWeight: pw.FontWeight.bold,
              letterSpacing: 0.25,
            ),
          ),
          pw.SizedBox(height: 5),
          pw.Container(height: 1, color: black),
          pw.SizedBox(height: 7),
        ],
      );

  /// Main column: line above, then title.
  pw.Widget mainHead(String title) => pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.stretch,
        children: [
          pw.SizedBox(height: 12),
          pw.Container(height: 1, color: black),
          pw.SizedBox(height: 7),
          pw.Text(
            title.toUpperCase(),
            style: pw.TextStyle(
              color: black,
              fontSize: 11,
              fontWeight: pw.FontWeight.bold,
              letterSpacing: 0.3,
            ),
          ),
          pw.SizedBox(height: 7),
        ],
      );

  pw.Widget bulletLine(String text) {
    final t = ps(text.trim());
    if (t.isEmpty) return pw.SizedBox();
    return pw.Padding(
      padding: const pw.EdgeInsets.only(bottom: 4),
      child: pw.Text('$pdfListPrefix$t', style: pw.TextStyle(fontSize: 9.5, height: 1.35, color: black)),
    );
  }

  pw.Widget personalRow(String label, String value) {
    if (value.trim().isEmpty) return pw.SizedBox();
    final v = ps(value.trim());
    return pw.Padding(
      padding: const pw.EdgeInsets.only(bottom: 5),
      child: pw.Row(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.SizedBox(
            width: 112,
            child: pw.Text(label, style: pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold, color: black)),
          ),
          pw.Expanded(
            child: pw.Text(v, style: pw.TextStyle(fontSize: 10, height: 1.35, color: black)),
          ),
        ],
      ),
    );
  }

  final loc = [
    r.basics.location.city,
    r.basics.location.region,
  ].where((x) => x.trim().isNotEmpty).join(', ');

  final skillLines = <String>[];
  for (final s in r.skills) {
    if (s.name.trim().isNotEmpty) skillLines.add(s.name.trim());
    for (final k in s.keywords) {
      if (k.trim().isNotEmpty) skillLines.add(k.trim());
    }
  }

  final langLines = r.languages.map((l) {
    if (l.language.trim().isEmpty) return l.fluency.trim();
    if (l.fluency.trim().isEmpty) return l.language.trim();
    return '${l.language.trim()} (${l.fluency.trim()})';
  }).where((x) => x.isNotEmpty);

  final certLines = r.awards.map((a) {
    var t = a.title.trim();
    if (a.awarder.trim().isNotEmpty) t = '$t - ${a.awarder.trim()}';
    return t;
  }).where((x) => x.isNotEmpty);

  final header = pw.Container(
    width: double.infinity,
    color: _pr3Blue,
    padding: const pw.EdgeInsets.fromLTRB(20, 16, 22, 16),
    child: pw.Row(
      crossAxisAlignment: pw.CrossAxisAlignment.center,
      children: [
        pw.Container(
          width: 70,
          height: 70,
          decoration: pw.BoxDecoration(
            color: white,
            border: pw.Border.all(color: _pr3BorderGrey, width: 1.2),
          ),
          child: headerPhoto != null
              ? pw.Image(headerPhoto, width: 70, height: 70, fit: pw.BoxFit.cover)
              : pw.Center(
                  child: pw.Text(
                    initials(),
                    style: pw.TextStyle(
                      color: _pr3Blue,
                      fontSize: 22,
                      fontWeight: pw.FontWeight.bold,
                    ),
                  ),
                ),
        ),
        pw.SizedBox(width: 16),
        pw.Expanded(
          child: pw.Text(
            displayName,
            style: pw.TextStyle(
              color: white,
              fontSize: 22,
              fontWeight: pw.FontWeight.bold,
              letterSpacing: 0.2,
            ),
          ),
        ),
      ],
    ),
  );

  final left = <pw.Widget>[
    pw.SizedBox(height: 6),
    sidebarHead('Get in touch!'),
    pw.Text(
      'Mobile',
      style: pw.TextStyle(fontSize: 9.5, fontWeight: pw.FontWeight.bold, color: _pr3LabelGray),
    ),
    pw.Text(
      r.basics.phone.trim().isEmpty ? '-' : ps(r.basics.phone.trim()),
      style: sideSmall,
    ),
    pw.SizedBox(height: 9),
    pw.Text(
      'Email',
      style: pw.TextStyle(fontSize: 9.5, fontWeight: pw.FontWeight.bold, color: _pr3LabelGray),
    ),
    pw.Text(
      r.basics.email.trim().isEmpty ? '-' : ps(r.basics.email.trim()),
      style: sideSmall,
    ),
    sidebarHead('Personal details'),
    if (loc.isNotEmpty) bulletLine('Current Location  $loc'),
    if (r.basics.dateOfBirth.trim().isNotEmpty)
      bulletLine('Date of Birth  ${r.basics.dateOfBirth.trim()}'),
    if (r.basics.gender.trim().isNotEmpty)
      bulletLine('Gender  ${r.basics.gender.trim()}'),
    if (loc.isEmpty &&
        r.basics.dateOfBirth.trim().isEmpty &&
        r.basics.gender.trim().isEmpty)
      bulletLine('-'),
    sidebarHead('Skills'),
    if (skillLines.isEmpty)
      bulletLine('-')
    else
      ...skillLines.map(bulletLine),
    sidebarHead('Languages known'),
    if (langLines.isEmpty)
      bulletLine('-')
    else
      ...langLines.map(bulletLine),
    sidebarHead('Certifications'),
    if (certLines.isEmpty)
      bulletLine('-')
    else
      ...certLines.map(bulletLine),
  ];

  final right = <pw.Widget>[pw.SizedBox(height: 4)];

  pw.TableRow pr3SchoolRow(String label, String xiiVal, String xVal) {
    const cell = pw.TextStyle(fontSize: 9, height: 1.3, color: PdfColors.black);
    return pw.TableRow(
      children: [
        pw.Padding(
          padding: const pw.EdgeInsets.all(4),
          child: pw.Text(label, style: cell),
        ),
        pw.Padding(
          padding: const pw.EdgeInsets.all(4),
          child: pw.Text(xiiVal.isEmpty ? '-' : ps(xiiVal), style: cell),
        ),
        pw.Padding(
          padding: const pw.EdgeInsets.all(4),
          child: pw.Text(xVal.isEmpty ? '-' : ps(xVal), style: cell),
        ),
      ],
    );
  }

  void addSummary() {
    if (r.basics.summary.trim().isEmpty) return;
    right.add(mainHead('Resume summary'));
    right.add(pw.Text(
      ps(r.basics.summary.trim()),
      textAlign: pw.TextAlign.justify,
      style: bodyStyle,
    ));
  }

  void addEducation() {
    if (r.education.isEmpty) return;
    right.add(mainHead('Education'));
    if (graduations.isNotEmpty) {
      for (final e in graduations) {
        right.add(pw.Text(
          'Graduation',
          style: pw.TextStyle(fontSize: 10.5, fontWeight: pw.FontWeight.bold, color: black),
        ));
        right.add(pw.SizedBox(height: 5));
        if (e.area.trim().isNotEmpty) {
          right.add(personalRow('Course', e.area.trim()));
        }
        if (e.institution.trim().isNotEmpty) {
          right.add(personalRow('College', e.institution.trim()));
        }
        if (e.score.trim().isNotEmpty) {
          right.add(personalRow('Score', e.score.trim()));
        }
        final dl = priRange(e.startDate, e.endDate);
        if (dl.isNotEmpty) {
          right.add(personalRow('Duration', dl));
        }
        right.add(pw.SizedBox(height: 10));
      }
    }
    if (xii != null || x != null) {
      right.add(pw.Text(
        'Class XII / Schooling',
        style: pw.TextStyle(fontSize: 10.5, fontWeight: pw.FontWeight.bold, color: black),
      ));
      right.add(pw.SizedBox(height: 6));
      right.add(
        pw.Table(
          border: pw.TableBorder(
            horizontalInside: pw.BorderSide(width: 0.5, color: black),
            top: pw.BorderSide(width: 0.5, color: black),
            bottom: pw.BorderSide(width: 0.5, color: black),
            verticalInside: pw.BorderSide(width: 0.5, color: black),
          ),
          columnWidths: {
            0: const pw.FlexColumnWidth(2.2),
            1: const pw.FlexColumnWidth(2),
            2: const pw.FlexColumnWidth(2),
          },
          children: [
            pw.TableRow(
              children: [
                pw.SizedBox(),
                pw.Padding(
                  padding: const pw.EdgeInsets.all(4),
                  child: pw.Text(
                    'CLASS XII',
                    style: pw.TextStyle(
                      color: black,
                      fontSize: 9,
                      fontWeight: pw.FontWeight.bold,
                    ),
                  ),
                ),
                pw.Padding(
                  padding: const pw.EdgeInsets.all(4),
                  child: pw.Text(
                    'CLASS X',
                    style: pw.TextStyle(
                      color: black,
                      fontSize: 9,
                      fontWeight: pw.FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            pr3SchoolRow('Board Name', xii?.institution ?? '', x?.institution ?? ''),
            pr3SchoolRow('Medium', xii?.studyType ?? '', x?.studyType ?? ''),
            pr3SchoolRow(
              'Year of Passing',
              xii?.endDate.isNotEmpty == true ? xii!.endDate : priRange(xii?.startDate ?? '', xii?.endDate ?? ''),
              x?.endDate.isNotEmpty == true ? x!.endDate : priRange(x?.startDate ?? '', x?.endDate ?? ''),
            ),
            pr3SchoolRow('Score', xii?.score ?? '', x?.score ?? ''),
          ],
        ),
      );
    }
  }

  void addInternships() {
    if (r.volunteer.isEmpty) return;
    right.add(mainHead('Internships'));
    for (final v in r.volunteer) {
      final rawOrg = v.organization.trim().isNotEmpty
          ? v.organization.trim()
          : v.position.trim();
      final org = ps(rawOrg);
      final dur = priRange(v.startDate, v.endDate);
      final head = dur.isNotEmpty ? '${org.toUpperCase()}, $dur' : org.toUpperCase();
      if (head.trim().isNotEmpty) {
        right.add(pw.Text(
          ps(head),
          style: pw.TextStyle(
            color: black,
            fontSize: 10,
            fontWeight: pw.FontWeight.bold,
          ),
        ));
      }
      if (v.position.trim().isNotEmpty && v.organization.trim().isNotEmpty) {
        right.add(pw.Text(
          ps(v.position.trim()),
          style: pw.TextStyle(fontSize: 9.5, fontStyle: pw.FontStyle.italic, color: _pr3LabelGray),
        ));
      }
      if (v.summary.trim().isNotEmpty) {
        right.add(pw.Padding(
          padding: const pw.EdgeInsets.only(top: 3),
          child: pw.Text('${pdfListPrefix}${ps(v.summary.trim())}', style: pw.TextStyle(fontSize: 9.5, height: 1.35, color: black)),
        ));
      }
      for (final h in v.highlights) {
        if (h.trim().isEmpty) continue;
        right.add(bulletLine(h.trim()));
      }
      right.add(pw.SizedBox(height: 9));
    }
  }

  void addProjects() {
    if (r.publications.isEmpty) return;
    right.add(mainHead('Projects'));
    for (final p in r.publications) {
      final dur = p.releaseDate.trim();
      final head = dur.isNotEmpty ? '${ps(p.name.trim())}, $dur' : ps(p.name.trim());
      if (head.trim().isNotEmpty) {
        right.add(pw.Text(
          head,
          style: pw.TextStyle(
            color: black,
            fontSize: 10,
            fontWeight: pw.FontWeight.bold,
          ),
        ));
      }
      if (p.summary.trim().isNotEmpty) {
        right.add(pw.Padding(
          padding: const pw.EdgeInsets.only(top: 5),
          child: pw.Text(
            ps(p.summary.trim()),
            style: pw.TextStyle(fontSize: 9.5, height: 1.4, color: black),
          ),
        ));
      }
      if (p.skillsUsed.trim().isNotEmpty) {
        right.add(pw.Padding(
          padding: const pw.EdgeInsets.only(top: 4),
          child: pw.Text(
            'Key Features: ${ps(p.skillsUsed.trim())}',
            style: pw.TextStyle(fontSize: 9.2, height: 1.35, color: black),
          ),
        ));
      }
      right.add(pw.SizedBox(height: 9));
    }
  }

  void addWork() {
    if (r.work.isEmpty && r.totalWorkExperience.trim().isEmpty) return;
    right.add(mainHead('Work experience'));
    if (r.totalWorkExperience.trim().isNotEmpty) {
      right.add(personalRow('Total Experience', r.totalWorkExperience.trim()));
    }
    if (r.work.isEmpty) return;
    for (final w in r.work) {
      final comp = ps(w.name.trim());
      final dur = priRange(w.startDate, w.endDate);
      final head = dur.isNotEmpty
          ? '${comp.isNotEmpty ? comp.toUpperCase() : 'COMPANY'}, $dur'
          : (comp.isNotEmpty ? comp.toUpperCase() : 'COMPANY');
      right.add(pw.Text(
        ps(head),
        style: pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold, color: black),
      ));
      if (w.position.trim().isNotEmpty) {
        right.add(pw.Text(
          ps(w.position.trim()),
          style: pw.TextStyle(fontSize: 9.5, fontStyle: pw.FontStyle.italic, color: _pr3LabelGray),
        ));
      }
      if (w.summary.trim().isNotEmpty) {
        right.add(pw.Padding(
          padding: const pw.EdgeInsets.only(top: 3),
          child: pw.Text('${pdfListPrefix}${ps(w.summary.trim())}', style: pw.TextStyle(fontSize: 9.5, height: 1.35, color: black)),
        ));
      }
      for (final h in w.highlights) {
        if (h.trim().isEmpty) continue;
        right.add(bulletLine(h.trim()));
      }
      right.add(pw.SizedBox(height: 9));
    }
  }

  addSummary();
  addEducation();
  addInternships();
  addProjects();
  addWork();

  final hasBody = r.basics.summary.trim().isNotEmpty ||
      r.education.isNotEmpty ||
      r.volunteer.isNotEmpty ||
      r.publications.isNotEmpty ||
      r.work.isNotEmpty ||
      r.totalWorkExperience.trim().isNotEmpty;
  if (!hasBody) {
    right.add(mainHead('Resume summary'));
    right.add(pw.Text(
      'Add summary, education, internships, and projects in the resume builder.',
      textAlign: pw.TextAlign.justify,
      style: pw.TextStyle(fontSize: 10, color: PdfColors.grey700, height: 1.4),
    ));
  }

  right.add(pw.SizedBox(height: 22));

  // Single column for MultiPage: avoids unbounded height on a standalone [Partitions]
  // sibling. No middle [Expanded] partition (that flex layout fails when height is infinite).
  return [
    pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.stretch,
      children: [
        header,
        pw.Partitions(
          children: [
            pw.Partition(
              flex: 3,
              child: pw.Container(
                decoration: const pw.BoxDecoration(
                  border: pw.Border(
                    right: pw.BorderSide(color: black, width: 1),
                  ),
                ),
                padding: const pw.EdgeInsets.only(right: 10),
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.stretch,
                  children: left,
                ),
              ),
            ),
            pw.Partition(
              flex: 7,
              child: pw.Padding(
                padding: const pw.EdgeInsets.only(left: 12),
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.stretch,
                  children: right,
                ),
              ),
            ),
          ],
        ),
      ],
    ),
  ];
}
