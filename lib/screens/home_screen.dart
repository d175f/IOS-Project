import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/hotel.dart';
import '../models/user.dart';
import '../providers/auth_provider.dart';
import '../providers/hotel_provider.dart';
import '../utils/amenities.dart';
import '../widgets/app_network_image.dart';
import '../widgets/common.dart';
import '../widgets/hotel_card.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final User? user = context.watch<AuthProvider>().currentUser;
    final HotelProvider hotels = context.watch<HotelProvider>();
    final TextTheme text = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('TravelBook'),
        actions: <Widget>[
          IconButton(
            tooltip: 'Profile',
            onPressed: () => context.go('/profile'),
            icon: CircleAvatar(
              radius: 16,
              child: Text(
                user?.initials ?? '?',
                style: const TextStyle(fontSize: 12),
              ),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: <Widget>[
          Text(
            'Hello, ${user?.firstName ?? 'traveller'}',
            style: text.titleMedium,
          ),
          Text('Where do you want to stay?', style: text.headlineSmall),
          const SizedBox(height: 16),
          const _EssentialsBanner(),
          const SectionHeader(title: 'Categories'),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: HotelCategories.all.map((String category) {
              return ActionChip(
                avatar: Icon(HotelCategories.icon(category), size: 18),
                label: Text(category),
                onPressed: () {
                  context.read<HotelProvider>().showCategory(category);
                  context.go('/explore');
                },
              );
            }).toList(),
          ),
          const SectionHeader(title: 'Popular cities'),
          SizedBox(
            height: 150,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: hotels.destinations.length,
              separatorBuilder: (_, _) => const SizedBox(width: 12),
              itemBuilder: (context, index) {
                final Destination d = hotels.destinations[index];
                return _CityCard(
                  destination: d,
                  hotelCount: hotels.hotelCountIn(d.city),
                );
              },
            ),
          ),
          SectionHeader(
            title: 'Recommended for you',
            actionLabel: 'See all',
            onAction: () {
              context.read<HotelProvider>().resetFilters();
              context.go('/explore');
            },
          ),
          for (final Hotel hotel in hotels.recommended)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: HotelCard(
                hotel: hotel,
                heroTag: 'home-${hotel.id}',
                onTap: () => context.push(
                  '/hotel/${hotel.id}',
                  extra: 'home-${hotel.id}',
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _EssentialsBanner extends StatelessWidget {
  const _EssentialsBanner();

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    final TextTheme text = Theme.of(context).textTheme;

    return Card(
      key: const Key('essentialsBanner'),
      color: colors.primaryContainer,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.push('/essentials'),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: <Widget>[
              CircleAvatar(
                radius: 26,
                backgroundColor: colors.primary,
                foregroundColor: colors.onPrimary,
                child: const Icon(Icons.shopping_bag_outlined),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      'Travel essentials',
                      style: text.titleMedium?.copyWith(
                        color: colors.onPrimaryContainer,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      'Sunglasses, bags and chargers for your trip',
                      style: text.bodyMedium?.copyWith(
                        color: colors.onPrimaryContainer,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(Icons.arrow_forward, color: colors.onPrimaryContainer),
            ],
          ),
        ),
      ),
    );
  }
}

class _CityCard extends StatelessWidget {
  const _CityCard({required this.destination, required this.hotelCount});

  final Destination destination;
  final int hotelCount;

  @override
  Widget build(BuildContext context) {
    final TextTheme text = Theme.of(context).textTheme;

    return SizedBox(
      width: 120,
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () {
          context.read<HotelProvider>().showCity(destination.city);
          context.go('/explore');
        },
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            AppNetworkImage(
              url: destination.imageUrl,
              width: 120,
              height: 100,
              cacheWidth: 300,
              borderRadius: BorderRadius.circular(12),
            ),
            const SizedBox(height: 6),
            Text(
              destination.city,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: text.titleSmall,
            ),
            Text(
              hotelCount == 1 ? '1 hotel' : '$hotelCount hotels',
              style: text.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}
