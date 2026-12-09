import 'package:material_ui/material_ui.dart';

import '../models/user.dart';
import '../services/auth_service.dart';
import '../services/json_storage_service.dart';
import 'booking_provider.dart';
import 'favorite_provider.dart';

class AuthProvider extends ChangeNotifier {
  AuthProvider({
    required AuthService authService,
    required JsonStorageService storage,
    required FavoriteProvider favorites,
    required BookingProvider bookings,
    User? initialUser,
  }) : _authService = authService,
       _storage = storage,
       _favorites = favorites,
       _bookings = bookings,
       _currentUser = initialUser;

  final AuthService _authService;
  final JsonStorageService _storage;
  final FavoriteProvider _favorites;
  final BookingProvider _bookings;

  User? _currentUser;

  User? get currentUser => _currentUser;
  bool get isLoggedIn => _currentUser != null;

  Future<void> register({
    required String name,
    required String email,
    required String password,
  }) async {
    final User user = await _authService.register(
      name: name,
      email: email,
      password: password,
    );
    await _openSession(user);
  }

  Future<void> login({required String email, required String password}) async {
    final User user = await _authService.login(
      email: email,
      password: password,
    );
    await _openSession(user);
  }

  Future<void> logout() async {
    await _authService.clearSession();
    _currentUser = null;
    notifyListeners();
    await _favorites.loadFor(null);
    await _bookings.loadFor(null);
  }

  Future<void> updateName(String name) async {
    final User? user = _currentUser;
    if (user == null) return;
    _currentUser = await _authService.updateName(user, name);
    notifyListeners();
  }

  Future<void> _openSession(User user) async {
    final JsonStorageService userStorage = _storage.forUser(user.id);
    await _favorites.loadFor(userStorage);
    await _bookings.loadFor(userStorage);
    await _authService.saveSession(user.id);
    _currentUser = user;
    notifyListeners();
  }
}
