import 'json_resume.dart';
import 'resume_template.dart';

/// Returned when [ResumeTemplatesScreen] is used to pick a new layout for an existing resume.
class ResumeTemplatePickResult {
  final ResumeTemplate template;
  final JsonResume resume;
  final String? existingResumeId;

  const ResumeTemplatePickResult({
    required this.template,
    required this.resume,
    this.existingResumeId,
  });
}
