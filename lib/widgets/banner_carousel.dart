import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/banner.dart' as banner_model;
import '../utils/app_colors.dart';

class BannerCarousel extends StatefulWidget {
  final List<banner_model.PromoBanner> banners;

  const BannerCarousel({
    super.key,
    required this.banners,
  });

  @override
  State<BannerCarousel> createState() => _BannerCarouselState();
}

class _BannerCarouselState extends State<BannerCarousel> {
  late PageController _pageController;
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    _pageController = PageController(viewportFraction: 0.95);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _launchUrl(String? url) async {
    if (url == null || url.trim().isEmpty) return;
    var trimmed = url.trim();
    var uri = Uri.tryParse(trimmed);
    if (uri == null) return;
    if (!uri.hasScheme) {
      uri = Uri.tryParse('https://$trimmed');
    }
    if (uri == null || !uri.hasScheme) return;
    try {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (e) {
      debugPrint('Could not launch $url: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.banners.isEmpty) {
      return const SizedBox.shrink();
    }

    return Column(
      children: [
        SizedBox(
          height: 170,
          child: PageView.builder(
            controller: _pageController,
            onPageChanged: (index) {
              setState(() => _currentIndex = index);
            },
            itemCount: widget.banners.length,
            itemBuilder: (context, index) {
              final banner = widget.banners[index];
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: _BannerCard(
                  banner: banner,
                  onTap: () {
                    final link = banner.buttonLink?.trim();
                    if (link != null && link.isNotEmpty) {
                      _launchUrl(link);
                    }
                  },
                ),
              );
            },
          ),
        ),
        if (widget.banners.length > 1) ...[
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(
              widget.banners.length,
              (index) => GestureDetector(
                onTap: () {
                  _pageController.animateToPage(
                    index,
                    duration: const Duration(milliseconds: 300),
                    curve: Curves.easeInOut,
                  );
                },
                child: Container(
                  width: 8,
                  height: 8,
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: _currentIndex == index
                        ? AppColors.primary
                        : AppColors.primary.withOpacity(0.3),
                  ),
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class _BannerCard extends StatelessWidget {
  final banner_model.PromoBanner banner;
  final VoidCallback onTap;

  const _BannerCard({
    required this.banner,
    required this.onTap,
  });

  Color _parseColor(String? colorString) {
    if (colorString == null || colorString.isEmpty) {
      return AppColors.primary;
    }

    try {
      return Color(int.parse(colorString.replaceFirst('#', '0xff')));
    } catch (_) {
      return AppColors.primary;
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final hasImage =
        banner.imageUrl != null && banner.imageUrl!.trim().isNotEmpty;
    final bgColor = _parseColor(banner.backgroundColor);
    final textColor = _parseColor(banner.textColor ?? '#FFFFFF');
    final fgColor = hasImage ? Colors.white : textColor;
    final hasLink =
        banner.buttonLink != null && banner.buttonLink!.trim().isNotEmpty;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: hasLink ? onTap : null,
        borderRadius: BorderRadius.circular(16),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: Stack(
            fit: StackFit.expand,
            children: [
              if (hasImage)
                Image.network(
                  banner.imageUrl!.trim(),
                  fit: BoxFit.cover,
                  width: double.infinity,
                  height: double.infinity,
                  alignment: Alignment.center,
                  errorBuilder: (context, error, stackTrace) {
                    return ColoredBox(
                      color: bgColor,
                      child: Center(
                        child: Icon(
                          Icons.broken_image_outlined,
                          color: fgColor.withOpacity(0.6),
                          size: 48,
                        ),
                      ),
                    );
                  },
                )
              else
                DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        bgColor,
                        bgColor.withOpacity(0.85),
                      ],
                    ),
                  ),
                ),
              Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment:
                      hasImage ? MainAxisAlignment.end : MainAxisAlignment.center,
                  mainAxisSize: MainAxisSize.max,
                  children: [
                    Text(
                      banner.title,
                      style: textTheme.titleLarge?.copyWith(
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                            color: fgColor,
                            letterSpacing: 0.3,
                            height: 1.1,
                          ) ??
                          TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                            color: fgColor,
                            letterSpacing: 0.3,
                            height: 1.1,
                          ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (banner.subtitle != null &&
                        banner.subtitle!.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Text(
                        banner.subtitle!,
                        style: TextStyle(
                          fontSize: 13,
                          color: hasImage
                              ? Colors.white.withOpacity(0.95)
                              : textColor.withOpacity(0.9),
                          fontWeight: FontWeight.w500,
                          height: 1.3,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                    if (banner.buttonText != null &&
                        banner.buttonText!.isNotEmpty) ...[
                      const SizedBox(height: 10),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: hasImage
                              ? Colors.white.withOpacity(0.95)
                              : Colors.white.withOpacity(0.9),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          banner.buttonText!,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: hasImage ? Colors.black87 : bgColor,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
