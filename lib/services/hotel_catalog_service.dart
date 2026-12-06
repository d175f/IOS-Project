import 'dart:convert';

import 'package:flutter/services.dart' show AssetBundle, rootBundle;

import '../models/hotel.dart';
import '../utils/constants.dart';

class HotelCatalog {
  const HotelCatalog({required this.hotels, required this.destinations});

  final List<Hotel> hotels;
  final List<Destination> destinations;
}

class HotelCatalogService {
  HotelCatalogService({AssetBundle? bundle}) : _bundle = bundle ?? rootBundle;

  final AssetBundle _bundle;

  Future<HotelCatalog> load() async {
    final String raw = await _bundle.loadString(AppConstants.hotelsAsset);
    return parse(raw);
  }

  static HotelCatalog parse(String raw) {
    final Map<String, dynamic> json = jsonDecode(raw) as Map<String, dynamic>;
    final List<Hotel> hotels = (json['hotels'] as List<dynamic>)
        .map((dynamic e) => Hotel.fromJson(e as Map<String, dynamic>))
        .toList();
    final List<Destination> destinations =
        (json['destinations'] as List<dynamic>? ?? <dynamic>[])
            .map((dynamic e) => Destination.fromJson(e as Map<String, dynamic>))
            .toList();
    return HotelCatalog(hotels: hotels, destinations: destinations);
  }
}
