import 'package:flutter/material.dart';

/// Model representing a subject with weekend class status
class WeekendSubject {
  final int id;
  final String name;
  final String saturdayStatus;
  final String sundayStatus;

  WeekendSubject({
    required this.id,
    required this.name,
    required this.saturdayStatus,
    required this.sundayStatus,
  });

  factory WeekendSubject.fromJson(Map<String, dynamic> json) {
    return WeekendSubject(
      id: json['id'] as int,
      name: json['name'] as String,
      saturdayStatus: (json['saturday_status'] as String)
          .toLowerCase()
          .replaceAll(' ', '_'),
      sundayStatus:
          (json['sunday_status'] as String).toLowerCase().replaceAll(' ', '_'),
    );
  }

  /// Get the color for a given status
  static Color getStatusColor(String status) {
    final normalizedStatus = status.toLowerCase().replaceAll(' ', '_');
    switch (normalizedStatus) {
      case 'confirm':
        return const Color(0xFF16A34A); // Green
      case 'not_confirm':
        return const Color(0xFFF97316); // Orange
      case 'canceled':
        return const Color(0xFFEF4444); // Red
      default:
        return const Color(0xFF6B7280); // Gray (fallback)
    }
  }

  /// Get formatted status text
  static String getStatusText(String status) {
    final normalizedStatus = status.toLowerCase().replaceAll(' ', '_');
    switch (normalizedStatus) {
      case 'confirm':
        return 'Confirm';
      case 'not_confirm':
        return 'Not Confirm';
      case 'canceled':
        return 'Canceled';
      default:
        return 'Unknown';
    }
  }
}

/// Model for individual class card display
class WeekendClass {
  final int subjectId;
  final String name;
  final String status;

  WeekendClass({
    required this.subjectId,
    required this.name,
    required this.status,
  });

  /// Get the color associated with the class status
  Color getStatusColor() => WeekendSubject.getStatusColor(status);

  /// Get formatted status text for display
  String getStatusText() => WeekendSubject.getStatusText(status);

  /// Get priority for sorting (lower number = higher priority)
  int get sortPriority {
    final normalizedStatus = status.toLowerCase().replaceAll(' ', '_');
    switch (normalizedStatus) {
      case 'confirm':
        return 1; // First
      case 'not_confirm':
        return 2; // Second
      case 'canceled':
        return 3; // Third
      default:
        return 4; // Last
    }
  }
}

/// Response model for weekend classes API
class WeekendClassResponse {
  final bool success;
  final List<WeekendSubject> subjects;
  final List<WeekendClass> saturdayClasses;
  final List<WeekendClass> sundayClasses;

  WeekendClassResponse({
    required this.success,
    required this.subjects,
  })  : saturdayClasses = (subjects
            .map((s) => WeekendClass(
                  subjectId: s.id,
                  name: s.name,
                  status: s.saturdayStatus,
                ))
            .toList()
          ..sort((a, b) => a.sortPriority.compareTo(b.sortPriority))),
        sundayClasses = (subjects
            .map((s) => WeekendClass(
                  subjectId: s.id,
                  name: s.name,
                  status: s.sundayStatus,
                ))
            .toList()
          ..sort((a, b) => a.sortPriority.compareTo(b.sortPriority)));

  factory WeekendClassResponse.fromJson(Map<String, dynamic> json) {
    return WeekendClassResponse(
      success: json['success'] as bool,
      subjects: (json['subjects'] as List<dynamic>)
          .map((item) => WeekendSubject.fromJson(item as Map<String, dynamic>))
          .toList(),
    );
  }

  /// Check if there are any classes scheduled for the weekend
  bool get hasAnyClasses => subjects.isNotEmpty;

  /// Check if there are any confirmed classes in Saturday or Sunday
  bool get hasConfirmedClasses {
    return subjects.any((s) =>
        s.saturdayStatus.toLowerCase() == 'confirm' ||
        s.sundayStatus.toLowerCase() == 'confirm');
  }
}
