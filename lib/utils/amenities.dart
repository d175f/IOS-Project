import 'package:material_ui/material_ui.dart';

class Amenities {
  Amenities._();

  static const Map<String, String> labels = <String, String>{
    'wifi': 'Free Wi-Fi',
    'pool': 'Pool',
    'spa': 'Spa',
    'gym': 'Gym',
    'parking': 'Parking',
    'breakfast': 'Breakfast',
    'restaurant': 'Restaurant',
    'bar': 'Bar',
    'airport_shuttle': 'Airport shuttle',
    'beach': 'Beach access',
    'pet_friendly': 'Pet friendly',
    'air_conditioning': 'Air conditioning',
    'kitchen': 'Kitchen',
    'ski': 'Ski access',
  };

  static const Map<String, IconData> icons = <String, IconData>{
    'wifi': Icons.wifi_rounded,
    'pool': Icons.pool_rounded,
    'spa': Icons.spa_rounded,
    'gym': Icons.fitness_center_rounded,
    'parking': Icons.local_parking_rounded,
    'breakfast': Icons.free_breakfast_rounded,
    'restaurant': Icons.restaurant_rounded,
    'bar': Icons.local_bar_rounded,
    'airport_shuttle': Icons.airport_shuttle_rounded,
    'beach': Icons.beach_access_rounded,
    'pet_friendly': Icons.pets_rounded,
    'air_conditioning': Icons.ac_unit_rounded,
    'kitchen': Icons.kitchen_rounded,
    'ski': Icons.downhill_skiing_rounded,
  };

  static String label(String key) => labels[key] ?? key;
  static IconData icon(String key) => icons[key] ?? Icons.check_circle_outline;
}

class HotelCategories {
  HotelCategories._();

  static const List<String> all = <String>[
    'Resort',
    'Luxury',
    'Business',
    'Apartment',
    'Budget',
  ];

  static IconData icon(String category) {
    switch (category) {
      case 'Resort':
        return Icons.beach_access_rounded;
      case 'Luxury':
        return Icons.diamond_rounded;
      case 'Business':
        return Icons.business_center_rounded;
      case 'Apartment':
        return Icons.apartment_rounded;
      case 'Budget':
        return Icons.savings_rounded;
      default:
        return Icons.hotel_rounded;
    }
  }
}
