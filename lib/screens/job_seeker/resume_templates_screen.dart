import 'package:flutter/material.dart';
import '../../models/resume_template.dart';
import '../../services/app_session.dart';
import '../../services/job_seeker_api_service.dart';
import '../../services/resume_service.dart';
import '../../utils/app_colors.dart';
import '../../utils/resume_draft_utils.dart';
import '../../models/json_resume.dart';
import '../../models/resume_navigation.dart';
import '../../models/seeker_profile.dart';
import '../../widgets/template_preview.dart';
import 'resume_builder_screen.dart';

class ResumeTemplatesScreen extends StatefulWidget {
  final String userId;
  final String token;

  /// When set, choosing a template pops this screen with [ResumeTemplatePickResult] (reuse same resume data).
  final JsonResume? resumeForReuse;
  final String? existingResumeIdForReuse;

  const ResumeTemplatesScreen({
    super.key,
    this.userId = 'demo-user',
    this.token = 'demo-token',
    this.resumeForReuse,
    this.existingResumeIdForReuse,
  });

  @override
  State<ResumeTemplatesScreen> createState() => _ResumeTemplatesScreenState();
}

class _ResumeTemplatesScreenState extends State<ResumeTemplatesScreen> {
  final ResumeService _resumeService = ResumeService();
  List<ResumeTemplate> templates = [];
  bool isLoading = true;
  String selectedCategory = 'all';
  SeekerProfileSummary? _profileSummary;

  late final PageController _carouselController;

  /// Draft + profile merged for template thumbnails (real-time style previews).
  JsonResume _previewResume = JsonResume();
  bool _previewResumeReady = false;
  int _carouselPage = 0;

  JsonResume? get _livePreviewResume {
    if (widget.resumeForReuse != null) return widget.resumeForReuse;
    if (!_previewResumeReady) return null;
    final r = _previewResume;
    final has = r.basics.name.trim().isNotEmpty ||
        r.basics.label.trim().isNotEmpty ||
        r.basics.email.trim().isNotEmpty ||
        r.basics.phone.trim().isNotEmpty ||
        r.basics.summary.trim().isNotEmpty ||
        r.basics.image.trim().isNotEmpty ||
        r.skills.isNotEmpty ||
        r.work.isNotEmpty ||
        r.education.isNotEmpty ||
        r.publications.isNotEmpty ||
        r.volunteer.isNotEmpty;
    return has ? r : null;
  }

  @override
  void initState() {
    super.initState();
    _carouselController = PageController(viewportFraction: 0.86);
    if (widget.resumeForReuse != null) {
      _previewResume = widget.resumeForReuse!;
      _previewResumeReady = true;
    }
    _loadTemplates();
    _loadProfile();
    if (widget.resumeForReuse == null) {
      _loadPreviewResume();
    }
  }

  @override
  void dispose() {
    _carouselController.dispose();
    super.dispose();
  }

  Future<void> _loadPreviewResume() async {
    var r = JsonResume();
    try {
      final raw = await JobSeekerApiService.instance.getResumeDrafts();
      final draft = pickBestResumeDraftForPrefill(raw);
      final map = draft != null ? resumeDraftContentMap(draft) : null;
      if (map != null && map.isNotEmpty) {
        r = JsonResume.fromJson(map);
      }
    } catch (_) {}

    final user = AppSession.user;
    if (r.basics.name.trim().isEmpty) {
      r.basics.name = user?['name']?.toString() ?? '';
    }
    if (r.basics.email.trim().isEmpty) {
      r.basics.email = user?['email']?.toString() ?? '';
    }
    if (r.basics.phone.trim().isEmpty) {
      r.basics.phone = user?['phone']?.toString() ?? '';
    }

    try {
      final prof = await JobSeekerApiService.instance.getSeekerProfile();
      if (r.basics.summary.trim().isEmpty) {
        final bio = prof['bio']?.toString() ?? '';
        if (bio.isNotEmpty) {
          r.basics.summary = bio;
        }
      }
      if (r.skills.isEmpty && prof['skills'] is List) {
        final skills =
            (prof['skills'] as List).map((s) => Skill(name: s.toString())).toList();
        r.skills.addAll(skills);
      }
      if (r.education.isEmpty && prof['education'] is List) {
        final edus = (prof['education'] as List).map((e) {
          if (e is! Map) return Education();
          return Education(
            institution: e['institution']?.toString() ?? '',
            area: e['title']?.toString() ?? '',
            endDate: e['year_completed']?.toString() ?? '',
            score: e['marks_or_grade']?.toString() ?? '',
          );
        }).toList();
        r.education.addAll(edus);
      }
      if (r.basics.image.trim().isEmpty) {
        final ph = prof['profile_photo_url']?.toString().trim() ??
            prof['profile_photo']?.toString().trim() ??
            '';
        if (ph.isNotEmpty) {
          r.basics.image = ph;
        }
      }
    } catch (_) {}

    if (!mounted) return;
    setState(() {
      _previewResume = r;
      _previewResumeReady = true;
    });
  }

