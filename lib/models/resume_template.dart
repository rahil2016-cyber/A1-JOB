class ResumeTemplate {
  final int id;
  final String name;
  final String description;
  final String thumbnail;
  final List<String> sections;
  final String category;

  /// Visual style for PDF header + preview (0–7; 4–7 = bundled ATS layouts).
  /// Defaults from template [id].
  final int designVariant;

  ResumeTemplate({
    required this.id,
    required this.name,
    required this.description,
    required this.thumbnail,
    required this.sections,
    required this.category,
    int? designVariant,
  }) : designVariant = designVariant ?? (((id - 1) % 4) + 4) % 4;

  factory ResumeTemplate.fromJson(Map<String, dynamic> json) {
    final idRaw = json['id'];
    final id = idRaw is int
        ? idRaw
        : int.tryParse(idRaw?.toString() ?? '') ?? 0;
    final dv = json['design_variant'];
    final variantRaw = dv is int
        ? dv
        : int.tryParse(dv?.toString() ?? '') ?? (((id - 1) % 4) + 4) % 4;
    final variant = variantRaw < 0
        ? 0
        : variantRaw > 10
            ? 10
            : variantRaw;
    return ResumeTemplate(
      id: id,
      name: json['name']?.toString() ?? 'Template',
      description: json['description']?.toString() ?? '',
      thumbnail: json['thumbnail']?.toString() ?? '',
      sections: List<String>.from(
        json['sections'] ??
            ['header', 'summary', 'experience', 'education', 'skills'],
      ),
      category: json['category']?.toString() ?? 'professional',
      designVariant: variant,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'thumbnail': thumbnail,
      'sections': sections,
      'category': category,
      'design_variant': designVariant,
    };
  }
}

/// Templates shown in the app picker (and bundled in [resumeTemplates]).
const Set<int> kActiveResumeTemplateIds = {14, 15, 16, 17, 18, 19};

/// Optional marketing screenshots: place `14.png`, `15.png`, `17.png`, `18.png` in
/// `assets/templates/filled/`. When the user has no resume data yet, [TemplatePreview]
/// shows this image so layouts look fully filled; if the file is missing, the app
/// falls back to the built-in miniature layout.
String? filledPreviewScreenshotPath(int templateId) {
  if (!kActiveResumeTemplateIds.contains(templateId)) return null;
  return 'assets/templates/filled/$templateId.png';
}

ResumeTemplate? resumeTemplateById(int id) {
  for (final t in resumeTemplates) {
    if (t.id == id) return t;
  }
  return null;
}

/// Opens a saved draft even if its stored [templateId] was retired — uses Priority Resume.
ResumeTemplate resumeTemplateOrDefaultForDraft(int? templateId) {
  if (templateId != null) {
    final found = resumeTemplateById(templateId);
    if (found != null) return found;
  }
  return resumeTemplates.first;
}

/// Curated row at the top of the templates screen (both Priority layouts).
List<ResumeTemplate> get resumeFeaturedTemplates {
  final out = <ResumeTemplate>[];
  for (final id in [19, 14, 15, 16, 17, 18]) {
    for (final t in resumeTemplates) {
      if (t.id == id) {
        out.add(t);
        break;
      }
    }
  }
  if (out.isEmpty && resumeTemplates.length >= 2) {
    return [resumeTemplates[0], resumeTemplates[1]];
  }
  if (out.isEmpty && resumeTemplates.isNotEmpty) {
    return [resumeTemplates.first];
  }
  return out;
}

