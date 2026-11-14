import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../data/models/turf_model.dart';
import '../../../data/repositories/mock_turf_repository.dart';

final adminSelectedTurfProvider = StateProvider<TurfModel>((ref) {
  return MockTurfRepository.sylhetVenues.first;
});

final adminSelectedDateProvider = StateProvider<DateTime>((ref) {
  final now = DateTime.now();
  return DateTime(now.year, now.month, now.day);
});

class AdminKpiStats {
  final int todayBookings;
  final int todayRevenue;
  final int peakOccupancyPercent;
  final int activeManagers;

  const AdminKpiStats({
    required this.todayBookings,
    required this.todayRevenue,
    required this.peakOccupancyPercent,
    required this.activeManagers,
  });
}

final adminKpiProvider = Provider<AdminKpiStats>((ref) {
  return const AdminKpiStats(
    todayBookings: 14,
    todayRevenue: 18200,
    peakOccupancyPercent: 88,
    activeManagers: 4,
  );
});

