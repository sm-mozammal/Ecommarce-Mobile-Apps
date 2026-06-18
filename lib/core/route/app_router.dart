import 'package:ecommerce_app/app.dart';
import 'package:ecommerce_app/core/di/injection.dart';
import 'package:ecommerce_app/core/route/route_names.dart';
import 'package:ecommerce_app/core/route/route_paths.dart';
import 'package:ecommerce_app/core/services/token_service.dart';
import 'package:ecommerce_app/features/auth/presentation/cubit/screens/login_screen.dart';
import 'package:ecommerce_app/features/product/presentation/screens/product_screen.dart';
import 'package:go_router/go_router.dart';

class AppRouter {
  final TokenService? tokenService = sl<TokenService>();
  late final GoRouter goRouter = GoRouter(
    redirect: (context, state) {
      final token = tokenService?.getAccessToken();
      final isLoggedIn = token != null;

      final isLogin = state.matchedLocation == RoutePaths.login;
      final isSplash = state.matchedLocation == RoutePaths.splash;

      /// 🚫 While splash is showing → don't redirect
      if (isSplash) return null;

      /// ❌ Not logged in → go login
      if (!isLoggedIn && !isLogin) {
        return RoutePaths.login;
      }

      /// ✅ Logged in → prevent going back to login
      if (isLoggedIn && isLogin) {
        return RoutePaths.home;
      }

      return null;
    },
    initialLocation: RoutePaths.splash,
    routes: [
      GoRoute(
        path: RoutePaths.splash,
        name: RouteNames.splash,
        builder: (context, state) => const AppShell(),
      ),
      GoRoute(
        path: RoutePaths.home,
        name: RouteNames.home,
        builder: (context, state) => const ProductScreen(),
      ),
      GoRoute(
        path: RoutePaths.login,
        name: RouteNames.login,
        builder:
            (context, state) => LoginScreen(
              onLoginSuccess: (_) {
                context.go(RoutePaths.home);
              },
            ),
      ),
    ],
  );
}
