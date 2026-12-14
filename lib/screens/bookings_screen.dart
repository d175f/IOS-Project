import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/booking.dart';
import '../providers/booking_provider.dart';
import '../widgets/booking_card.dart';
import '../widgets/state_views.dart';

class BookingsScreen extends StatelessWidget {
  const BookingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final BookingProvider provider = context.watch<BookingProvider>();
    final List<Booking> upcoming = provider.upcoming;
    final List<Booking> past = provider.past;

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('My bookings'),
          centerTitle: false,
          titleTextStyle: Theme.of(context).textTheme.headlineSmall,
          bottom: TabBar(
            tabs: <Tab>[
              Tab(text: 'Upcoming (${upcoming.length})'),
              Tab(text: 'Past (${past.length})'),
            ],
          ),
        ),
        body: TabBarView(
          children: <Widget>[
            _BookingList(
              bookings: upcoming,
              empty: EmptyView(
                icon: Icons.luggage_outlined,
                title: 'No upcoming trips',
                message: 'Find a hotel you like and make a demo booking.',
                actionLabel: 'Explore hotels',
                onAction: () => context.go('/explore'),
              ),
            ),
            _BookingList(
              bookings: past,
              empty: const EmptyView(
                icon: Icons.history_rounded,
                title: 'No past bookings',
                message: 'Completed and cancelled stays will appear here.',
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BookingList extends StatelessWidget {
  const _BookingList({required this.bookings, required this.empty});

  final List<Booking> bookings;
  final Widget empty;

  @override
  Widget build(BuildContext context) {
    if (bookings.isEmpty) return empty;
    return ListView.separated(
      padding: const EdgeInsets.all(20),
      itemCount: bookings.length,
      separatorBuilder: (_, _) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final Booking booking = bookings[index];
        return BookingCard(
          key: ValueKey<String>(booking.id),
          booking: booking,
          onTap: () => context.push('/booking/${booking.id}'),
        );
      },
    );
  }
}