  Future<void> _loadProfile() async {
    final tok = AppSession.token ?? widget.token;
    if (tok.isEmpty) return;
    try {
      final raw = await JobSeekerApiService.instance.getSeekerProfile();
      if (!mounted) return;
      setState(() => _profileSummary = SeekerProfileSummary.fromJson(raw));
    } catch (_) {}
  }

  Future<void> _loadTemplates() async {
    setState(() => isLoading = true);
    try {
      final loadedTemplates = await _resumeService.getTemplates();
      if (!mounted) return;
      setState(() {
        templates = loadedTemplates;
        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error loading templates: $e')),
      );
    }
  }

  List<ResumeTemplate> _getFilteredTemplates() {
    if (selectedCategory == 'all') {
      return templates;
    }
    return templates.where((t) => t.category == selectedCategory).toList();
  }

  int get _featuredTemplateCount =>
      templates.isEmpty ? 0 : (templates.length >= 10 ? 10 : templates.length);

  Widget _buildRealtimeTemplateCarousel(TextTheme textTheme) {
    final n = _featuredTemplateCount;
    if (n == 0) return const SizedBox.shrink();

    final mq = MediaQuery.sizeOf(context);
    final cardTotalH = (mq.height * 0.44).clamp(340.0, 520.0);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                widget.resumeForReuse != null
                    ? 'Your content in every layout'
                    : 'Your resume is ready — swipe to compare designs',
                style: textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w900,
                  color: AppColors.textPrimary,
                  height: 1.25,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                _livePreviewResume != null
                    ? 'Each card shows your name, skills, and history in that template (updates from your latest draft & profile).'
                    : (!_previewResumeReady
                        ? 'Loading your details for previews…'
                        : 'Add your profile or save a resume draft to see your own details in every template below.'),
                style: textTheme.bodyMedium?.copyWith(
                  color: AppColors.textSecondary,
                  fontWeight: FontWeight.w600,
                  height: 1.45,
                ),
              ),
            ],
          ),
        ),
        SizedBox(
          height: cardTotalH,
          child: PageView.builder(
            controller: _carouselController,
            itemCount: n,
            padEnds: true,
            onPageChanged: (i) => setState(() => _carouselPage = i),
            itemBuilder: (context, index) {
              final template = templates[index];
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6),
                child: _buildTemplateCard(
                  template,
                  textTheme,
                  isFeatured: true,
                  cardTotalHeight: cardTotalH,
                  liveResume: _livePreviewResume,
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(n, (i) {
            final active = i == _carouselPage;
            return GestureDetector(
              onTap: () {
                _carouselController.animateToPage(
                  i,
                  duration: const Duration(milliseconds: 280),
                  curve: Curves.easeOutCubic,
                );
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                margin: const EdgeInsets.symmetric(horizontal: 3),
                width: active ? 20 : 7,
                height: 7,
                decoration: BoxDecoration(
                  color: active ? AppColors.primary : Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            );
          }),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
          child: Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => _openBuilder(templates[_carouselPage.clamp(0, n - 1)]),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.primary,
                    side: const BorderSide(color: AppColors.primary, width: 1.2),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: const Text('Edit resume', style: TextStyle(fontWeight: FontWeight.w800)),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () => _selectTemplate(templates[_carouselPage.clamp(0, n - 1)]),
                  icon: const Icon(Icons.check_rounded, size: 20),
                  label: const Text('Use this template', style: TextStyle(fontWeight: FontWeight.w800)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC), // Slight slate tint for premium feel
      appBar: AppBar(
        title: Text(
          'Resume Templates',
          style: textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w900,
            color: AppColors.textPrimary,
          ),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded, color: AppColors.textPrimary),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
          : SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (widget.resumeForReuse != null)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(24, 12, 24, 0),
                      child: Material(
                        color: AppColors.primary.withOpacity(0.08),
                        borderRadius: BorderRadius.circular(14),
                        child: Padding(
                          padding: const EdgeInsets.all(14),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Icon(
                                Icons.swap_horiz_rounded,
                                color: AppColors.primary,
                                size: 22,
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  'Change layout only — your experience, education, skills, and photo stay with this resume. Save from the builder when done.',
                                  style: textTheme.bodySmall?.copyWith(
                                    color: AppColors.textPrimary,
                                    height: 1.4,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  // Search & Header
                  Container(
                    width: double.infinity,
                    color: Colors.white,
                    padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Search Bar
                        Container(
                          height: 52,
                          decoration: BoxDecoration(
                            color: const Color(0xFFF1F5F9),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: TextField(
                            decoration: InputDecoration(
                              hintText: 'Search templates (ex: Modern, Classic...)',
                              hintStyle: TextStyle(color: Colors.grey.shade500, fontSize: 14),
                              prefixIcon: const Icon(Icons.search_rounded, color: AppColors.primary),
                              border: InputBorder.none,
                              enabledBorder: InputBorder.none,
                              focusedBorder: InputBorder.none,
                              contentPadding: const EdgeInsets.symmetric(vertical: 14),
                            ),
                          ),
                        ),
                        const SizedBox(height: 24),
                        Text(
                          'Choose Your Perfect Design',
                          style: textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.w900,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Select from our high-converting templates crafted by career experts.',
                          style: textTheme.bodyMedium?.copyWith(
                            color: AppColors.textPrimary,
                            fontWeight: FontWeight.w700,
                            height: 1.5,
                          ),
                        ),
                      ],
                    ),
                  ),

                  _buildRealtimeTemplateCarousel(textTheme),

                  const SizedBox(height: 24),

                  // Categories
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                    child: Text(
                      'Browse by Category',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                  SizedBox(
                    height: 48,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      children: [
                        _buildCategoryChip('all', '✨ All Designs'),
                        _buildCategoryChip('professional', '👔 Professional'),
                        _buildCategoryChip('modern', '⚡ Modern'),
                        _buildCategoryChip('ats', '🎯 ATS Friendly'),
                        _buildCategoryChip('creative', '🎨 Creative'),
                        _buildCategoryChip('premium', '⭐ Premium'),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  // All Grid — aspect ratio from width so preview + footer fit
                  _buildSectionHeader('All Templates', textTheme),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 40),
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        const crossAxisCount = 2;
                        const crossSpacing = 16.0;
                        final tileW = (constraints.maxWidth - crossSpacing) /
                            crossAxisCount;
                        const footerBlock = 84.0;
                        final tileH = footerBlock + tileW * 1.22;
                        final ar = (tileW / tileH).clamp(0.40, 0.72);
                        return GridView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          gridDelegate:
                              SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: crossAxisCount,
                            childAspectRatio: ar,
                            crossAxisSpacing: crossSpacing,
                            mainAxisSpacing: 20,
                          ),
                          itemCount: _getFilteredTemplates().length,
                          itemBuilder: (context, index) {
                            final template = _getFilteredTemplates()[index];
                            return _buildTemplateCard(
                              template,
                              textTheme,
                              liveResume: _livePreviewResume,
                            );
                          },
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  Widget _buildSectionHeader(String title, TextTheme textTheme, {VoidCallback? onSeeAll}) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w900,
              color: AppColors.textPrimary,
              letterSpacing: -0.2,
            ),
          ),
          if (onSeeAll != null)
            GestureDetector(
              onTap: onSeeAll,
              child: Text(
                'View all',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                  color: AppColors.primary,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildCategoryChip(String id, String label) {
    final isSelected = selectedCategory == id;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: FilterChip(
        label: Text(label),
        selected: isSelected,
        onSelected: (selected) {
          setState(() => selectedCategory = id);
        },
        backgroundColor: Colors.grey.shade100,
        selectedColor: AppColors.primary.withOpacity(0.1),
        checkmarkColor: AppColors.primary,
        labelStyle: TextStyle(
          color: isSelected ? AppColors.primary : AppColors.textPrimary,
          fontWeight: isSelected ? FontWeight.w800 : FontWeight.w700,
        ),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(
            color: isSelected ? AppColors.primary : Colors.transparent,
            width: 1,
          ),
        ),
      ),
    );
  }

  Widget _buildTemplateCard(
    ResumeTemplate template,
    TextTheme textTheme, {
    bool isFeatured = false,
    double? cardTotalHeight,
    JsonResume? liveResume,
  }) {
    final double pad = isFeatured ? 12 : 8;
    final double bottomPadH = isFeatured ? 14.0 : 12.0;
    final double bottomPadV = isFeatured ? 12.0 : 10.0;
    final double footerBlock =
        bottomPadV * 2 + bottomPadH + (isFeatured ? 52 : 48);
    final double previewAreaH = cardTotalHeight != null
        ? (cardTotalHeight - footerBlock).clamp(120.0, 900.0)
        : 260;
    final double previewDesignHeight = previewAreaH;

    // Enable screenshot fallback even if a resume is provided, to show professional previews in the gallery.
    const useMock = true;

    Widget previewPane({required BoxConstraints constraints}) {
      final w = constraints.maxWidth;
      return FittedBox(
        fit: BoxFit.contain,
        alignment: Alignment.topCenter,
        clipBehavior: Clip.hardEdge,
        child: SizedBox(
          width: w,
          height: previewDesignHeight,
          child: TemplatePreview(
            variant: template.designVariant,
            height: previewDesignHeight,
            resume: liveResume,
            useMockData: useMock,
            filledScreenshotAsset: filledPreviewScreenshotPath(template.id),
          ),
        ),
      );
    }

    Widget previewStack() {
      return ClipRRect(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        child: ColoredBox(
          color: Colors.grey.shade50,
          child: Stack(
            fit: StackFit.expand,
            children: [
              Positioned.fill(
                child: Padding(
                  padding: EdgeInsets.all(pad),
                  child: LayoutBuilder(
                    builder: (context, c) => previewPane(constraints: c),
                  ),
                ),
              ),
              Positioned(
                top: 8,
                right: 8,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withOpacity(0.9),
                    borderRadius: BorderRadius.circular(8),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.1),
                        blurRadius: 4,
                      ),
                    ],
                  ),
                  child: const Text(
                    'FREE',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 9,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    return GestureDetector(
      onTap: () => _selectTemplate(template),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.white, width: 0),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(isFeatured ? 0.08 : 0.05),
              blurRadius: isFeatured ? 20 : 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (cardTotalHeight != null)
              SizedBox(height: previewAreaH, child: previewStack())
            else
              Expanded(child: previewStack()),
            Padding(
              padding: EdgeInsets.fromLTRB(
                bottomPadH,
                bottomPadV,
                bottomPadH,
                bottomPadV + 2,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    template.name,
                    style: textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: AppColors.textPrimary,
                      fontSize: isFeatured ? 14 : 13,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  SizedBox(height: isFeatured ? 6 : 4),
                  Row(
                    children: [
                      Flexible(
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                          decoration: BoxDecoration(
                            color: AppColors.primary.withOpacity(0.08),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            template.category.toUpperCase(),
                            style: TextStyle(
                              fontSize: 8,
                              color: AppColors.primary,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 0.4,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ),
                      const Spacer(),
                      const Icon(Icons.star_rounded, color: Colors.amber, size: 13),
                      const SizedBox(width: 2),
                      const Text(
                        '4.8',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w900,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _selectTemplate(ResumeTemplate template) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetCtx) => _TemplateDetailSheet(
        template: template,
        profileSummary: _profileSummary,
        liveResume: _livePreviewResume,
        onContinue: () {
          Navigator.pop(sheetCtx);
          final reuse = widget.resumeForReuse;
          if (reuse != null) {
            Navigator.pop(
              context,
              ResumeTemplatePickResult(
                template: template,
                resume: reuse,
                existingResumeId: widget.existingResumeIdForReuse,
              ),
            );
            return;
          }
          _openBuilder(template);
        },
      ),
    );
  }

  void _openBuilder(ResumeTemplate template) async {
    final uid = AppSession.userId ?? widget.userId;
    final tok = AppSession.token ?? widget.token;

    setState(() => isLoading = true);
    JsonResume? seed;
    try {
      final raw = await JobSeekerApiService.instance.getResumeDrafts();
      final draft = pickBestResumeDraftForPrefill(raw);
      final map = draft != null ? resumeDraftContentMap(draft) : null;
      if (map != null && map.isNotEmpty) {
        seed = JsonResume.fromJson(map);
      }
    } catch (_) {
      seed = null;
    }
    if (!mounted) return;
    setState(() => isLoading = false);

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ResumeBuilderScreen(
          template: template,
          userId: uid,
          token: tok,
          initialResume: seed,
        ),
      ),
    );
  }
}

class _TemplateDetailSheet extends StatelessWidget {
  final ResumeTemplate template;
  final SeekerProfileSummary? profileSummary;
  final JsonResume? liveResume;
  final VoidCallback onContinue;

  const _TemplateDetailSheet({
    required this.template,
    required this.profileSummary,
    required this.liveResume,
    required this.onContinue,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Container(
      height: MediaQuery.of(context).size.height * 0.7,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
      ),
      child: Column(
        children: [
          const SizedBox(height: 12),
          Container(
            width: 40,
            height: 5,
            decoration: BoxDecoration(
              color: Colors.grey.shade200,
              borderRadius: BorderRadius.circular(10),
            ),
          ),
          const SizedBox(height: 24),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppColors.primary.withOpacity(0.1),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(Icons.description_rounded, color: AppColors.primary),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              template.name,
                              style: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w900),
                            ),
                            Text(
                              '${template.category[0].toUpperCase()}${template.category.substring(1)} Template',
                              style: textTheme.bodyMedium?.copyWith(
                                color: AppColors.textPrimary,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  Container(
                    height: 240,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: Colors.grey.shade50,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: Colors.grey.shade100),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: TemplatePreview(
                        variant: template.designVariant,
                        height: 200,
                        resume: liveResume,
                        useMockData: liveResume == null,
                        filledScreenshotAsset: filledPreviewScreenshotPath(template.id),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    'Description',
                    style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    template.description,
                    style: textTheme.bodyMedium?.copyWith(
                      color: AppColors.textPrimary,
                      fontWeight: FontWeight.w600,
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    'Included Sections',
                    style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: template.sections.map((s) => Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                      decoration: BoxDecoration(
                        color: Colors.grey.shade100,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        s.replaceAll('_', ' ').toUpperCase(),
                        style: const TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    )).toList(),
                  ),
                  const SizedBox(height: 32),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(24),
            child: SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton(
                onPressed: onContinue,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  elevation: 0,
                ),
                child: const Text('Use This Template', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
