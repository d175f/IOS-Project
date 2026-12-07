import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../models/booking.dart';
import '../models/hotel.dart';
import '../services/json_storage_service.dart';
import '../utils/constants.dart';
import '../utils/formatters.dart';

class PriceBreakdown {
  const PriceBreakdown({
    required this.nights,
    required this.pricePerNight,
    required this.subtotal,
    required this.taxes,
    required this.total,
  });

  final int nights;
  final double pricePerNight;
  final double subtotal;
  final double taxes;
  final double total;
}

class BookingProvider extends ChangeNotifier {
  BookingProvider({
    JsonStorageService? storage,
    List<Booking> initialBookings = const <Booking>[],
  }) : _storage = storage,
       _bookings = List<Booking>.unmodifiable(initialBookings);

  JsonStorageService? _storage;
  final Random _random = Random();

  List<Booking> _bookings;

  List<Booking> get all => _bookings;

  List<Booking> get upcoming {
    final DateTime now = DateTime.now();
    return _bookings.where((Booking b) => b.isUpcoming(now)).toList()
      ..sort((Booking a, Booking b) => a.checkIn.compareTo(b.checkIn));
  }

  List<Booking> get past {
    final DateTime now = DateTime.now();
    return _bookings.where((Booking b) => !b.isUpcoming(now)).toList()
      ..sort((Booking a, Booking b) => b.checkIn.compareTo(a.checkIn));
  }

  int get upcomingCount => upcoming.length;

  Booking? findById(String id) {
    for (final Booking b in _bookings) {
      if (b.id == id) return b;
    }
    return null;
  }

  static Future<List<Booking>> loadSaved(JsonStorageService storage) async {
    final Object? json = await storage.read(AppConstants.bookingsFile);
    if (json is! List) return <Booking>[];
    final List<Booking> result = <Booking>[];
    for (final Object? item in json) {
      try {
        result.add(Booking.fromJson(item! as Map<String, dynamic>));
      } catch (_) {}
    }
    return result;
  }

  static PriceBreakdown calculatePrice({
    required double pricePerNight,
    required DateTime checkIn,
    required DateTime checkOut,
    required int rooms,
  }) {
    final int nights = Formatters.dateOnly(checkOut)
        .difference(Formatters.dateOnly(checkIn))
        .inDays;
    final int safeNights = nights < 0 ? 0 : nights;
    final double subtotal = pricePerNight * safeNights * rooms;
    final double taxes = _round(subtotal * AppConstants.taxRate);
    return PriceBreakdown(
      nights: safeNights,
      pricePerNight: pricePerNight,
      subtotal: _round(subtotal),
      taxes: taxes,
      total: _round(subtotal + taxes),
    );
  }

  static double roomPrice(Hotel hotel, RoomType room) =>
      room.pricePerNight - room.pricePerNight * hotel.discountPercent / 100;

  Future<Booking> createBooking({
    required Hotel hotel,
    required RoomType room,
    required DateTime checkIn,
    required DateTime checkOut,
    required int guests,
    required int rooms,
    required String guestName,
    required String guestEmail,
  }) async {
    final PriceBreakdown price = calculatePrice(
      pricePerNight: roomPrice(hotel, room),
      checkIn: checkIn,
      checkOut: checkOut,
      rooms: rooms,
    );
    final Booking booking = Booking(
      id: _generateId(),
      hotelId: hotel.id,
      hotelName: hotel.name,
      city: hotel.city,
      country: hotel.country,
      imageUrl: hotel.coverImage,
      roomName: room.name,
      checkIn: Formatters.dateOnly(checkIn),
      checkOut: Formatters.dateOnly(checkOut),
      guests: guests,
      rooms: rooms,
      pricePerNight: price.pricePerNight,
      subtotal: price.subtotal,
      taxes: price.taxes,
      totalPrice: price.total,
      guestName: guestName.trim(),
      guestEmail: guestEmail.trim(),
      createdAt: DateTime.now(),
    );

    _bookings = List<Booking>.unmodifiable(<Booking>[..._bookings, booking]);
    notifyListeners();
    await _save();
    return booking;
  }

  Future<void> cancelBooking(String id) async {
    _bookings = List<Booking>.unmodifiable(
      _bookings.map(
        (Booking b) =>
            b.id == id ? b.copyWith(status: BookingStatus.cancelled) : b,
      ),
    );
    notifyListeners();
    await _save();
  }

  Future<void> loadFor(JsonStorageService? userStorage) async {
    _storage = userStorage;
    _bookings = userStorage == null
        ? const <Booking>[]
        : List<Booking>.unmodifiable(await loadSaved(userStorage));
    notifyListeners();
  }

  Future<void> _save() async {
    await _storage?.write(
      AppConstants.bookingsFile,
      _bookings.map((Booking b) => b.toJson()).toList(),
    );
  }

  String _generateId() {
    const String chars = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
    final DateTime now = DateTime.now();
    final String date =
        '${(now.year % 100).toString().padLeft(2, '0')}'
        '${now.month.toString().padLeft(2, '0')}'
        '${now.day.toString().padLeft(2, '0')}';
    String id;
    do {
      final String suffix = List<String>.generate(
        4,
        (_) => chars[_random.nextInt(chars.length)],
      ).join();
      id = 'TB-$date-$suffix';
    } while (findById(id) != null);
    return id;
  }

  static double _round(double v) => v.roundToDouble();
}
