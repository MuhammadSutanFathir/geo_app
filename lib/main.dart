import 'package:flutter/material.dart';
import 'package:geo_app/data/local/local_database_service.dart';
import 'package:geo_app/data/services/location_service.dart';
import 'package:geo_app/provider/location_provider.dart';
import 'package:geo_app/ui/screen/location_history_page.dart';
import 'package:geo_app/workmanager/workmanager_service.dart';
import 'package:provider/provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final workmanagerService = WorkmanagerService();
  await workmanagerService.init();

  runApp(
    MultiProvider(
      providers: [
        Provider<LocalDatabaseService>(create: (_) => LocalDatabaseService()),

        Provider<LocationService>(create: (_) => LocationService()),

        ChangeNotifierProvider<LocationProvider>(
          create: (context) => LocationProvider(
            context.read<LocalDatabaseService>(),
            context.read<LocationService>(),
          )..loadAllLocations(),
        ),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(title: 'Flutter Demo', home: LocationHistoryPage());
  }
}
