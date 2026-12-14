import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/booking.dart';
import '../models/hotel.dart';
import '../models/user.dart';
import '../providers/booking_provider.dart';
import '../providers/hotel_provider.dart';
import '../providers/auth_provider.dart';
import '../services/secure_pin_service.dart';
import '../utils/app_router.dart';
import '../utils/constants.dart';
import '../utils/formatters.dart';
import '../utils/validators.dart';
import '../widgets/app_network_image.dart';
import '../widgets/common.dart';
import '../widgets/pin_dialog.dart';
import '../widgets/quantity_stepper.dart';
import '../widgets/state_views.dart';

class BookingScreen extends StatefulWidget {
  const BookingScreen({super.key, required this.hotelId});

  final int? hotelId;

  @override
  State<BookingScreen> createState() => _BookingScreenState();
}

class _BookingScreenState extends State<BookingScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _emailController;

  Hotel? _hotel;
  int _roomIndex = 0;
  DateTimeRange? _dates;
  int _guests = 2;
  int _rooms = 1;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final int? id = widget.hotelId;
    _hotel = id == null ? null : context.read<HotelProvider>().findById(id);

    final User? user = context.read<AuthProvider>().currentUser;
    _nameController = TextEditingController(text: user?.name ?? '');
    _emailController = TextEditingController(text: user?.email ?? '');

    final DateTime start = Formatters.dateOnly(DateTime.now())
        .add(const Duration(days: 1));
    _dates = DateTimeRange(
      start: start,
      end: start.add(const Duration(days: 3)),
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  RoomType get _room => _hotel!.rooms[_roomIndex];

  Future<void> _pickDates(FormFieldState<DateTimeRange> field) async {
    final DateTime today = Formatters.dateOnly(DateTime.now());
    final DateTimeRange? picked = await showDateRangePicker(
      context: context,
      firstDate: today,
      lastDate: today.add(const Duration(days: 365)),
      initialDateRange: _dates,
      helpText: 'Select check-in and check-out',
      saveText: 'Done',
    );
    if (picked == null) return;
    setState(() => _dates = picked);
    field.didChange(picked);
  }

  String? _validateDates(DateTimeRange? range) {
    if (range == null) return 'Please choose your dates';
    final int nights = range.end.difference(range.start).inDays;
    if (nights < 1) return 'Check-out must be after check-in';
    if (nights > AppConstants.maxNights) {
      return 'Maximum stay is ${AppConstants.maxNights} nights';
    }
    return null;
  }

  String? _validateCapacity(int? _) {
    final int capacity = _room.maxGuests * _rooms;
    if (_guests > capacity) {
      return '${_room.name} fits ${_room.maxGuests} guests. '
          'Add a room or choose a bigger room.';
    }
    if (_rooms > _guests) return 'Each room needs at least one guest';
    return null;
  }

  Future<void> _confirm() async {
    if (!_formKey.currentState!.validate()) return;

    final SecurePinService pinService = context.read<SecurePinService>();
    final String userId = context.read<AuthProvider>().currentUser!.id;
    if (await pinService.hasPin(userId)) {
      if (!mounted) return;
      final bool ok = await PinPromptDialog.show(
        context,
        pinService: pinService,
        userId: userId,
      );
      if (!ok) return;
    }

    setState(() => _saving = true);
    if (!mounted) return;
    final Booking booking = await context.read<BookingProvider>().createBooking(
      hotel: _hotel!,
      room: _room,
      checkIn: _dates!.start,
      checkOut: _dates!.end,
      guests: _guests,
      rooms: _rooms,
      guestName: _nameController.text,
      guestEmail: _emailController.text,
    );
    if (!mounted) return;
    context.go('/booking/${booking.id}/confirmed');
  }

  @override
  Widget build(BuildContext context) {
    final Hotel? hotel = _hotel;
    if (hotel == null) {
      return Scaffold(
        appBar: AppBar(
          leading: BackButton(onPressed: () => popOrGoHome(context)),
        ),
        body: EmptyView(
          icon: Icons.hotel_outlined,
          title: 'Hotel not found',
          message: 'This booking link is not valid.',
          actionLabel: 'Explore hotels',
          onAction: () => context.go('/explore'),
        ),
      );
    }

    final PriceBreakdown price = BookingProvider.calculatePrice(
      pricePerNight: BookingProvider.roomPrice(hotel, _room),
      checkIn: _dates?.start ?? DateTime.now(),
      checkOut: _dates?.end ?? DateTime.now(),
      rooms: _rooms,
    );
    final TextTheme text = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Your booking'),
        leading: BackButton(onPressed: () => popOrGoHome(context)),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          children: <Widget>[
            _HotelSummary(hotel: hotel),
            const SizedBox(height: 24),
            Text('Room type', style: text.titleMedium),
            const SizedBox(height: 10),
            ...List<Widget>.generate(hotel.rooms.length, (int i) {
              return _RoomOption(
                room: hotel.rooms[i],
                price: BookingProvider.roomPrice(hotel, hotel.rooms[i]),
                selected: i == _roomIndex,
                onTap: () => setState(() => _roomIndex = i),
              );
            }),
            const SizedBox(height: 16),
            Text('Dates', style: text.titleMedium),
            const SizedBox(height: 10),
            FormField<DateTimeRange>(
              initialValue: _dates,
              validator: _validateDates,
              builder: (field) => _DatesTile(
                dates: _dates,
                errorText: field.errorText,
                onTap: () => _pickDates(field),
              ),
            ),
            const SizedBox(height: 20),
            Text('Guests & rooms', style: text.titleMedium),
            const SizedBox(height: 10),
            FormField<int>(
              validator: _validateCapacity,
              builder: (field) => InfoPanel(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    QuantityStepper(
                      label: 'Guests',
                      icon: Icons.people_alt_outlined,
                      value: _guests,
                      min: 1,
                      max: AppConstants.maxGuests,
                      onChanged: (int v) {
                        setState(() => _guests = v);
                        field.didChange(v);
                      },
                    ),
                    const Divider(height: 24),
                    QuantityStepper(
                      label: 'Rooms',
                      subtitle: 'Up to ${_room.maxGuests} guests per room',
                      icon: Icons.meeting_room_outlined,
                      value: _rooms,
                      min: 1,
                      max: AppConstants.maxRooms,
                      onChanged: (int v) {
                        setState(() => _rooms = v);
                        field.didChange(v);
                      },
                    ),
                    if (field.hasError) ...<Widget>[
                      const SizedBox(height: 10),
                      Text(
                        field.errorText!,
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.error,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            Text('Contact details', style: text.titleMedium),
            const SizedBox(height: 10),
            TextFormField(
              key: const Key('guestNameField'),
              controller: _nameController,
              textCapitalization: TextCapitalization.words,
              textInputAction: TextInputAction.next,
              decoration: const InputDecoration(
                labelText: 'Full name',
                prefixIcon: Icon(Icons.person_outline_rounded),
              ),
              validator: Validators.name,
            ),
            const SizedBox(height: 12),
            TextFormField(
              key: const Key('guestEmailField'),
              controller: _emailController,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.done,
              decoration: const InputDecoration(
                labelText: 'Email',
                prefixIcon: Icon(Icons.alternate_email_rounded),
              ),
              validator: Validators.email,
            ),
            const SizedBox(height: 24),
            Text('Price details', style: text.titleMedium),
            const SizedBox(height: 10),
            InfoPanel(
              child: Column(
                children: <Widget>[
                  KeyValueRow(
                    label:
                        '${Formatters.money(price.pricePerNight)} × '
                        '${Formatters.plural(price.nights, 'night')} × '
                        '${Formatters.plural(_rooms, 'room')}',
                    value: Formatters.money(price.subtotal),
                  ),
                  KeyValueRow(
                    label: 'Taxes & fees (12%)',
                    value: Formatters.money(price.taxes),
                  ),
                  const Divider(height: 20),
                  KeyValueRow(
                    label: 'Total',
                    value: Formatters.money(price.total),
                    bold: true,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Demo booking: no payment is taken and the hotel is not '
              'contacted. Your reservation is saved only on this device.',
              style: text.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
          child: FilledButton(
            key: const Key('confirmBookingButton'),
            onPressed: _saving ? null : _confirm,
            child: _saving
                ? const SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.5,
                      color: Colors.white,
                    ),
                  )
                : Text('Confirm booking · ${Formatters.money(price.total)}'),
          ),
        ),
      ),
    );
  }
}

class _HotelSummary extends StatelessWidget {
  const _HotelSummary({required this.hotel});

  final Hotel hotel;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        AppNetworkImage(
          url: hotel.coverImage,
          width: 80,
          height: 80,
          cacheWidth: 300,
          borderRadius: BorderRadius.circular(16),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                hotel.name,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 4),
              LocationText(hotel.location),
              const SizedBox(height: 4),
              RatingBadge(rating: hotel.rating, reviewCount: hotel.reviewCount),
            ],
          ),
        ),
      ],
    );
  }
}

