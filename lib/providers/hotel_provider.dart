import 'package:material_ui/material_ui.dart';

import '../models/hotel.dart';
import '../models/hotel_sort.dart';

class HotelProvider extends ChangeNotifier {
  HotelProvider({
    required List<Hotel> hotels,
    required List<Destination> destinations,
  }) : _hotels = List<Hotel>.unmodifiable(hotels),
       _destinations = List<Destination>.unmodifiable(destinations);

  final List<Hotel> _hotels;
  final List<Destination> _destinations;

  String _query = '';
  String? _category;
  String? _city;
  double _minPrice = 0;
  double? _maxPrice;
  Set<String> _amenities = <String>{};
  HotelSort _sort = HotelSort.recommended;

  List<Hotel> get hotels => _hotels;
  List<Destination> get destinations => _destinations;
  String get query => _query;
  String? get category => _category;
  String? get city => _city;
  double get minPrice => _minPrice;
  double? get maxPrice => _maxPrice;
  Set<String> get amenities => _amenities;
  HotelSort get sort => _sort;

  int get activeFilterCount {
    int count = 0;
    if (_category != null) count++;
    if (_city != null) count++;
    if (hasPriceFilter) count++;
    count += _amenities.length;
    return count;
  }

  bool get hasPriceFilter => _minPrice > 0 || _maxPrice != null;

  List<Hotel> get recommended {
    final List<Hotel> sorted = List<Hotel>.of(_hotels)
      ..sort((Hotel a, Hotel b) => b.rating.compareTo(a.rating));
    return sorted.take(6).toList();
  }

  List<String> get cities =>
      _hotels.map((Hotel h) => h.city).toSet().toList()..sort();

  List<String> get allAmenities =>
      _hotels.expand((Hotel h) => h.amenities).toSet().toList()..sort();

  double get highestPrice => _hotels.fold(
    0,
    (double max, Hotel h) =>
        h.finalPricePerNight > max ? h.finalPricePerNight : max,
  );

  int hotelCountIn(String city) =>
      _hotels.where((Hotel h) => h.city == city).length;

  Hotel? findById(int id) {
    for (final Hotel h in _hotels) {
      if (h.id == id) return h;
    }
    return null;
  }

  List<Hotel> findByIds(List<int> ids) {
    final List<Hotel> result = <Hotel>[];
    for (final int id in ids) {
      final Hotel? hotel = findById(id);
      if (hotel != null) result.add(hotel);
    }
    return result;
  }

  List<Hotel> get filteredHotels {
    final String q = _query.trim().toLowerCase();

    final List<Hotel> result = _hotels.where((Hotel h) {
      final double price = h.finalPricePerNight;
      final bool matchesQuery =
          q.isEmpty ||
          h.name.toLowerCase().contains(q) ||
          h.city.toLowerCase().contains(q) ||
          h.country.toLowerCase().contains(q) ||
          h.category.toLowerCase().contains(q);
      return matchesQuery &&
          (_category == null || h.category == _category) &&
          (_city == null || h.city == _city) &&
          price >= _minPrice &&
          (_maxPrice == null || price <= _maxPrice!) &&
          _amenities.every(h.amenities.contains);
    }).toList();

    if (_sort == HotelSort.priceLowToHigh) {
      result.sort(
        (Hotel a, Hotel b) =>
            a.finalPricePerNight.compareTo(b.finalPricePerNight),
      );
    } else if (_sort == HotelSort.priceHighToLow) {
      result.sort(
        (Hotel a, Hotel b) =>
            b.finalPricePerNight.compareTo(a.finalPricePerNight),
      );
    } else {
      result.sort(
        (Hotel a, Hotel b) => (b.hasOffer ? 1 : 0) - (a.hasOffer ? 1 : 0),
      );
    }
    return result;
  }

  void setQuery(String value) {
    if (value == _query) return;
    _query = value;
    notifyListeners();
  }

  void applyFilters({
    String? category,
    String? city,
    double minPrice = 0,
    double? maxPrice,
    Set<String> amenities = const <String>{},
    HotelSort sort = HotelSort.recommended,
  }) {
    _category = category;
    _city = city;
    _minPrice = minPrice;
    _maxPrice = maxPrice;
    _amenities = Set<String>.of(amenities);
    _sort = sort;
    notifyListeners();
  }

  void setSort(HotelSort sort) {
    _sort = sort;
    notifyListeners();
  }

  void removeCategory() {
    _category = null;
    notifyListeners();
  }

  void removeCity() {
    _city = null;
    notifyListeners();
  }

  void removePrice() {
    _minPrice = 0;
    _maxPrice = null;
    notifyListeners();
  }

  void removeAmenity(String amenity) {
    _amenities = _amenities.where((String a) => a != amenity).toSet();
    notifyListeners();
  }

  void showCategory(String category) {
    _query = '';
    _clearFilters();
    _category = category;
    notifyListeners();
  }

  void showCity(String city) {
    _query = '';
    _clearFilters();
    _city = city;
    notifyListeners();
  }

  void resetFilters() {
    _clearFilters();
    notifyListeners();
  }

  void _clearFilters() {
    _category = null;
    _city = null;
    _minPrice = 0;
    _maxPrice = null;
    _amenities = <String>{};
    _sort = HotelSort.recommended;
  }
}
