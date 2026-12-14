import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/hotel.dart';
import '../providers/favorite_provider.dart';
import '../providers/hotel_provider.dart';
import '../utils/app_colors.dart';
import '../widgets/hotel_card.dart';
import '../widgets/state_views.dart';

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  void _remove(BuildContext context, Hotel hotel) {
    final FavoriteProvider favorites = context.read<FavoriteProvider>();
    favorites.remove(hotel.id);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('${hotel.name} removed from favorites'),
          action: SnackBarAction(
            label: 'UNDO',
            onPressed: () => favorites.toggle(hotel.id),
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final List<int> ids = context.watch<FavoriteProvider>().ids;
    final List<Hotel> hotels = context.read<HotelProvider>().findByIds(ids);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Favorites'),
        centerTitle: false,
        titleTextStyle: Theme.of(context).textTheme.headlineSmall,
      ),
      body: hotels.isEmpty
          ? EmptyView(
              icon: Icons.favorite_border_rounded,
              title: 'No favorites yet',
              message: 'Tap the heart on any hotel to save it here.',
              actionLabel: 'Explore hotels',
              onAction: () => context.go('/explore'),
            )
          : ListView.separated(
              padding: const EdgeInsets.all(20),
              itemCount: hotels.length,
              separatorBuilder: (_, _) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final Hotel hotel = hotels[index];
                return Dismissible(
                  key: ValueKey<int>(hotel.id),
                  direction: DismissDirection.endToStart,
                  background: Container(
                    alignment: Alignment.centerRight,
                    padding: const EdgeInsets.only(right: 24),
                    decoration: BoxDecoration(
                      color: AppColors.danger,
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: const Icon(
                      Icons.delete_outline_rounded,
                      color: Colors.white,
                    ),
                  ),
                  onDismissed: (_) => _remove(context, hotel),
                  child: HotelListTile(
                    hotel: hotel,
                    heroTag: 'fav-${hotel.id}',
                    onTap: () => context.push(
                      '/hotel/${hotel.id}',
                      extra: 'fav-${hotel.id}',
                    ),
                    trailing: IconButton(
                      tooltip: 'Remove from favorites',
                      icon: const Icon(
                        Icons.favorite_rounded,
                        color: AppColors.danger,
                      ),
                      onPressed: () => _remove(context, hotel),
                    ),
                  ),
                );
              },
            ),
    );
  }
}
