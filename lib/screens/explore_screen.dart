import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/hotel.dart';
import '../models/hotel_sort.dart';
import '../providers/hotel_provider.dart';
import '../utils/amenities.dart';
import '../utils/constants.dart';
import '../utils/debouncer.dart';
import '../widgets/filter_sheet.dart';
import '../widgets/hotel_card.dart';
import '../widgets/state_views.dart';

class ExploreScreen extends StatefulWidget {
  const ExploreScreen({super.key});

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  late final TextEditingController _searchController;
  final Debouncer _debouncer = Debouncer(delay: AppConstants.searchDebounce);
  String _lastQuery = '';

  @override
  void initState() {
    super.initState();
    _lastQuery = context.read<HotelProvider>().query;
    _searchController = TextEditingController(text: _lastQuery);
  }

  @override
  void dispose() {
    _debouncer.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged(String text) {
    setState(() {});
    _debouncer.run(() {
      _lastQuery = text;
      context.read<HotelProvider>().setQuery(text);
    });
  }

  void _clearSearch() {
    _debouncer.cancel();
    _searchController.clear();
    _lastQuery = '';
    context.read<HotelProvider>().setQuery('');
    setState(() {});
  }

  void _openFilters() => FilterSheet.show(context);

  void _syncSearchField(String query) {
    if (query == _lastQuery) return;
    _lastQuery = query;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _searchController.text != query) {
        _searchController.text = query;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final HotelProvider provider = context.watch<HotelProvider>();
    final List<Hotel> results = provider.filteredHotels;
    _syncSearchField(provider.query);

    return Scaffold(
      appBar: AppBar(title: const Text('Explore')),
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
              child: Row(
                children: <Widget>[
                  Expanded(
                    child: TextField(
                      key: const Key('exploreSearchField'),
                      controller: _searchController,
                      onChanged: _onSearchChanged,
                      textInputAction: TextInputAction.search,
                      decoration: InputDecoration(
                        hintText: 'Hotel, city or country',
                        prefixIcon: const Icon(Icons.search_rounded),
                        suffixIcon: _searchController.text.isEmpty
                            ? null
                            : IconButton(
                                tooltip: 'Clear search',
                                icon: const Icon(Icons.close_rounded),
                                onPressed: _clearSearch,
                              ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Badge.count(
                    count: provider.activeFilterCount,
                    isLabelVisible: provider.activeFilterCount > 0,
                    child: IconButton.filledTonal(
                      tooltip: 'Filters',
                      onPressed: _openFilters,
                      icon: const Icon(Icons.tune),
                    ),
                  ),
                ],
              ),
            ),
            _ActiveFiltersBar(resultCount: results.length),
            Expanded(
              child: results.isEmpty
                  ? EmptyView(
                      icon: Icons.search_off_rounded,
                      title: 'No hotels found',
                      message: 'Try another search or remove some filters.',
                      actionLabel: 'Reset filters',
                      onAction: () {
                        _clearSearch();
                        context.read<HotelProvider>().resetFilters();
                      },
                    )
                  : _ResultsList(hotels: results),
            ),
          ],
        ),
      ),
    );
  }
}

class _ActiveFiltersBar extends StatelessWidget {
  const _ActiveFiltersBar({required this.resultCount});

  final int resultCount;

  @override
  Widget build(BuildContext context) {
    final HotelProvider provider = context.watch<HotelProvider>();
    final HotelProvider actions = context.read<HotelProvider>();
    final List<Widget> chips = <Widget>[
      if (provider.category != null)
        _chip(provider.category!, actions.removeCategory),
      if (provider.city != null) _chip(provider.city!, actions.removeCity),
      if (provider.hasPriceFilter) _chip('Price', actions.removePrice),
      for (final String a in provider.amenities)
        _chip(Amenities.label(a), () => actions.removeAmenity(a)),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 8, 0),
          child: Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  resultCount == 1 ? '1 hotel' : '$resultCount hotels',
                  key: const Key('resultCount'),
                  style: Theme.of(context).textTheme.titleSmall,
                ),
              ),
              PopupMenuButton<HotelSort>(
                tooltip: 'Sort',
                initialValue: provider.sort,
                onSelected: actions.setSort,
                itemBuilder: (_) => HotelSort.values
                    .map(
                      (HotelSort s) => PopupMenuItem<HotelSort>(
                        value: s,
                        child: Text(sortLabel(s)),
                      ),
                    )
                    .toList(),
                child: Padding(
                  padding: const EdgeInsets.all(8),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      const Icon(Icons.swap_vert_rounded, size: 20),
                      const SizedBox(width: 4),
                      Text(sortLabel(provider.sort)),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        if (chips.isNotEmpty)
          SizedBox(
            height: 44,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              itemCount: chips.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (_, int i) => chips[i],
            ),
          ),
      ],
    );
  }

  Widget _chip(String label, VoidCallback onRemove) {
    return InputChip(
      label: Text(label),
      onDeleted: onRemove,
      deleteIcon: const Icon(Icons.close_rounded, size: 16),
    );
  }
}

class _ResultsList extends StatelessWidget {
  const _ResultsList({required this.hotels});

  final List<Hotel> hotels;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 600),
        child: ListView.builder(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          itemCount: hotels.length,
          itemBuilder: (context, index) {
            final Hotel hotel = hotels[index];
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: HotelCard(
                key: ValueKey<int>(hotel.id),
                hotel: hotel,
                heroTag: 'explore-${hotel.id}',
                onTap: () => context.push(
                  '/hotel/${hotel.id}',
                  extra: 'explore-${hotel.id}',
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
