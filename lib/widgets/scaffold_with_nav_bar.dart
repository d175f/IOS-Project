import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../providers/booking_provider.dart';
import '../providers/favorite_provider.dart';

class ScaffoldWithNavBar extends StatelessWidget {
  const ScaffoldWithNavBar({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context) {
    final int favorites = context.watch<FavoriteProvider>().count;
    final int upcoming = context.watch<BookingProvider>().upcomingCount;

    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: NavigationBar(
        selectedIndex: navigationShell.currentIndex,
        onDestinationSelected: (int index) => navigationShell.goBranch(
          index,
          initialLocation: index == navigationShell.currentIndex,
        ),
        destinations: <NavigationDestination>[
          const NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home_rounded),
            label: 'Home',
          ),
          const NavigationDestination(
            icon: Icon(Icons.search_rounded),
            selectedIcon: Icon(Icons.travel_explore_rounded),
            label: 'Explore',
          ),
          NavigationDestination(
            icon: Badge.count(
              count: favorites,
              isLabelVisible: favorites > 0,
              child: const Icon(Icons.favorite_border_rounded),
            ),
            selectedIcon: Badge.count(
              count: favorites,
              isLabelVisible: favorites > 0,
              child: const Icon(Icons.favorite_rounded),
            ),
            label: 'Favorites',
          ),
          NavigationDestination(
            icon: Badge.count(
              count: upcoming,
              isLabelVisible: upcoming > 0,
              child: const Icon(Icons.luggage_outlined),
            ),
            selectedIcon: Badge.count(
              count: upcoming,
              isLabelVisible: upcoming > 0,
              child: const Icon(Icons.luggage_rounded),
            ),
            label: 'Bookings',
          ),
          const NavigationDestination(
            icon: Icon(Icons.person_outline_rounded),
            selectedIcon: Icon(Icons.person_rounded),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}
