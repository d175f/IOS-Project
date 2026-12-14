import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/hotel.dart';
import '../providers/booking_provider.dart';
import '../providers/hotel_provider.dart';
import '../utils/amenities.dart';
import '../utils/app_colors.dart';
import '../utils/app_router.dart';
import '../utils/formatters.dart';
import '../widgets/app_network_image.dart';
import '../widgets/common.dart';
import '../widgets/favorite_button.dart';
import '../widgets/state_views.dart';

class HotelDetailsScreen extends StatelessWidget {
  const HotelDetailsScreen({super.key, required this.hotelId, this.heroTag});

  final int? hotelId;
  final String? heroTag;

  @override
  Widget build(BuildContext context) {
    final Hotel? hotel = hotelId == null
        ? null
        : context.read<HotelProvider>().findById(hotelId!);

    if (hotel == null) {
      return Scaffold(
        appBar: AppBar(
          leading: BackButton(onPressed: () => popOrGoHome(context)),
        ),
        body: EmptyView(
          icon: Icons.hotel_outlined,
          title: 'Hotel not found',
          message: 'We could not find a hotel with id "${hotelId ?? '?'}".',
          actionLabel: 'Explore hotels',
          onAction: () => context.go('/explore'),
        ),
      );
    }

    final TextTheme text = Theme.of(context).textTheme;

    return PopScope(
      canPop: context.canPop(),
      onPopInvokedWithResult: (bool didPop, Object? result) {
        if (!didPop) context.go('/home');
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Hotel details'),
          leading: BackButton(onPressed: () => popOrGoHome(context)),
          actions: <Widget>[FavoriteButton(hotelId: hotel.id)],
        ),
        body: ListView(
          children: <Widget>[
            _PhotoCarousel(
              images: hotel.images,
              heroTag: heroTag ?? 'hotel-${hotel.id}',
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(hotel.name, style: text.headlineSmall),
                  const SizedBox(height: 4),
                  Text(
                    '${hotel.category} · ${hotel.stars}-star hotel',
                    style: text.bodyMedium,
                  ),
                  const SizedBox(height: 4),
                  LocationText(hotel.address),
                  const SizedBox(height: 8),
                  RatingBadge(
                    rating: hotel.rating,
                    reviewCount: hotel.reviewCount,
                  ),
                  if (hotel.hasOffer) ...<Widget>[
                    const SizedBox(height: 8),
                    Container(
                      key: const Key('offerBox'),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.danger.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        'Special offer -${hotel.discountPercent}%: '
                        '${Formatters.money(hotel.pricePerNight)} → '
                        '${Formatters.money(hotel.finalPricePerNight)} / night',
                        style: text.titleSmall?.copyWith(
                          color: AppColors.danger,
                        ),
                      ),
                    ),
                  ],
                  const SectionHeader(title: 'About'),
                  Text(hotel.description),
                  const SectionHeader(title: 'Amenities'),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: hotel.amenities.map((String a) {
                      return Chip(
                        avatar: Icon(Amenities.icon(a), size: 18),
                        label: Text(Amenities.label(a)),
                      );
                    }).toList(),
                  ),
                  const SectionHeader(title: 'Rooms'),
                  for (final RoomType room in hotel.rooms)
                    Card(
                      child: ListTile(
                        leading: const Icon(Icons.bed),
                        title: Text(room.name),
                        subtitle: Text(
                          '${room.beds} · up to ${room.maxGuests} guests · '
                          '${room.sizeM2} m²',
                        ),
                        trailing: Text(
                          Formatters.money(
                            BookingProvider.roomPrice(hotel, room),
                          ),
                          style: text.titleSmall,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
        bottomNavigationBar: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: Row(
              children: <Widget>[
                Expanded(
                  child: Text(
                    'From ${Formatters.money(hotel.finalPricePerNight)} / night',
                    style: text.titleMedium,
                  ),
                ),
                const SizedBox(width: 12),
                FilledButton(
                  key: const Key('bookNowButton'),
                  onPressed: () => context.push('/hotel/${hotel.id}/book'),
                  child: const Text('Book now'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _PhotoCarousel extends StatefulWidget {
  const _PhotoCarousel({required this.images, required this.heroTag});

  final List<String> images;
  final String heroTag;

  @override
  State<_PhotoCarousel> createState() => _PhotoCarouselState();
}

class _PhotoCarouselState extends State<_PhotoCarousel> {
  int _page = 0;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;

    return Column(
      children: <Widget>[
        SizedBox(
          height: 240,
          child: PageView.builder(
            itemCount: widget.images.length,
            onPageChanged: (int index) => setState(() => _page = index),
            itemBuilder: (context, index) {
              final Widget photo = AppNetworkImage(
                url: widget.images[index],
                width: double.infinity,
                cacheWidth: 1200,
              );
              return index == 0
                  ? Hero(tag: widget.heroTag, child: photo)
                  : photo;
            },
          ),
        ),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            for (int i = 0; i < widget.images.length; i++)
              Container(
                margin: const EdgeInsets.all(3),
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: i == _page ? colors.primary : colors.outlineVariant,
                ),
              ),
          ],
        ),
      ],
    );
  }
}
