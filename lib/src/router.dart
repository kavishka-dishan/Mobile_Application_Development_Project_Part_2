import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'screens/auth/login_screen.dart';
import 'screens/auth/register_screen.dart';
import 'screens/cart/cart_screen.dart';
import 'screens/checkout/checkout_screen.dart';
import 'screens/home/home_screen.dart';
import 'screens/listing/product_listing_screen.dart';
import 'screens/orders/order_list_screen.dart';
import 'screens/product/product_details_screen.dart';
import 'screens/profile/profile_screen.dart';
import 'screens/shell/shell_screen.dart';
import 'screens/splash/splash_screen.dart';
import 'state/app_state.dart';

GoRouter buildRouter(AppState app) {
  return GoRouter(
    initialLocation: '/splash',
    refreshListenable: app,
    redirect: (context, state) {
      final loc = state.uri.toString();

      final isSplash = loc == '/splash';

      final isAuth = loc.startsWith('/login') || loc.startsWith('/register');

      /// Firebase current user
      final user = FirebaseAuth.instance.currentUser;

      /// Wait until app bootstrap + splash finish
      if (!app.isBootstrapped || !app.isSplashDone) {
        return isSplash ? null : '/splash';
      }

      /// Splash redirect
      if (isSplash) {
        return user != null ? '/' : '/login';
      }

      /// Not logged in
      if (user == null && !isAuth) {
        return '/login';
      }

      /// Already logged in
      if (user != null && isAuth) {
        return '/';
      }

      return null;
    },
    routes: [
      /// Splash
      GoRoute(
        path: '/splash',
        pageBuilder: (context, state) => const NoTransitionPage(
          child: SplashScreen(),
        ),
      ),

      /// Login
      GoRoute(
        path: '/login',
        pageBuilder: (context, state) => const MaterialPage(
          child: LoginScreen(),
        ),
      ),

      /// Register
      GoRoute(
        path: '/register',
        pageBuilder: (context, state) => const MaterialPage(
          child: RegisterScreen(),
        ),
      ),

      /// Orders
      GoRoute(
        path: '/orders',
        pageBuilder: (context, state) => const MaterialPage(
          child: OrderListScreen(),
        ),
      ),

      /// Bottom navigation shell
      StatefulShellRoute.indexedStack(
        builder: (context, state, navShell) => ShellScreen(navShell: navShell),
        branches: [
          /// Home branch
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/',
                pageBuilder: (context, state) => const MaterialPage(
                  child: HomeScreen(),
                ),
                routes: [
                  GoRoute(
                    path: 'listing',
                    pageBuilder: (context, state) {
                      final category = state.uri.queryParameters['category'];

                      return MaterialPage(
                        child: ProductListingScreen(
                          categoryQuery: category,
                        ),
                      );
                    },
                  ),
                ],
              ),
            ],
          ),

          /// Cart branch
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/cart',
                pageBuilder: (context, state) => const MaterialPage(
                  child: CartScreen(),
                ),
                routes: [
                  GoRoute(
                    path: 'checkout',
                    pageBuilder: (context, state) => const MaterialPage(
                      child: CheckoutScreen(),
                    ),
                  ),
                ],
              ),
            ],
          ),

          /// Profile branch
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/profile',
                pageBuilder: (context, state) => const MaterialPage(
                  child: ProfileScreen(),
                ),
              ),
            ],
          ),
        ],
      ),

      /// Product details
      GoRoute(
        path: '/product/:id',
        pageBuilder: (context, state) {
          final id = state.pathParameters['id']!;

          return CustomTransitionPage(
            child: ProductDetailsScreen(
              productId: id,
            ),
            transitionsBuilder: (
              context,
              animation,
              secondaryAnimation,
              child,
            ) {
              final curved = CurvedAnimation(
                parent: animation,
                curve: Curves.easeOutCubic,
              );

              return FadeTransition(
                opacity: curved,
                child: SlideTransition(
                  position: Tween<Offset>(
                    begin: const Offset(0, 0.04),
                    end: Offset.zero,
                  ).animate(curved),
                  child: child,
                ),
              );
            },
          );
        },
      ),
    ],
  );
}
