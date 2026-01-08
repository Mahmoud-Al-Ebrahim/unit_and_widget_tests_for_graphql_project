import 'package:flutter/material.dart';
import 'package:nhost_graphql/features/auth/presentation/screens/login_page.dart';
import 'package:nhost_graphql/features/auth/presentation/screens/profile_page.dart';
import 'package:nhost_graphql/features/auth/presentation/screens/sign_up_page.dart';
import 'package:nhost_graphql/features/home/presentation/screens/home_page.dart';
import '../../features/auth/presentation/screens/waiting_page.dart';
import '../../splash_page.dart';
import 'error_screen.dart';
import 'router_config.dart';
import 'package:go_router/go_router.dart';

class GRouter {
  static GoRouter get router => _router;

  static RouterConfiguration get config => _config;

  static final RouterConfiguration _config = RouterConfiguration.init();

  static final GoRouter _router = GoRouter(
    routes: <RouteBase>[
      GoRoute(
        path: _config.kRootRoute,
        pageBuilder: (BuildContext context, GoRouterState state) {
          return _builderPage(child:  const SplashPage(),
              state: state);
        },
      ),
      GoRoute(
        path: _config.applicationRoutes.kLoginPage,
        pageBuilder: (BuildContext context, GoRouterState state) {
          return _builderPage(child: LoginScreen(), state: state);
        },
      ),
      GoRoute(
        path: _config.applicationRoutes.kRegisterPage,
        pageBuilder: (BuildContext context, GoRouterState state) {
          return _builderPage(child: SignUpScreen(), state: state);
        },
      ),
      GoRoute(
        path: _config.applicationRoutes.kHomePage,
        pageBuilder: (BuildContext context, GoRouterState state) {
          return _builderPage(
            child: HomePage(),
            state: state,
          );
        },
      ),

      GoRoute(
        path: _config.applicationRoutes.kProfilePage,
        pageBuilder: (BuildContext context, GoRouterState state) {
          return _builderPage(
            child: ProfilePage(),
            state: state,
          );
        },
      ),

      GoRoute(
        path: "${_config.applicationRoutes.kWaitingPage}/:email",
        pageBuilder: (BuildContext context, GoRouterState state) {
          final email = state.pathParameters['email']!;
          return _builderPage(
            child: WaitingPage(email: email),
            state: state,
          );
        },
      ),

    ],
    errorBuilder: (context, state) => ErrorScreen(exception: state.error),
  );

  static Page<dynamic> _builderPage<T>({
    required Widget child,
    required GoRouterState state,
  }) {
    //if (Platform.isIOS) {
    return MaterialPage<T>(child: child, key: state.pageKey);
    // } else {
    //   return MaterialPage<T>(child: child, key: state.pageKey);
    // }
  }
}
