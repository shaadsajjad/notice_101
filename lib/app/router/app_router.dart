import 'package:go_router/go_router.dart';
import 'package:notice_101/app/router/app_routes.dart';
import 'package:notice_101/features/notices/presentation/screens/notices_screen.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'app_router.g.dart';

/// Kept alive so the router, and the current location, last as long as the app.
@Riverpod(keepAlive: true)
GoRouter appRouter(Ref ref) {
  final router = GoRouter(
    routes: [
      GoRoute(
        path: AppRoutes.notices,
        builder: (context, state) => const NoticesScreen(),
      ),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
}
