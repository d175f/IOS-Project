class AppConstants {
  AppConstants._();

  static const String appName = 'TravelBook';
  static const String appVersion = '1.0.0';

  static const String dataFolder = 'travelbook_data';
  static const String usersFolder = 'users';
  static const String accountsFile = 'accounts.json';
  static const String sessionFile = 'session.json';
  static const String settingsFile = 'settings.json';
  static const String favoritesFile = 'favorites.json';
  static const String bookingsFile = 'bookings.json';

  static const int passwordIterations = 100000;
  static const int minPasswordLength = 8;

  static const String hotelsAsset = 'lib/data/hotels.json';

  static const String dummyJsonBaseUrl = 'https://dummyjson.com';
  static const Duration requestTimeout = Duration(seconds: 12);

  static const List<String> travelProductCategories = <String>[
    'sunglasses',
    'womens-bags',
    'mobile-accessories',
    'skin-care',
  ];

  static const double usdToKzt = 500;

  static const double taxRate = 0.12;
  static const int maxNights = 30;
  static const int maxRooms = 5;
  static const int maxGuests = 10;

  static const Duration searchDebounce = Duration(milliseconds: 400);

  static const List<String> deepLinkSchemes = <String>['travelbook', 'narxoz'];
}
