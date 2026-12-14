import 'package:flutter/material.dart';
import 'package:online_complaint_registration/core/constants/app_assets.dart';
import 'package:online_complaint_registration/core/constants/app_spacing.dart';
import 'package:online_complaint_registration/core/constants/app_strings.dart';
import 'package:online_complaint_registration/core/ui/brand_mark.dart';
import 'package:online_complaint_registration/features/onboarding/presentation/widgets/onboarding_page.dart';
import 'package:online_complaint_registration/features/onboarding/presentation/widgets/page_indicator.dart';

/// Three intro slides. Only UI state (current page), so no bloc is needed.
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({required this.onFinished, super.key});

  static const Key skipButtonKey = Key('onboarding_skip_button');
  static const Key nextButtonKey = Key('onboarding_next_button');

  static const List<OnboardingItem> items = [
    OnboardingItem(
      image: AppAssets.onboarding1,
      title: AppStrings.onboardingTitle1,
      description: AppStrings.onboardingBody1,
    ),
    OnboardingItem(
      image: AppAssets.onboarding2,
      title: AppStrings.onboardingTitle2,
      description: AppStrings.onboardingBody2,
    ),
    OnboardingItem(
      image: AppAssets.onboarding3,
      title: AppStrings.onboardingTitle3,
      description: AppStrings.onboardingBody3,
    ),
  ];

  final VoidCallback onFinished;

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  static const Duration _pageAnimation = Duration(milliseconds: 300);

  final _controller = PageController();
  int _currentPage = 0;

  bool get _isLastPage => _currentPage == OnboardingScreen.items.length - 1;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _next() async {
    if (_isLastPage) {
      widget.onFinished();
      return;
    }
    await _controller.nextPage(duration: _pageAnimation, curve: Curves.ease);
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.xxl,
                AppSpacing.md,
                AppSpacing.sm,
                AppSpacing.xxl,
              ),
              child: Row(
                children: [
                  const BrandMark(size: AppSpacing.iconBox - AppSpacing.xs),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Text(
                      AppStrings.appShortTitle,
                      style: textTheme.titleMedium,
                    ),
                  ),
                  Visibility(
                    visible: !_isLastPage,
                    maintainSize: true,
                    maintainAnimation: true,
                    maintainState: true,
                    child: TextButton(
                      key: OnboardingScreen.skipButtonKey,
                      onPressed: widget.onFinished,
                      child: const Text(AppStrings.onboardingSkip),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: PageView.builder(
                controller: _controller,
                itemCount: OnboardingScreen.items.length,
                onPageChanged: (index) => setState(() => _currentPage = index),
                itemBuilder: (context, index) =>
                    OnboardingPage(item: OnboardingScreen.items[index]),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(AppSpacing.xxl),
              child: Column(
                children: [
                  PageIndicator(
                    count: OnboardingScreen.items.length,
                    currentIndex: _currentPage,
                  ),
                  const SizedBox(height: AppSpacing.xxl),
                  ElevatedButton(
                    key: OnboardingScreen.nextButtonKey,
                    onPressed: _next,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          _isLastPage
                              ? AppStrings.onboardingFinish
                              : AppStrings.onboardingNext,
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        const Icon(
                          Icons.arrow_forward_rounded,
                          size: AppSpacing.iconSm,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
