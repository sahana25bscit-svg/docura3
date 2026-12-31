import 'package:material_ui/material_ui.dart';

import '../core/constants.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../widgets/responsive_container.dart';

class _OnboardingSlide {
  const _OnboardingSlide({
    required this.icon,
    required this.accent,
    required this.badge,
    required this.title,
    required this.description,
    required this.highlights,
  });

  final IconData icon;
  final Color accent;
  final String badge;
  final String title;
  final String description;
  final List<String> highlights;
}

/// Three-step onboarding flow explaining Docura's purpose, scenario checklists,
/// and offline progress tracking.
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({
    super.key,
    required this.onComplete,
  });

  final Future<void> Function() onComplete;

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _pageIndex = 0;

  static const List<_OnboardingSlide> _slides = [
    _OnboardingSlide(
      icon: Icons.verified_user_rounded,
      accent: AppColors.primary,
      badge: 'PURPOSE & PRIVACY',
      title: 'Accurate government checklists, even offline.',
      description:
          'Docura helps Indian citizens prepare the right paperwork before visiting a Seva Kendra, RTO, PSK, or Taluk office — with zero login and zero data uploaded.',
      highlights: [
        'Works 100% offline with built-in guides & helplines',
        'Never asks for Aadhaar, PAN, or bank numbers',
        'Designed for readability across every screen size',
      ],
    ),
    _OnboardingSlide(
      icon: Icons.alt_route_rounded,
      accent: AppColors.saffron,
      badge: 'SCENARIO-BASED CHECKLISTS',
      title: 'Exact rules for your specific scenario.',
      description:
          'Every service adapts to what you actually need — fresh application, renewal, address update, minor applicant, or correction — so you never carry unnecessary papers.',
      highlights: [
        'Clear Mandatory, Conditional & Optional badges',
        'Accepted alternatives & validity rules for each proof',
        'Original, photocopy & self-attested format guidance',
      ],
    ),
    _OnboardingSlide(
      icon: Icons.checklist_rounded,
      accent: AppColors.verified,
      badge: 'PROGRESS TRACKING',
      title: 'Track readiness and reuse proofs easily.',
      description:
          'Check off documents as you gather them, add personal notes, and mark common proofs once inside My Document Wallet to auto-match future applications.',
      highlights: [
        'Save progress automatically on your device',
        'Follow step-by-step timelines to avoid rejections',
        'Copy clean checklist summaries to share or print',
      ],
    ),
  ];

  bool get _isLast => _pageIndex == _slides.length - 1;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _next() {
    if (_isLast) {
      widget.onComplete();
      return;
    }
    _pageController.nextPage(
      duration: const Duration(milliseconds: 280),
      curve: Curves.easeOutCubic,
    );
  }

  void _back() {
    if (_pageIndex == 0) return;
    _pageController.previousPage(
      duration: const Duration(milliseconds: 260),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      body: SafeArea(
        child: ResponsiveContainer(
          maxWidth: 640,
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.only(top: AppSpacing.sm),
                child: Row(
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color: colors.primary.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Icon(
                            Icons.fact_check_outlined,
                            color: colors.primary,
                            size: 18,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.xs),
                        Text(AppConstants.appName, style: textTheme.titleLarge),
                      ],
                    ),
                    const Spacer(),
                    if (!_isLast)
                      TextButton(
                        onPressed: widget.onComplete,
                        child: const Text('Skip'),
                      ),
                  ],
                ),
              ),
              Expanded(
                child: PageView.builder(
                  controller: _pageController,
                  itemCount: _slides.length,
                  onPageChanged: (index) => setState(() => _pageIndex = index),
                  itemBuilder: (context, index) {
                    final slide = _slides[index];
                    return Center(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.symmetric(
                          vertical: AppSpacing.lg,
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Center(
                              child: Container(
                                width: 108,
                                height: 108,
                                decoration: BoxDecoration(
                                  color: slide.accent.withValues(alpha: 0.14),
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(
                                  slide.icon,
                                  size: 52,
                                  color: slide.accent,
                                ),
                              ),
                            ),
                            const SizedBox(height: AppSpacing.xl),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: slide.accent.withValues(alpha: 0.12),
                                borderRadius: BorderRadius.circular(
                                  AppSpacing.radiusBadge,
                                ),
                              ),
                              child: Text(
                                slide.badge,
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 0.6,
                                  color: slide.accent,
                                ),
                              ),
                            ),
                            const SizedBox(height: AppSpacing.sm),
                            Text(slide.title, style: textTheme.headlineLarge),
                            const SizedBox(height: AppSpacing.sm),
                            Text(slide.description, style: textTheme.bodyLarge),
                            const SizedBox(height: AppSpacing.lg),
                            Card(
                              child: Padding(
                                padding: const EdgeInsets.all(AppSpacing.md),
                                child: Column(
                                  children: [
                                    for (var i = 0;
                                        i < slide.highlights.length;
                                        i++) ...[
                                      if (i > 0)
                                        const SizedBox(height: AppSpacing.sm),
                                      Row(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Icon(
                                            Icons.check_circle_rounded,
                                            size: 18,
                                            color: slide.accent,
                                          ),
                                          const SizedBox(width: AppSpacing.sm),
                                          Expanded(
                                            child: Text(
                                              slide.highlights[i],
                                              style: textTheme.bodyMedium
                                                  ?.copyWith(
                                                color: colors.onSurface,
                                                fontWeight: FontWeight.w500,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.lg),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        for (var i = 0; i < _slides.length; i++)
                          AnimatedContainer(
                            duration: const Duration(milliseconds: 220),
                            margin: const EdgeInsets.symmetric(horizontal: 4),
                            width: _pageIndex == i ? 26 : 8,
                            height: 8,
                            decoration: BoxDecoration(
                              color: _pageIndex == i
                                  ? _slides[_pageIndex].accent
                                  : colors.outlineVariant,
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Row(
                      children: [
                        if (_pageIndex > 0) ...[
                          OutlinedButton.icon(
                            onPressed: _back,
                            icon: const Icon(Icons.arrow_back_rounded, size: 18),
                            label: const Text('Back'),
                          ),
                          const SizedBox(width: AppSpacing.sm),
                        ],
                        Expanded(
                          child: FilledButton.icon(
                            onPressed: _next,
                            icon: Icon(
                              _isLast
                                  ? Icons.check_rounded
                                  : Icons.arrow_forward_rounded,
                              size: 18,
                            ),
                            label: Text(_isLast ? 'Get Started' : 'Next'),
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
      ),
    );
  }
}
