import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/booking.dart';
import '../providers/booking_provider.dart';
import '../utils/app_colors.dart';
import '../utils/app_router.dart';
import '../utils/formatters.dart';
import '../widgets/app_network_image.dart';
import '../widgets/common.dart';
import '../widgets/state_views.dart';

class BookingDetailsScreen extends StatelessWidget {
  const BookingDetailsScreen({super.key, required this.bookingId});

  final String bookingId;

  Future<void> _cancel(BuildContext context, Booking booking) async {
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Cancel this booking?'),
        content: Text(
          'Your stay at ${booking.hotelName} '
          '(${Formatters.dateRange(booking.checkIn, booking.checkOut)}) '
          'will be cancelled.',
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Keep booking'),
          ),
          TextButton(
            key: const Key('confirmCancelButton'),
            style: TextButton.styleFrom(foregroundColor: AppColors.danger),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Cancel booking'),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;

    await context.read<BookingProvider>().cancelBooking(booking.id);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('Booking cancelled')));
  }

  @override
  Widget build(BuildContext context) {
    final Booking? booking = context.watch<BookingProvider>().findById(
      bookingId,
    );

    if (booking == null) {
      return Scaffold(
        appBar: AppBar(
          leading: BackButton(onPressed: () => popOrGoHome(context)),
        ),
        body: EmptyView(
          icon: Icons.receipt_long_outlined,
          title: 'Booking not found',
          message: 'No booking with number $bookingId on this device.',
          actionLabel: 'My bookings',
          onAction: () => context.go('/bookings'),
        ),
      );
    }

    final TextTheme text = Theme.of(context).textTheme;
    final ColorScheme colors = Theme.of(context).colorScheme;
    final bool canCancel = booking.isUpcoming(DateTime.now());

    return Scaffold(
      appBar: AppBar(
        title: const Text('Booking details'),
        leading: BackButton(onPressed: () => popOrGoHome(context)),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        children: <Widget>[
          AppNetworkImage(
            url: booking.imageUrl,
            height: 180,
            width: double.infinity,
            cacheWidth: 900,
            borderRadius: BorderRadius.circular(20),
          ),
          const SizedBox(height: 16),
          Text(booking.hotelName, style: text.headlineSmall),
          const SizedBox(height: 4),
          LocationText(booking.destination),
          const SizedBox(height: 12),
          if (booking.isCancelled)
            const _StatusBanner(
              color: AppColors.danger,
              icon: Icons.cancel_outlined,
              text: 'This booking was cancelled.',
            )
          else if (canCancel)
            const _StatusBanner(
              color: AppColors.success,
              icon: Icons.verified_outlined,
              text: 'Confirmed. See you soon!',
            )
          else
            _StatusBanner(
              color: colors.onSurfaceVariant,
              icon: Icons.history_rounded,
              text: 'This stay is completed.',
            ),
          const SizedBox(height: 16),
          InfoPanel(
            child: Column(
              children: <Widget>[
                KeyValueRow(label: 'Booking number', value: booking.id),
                KeyValueRow(label: 'Room', value: booking.roomName),
                KeyValueRow(
                  label: 'Check-in',
                  value: Formatters.date(booking.checkIn),
                ),
                KeyValueRow(
                  label: 'Check-out',
                  value: Formatters.date(booking.checkOut),
                ),
                KeyValueRow(
                  label: 'Stay',
                  value: Formatters.plural(booking.nights, 'night'),
                ),
                KeyValueRow(
                  label: 'Guests',
                  value:
                      '${Formatters.plural(booking.guests, 'guest')}, '
                      '${Formatters.plural(booking.rooms, 'room')}',
                ),
                KeyValueRow(label: 'Guest name', value: booking.guestName),
                KeyValueRow(label: 'Email', value: booking.guestEmail),
                KeyValueRow(
                  label: 'Booked on',
                  value: Formatters.date(booking.createdAt),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          InfoPanel(
            child: Column(
              children: <Widget>[
                KeyValueRow(
                  label: 'Price per night',
                  value: Formatters.money(booking.pricePerNight),
                ),
                KeyValueRow(
                  label: 'Subtotal',
                  value: Formatters.money(booking.subtotal),
                ),
                KeyValueRow(
                  label: 'Taxes & fees',
                  value: Formatters.money(booking.taxes),
                ),
                const Divider(height: 20),
                KeyValueRow(
                  label: 'Total',
                  value: Formatters.money(booking.totalPrice),
                  bold: true,
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          OutlinedButton.icon(
            onPressed: () => context.push('/hotel/${booking.hotelId}'),
            icon: const Icon(Icons.hotel_rounded),
            label: const Text('View hotel'),
          ),
          if (canCancel) ...<Widget>[
            const SizedBox(height: 10),
            OutlinedButton.icon(
              key: const Key('cancelBookingButton'),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.danger,
                side: const BorderSide(color: AppColors.danger),
              ),
              onPressed: () => _cancel(context, booking),
              icon: const Icon(Icons.cancel_outlined),
              label: const Text('Cancel booking'),
            ),
          ],
        ],
      ),
    );
  }
}

class _StatusBanner extends StatelessWidget {
  const _StatusBanner({
    required this.color,
    required this.icon,
    required this.text,
  });

  final Color color;
  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: <Widget>[
          Icon(icon, color: color),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: TextStyle(color: color, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}
