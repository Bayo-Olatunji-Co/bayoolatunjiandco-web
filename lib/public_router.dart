import 'package:go_router/go_router.dart';
import 'pages/article_page.dart';
import 'pages/home_page.dart';
import 'pages/not_found_page.dart';

final publicRouter = GoRouter(
  errorBuilder: (_, __) => const NotFoundPage(),
  routes: [
    GoRoute(path: '/', builder: (_, __) => const HomePage()),
    GoRoute(
      path: '/insights/:slug',
      builder: (_, state) => ArticlePage(slug: state.pathParameters['slug']!),
    ),
  ],
);
