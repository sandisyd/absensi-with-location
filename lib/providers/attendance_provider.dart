import 'package:flutter/material.dart';
import '../data/databases/database_helper.dart';
import 'location_provider.dart';

class AttendanceProvider extends ChangeNotifier {
  bool _isLoading = false;
  String? _error;
  bool _isCheckedInToday = false;

  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get isCheckedInToday => _isCheckedInToday;

  Future<void> checkIn({
    required int locationId,
    required String name,
  }) async {
    final db = await DatabaseHelper.instance.database;
    await db.insert('attendance', {
      'name': name,
      'location_id': locationId,
      'created_at': DateTime.now().toIso8601String(),
    });
  }
}
