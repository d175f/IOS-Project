import 'package:material_ui/material_ui.dart';

import 'utils/app_theme.dart';
import 'utils/constants.dart';

void main() {
  runApp(const TravelBookApp());
}

class TravelBookApp extends StatelessWidget {
  const TravelBookApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      home: const Scaffold(body: Center(child: Text(AppConstants.appName))),
    );
  }
}
