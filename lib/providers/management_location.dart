import 'package:flutter/material.dart';
import '../data/databases/database_helper.dart';
import '../data/models/location_models.dart';

class ManagementLocationProvider extends ChangeNotifier {
  List<LocationModel> _locations = [];
  bool _isLoading = false;

  List<LocationModel> get locations => _locations;
  bool get isLoading => _isLoading;

  Future<void> fetchLocations() async {
    _isLoading = true;
    notifyListeners();

    _locations = await DatabaseHelper.instance.getLocations();

    _isLoading = false;
    notifyListeners();
  }

  Future<void> addLocation(LocationModel location) async {
    await DatabaseHelper.instance.insertLocation(location);
    await fetchLocations();
  }
}
