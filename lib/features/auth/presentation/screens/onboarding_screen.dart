import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_routes.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/mostawa_theme_extension.dart';
import '../../../../core/widgets/mostawa_icon.dart';
import '../../../../core/widgets/mostawa_illustrations.dart';
import '../../../../core/widgets/primary_gradient_button.dart';
import '../providers/auth_provider.dart';

/// Screens 02–04: 3-slide Onboarding PageView with dots, Skip ->, and Get Started gradient CTA.
class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _nextSlide() {
    _pageController.nextPage(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOutCubic,
    );
  }

  Future<void> _finishOnboarding() async {
    await ref.read(authProvider.notifier).completeOnboarding();
    if (mounted) {
      context.go(AppRoutes.login);
    }
  }

  @override
  Widget build(BuildContext context) {
    final ext = context.mostawaTheme;

    final slides = [
      (
        OnboardingSlideKind.progress,
        context.tr('onboardingTitle1'),
        context.tr('onboardingDesc1'),
      ),
      (
        OnboardingSlideKind.notifications,
        context.tr('onboardingTitle2'),
        context.tr('onboardingDesc2'),
      ),
      (
        OnboardingSlideKind.aiInsights,
        context.tr('onboardingTitle3'),
        context.tr('onboardingDesc3'),
      ),
    ];

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
          child: Column(
            children: [
              Expanded(
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final illustrationSize = math.min(
                      294.0,
                      math.min(
                        constraints.maxWidth - 8,
                        constraints.maxHeight * 0.56,
                      ),
                    );
                    return PageView.builder(
                      controller: _pageController,
                      itemCount: slides.length,
                      onPageChanged: (index) =>
                          setState(() => _currentPage = index),
                      itemBuilder: (context, index) {
                        final slide = slides[index];
                        return Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            OnboardingIllustration(
                              kind: slide.$1,
                              size: illustrationSize,
                            ),
                            const SizedBox(height: 24),
                            Text(
                              slide.$2,
                              textAlign: TextAlign.center,
                              style: Theme.of(context)
                                  .textTheme
                                  .headlineMedium
                                  ?.copyWith(
                                    fontSize: 27,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: -0.4,
                                    color: ext.headingColor,
                                  ),
                            ),
                            const SizedBox(height: 12),
                            Padding(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 16),
                              child: Text(
                                slide.$3,
                                textAlign: TextAlign.center,
                                style: Theme.of(context)
                                    .textTheme
                                    .bodyLarge
                                    ?.copyWith(
                                      fontSize: 14.5,
                                      fontWeight: FontWeight.w500,
                                      color: ext.headingColor.withAlpha(225),
                                      height: 1.45,
                                    ),
                              ),
                            ),
                          ],
                        );
                      },
                    );
                  },
                ),
              ),
              // Page indicator dots (3 equal 10px circles matching Figma)
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(slides.length, (index) {
                  final active = index == _currentPage;
                  return AnimatedContainer(
                    duration: const Duration(milliseconds: 220),
                    margin: const EdgeInsets.symmetric(horizontal: 6),
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(
                      color: active ? ext.headingColor : ext.infoBg,
                      shape: BoxShape.circle,
                    ),
                  );
                }),
              ),
              const SizedBox(height: 44),
              SizedBox(
                height: 52,
                child: _currentPage == slides.length - 1
                    ? PrimaryGradientButton(
                        label: context.tr('getStarted'),
                        height: 52,
                        borderRadius: 14,
                        onPressed: _finishOnboarding,
                      )
                    : Align(
                        alignment: AlignmentDirectional.centerEnd,
                        child: TextButton(
                          onPressed: _nextSlide,
                          style: TextButton.styleFrom(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 8,
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                context.tr('skip'),
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w500,
                                  color: ext.headingColor,
                                ),
                              ),
                              const SizedBox(width: 10),
                              MostawaIcon(
                                MostawaIcons.arrowForward,
                                color: ext.headingColor,
                                size: 18,
                                matchTextDirection: true,
                              ),
                            ],
                          ),
                        ),
                      ),
              ),
              const SizedBox(height: 18),
            ],
          ),
        ),
      ),
    );
  }
}
