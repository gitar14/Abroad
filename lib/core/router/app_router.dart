import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../providers/auth_provider.dart';
import '../../presentation/screens/article_detail_screen.dart';
import '../../presentation/screens/chatbot_screen.dart';
import '../../presentation/screens/home_shell_screen.dart';
import '../../presentation/screens/login_screen.dart';
import '../../presentation/screens/map_screen.dart';
import '../../presentation/screens/notification_screen.dart';
import '../../presentation/screens/onboarding_screen.dart';
import '../../presentation/screens/register_screen.dart';
import '../../presentation/screens/scholarship_detail_screen.dart';
import '../../presentation/screens/splash_screen.dart';
import '../../models/article.dart';
import '../../models/scholarship.dart';
import '../../models/university.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  final authState = ref.watch(authStateProvider);

  return GoRouter(
    initialLocation: '/splash',
    redirect: (context, state) {
      final location = state.matchedLocation;
      const allowedWhenUnauthed = {
        '/login',
        '/register',
        '/onboarding',
        '/splash'
      };

      if (authState.isLoading) {
        return location == '/splash' ? null : '/splash';
      }

      final isAuthenticated = authState.value ?? false;

      if (!isAuthenticated) {
        if (allowedWhenUnauthed.contains(location)) return null;
        if (location.startsWith('/app')) return '/login';
        return '/login';
      }

      if (location == '/login' || location == '/register') {
        return '/app';
      }

      return null;
    },
    routes: [
      GoRoute(path: '/splash', builder: (_, __) => const SplashScreen()),
      GoRoute(
          path: '/onboarding', builder: (_, __) => const OnboardingScreen()),
      GoRoute(path: '/login', builder: (_, __) => const LoginScreen()),
      GoRoute(path: '/register', builder: (_, __) => const RegisterScreen()),
      GoRoute(path: '/app', builder: (_, __) => const HomeShellScreen()),
      GoRoute(path: '/chat', builder: (_, __) => const ChatbotScreen()),
      GoRoute(
        path: '/article-detail',
        builder: (_, state) {
          final article = state.extra as StudyArticle;
          return ArticleDetailScreen(article: article);
        },
      ),
      GoRoute(
        path: '/scholarship-detail',
        builder: (_, state) {
          final scholarship = state.extra as Scholarship;
          return ScholarshipDetailScreen(scholarship: scholarship);
        },
      ),
      GoRoute(
          path: '/notifications',
          builder: (_, __) => const NotificationScreen()),
      GoRoute(
        path: '/map',
        builder: (_, state) {
          final universities = (state.extra as List<University>?) ?? const [];
          return MapScreen(universities: universities);
        },
      ),
    ],
  );
});
