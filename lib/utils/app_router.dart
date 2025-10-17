import 'package:flutter/material.dart';
import '../splash_screen.dart';
import '../login_screen.dart';
import '../signup_screen.dart';
import '../home_screen.dart';
import '../chat_screen.dart';
import '../post_screen.dart';
import '../profile_screen.dart';
import '../search_screen.dart';
import '../bookmarks_screen.dart';
import '../trending_screen.dart';
import '../edit_profile_screen.dart';
import '../onboarding/onboarding_screen.dart';

class AppRouter {
  static const String splash = '/';
  static const String login = '/login';
  static const String signup = '/signup';
  static const String home = '/home';
  static const String chat = '/chat';
  static const String post = '/post';
  static const String profile = '/profile';
  static const String editProfile = '/edit-profile';
  static const String search = '/search';
  static const String bookmarks = '/bookmarks';
  static const String trending = '/trending';
  static const String onboarding = '/onboarding';

  static Route<dynamic> generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case splash:
        return _createSlideRoute(const SplashScreen());
      case onboarding:
        return _createSlideRoute(const OnboardingScreen());
      case login:
        return _createFadeRoute(const LoginScreen());
      case signup:
        return _createSlideRoute(const SignUpScreen());
      case home:
        return _createFadeRoute(const HomeScreen());
      case chat:
        return _createSlideRoute(const ChatScreen());
      case post:
        return _createSlideRoute(const PostScreen());
      case profile:
        return _createSlideRoute(const ProfileScreen());
      case editProfile:
        return _createSlideRoute(const EditProfileScreen());
      case search:
        return _createSlideRoute(const SearchScreen());
      case bookmarks:
        return _createSlideRoute(const BookmarksScreen());
      case trending:
        return _createSlideRoute(const TrendingScreen());
      default:
        return _createFadeRoute(
          Scaffold(
            body: Center(child: Text('No route defined for ${settings.name}')),
          ),
        );
    }
  }

  // Slide transition from right to left
  static Route _createSlideRoute(Widget page) {
    return PageRouteBuilder(
      pageBuilder: (context, animation, secondaryAnimation) => page,
      transitionDuration: const Duration(milliseconds: 300),
      reverseTransitionDuration: const Duration(milliseconds: 300),
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        const begin = Offset(1.0, 0.0);
        const end = Offset.zero;
        const curve = Curves.easeInOutCubic;

        var tween = Tween(
          begin: begin,
          end: end,
        ).chain(CurveTween(curve: curve));

        return SlideTransition(position: animation.drive(tween), child: child);
      },
    );
  }

  // Fade transition
  static Route _createFadeRoute(Widget page) {
    return PageRouteBuilder(
      pageBuilder: (context, animation, secondaryAnimation) => page,
      transitionDuration: const Duration(milliseconds: 400),
      reverseTransitionDuration: const Duration(milliseconds: 400),
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        return FadeTransition(opacity: animation, child: child);
      },
    );
  }

  // Navigation helpers
  static void navigateToHome(BuildContext context) {
    Navigator.pushReplacementNamed(context, home);
  }

  static void navigateToLogin(BuildContext context) {
    Navigator.pushReplacementNamed(context, login);
  }

  static void navigateToChat(BuildContext context) {
    Navigator.pushNamed(context, chat);
  }

  static void navigateToPost(BuildContext context) {
    Navigator.pushNamed(context, post);
  }
}
