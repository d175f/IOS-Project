import '../utils/formatters.dart';

enum BookingStatus { confirmed, cancelled }

class Booking {
  const Booking({
    required this.id,
    required this.hotelId,
    required this.hotelName,
    required this.city,
    required this.country,
    required this.imageUrl,
    required this.roomName,
    required this.checkIn,
    required this.checkOut,
    required this.guests,
    required this.rooms,
    required this.pricePerNight,
    required this.subtotal,
    required this.taxes,
    required this.totalPrice,
    required this.guestName,
    required this.guestEmail,
    required this.createdAt,
    this.status = BookingStatus.confirmed,
  });

  final String id;
  final int hotelId;
  final String hotelName;
  final String city;
  final String country;
  final String imageUrl;
  final String roomName;
  final DateTime checkIn;
  final DateTime checkOut;
  final int guests;
  final int rooms;
  final double pricePerNight;
  final double subtotal;
  final double taxes;
  final double totalPrice;
  final String guestName;
  final String guestEmail;
  final DateTime createdAt;
  final BookingStatus status;

  int get nights => checkOut.difference(checkIn).inDays;
  String get destination => '$city, $country';
  bool get isCancelled => status == BookingStatus.cancelled;

  bool isUpcoming(DateTime now) =>
      !isCancelled && !checkOut.isBefore(Formatters.dateOnly(now));

  Booking copyWith({BookingStatus? status}) {
    return Booking(
      id: id,
      hotelId: hotelId,
      hotelName: hotelName,
      city: city,
      country: country,
      imageUrl: imageUrl,
      roomName: roomName,
      checkIn: checkIn,
      checkOut: checkOut,
      guests: guests,
      rooms: rooms,
      pricePerNight: pricePerNight,
      subtotal: subtotal,
      taxes: taxes,
      totalPrice: totalPrice,
      guestName: guestName,
      guestEmail: guestEmail,
      createdAt: createdAt,
      status: status ?? this.status,
    );
  }

  factory Booking.fromJson(Map<String, dynamic> json) {
    return Booking(
      id: json['id'] as String,
      hotelId: (json['hotelId'] as num).toInt(),
      hotelName: json['hotelName'] as String,
      city: json['city'] as String,
      country: json['country'] as String? ?? '',
      imageUrl: json['imageUrl'] as String? ?? '',
      roomName: json['roomName'] as String? ?? 'Standard Room',
      checkIn: DateTime.parse(json['checkIn'] as String),
      checkOut: DateTime.parse(json['checkOut'] as String),
      guests: (json['guests'] as num).toInt(),
      rooms: (json['rooms'] as num).toInt(),
      pricePerNight: (json['pricePerNight'] as num).toDouble(),
      subtotal: (json['subtotal'] as num).toDouble(),
      taxes: (json['taxes'] as num).toDouble(),
      totalPrice: (json['totalPrice'] as num).toDouble(),
      guestName: json['guestName'] as String? ?? '',
      guestEmail: json['guestEmail'] as String? ?? '',
      createdAt: DateTime.parse(json['createdAt'] as String),
      status: BookingStatus.values.firstWhere(
        (BookingStatus s) => s.name == json['status'],
        orElse: () => BookingStatus.confirmed,
      ),
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
    'id': id,
    'hotelId': hotelId,
    'hotelName': hotelName,
    'city': city,
    'country': country,
    'imageUrl': imageUrl,
    'roomName': roomName,
    'checkIn': checkIn.toIso8601String(),
    'checkOut': checkOut.toIso8601String(),
    'guests': guests,
    'rooms': rooms,
    'pricePerNight': pricePerNight,
    'subtotal': subtotal,
    'taxes': taxes,
    'totalPrice': totalPrice,
    'guestName': guestName,
    'guestEmail': guestEmail,
    'createdAt': createdAt.toIso8601String(),
    'status': status.name,
  };

  Map<String, String> toTransferMap() => <String, String>{
    'bookingId': id,
    'hotelId': '$hotelId',
    'hotelName': hotelName,
    'destination': destination,
    'checkIn': checkIn.toIso8601String().substring(0, 10),
    'checkOut': checkOut.toIso8601String().substring(0, 10),
    'guests': '$guests',
  };
}
