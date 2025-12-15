import 'package:flutter/material.dart';
import 'package:geo_app/data/services/location_service.dart';
import 'package:workmanager/workmanager.dart';
import 'package:geo_app/data/local/local_database_service.dart';

class MyWorkmanager {
  static const String periodicTaskName = "periodicLocationTask";
  static const String periodicUniqueName = "periodicLocationTaskUnique";
}

@pragma('vm:entry-point')
void callbackDispatcher() {
  Workmanager().executeTask((task, inputData) async {
    try {
      if (task == MyWorkmanager.periodicTaskName ||
          task == Workmanager.iOSBackgroundTask) {
        debugPrint("✅ Background task started: $task");

        final locationService = LocationService();
        final databaseService = LocalDatabaseService();

        final location = await locationService.getCurrentLocationBackground();
        await databaseService.insertItem(location);

        debugPrint(
          "✅ Background location saved: "
          "lat=${location.latitude}, lng=${location.longitude}, date=${location.date}",
        );
      }
    } catch (e, st) {
      debugPrint("❌ Background task error: $e\n$st");
    }

    return Future.value(true);
  });
}

class WorkmanagerService {
  final Workmanager _workmanager;

  WorkmanagerService([Workmanager? workmanager])
    : _workmanager = workmanager ??= Workmanager();

  Future<void> init() async {
    await _workmanager.initialize(callbackDispatcher);

    await _registerPeriodicTask();
  }

  Future<void> _registerPeriodicTask() async {
    await _workmanager.registerPeriodicTask(
      MyWorkmanager.periodicUniqueName,
      MyWorkmanager.periodicTaskName,
      frequency: Duration(minutes: 15),
      initialDelay: Duration.zero,
      inputData: {"type": "periodic", "message": "Save location periodically"},
    );
  }
}
