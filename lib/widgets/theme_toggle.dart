import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/theme_provider.dart';
import '../theme/app_theme.dart';

class ThemeToggle extends StatelessWidget {
  final bool showLabel;
  final double? size;

  const ThemeToggle({super.key, this.showLabel = true, this.size});

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final themeProvider = Provider.of<ThemeProvider>(context);

    return GestureDetector(
      onTap: () {
        themeProvider.toggleTheme();
        _showThemeChangedSnackBar(context, themeProvider.isDarkMode);
      },
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: screenWidth * 0.03,
          vertical: screenWidth * 0.02,
        ),
        decoration: BoxDecoration(
          color: AppTheme.surfaceColor(themeProvider.isDarkMode),
          borderRadius: BorderRadius.circular(25),
          border: Border.all(
            color: AppTheme.cardColor(themeProvider.isDarkMode),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 300),
              child: Icon(
                themeProvider.isDarkMode ? Icons.dark_mode : Icons.light_mode,
                key: ValueKey(themeProvider.isDarkMode),
                color: themeProvider.isDarkMode ? Colors.amber : Colors.orange,
                size: size ?? screenWidth * 0.05,
              ),
            ),
            if (showLabel) ...[
              SizedBox(width: screenWidth * 0.02),
              Text(
                themeProvider.isDarkMode ? 'Dark' : 'Light',
                style: TextStyle(
                  color: AppTheme.textPrimary(themeProvider.isDarkMode),
                  fontSize: screenWidth * 0.035,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  void _showThemeChangedSnackBar(BuildContext context, bool isDark) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              isDark ? Icons.dark_mode : Icons.light_mode,
              color: Colors.white,
              size: 20,
            ),
            const SizedBox(width: 8),
            Text('Switched to ${isDark ? 'Dark' : 'Light'} theme'),
          ],
        ),
        backgroundColor: AppTheme.primaryColor,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        duration: const Duration(seconds: 2),
      ),
    );
  }
}

class AnimatedThemeToggle extends StatefulWidget {
  const AnimatedThemeToggle({super.key});

  @override
  State<AnimatedThemeToggle> createState() => _AnimatedThemeToggleState();
}

class _AnimatedThemeToggleState extends State<AnimatedThemeToggle>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final screenWidth = MediaQuery.of(context).size.width;

    return GestureDetector(
      onTap: () {
        themeProvider.toggleTheme();
        if (themeProvider.isDarkMode) {
          _animationController.forward();
        } else {
          _animationController.reverse();
        }
      },
      child: Container(
        width: screenWidth * 0.15,
        height: screenWidth * 0.08,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(25),
          color:
              themeProvider.isDarkMode
                  ? const Color(0xFF374151)
                  : const Color(0xFFE2E8F0),
        ),
        child: Stack(
          children: [
            AnimatedPositioned(
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeInOut,
              left:
                  themeProvider.isDarkMode
                      ? screenWidth * 0.08
                      : screenWidth * 0.01,
              top: screenWidth * 0.01,
              child: Container(
                width: screenWidth * 0.06,
                height: screenWidth * 0.06,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color:
                      themeProvider.isDarkMode ? Colors.amber : Colors.orange,
                  boxShadow: [
                    BoxShadow(
                      color: (themeProvider.isDarkMode
                              ? Colors.amber
                              : Colors.orange)
                          .withValues(alpha: 0.3),
                      blurRadius: 8,
                      spreadRadius: 2,
                    ),
                  ],
                ),
                child: Icon(
                  themeProvider.isDarkMode
                      ? Icons.nightlight_round
                      : Icons.wb_sunny,
                  color: Colors.white,
                  size: screenWidth * 0.03,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }
}
