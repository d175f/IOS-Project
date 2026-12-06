class RoomType {
  const RoomType({
    required this.name,
    required this.beds,
    required this.maxGuests,
    required this.sizeM2,
    required this.pricePerNight,
  });

  final String name;
  final String beds;
  final int maxGuests;
  final int sizeM2;
  final double pricePerNight;

  factory RoomType.fromJson(Map<String, dynamic> json) {
    return RoomType(
      name: json['name'] as String,
      beds: json['beds'] as String? ?? '',
      maxGuests: (json['maxGuests'] as num).toInt(),
      sizeM2: (json['sizeM2'] as num?)?.toInt() ?? 0,
      pricePerNight: (json['pricePerNight'] as num).toDouble(),
    );
  }
}

class Hotel {
  const Hotel({
    required this.id,
    required this.name,
    required this.city,
    required this.country,
    required this.category,
    required this.stars,
    required this.rating,
    required this.reviewCount,
    required this.pricePerNight,
    required this.discountPercent,
    required this.latitude,
    required this.longitude,
    required this.address,
    required this.description,
    required this.amenities,
    required this.images,
    required this.rooms,
  });

  final int id;
  final String name;
  final String city;
  final String country;
  final String category;
  final int stars;
  final double rating;
  final int reviewCount;
  final double pricePerNight;
  final int discountPercent;
  final double latitude;
  final double longitude;
  final String address;
  final String description;
  final List<String> amenities;
  final List<String> images;
  final List<RoomType> rooms;

  String get location => '$city, $country';
  String get coverImage => images.isNotEmpty ? images.first : '';
  bool get hasOffer => discountPercent > 0;

  double get finalPricePerNight =>
      pricePerNight - pricePerNight * discountPercent / 100;

  factory Hotel.fromJson(Map<String, dynamic> json) {
    return Hotel(
      id: (json['id'] as num).toInt(),
      name: json['name'] as String,
      city: json['city'] as String,
      country: json['country'] as String,
      category: json['category'] as String? ?? 'Hotel',
      stars: (json['stars'] as num?)?.toInt() ?? 3,
      rating: (json['rating'] as num).toDouble(),
      reviewCount: (json['reviewCount'] as num?)?.toInt() ?? 0,
      pricePerNight: (json['pricePerNight'] as num).toDouble(),
      discountPercent: (json['discountPercent'] as num?)?.toInt() ?? 0,
      latitude: (json['latitude'] as num).toDouble(),
      longitude: (json['longitude'] as num).toDouble(),
      address: json['address'] as String? ?? '',
      description: json['description'] as String? ?? '',
      amenities: (json['amenities'] as List<dynamic>? ?? <dynamic>[])
          .map((dynamic e) => e as String)
          .toList(),
      images: (json['images'] as List<dynamic>? ?? <dynamic>[])
          .map((dynamic e) => e as String)
          .toList(),
      rooms: (json['rooms'] as List<dynamic>? ?? <dynamic>[])
          .map((dynamic e) => RoomType.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}

class Destination {
  const Destination({
    required this.city,
    required this.country,
    required this.latitude,
    required this.longitude,
    required this.imageUrl,
  });

  final String city;
  final String country;
  final double latitude;
  final double longitude;
  final String imageUrl;

  factory Destination.fromJson(Map<String, dynamic> json) {
    return Destination(
      city: json['city'] as String,
      country: json['country'] as String,
      latitude: (json['latitude'] as num).toDouble(),
      longitude: (json['longitude'] as num).toDouble(),
      imageUrl: json['imageUrl'] as String,
    );
  }
}