class _RoomOption extends StatelessWidget {
  const _RoomOption({
    required this.room,
    required this.price,
    required this.selected,
    required this.onTap,
  });

  final RoomType room;
  final double price;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        selected: selected,
        onTap: onTap,
        leading: Icon(
          selected ? Icons.radio_button_checked : Icons.radio_button_off,
        ),
        title: Text(room.name),
        subtitle: Text('${room.beds} · up to ${room.maxGuests} guests'),
        trailing: Text(Formatters.money(price)),
      ),
    );
  }
}

class _DatesTile extends StatelessWidget {
  const _DatesTile({required this.dates, required this.onTap, this.errorText});

  final DateTimeRange? dates;
  final VoidCallback onTap;
  final String? errorText;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    final TextTheme text = Theme.of(context).textTheme;
    final DateTimeRange? d = dates;

    Widget column(String label, String value) => Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: text.bodySmall?.copyWith(color: colors.onSurfaceVariant),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: text.titleSmall,
          ),
        ],
      ),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        InkWell(
          key: const Key('datesTile'),
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: colors.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(16),
              border: errorText == null
                  ? null
                  : Border.all(color: colors.error),
            ),
            child: Row(
              children: <Widget>[
                Icon(Icons.calendar_month_rounded, color: colors.primary),
                const SizedBox(width: 12),
                column('Check-in', d == null ? '—' : Formatters.date(d.start)),
                const SizedBox(width: 12),
                column(
                  d == null
                      ? 'Check-out'
                      : 'Check-out · '
                            '${Formatters.plural(d.duration.inDays, 'night')}',
                  d == null ? '—' : Formatters.date(d.end),
                ),
              ],
            ),
          ),
        ),
        if (errorText != null)
          Padding(
            padding: const EdgeInsets.only(top: 6, left: 12),
            child: Text(
              errorText!,
              style: TextStyle(color: colors.error, fontSize: 12),
            ),
          ),
      ],
    );
  }
}
