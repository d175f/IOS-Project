import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'models/booking.dart';
import 'models/user.dart';
import 'providers/auth_provider.dart';
import 'providers/booking_provider.dart';
import 'providers/favorite_provider.dart';
import 'providers/hotel_provider.dart';
import 'providers/product_provider.dart';
import 'providers/theme_provider.dart';
import 'services/auth_service.dart';
import 'services/hotel_catalog_service.dart';
import 'services/json_storage_service.dart';
import 'services/product_api_service.dart';
import 'services/secure_pin_service.dart';
import 'utils/app_router.dart';
import 'utils/app_theme.dart';
import 'utils/constants.dart';

class InitialData {
  const InitialData({
    required this.catalog,
    required this.themeMode,
    required this.user,
    required this.favoriteIds,
    required this.bookings,
  });

  final HotelCatalog catalog;
  final ThemeMode themeMode;
  final User? user;
  final List<int> favoriteIds;
  final List<Booking> bookings;
}

Future<InitialData> loadInitialData({
  required JsonStorageService storage,
  required AuthService authService,
  required HotelCatalog catalog,
}) async {
  final ThemeMode themeMode = await ThemeProvider.loadSavedMode(storage);
  final User? user = await authService.restoreSession();

  List<int> favoriteIds = <int>[];
  List<Booking> bookings = <Booking>[];
  if (user != null) {
    final JsonStorageService userStorage = storage.forUser(user.id);
    favoriteIds = await FavoriteProvider.loadSaved(userStorage);
    bookings = await BookingProvider.loadSaved(userStorage);
  }

  return InitialData(
    catalog: catalog,
    themeMode: themeMode,
    user: user,
    favoriteIds: favoriteIds,
    bookings: bookings,
  );
}

class TravelBookApp extends StatefulWidget {
  const TravelBookApp({
    super.key,
    required this.initialData,
    required this.storage,
    required this.authService,
    required this.productApi,
    required this.pinService,
    this.initialLocation = '/home',
  });

  final InitialData initialData;
  final JsonStorageService storage;
  final AuthService authService;
  final ProductApiService productApi;
  final SecurePinService pinService;
  final String initialLocation;

  @override
  State<TravelBookApp> createState() => _TravelBookAppState();
}

class _TravelBookAppState extends State<TravelBookApp> {
  late final FavoriteProvider _favorites;
  late final BookingProvider _bookings;
  late final AuthProvider _auth;
  late final GoRouter _router;

  @override
  void initState() {
    super.initState();
    final InitialData data = widget.initialData;
    final User? user = data.user;
    final JsonStorageService? userStorage = user == null
        ? null
        : widget.storage.forUser(user.id);

    _favorites = FavoriteProvider(
      storage: userStorage,
      initialIds: data.favoriteIds,
    );
    _bookings = BookingProvider(
      storage: userStorage,
      initialBookings: data.bookings,
    );
    _auth = AuthProvider(
      authService: widget.authService,
      storage: widget.storage,
      favorites: _favorites,
      bookings: _bookings,
      initialUser: user,
    );
    _router = AppRouter.create(
      auth: _auth,
      initialLocation: widget.initialLocation,
    );
  }

  @override
  void dispose() {
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final InitialData data = widget.initialData;

    return MultiProvider(
      providers: [
        Provider<SecurePinService>.value(value: widget.pinService),
        ChangeNotifierProvider<ThemeProvider>(
          create: (_) => ThemeProvider(
            storage: widget.storage,
            initialMode: data.themeMode,
          ),
        ),
        ChangeNotifierProvider<HotelProvider>(
          create: (_) => HotelProvider(
            hotels: data.catalog.hotels,
            destinations: data.catalog.destinations,
          ),
        ),
        ChangeNotifierProvider<ProductProvider>(
          create: (_) => ProductProvider(api: widget.productApi),
        ),
        ChangeNotifierProvider<FavoriteProvider>.value(value: _favorites),
        ChangeNotifierProvider<BookingProvider>.value(value: _bookings),
        ChangeNotifierProvider<AuthProvider>.value(value: _auth),
      ],
      child: _ThemedApp(router: _router),
    );
  }
}

class _ThemedApp extends StatelessWidget {
  const _ThemedApp({required this.router});

  final GoRouter router;

  @override
  Widget build(BuildContext context) {
    final ThemeMode mode = context.watch<ThemeProvider>().themeMode;

    return MaterialApp.router(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: mode,
      routerConfig: router,
    );
  }
}
