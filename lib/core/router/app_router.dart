import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../features/auth/presentation/screens/login_screen.dart';
import '../../features/auth/presentation/screens/register_screen.dart';
import '../../features/auth/presentation/screens/forgot_password_screen.dart';
import '../../features/auth/presentation/screens/email_verification_screen.dart';
import '../../features/onboarding/presentation/onboarding_screen.dart';
import '../../features/splash/presentation/splash_screen.dart';
import '../../features/main/presentation/main_scaffold.dart';
import '../../features/place_details/presentation/place_details_screen.dart';
import '../../features/orders/presentation/order_details_screen.dart';
import '../../features/search/presentation/search_screen.dart';
import '../../features/tracking/presentation/order_tracking_screen.dart';
import '../../features/offers/presentation/offers_screen.dart';
import '../../features/filter/presentation/filter_screen.dart';
import '../../features/popular/presentation/popular_places_screen.dart';

// Route names
abstract class AppRoutes {
  static const splash = '/';
  static const onboarding = '/onboarding';
  static const login = '/login';
  static const register = '/register';
  static const forgotPassword = '/forgot-password';
  static const emailVerification = '/email-verification';
  static const home = '/home';
  static const placeDetails = '/place-details';
  static const orderDetails = '/order-details';
  static const orderTracking = '/order-tracking';
  static const offers = '/offers';
  static const filter = '/filter';
  static const popularPlaces = '/popular-places';
  static const search = '/search';
}

final _rootNavigatorKey = GlobalKey<NavigatorState>();

final routerProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: AppRoutes.splash,
    debugLogDiagnostics: false,
    routes: [
      GoRoute(
        path: AppRoutes.splash,
        name: 'splash',
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: AppRoutes.onboarding,
        name: 'onboarding',
        builder: (context, state) => const OnboardingScreen(),
      ),
      GoRoute(
        path: AppRoutes.login,
        name: 'login',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: AppRoutes.register,
        name: 'register',
        builder: (context, state) => const RegisterScreen(),
      ),
      GoRoute(
        path: AppRoutes.forgotPassword,
        name: 'forgotPassword',
        builder: (context, state) => const ForgotPasswordScreen(),
      ),
      GoRoute(
        path: AppRoutes.emailVerification,
        name: 'emailVerification',
        builder: (context, state) => const EmailVerificationScreen(),
      ),
      GoRoute(
        path: AppRoutes.home,
        name: 'home',
        builder: (context, state) => const MainScaffold(),
      ),
      GoRoute(
        path: '${AppRoutes.placeDetails}/:placeId',
        name: 'placeDetails',
        builder: (context, state) {
          final placeId = state.pathParameters['placeId'] ?? '1';
          return PlaceDetailsScreen(placeId: placeId);
        },
      ),
      GoRoute(
        path: '${AppRoutes.orderDetails}/:orderId',
        name: 'orderDetails',
        builder: (context, state) {
          final orderId = state.pathParameters['orderId'] ?? '1';
          return OrderDetailsScreen(orderId: orderId);
        },
      ),
      GoRoute(
        path: AppRoutes.search,
        name: 'search',
        builder: (context, state) => const SearchScreen(),
      ),
      GoRoute(
        path: '${AppRoutes.orderTracking}/:orderId',
        name: 'orderTracking',
        builder: (context, state) {
          final orderId = state.pathParameters['orderId'] ?? '1';
          return OrderTrackingScreen(orderId: orderId);
        },
      ),
      GoRoute(
        path: AppRoutes.offers,
        name: 'offers',
        builder: (context, state) => const OffersScreen(),
      ),
      GoRoute(
        path: '${AppRoutes.filter}/:category',
        name: 'filter',
        builder: (context, state) {
          final category = state.pathParameters['category'];
          return FilterScreen(category: category);
        },
      ),
      GoRoute(
        path: AppRoutes.popularPlaces,
        name: 'popularPlaces',
        builder: (context, state) => const PopularPlacesScreen(),
      ),
    ],
    errorBuilder: (context, state) => Scaffold(
      body: Center(
        child: Text('الصفحة غير موجودة: ${state.error}'),
      ),
    ),
  );
});
