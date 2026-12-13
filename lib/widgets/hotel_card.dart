import 'package:material_ui/material_ui.dart';

import '../models/hotel.dart';
import '../utils/formatters.dart';
import 'app_network_image.dart';
import 'common.dart';
import 'favorite_button.dart';

class HotelCard extends StatelessWidget {
  const HotelCard({
    super.key,
    required this.hotel,
    required this.heroTag,
    required this.onTap,
  });

  final Hotel hotel;
  final String heroTag;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final TextTheme text = Theme.of(context).textTheme;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Hero(
              tag: heroTag,
              child: AppNetworkImage(
                url: hotel.coverImage,
                height: 160,
                width: double.infinity,
                cacheWidth: 800,
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 4, 12),
              child: Row(
                children: <Widget>[
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          hotel.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: text.titleMedium,
                        ),
                        Text(
                          hotel.location,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: text.bodySmall,
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: <Widget>[
                            RatingBadge(rating: hotel.rating),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                _priceText(hotel),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: text.titleSmall?.copyWith(
                                  color: Theme.of(context).colorScheme.primary,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  FavoriteButton(hotelId: hotel.id),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class HotelListTile extends StatelessWidget {
  const HotelListTile({
    super.key,
    required this.hotel,
    required this.heroTag,
    required this.onTap,
    this.trailing,
  });

  final Hotel hotel;
  final String heroTag;
  final VoidCallback onTap;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        onTap: onTap,
        contentPadding: const EdgeInsets.fromLTRB(8, 4, 4, 4),
        leading: Hero(
          tag: heroTag,
          child: AppNetworkImage(
            url: hotel.coverImage,
            width: 64,
            height: 64,
            cacheWidth: 200,
            borderRadius: BorderRadius.circular(8),
          ),
        ),
        title: Text(hotel.name, maxLines: 1, overflow: TextOverflow.ellipsis),
        subtitle: Text(
          '${hotel.city} · ${_priceText(hotel)}',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        trailing: trailing,
      ),
    );
  }
}

String _priceText(Hotel hotel) {
  final String price = '${Formatters.money(hotel.finalPricePerNight)} / night';
  return hotel.hasOffer ? '$price (-${hotel.discountPercent}%)' : price;
}
