import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'event_provider.dart';
import 'checkin_provider.dart';

class DashboardState {
  final int totalCapacity;
  final int checkedIn;
  final int remaining;
  final double percentage;
  final String statusText;
  final String statusLevel; // safe, moderate, full

  DashboardState({
    required this.totalCapacity,
    required this.checkedIn,
    required this.remaining,
    required this.percentage,
    required this.statusText,
    required this.statusLevel,
  });
}

final dashboardProvider = Provider<DashboardState>((ref) {
  final event = ref.watch(eventProvider);
  final checkins = ref.watch(checkinProvider);

  if (event == null) {
    return DashboardState(
      totalCapacity: 0,
      checkedIn: 0,
      remaining: 0,
      percentage: 0.0,
      statusText: 'No Event Configured',
      statusLevel: 'safe',
    );
  }

  final capacity = event.maxCapacity;
  final checkedIn = checkins.length;
  final remaining = capacity - checkedIn;
  final percentage = capacity == 0 ? 0.0 : (checkedIn / capacity);

  String text = 'Safe';
  String level = 'safe';

  if (percentage >= 1.0) {
    text = 'Full Capacity';
    level = 'full';
  } else if (percentage >= 0.8) {
    text = 'Moderate / Filling Up';
    level = 'moderate';
  }

  return DashboardState(
    totalCapacity: capacity,
    checkedIn: checkedIn,
    remaining: remaining < 0 ? 0 : remaining,
    percentage: percentage > 1.0 ? 1.0 : percentage,
    statusText: text,
    statusLevel: level,
  );
});
