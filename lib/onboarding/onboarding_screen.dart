import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../theme/app_theme.dart';
import '../widgets/custom_button.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  final List<OnboardingPage> _pages = [
    OnboardingPage(
      title: "Welcome to Metro Mind",
      description:
          "Your intelligent companion for navigating city life with real-time insights and community-driven updates.",
      icon: Icons.location_city,
      color: AppTheme.primaryColor,
    ),
    OnboardingPage(
      title: "Real-Time Traffic Updates",
      description:
          "Get instant notifications about traffic conditions, road closures, and the best routes to your destination.",
      icon: Icons.traffic,
      color: AppTheme.warningColor,
    ),
    OnboardingPage(
      title: "Community Reports",
      description:
          "Share and discover local incidents, events, and conditions reported by your community in real-time.",
      icon: Icons.people,
      color: AppTheme.successColor,
    ),
    OnboardingPage(
      title: "AI-Powered Insights",
      description:
          "Experience intelligent analysis of city patterns, crowd density, and personalized recommendations.",
      icon: Icons.psychology,
      color: AppTheme.secondaryColor,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;

    return Scaffold(
      backgroundColor: AppTheme.backgroundColor(true),
      body: SafeArea(
        child: Column(
          children: [
            // Skip button
            Align(
              alignment: Alignment.centerRight,
              child: Padding(
                padding: EdgeInsets.all(screenWidth * 0.04),
                child: TextButton(
                  onPressed: _completeOnboarding,
                  child: Text(
                    'Skip',
                    style: TextStyle(
                      color: AppTheme.textSecondary(true),
                      fontSize: screenWidth * 0.04,
                    ),
                  ),
                ),
              ),
            ),

            // Page view
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                onPageChanged: (index) {
                  setState(() {
                    _currentPage = index;
                  });
                },
                itemCount: _pages.length,
                itemBuilder: (context, index) {
                  return _buildPage(_pages[index], screenWidth, screenHeight);
                },
              ),
            ),

            // Page indicators
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(
                _pages.length,
                (index) => _buildIndicator(index, screenWidth),
              ),
            ),

            SizedBox(height: screenHeight * 0.04),

            // Navigation buttons
            Padding(
              padding: EdgeInsets.symmetric(horizontal: screenWidth * 0.06),
              child: Row(
                children: [
                  if (_currentPage > 0)
                    Expanded(
                      child: CustomButton(
                        text: 'Previous',
                        onPressed: _previousPage,
                        isSecondary: true,
                      ),
                    ),
                  if (_currentPage > 0) SizedBox(width: screenWidth * 0.04),
                  Expanded(
                    child: CustomButton(
                      text:
                          _currentPage == _pages.length - 1
                              ? 'Get Started'
                              : 'Next',
                      onPressed:
                          _currentPage == _pages.length - 1
                              ? _completeOnboarding
                              : _nextPage,
                      icon:
                          _currentPage == _pages.length - 1
                              ? Icons.rocket_launch
                              : Icons.arrow_forward,
                    ),
                  ),
                ],
              ),
            ),

            SizedBox(height: screenHeight * 0.04),
          ],
        ),
      ),
    );
  }

  Widget _buildPage(
    OnboardingPage page,
    double screenWidth,
    double screenHeight,
  ) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: screenWidth * 0.06),
      child: SingleChildScrollView(
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: screenHeight * 0.6),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
          // Icon with animated container
          AnimatedContainer(
            duration: const Duration(milliseconds: 600),
            curve: Curves.easeInOutBack,
            padding: EdgeInsets.all(screenWidth * 0.08),
            decoration: BoxDecoration(
              color: page.color.withValues(alpha: 0.1),
              shape: BoxShape.circle,
              border: Border.all(
                color: page.color.withValues(alpha: 0.3),
                width: 2,
              ),
            ),
            child: Icon(page.icon, size: screenWidth * 0.2, color: page.color),
          ),

          SizedBox(height: screenHeight * 0.06),

          // Title
          Text(
            page.title,
            style: TextStyle(
              fontSize: screenWidth * 0.07,
              fontWeight: FontWeight.bold,
              color: AppTheme.textPrimary(true),
            ),
            textAlign: TextAlign.center,
          ),

          SizedBox(height: screenHeight * 0.03),

          // Description
          Text(
            page.description,
            style: TextStyle(
              fontSize: screenWidth * 0.04,
              color: AppTheme.textSecondary(true),
              height: 1.5,
            ),
            textAlign: TextAlign.center,
          ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildIndicator(int index, double screenWidth) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      margin: EdgeInsets.symmetric(horizontal: screenWidth * 0.01),
      height: screenWidth * 0.02,
      width: _currentPage == index ? screenWidth * 0.08 : screenWidth * 0.02,
      decoration: BoxDecoration(
        color:
            _currentPage == index
                ? AppTheme.primaryColor
                : AppTheme.textSecondary(true).withValues(alpha: 0.3),
        borderRadius: BorderRadius.circular(screenWidth * 0.01),
      ),
    );
  }

  void _nextPage() {
    if (_currentPage < _pages.length - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  void _previousPage() {
    if (_currentPage > 0) {
      _pageController.previousPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  Future<void> _completeOnboarding() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('onboarding_completed', true);

    if (mounted) {
      Navigator.pushReplacementNamed(context, '/login');
    }
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }
}

class OnboardingPage {
  final String title;
  final String description;
  final IconData icon;
  final Color color;

  OnboardingPage({
    required this.title,
    required this.description,
    required this.icon,
    required this.color,
  });
}
