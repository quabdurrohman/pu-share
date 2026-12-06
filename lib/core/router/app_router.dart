import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../widgets/app_drawer.dart';
import 'app_routes.dart';

final appRouter = GoRouter(
  initialLocation: AppRoutes.home,
  routes: [
    GoRoute(path: AppRoutes.login, builder: (context, state) => const _TempScreen('Login')),
    GoRoute(path: AppRoutes.signup, builder: (context, state) => const _TempScreen('Sign up')),
    GoRoute(path: AppRoutes.home, builder: (context, state) => const _TempScreen('Home')),
    GoRoute(
      path: AppRoutes.materialDetail,
      builder: (context, state) => _TempScreen('Material ${state.pathParameters['id']}'),
    ),
    GoRoute(
      path: AppRoutes.aiSummary,
      builder: (context, state) => _TempScreen('AI summary ${state.pathParameters['id']}'),
    ),
    GoRoute(path: AppRoutes.upload, builder: (context, state) => const _TempScreen('Upload')),
    GoRoute(path: AppRoutes.myUploads, builder: (context, state) => const _TempScreen('My uploads')),
    GoRoute(path: AppRoutes.downloads, builder: (context, state) => const _TempScreen('Downloads')),
    GoRoute(path: AppRoutes.account, builder: (context, state) => const _TempScreen('Account')),
  ],
);

// Temporary: each owner replaces their _TempScreen with their real screen.
class _TempScreen extends StatelessWidget {
  final String title;
  const _TempScreen(this.title);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      drawer: const AppDrawer(),
      body: Center(child: Text(title)),
    );
  }
}