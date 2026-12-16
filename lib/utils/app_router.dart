import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../screens/booking_confirmation_screen.dart';
import '../screens/booking_details_screen.dart';
import '../screens/booking_screen.dart';
import '../screens/bookings_screen.dart';
import '../screens/essentials_screen.dart';
import '../screens/explore_screen.dart';
import '../screens/favorites_screen.dart';
import '../screens/home_screen.dart';
import '../providers/auth_provider.dart';
import '../screens/hotel_details_screen.dart';
import '../screens/login_screen.dart';
import '../screens/not_found_screen.dart';
import '../screens/product_details_screen.dart';
import '../screens/profile_screen.dart';
import '../screens/register_screen.dart';
import '../screens/welcome_screen.dart';
import '../widgets/scaffold_with_nav_bar.dart';
import 'deep_link.dart';

class AppRouter {
  AppRouter._();

  static const List<String> _authPages = <String>[
    '/welcome',
    '/login',
    '/register',
  ];

  static GoRouter create({
    required AuthProvider auth,
    String initialLocation = '/home',
  }) {
    final GlobalKey<NavigatorState> rootKey = GlobalKey<NavigatorState>(
      debugLabel: 'root',
    );

    return GoRouter(
      navigatorKey: rootKey,
      initialLocation: initialLocation,
      refreshListenable: auth,
      redirect: (BuildContext context, GoRouterState state) {
        final String? deepLinkPath = deepLinkToPath(state.uri);
        if (deepLinkPath != null) return deepLinkPath;

        final String path = state.uri.path;
        final bool onAuthPage = _authPages.contains(path);

        if (!auth.isLoggedIn && !onAuthPage) {
          final bool isLinkPage =
              path.startsWith('/hotel/') || path.startsWith('/store/product/');
          if (!isLinkPage) return '/welcome';
          return Uri(
            path: '/welcome',
            queryParameters: <String, String>{'from': state.uri.toString()},
          ).toString();
        }

        if (auth.isLoggedIn && onAuthPage) {
          return state.uri.queryParameters['from'] ?? '/home';
        }
        return null;
      },
      errorBuilder: (BuildContext context, GoRouterState state) =>
          NotFoundScreen(location: state.uri.toString()),
      routes: <RouteBase>[
        GoRoute(path: '/', redirect: (_, _) => '/home'),

        GoRoute(
          path: '/welcome',
          builder: (context, state) =>
              WelcomeScreen(from: state.uri.queryParameters['from']),
        ),
        GoRoute(
          path: '/login',
          builder: (context, state) =>
              LoginScreen(from: state.uri.queryParameters['from']),
        ),
        GoRoute(
          path: '/register',
          builder: (context, state) =>
              RegisterScreen(from: state.uri.queryParameters['from']),
        ),

        StatefulShellRoute.indexedStack(
          builder: (context, state, navigationShell) =>
              ScaffoldWithNavBar(navigationShell: navigationShell),
          branches: <StatefulShellBranch>[
            _tab('/home', const HomeScreen()),
            _tab('/explore', const ExploreScreen()),
            _tab('/favorites', const FavoritesScreen()),
            _tab('/bookings', const BookingsScreen()),
            _tab('/profile', const ProfileScreen()),
          ],
        ),

        GoRoute(
          path: '/hotel/:id',
          parentNavigatorKey: rootKey,
          builder: (context, state) => HotelDetailsScreen(
            hotelId: int.tryParse(state.pathParameters['id'] ?? ''),
            heroTag: state.extra is String ? state.extra! as String : null,
          ),
          routes: <RouteBase>[
            GoRoute(
              path: 'book',
              parentNavigatorKey: rootKey,
              builder: (context, state) => BookingScreen(
                hotelId: int.tryParse(state.pathParameters['id'] ?? ''),
              ),
            ),
          ],
        ),
        GoRoute(
          path: '/booking/:bookingId',
          parentNavigatorKey: rootKey,
          builder: (context, state) => BookingDetailsScreen(
            bookingId: state.pathParameters['bookingId']!,
          ),
          routes: <RouteBase>[
            GoRoute(
              path: 'confirmed',
              parentNavigatorKey: rootKey,
              builder: (context, state) => BookingConfirmationScreen(
                bookingId: state.pathParameters['bookingId']!,
              ),
            ),
          ],
        ),
        GoRoute(
          path: '/essentials',
          parentNavigatorKey: rootKey,
          builder: (context, state) => const EssentialsScreen(),
        ),
        GoRoute(
          path: '/store/product/:id',
          parentNavigatorKey: rootKey,
          builder: (context, state) => ProductDetailsScreen(
            productId: int.tryParse(state.pathParameters['id'] ?? ''),
          ),
        ),
      ],
    );
  }

  static StatefulShellBranch _tab(String path, Widget screen) {
    return StatefulShellBranch(
      routes: <RouteBase>[
        GoRoute(
          path: path,
          pageBuilder: (context, state) =>
              NoTransitionPage<void>(child: screen),
        ),
      ],
    );
  }
}

void popOrGoHome(BuildContext context) {
  if (context.canPop()) {
    context.pop();
  } else {
    context.go('/home');
  }
}
