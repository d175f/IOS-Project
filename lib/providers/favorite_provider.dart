import 'package:material_ui/material_ui.dart';

import '../services/json_storage_service.dart';
import '../utils/constants.dart';

class FavoriteProvider extends ChangeNotifier {
  FavoriteProvider({
    JsonStorageService? storage,
    List<int> initialIds = const <int>[],
  }) : _storage = storage,
       _ids = List<int>.unmodifiable(initialIds);

  JsonStorageService? _storage;
  List<int> _ids;

  List<int> get ids => _ids;
  int get count => _ids.length;
  bool isFavorite(int hotelId) => _ids.contains(hotelId);

  static Future<List<int>> loadSaved(JsonStorageService storage) async {
    final Object? json = await storage.read(AppConstants.favoritesFile);
    if (json is! List) return <int>[];
    return json.whereType<num>().map((num e) => e.toInt()).toList();
  }

  Future<void> loadFor(JsonStorageService? userStorage) async {
    _storage = userStorage;
    _ids = userStorage == null
        ? const <int>[]
        : List<int>.unmodifiable(await loadSaved(userStorage));
    notifyListeners();
  }

  Future<void> toggle(int hotelId) async {
    if (isFavorite(hotelId)) {
      await remove(hotelId);
    } else {
      _ids = List<int>.unmodifiable(<int>[hotelId, ..._ids]);
      notifyListeners();
      await _save();
    }
  }

  Future<void> remove(int hotelId) async {
    _ids = List<int>.unmodifiable(_ids.where((int id) => id != hotelId));
    notifyListeners();
    await _save();
  }

  Future<void> _save() async {
    await _storage?.write(AppConstants.favoritesFile, _ids);
  }
}
