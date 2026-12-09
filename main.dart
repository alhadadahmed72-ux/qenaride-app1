import 'package:flutter/material.dart';
import 'screens/home_entry_screen.dart';
import 'services/ride_controller.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await RideController.instance.initFromStorage();
  runApp(const QenaRideApp());
}

class QenaRideApp extends StatelessWidget {
  const QenaRideApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'QenaRide',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.blueTheme,
      home: const QenaRideEntryScreen(),
    );
  }
}