/// Bundled layouts (picker is limited to these until more are designed).
List<ResumeTemplate> resumeTemplates = [
  ResumeTemplate(
    id: 19,
    name: 'Professional Grand',
    description:
        'Ultramodern two-column design with teal accents, refined grid for personal details, and a dedicated schooling table. Optimized for premium presentation.',
    thumbnail: 'assets/templates/dynamic.png',
    sections: [
      'skills',
      'languages',
      'certifications',
      'summary',
      'personal',
      'education',
      'internships',
      'projects',
      'experience',
    ],
    category: 'premium',
    designVariant: 9,
  ),
  ResumeTemplate(
    id: 14,
    name: 'Summit Stream',
    description:
        'Single-column ATS flow with teal accents: contact band, summary, personal details, education, internships & projects, skills block, then experience.',
    thumbnail: 'assets/templates/dynamic.png',
    sections: [
      'skills',
      'languages',
      'certifications',
      'summary',
      'personal',
      'education',
      'internships',
      'projects',
      'experience',
    ],
    category: 'modern',
    designVariant: 4,
  ),
  ResumeTemplate(
    id: 15,
    name: 'Golden Minimalist',
    description:
        'Premium two-column layout with a golden accent: square profile photo, bold caps name with underline, and sleek vertical divider. Features professional language proficiency bars.',
    thumbnail: 'assets/templates/dynamic.png',
    sections: [
      'skills',
      'languages',
      'certifications',
      'summary',
      'personal',
      'education',
      'internships',
      'projects',
      'experience',
    ],
    category: 'modern',
    designVariant: 5,
  ),
  ResumeTemplate(
    id: 17,
    name: 'Regent Crown',
    description:
        'Royal-blue header with square photo and name; sidebar for contact, skills, languages, and certifications; main column with bold section rules.',
    thumbnail: 'assets/templates/dynamic.png',
    sections: [
      'skills',
      'languages',
      'certifications',
      'summary',
      'personal',
      'education',
      'internships',
      'projects',
      'experience',
    ],
    category: 'modern',
    designVariant: 6,
  ),
  ResumeTemplate(
    id: 18,
    name: 'Pillar Bare',
    description:
        'Minimal slate-and-amber single column: plain typography, amber accent rules, and pipe-separated contact—optimized for ATS parsers.',
    thumbnail: 'assets/templates/dynamic.png',
    sections: [
      'skills',
      'languages',
      'certifications',
      'summary',
      'personal',
      'education',
      'internships',
      'projects',
      'experience',
    ],
    category: 'professional',
    designVariant: 7,
  ),
  ResumeTemplate(
    id: 16,
    name: 'Professional Sidebar',
    description:
        'Sleek two-column layout with a right sidebar: main column for experience and summary; grey sidebar for key achievements, skills, and education. Inspired by Ethan Smith design.',
    thumbnail: 'assets/templates/dynamic.png',
    sections: [
      'summary',
      'experience',
      'achievements',
      'skills',
      'education',
      'interests',
    ],
    category: 'professional',
    designVariant: 8,
  ),
  ResumeTemplate(
    id: 20,
    name: 'ATS Classic Clean',
    description:
        'Pure text-based ATS format: simple single column with bold section headers and pipe-separated contact info. Zero formatting—maximum parser compatibility.',
    thumbnail: 'assets/templates/dynamic.png',
    sections: [
      'summary',
      'experience',
      'education',
      'skills',
      'certifications',
      'languages',
    ],
    category: 'ats',
    designVariant: 0,
  ),
  ResumeTemplate(
    id: 21,
    name: 'ATS Standard',
    description:
        'Traditional single-column format with clear section dividers. Optimized for all ATS systems—no colors, graphics, or complex layouts.',
    thumbnail: 'assets/templates/dynamic.png',
    sections: [
      'personal',
      'summary',
      'experience',
      'education',
      'skills',
      'certifications',
      'languages',
      'projects',
    ],
    category: 'ats',
    designVariant: 1,
  ),
  ResumeTemplate(
    id: 22,
    name: 'ATS Preferred',
    description:
        'Simple chronological layout with standard formatting. Headers only, no tables or text boxes. Guaranteed compatibility with major ATS platforms.',
    thumbnail: 'assets/templates/dynamic.png',
    sections: [
      'summary',
      'experience',
      'education',
      'skills',
      'certifications',
      'projects',
      'languages',
      'volunteer',
    ],
    category: 'ats',
    designVariant: 2,
  ),
  ResumeTemplate(
    id: 23,
    name: 'ATS Executive',
    description:
        'Executive-focused ATS format with emphasis on achievements and leadership. Single column, professional text-only design.',
    thumbnail: 'assets/templates/dynamic.png',
    sections: [
      'summary',
      'achievements',
      'experience',
      'education',
      'skills',
      'certifications',
      'languages',
    ],
    category: 'ats',
    designVariant: 3,
  ),
];
