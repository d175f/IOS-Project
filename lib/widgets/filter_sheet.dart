import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/hotel_sort.dart';
import '../providers/hotel_provider.dart';
import '../utils/amenities.dart';
import '../utils/formatters.dart';

class FilterSheet extends StatefulWidget {
  const FilterSheet({super.key});

  static Future<void> show(BuildContext context) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (_) => const FilterSheet(),
    );
  }

  @override
  State<FilterSheet> createState() => _FilterSheetState();
}

class _FilterSheetState extends State<FilterSheet> {
  late List<String> _allCities;
  late List<String> _allAmenities;
  late double _sliderMax;

  String? _category;
  String? _city;
  double _minPrice = 0;
  double? _maxPrice;
  Set<String> _amenities = <String>{};
  HotelSort _sort = HotelSort.recommended;

  @override
  void initState() {
    super.initState();
    final HotelProvider provider = context.read<HotelProvider>();
    _allCities = provider.cities;
    _allAmenities = provider.allAmenities;
    _sliderMax = (provider.highestPrice / 5000).ceil() * 5000.0;

    _category = provider.category;
    _city = provider.city;
    _minPrice = provider.minPrice;
    _maxPrice = provider.maxPrice;
    _amenities = Set<String>.of(provider.amenities);
    _sort = provider.sort;
  }

  RangeValues get _priceRange => RangeValues(
    _minPrice.clamp(0, _sliderMax),
    (_maxPrice ?? _sliderMax).clamp(0, _sliderMax),
  );

  void _reset() {
    setState(() {
      _category = null;
      _city = null;
      _minPrice = 0;
      _maxPrice = null;
      _amenities = <String>{};
    });
  }

  void _apply() {
    context.read<HotelProvider>().applyFilters(
      category: _category,
      city: _city,
      minPrice: _minPrice,
      maxPrice: _maxPrice,
      amenities: _amenities,
      sort: _sort,
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final TextTheme text = Theme.of(context).textTheme;

    return SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              children: <Widget>[
                Expanded(child: Text('Filters', style: text.titleLarge)),
                TextButton(onPressed: _reset, child: const Text('Reset')),
              ],
            ),
          ),
          Flexible(
            child: ListView(
              shrinkWrap: true,
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
              children: <Widget>[
                _title(context, 'Sort by'),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: HotelSort.values.map((HotelSort s) {
                    return ChoiceChip(
                      label: Text(sortLabel(s)),
                      selected: _sort == s,
                      onSelected: (_) => setState(() => _sort = s),
                    );
                  }).toList(),
                ),
                _title(
                  context,
                  'Price per night: ${Formatters.money(_priceRange.start)}'
                  ' – ${Formatters.money(_priceRange.end)}',
                ),
                RangeSlider(
                  values: _priceRange,
                  max: _sliderMax,
                  divisions: (_sliderMax / 5000).round(),
                  labels: RangeLabels(
                    Formatters.money(_priceRange.start),
                    Formatters.money(_priceRange.end),
                  ),
                  onChanged: (RangeValues v) => setState(() {
                    _minPrice = v.start;
                    _maxPrice = v.end >= _sliderMax ? null : v.end;
                  }),
                ),
                _title(context, 'Location'),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: <Widget>[
                    ChoiceChip(
                      label: const Text('Anywhere'),
                      selected: _city == null,
                      onSelected: (_) => setState(() => _city = null),
                    ),
                    ..._allCities.map((String c) {
                      return ChoiceChip(
                        label: Text(c),
                        selected: _city == c,
                        onSelected: (_) => setState(() => _city = c),
                      );
                    }),
                  ],
                ),
                _title(context, 'Category'),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: <Widget>[
                    ChoiceChip(
                      label: const Text('All'),
                      selected: _category == null,
                      onSelected: (_) => setState(() => _category = null),
                    ),
                    ...HotelCategories.all.map((String c) {
                      return ChoiceChip(
                        label: Text(c),
                        selected: _category == c,
                        onSelected: (_) => setState(() => _category = c),
                      );
                    }),
                  ],
                ),
                _title(context, 'Amenities'),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: _allAmenities.map((String a) {
                    return FilterChip(
                      avatar: Icon(Amenities.icon(a), size: 18),
                      label: Text(Amenities.label(a)),
                      selected: _amenities.contains(a),
                      showCheckmark: false,
                      onSelected: (bool selected) => setState(() {
                        if (selected) {
                          _amenities.add(a);
                        } else {
                          _amenities.remove(a);
                        }
                      }),
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
            child: FilledButton(
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(48),
              ),
              key: const Key('showResultsButton'),
              onPressed: _apply,
              child: const Text('Show results'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _title(BuildContext context, String title) {
    return Padding(
      padding: const EdgeInsets.only(top: 20, bottom: 10),
      child: Text(title, style: Theme.of(context).textTheme.titleSmall),
    );
  }
}
