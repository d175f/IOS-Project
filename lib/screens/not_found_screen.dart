import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../widgets/state_views.dart';

class NotFoundScreen extends StatelessWidget {
  const NotFoundScreen({super.key, required this.location});

  final String location;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(),
      body: EmptyView(
        icon: Icons.explore_off_rounded,
        title: 'Page not found',
        message: 'Nothing lives at "$location".',
        actionLabel: 'Go to Home',
        onAction: () => context.go('/home'),
      ),
    );
  }
}
