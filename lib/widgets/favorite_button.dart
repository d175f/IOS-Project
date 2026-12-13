import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../providers/favorite_provider.dart';

class FavoriteButton extends StatelessWidget {
  const FavoriteButton({super.key, required this.hotelId});

  final int hotelId;

  @override
  Widget build(BuildContext context) {
    final bool isFavorite = context.watch<FavoriteProvider>().isFavorite(
      hotelId,
    );

    return IconButton(
      tooltip: isFavorite ? 'Remove from favorites' : 'Add to favorites',
      onPressed: () => context.read<FavoriteProvider>().toggle(hotelId),
      icon: Icon(
        isFavorite ? Icons.favorite : Icons.favorite_border,
        color: isFavorite ? Colors.red : null,
      ),
    );
  }
}
