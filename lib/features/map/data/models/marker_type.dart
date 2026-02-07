import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';

enum MarkerType {
  visited,
  request,
  custom;

  static MarkerType fromString(String value) {
    return MarkerType.values.firstWhere(
      (e) => e.name == value,
      orElse: () => MarkerType.visited,
    );
  }

  String get displayName {
    switch (this) {
      case MarkerType.visited:
        return 'Visited';
      case MarkerType.request:
        return 'Want to Visit';
      case MarkerType.custom:
        return 'Custom';
    }
  }

  IconData get icon {
    switch (this) {
      case MarkerType.visited:
        return Icons.check_circle;
      case MarkerType.request:
        return Icons.bookmark;
      case MarkerType.custom:
        return Icons.place;
    }
  }

  Color get color {
    switch (this) {
      case MarkerType.visited:
        return AppColors.markerVisited;
      case MarkerType.request:
        return AppColors.markerRequest;
      case MarkerType.custom:
        return AppColors.markerCustom;
    }
  }
}
