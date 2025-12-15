import 'package:flutter/material.dart';
import 'package:geo_app/data/local/local_database_service.dart';
import 'package:geo_app/data/model/location_history.dart';
import 'package:geo_app/data/services/location_service.dart';

class LocationProvider extends ChangeNotifier {
  final LocalDatabaseService _dbService;
  final LocationService _locationService;

  LocationProvider(this._dbService, this._locationService);

  String _message = "";
  String get message => _message;

  List<LocationHistory>? _locationList;
  List<LocationHistory>? get locationList => _locationList;

  LocationHistory? _location;
  LocationHistory? get location => _location;
  bool isLoading = false;
  Future<void> saveLocationForeground() async {
    isLoading = true;
    notifyListeners();

    try {
      final location = await _locationService.getCurrentLocationForeground();
      await _dbService.insertItem(location);
      _message = 'Lokasi berhasil disimpan';
    } catch (e) {
      _message = 'Gagal menyimpan lokasi';
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadAllLocations() async {
    try {
      _locationList = await _dbService.getAllItems();
      _location = null;
      _message = "All location history loaded";
      notifyListeners();
    } catch (e) {
      _message = "Failed to load location history";
      notifyListeners();
    }
  }
}
