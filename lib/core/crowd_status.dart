import 'package:flutter/material.dart';

/// Crowd density relative to venue capacity.
enum CrowdStatus {
  safe,
  moderate,
  full,
}

extension CrowdStatusX on CrowdStatus {
  String get label => switch (this) {
        CrowdStatus.safe => 'Safe',
        CrowdStatus.moderate => 'Moderate',
        CrowdStatus.full => 'Full',
      };

  Color resolveColor(ColorScheme scheme) => switch (this) {
        CrowdStatus.safe => const Color(0xFF2E7D32),
        CrowdStatus.moderate => const Color(0xFFF9A825),
        CrowdStatus.full => const Color(0xFFC62828),
      };
}

CrowdStatus crowdStatusFor({required int checkedIn, required int capacity}) {
  if (capacity <= 0) return CrowdStatus.safe;
  if (checkedIn >= capacity) return CrowdStatus.full;
  final ratio = checkedIn / capacity;
  if (ratio >= 0.95) return CrowdStatus.full;
  if (ratio >= 0.70) return CrowdStatus.moderate;
  return CrowdStatus.safe;
}
