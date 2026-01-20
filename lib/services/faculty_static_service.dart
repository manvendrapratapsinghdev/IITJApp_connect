import 'package:flutter/services.dart' show rootBundle;

import '../models/faculty_models.dart';

/// Service to load faculty data from bundled static JSON.
class FacultyStaticService {
  FacultyStaticService._();

  static final FacultyStaticService instance = FacultyStaticService._();

  FacultyData? _cache;

  Future<FacultyData> loadFacultyData() async {
    if (_cache != null) return _cache!;

    final jsonStr =
        await rootBundle.loadString('lib/static_data/faculty.json');
    _cache = FacultyData.fromJsonString(jsonStr);
    return _cache!;
  }
}
