import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/booking.dart';
import '../providers/booking_provider.dart';
import '../utils/app_colors.dart';
import '../utils/formatters.dart';
import '../widgets/common.dart';
import '../widgets/state_views.dart';

class BookingConfirmationScreen extends StatelessWidget {
  const BookingConfirmationScreen({super.key, required this.bookingId});

  final String bookingId;

  @override
  Widget build(BuildContext context) {
    final Booking? booking = context.watch<BookingProvider>().findById(
      bookingId,
    );

    if (booking == null) {
      return Scaffold(
        appBar: AppBar(),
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

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (bool didPop, Object? _) {
        if (!didPop) context.go('/bookings');
      },
      child: Scaffold(
        appBar: AppBar(
          automaticallyImplyLeading: false,
          actions: <Widget>[
            IconButton(
              tooltip: 'Close',
              icon: const Icon(Icons.close_rounded),
              onPressed: () => context.go('/bookings'),
            ),
          ],
        ),
        body: ListView(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
          children: <Widget>[
            Center(
              child: CircleAvatar(
                radius: 44,
                backgroundColor: AppColors.success.withValues(alpha: 0.12),
                child: const Icon(
                  Icons.check,
                  size: 48,
                  color: AppColors.success,
                ),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'Booking confirmed!',
              textAlign: TextAlign.center,
              style: text.headlineSmall,
            ),
            const SizedBox(height: 8),
            Text(
              'Your stay at ${booking.hotelName} is reserved.',
              textAlign: TextAlign.center,
              style: TextStyle(color: colors.onSurfaceVariant),
            ),
            const SizedBox(height: 24),
            InfoPanel(
              child: Row(
                children: <Widget>[
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          'Booking number',
                          style: text.bodySmall?.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 2),
                        SelectableText(
                          booking.id,
                          key: const Key('bookingIdText'),
                          style: text.titleMedium?.copyWith(letterSpacing: 1),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: 'Copy booking number',
                    icon: const Icon(Icons.copy_rounded),
                    onPressed: () {
                      Clipboard.setData(ClipboardData(text: booking.id));
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Booking number copied')),
                      );
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            InfoPanel(
              child: Column(
                children: <Widget>[
                  KeyValueRow(label: 'Hotel', value: booking.hotelName),
                  KeyValueRow(label: 'Destination', value: booking.destination),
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
                    label: 'Guests',
                    value:
                        '${Formatters.plural(booking.guests, 'guest')}, '
                        '${Formatters.plural(booking.rooms, 'room')}',
                  ),
                  const Divider(height: 20),
                  KeyValueRow(
                    label: 'Total price',
                    value: Formatters.money(booking.totalPrice),
                    bold: true,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'This is a demo reservation stored on your device. '
              'No payment was made and the hotel was not contacted.',
              textAlign: TextAlign.center,
              style: text.bodySmall?.copyWith(color: colors.onSurfaceVariant),
            ),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: () => context.go('/bookings'),
              child: const Text('View my bookings'),
            ),
            const SizedBox(height: 10),
            OutlinedButton(
              onPressed: () => context.go('/home'),
              child: const Text('Back to home'),
            ),
          ],
        ),
      ),
    );
  }
}
