import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../data/models/slot_model.dart';
import '../../../data/models/turf_model.dart';
import '../../../data/repositories/mock_turf_repository.dart';
import '../../explore/providers/explore_providers.dart';

final selectedDateProvider = StateProvider<DateTime>((ref) {
  final now = DateTime.now();
  return DateTime(now.year, now.month, now.day);
});

final selectedDurationProvider = StateProvider<double>((ref) => 1.0); // 1.0, 1.5, 2.0 hrs
final selectedSlotProvider = StateProvider<SlotModel?>((ref) => null);

final squadPlayerCountProvider = StateProvider<int>((ref) => 10); // 10 to 16 players
final isAdvancePaymentProvider = StateProvider<bool>((ref) => true); // 30% advance
final selectedPaymentMethodProvider = StateProvider<String>((ref) => 'bKash');

class TurfSlotsNotifier extends StateNotifier<Map<String, List<SlotModel>>> {
  final Ref _ref;
  TurfSlotsNotifier(this._ref) : super({});

  String _getKey(String turfId, DateTime date) {
    return '${turfId}_${date.year}_${date.month}_${date.day}';
  }

  // Pure getter - NEVER mutates provider state during build!
  List<SlotModel> getSlotsForTurf(TurfModel turf, DateTime date, double duration) {
    final key = _getKey(turf.id, date);
    final baseSlots = state.containsKey(key)
        ? state[key]!
        : _createDefaultSlots(turf, date);
    return _applyDuration(baseSlots, duration);
  }

  List<SlotModel> _applyDuration(List<SlotModel> slots, double duration) {
    return slots.map((s) {
      return SlotModel(
        id: s.id,
        turfId: s.turfId,
        date: s.date,
        startHour: s.startHour,
        durationHours: duration,
        price: (s.price * duration).round(),
        isPeakNight: s.isPeakNight,
        status: s.status,
        bookedBy: s.bookedBy,
      );
    }).toList();
  }

  List<SlotModel> _createDefaultSlotsForId(String turfId, DateTime date) {
    final allTurfs = _ref.read(allTurfsProvider);
    final turf = allTurfs.firstWhere(
      (t) => t.id == turfId,
      orElse: () => MockTurfRepository.sylhetVenues.first,
    );
    return _createDefaultSlots(turf, date);
  }

  List<SlotModel> _createDefaultSlots(TurfModel turf, DateTime date) {
    final key = _getKey(turf.id, date);
    final List<SlotModel> slots = [];

    // From 6 AM (6) to 2 AM next morning (26)
    final startRange = turf.isOpen247 ? 0 : 6;
    final endRange = turf.isOpen247 ? 24 : 26; // 26 represents 2 AM

    for (int hour = startRange; hour < endRange; hour++) {
      final actual24Hour = hour % 24;
      // Peak night is defined as 4 PM (16:00) through 3 AM
      final isPeakNight = actual24Hour >= 16 || actual24Hour < 4;
      final price = isPeakNight ? turf.nightPrice : turf.dayPrice;

      // Realistic initial seed: 8 PM (20:00) and 10 PM (22:00) booked at popular turfs
      final isSeedBooked = (actual24Hour == 20 && turf.id.contains('goal')) ||
          (actual24Hour == 22 && turf.id.contains('soccer'));

      slots.add(
        SlotModel(
          id: '${key}_slot_$hour',
          turfId: turf.id,
          date: date,
          startHour: actual24Hour,
          durationHours: 1.0,
          price: price,
          isPeakNight: isPeakNight,
          status: isSeedBooked ? SlotState.booked : SlotState.available,
          bookedBy: isSeedBooked ? 'Sylhet Super Strikers' : null,
        ),
      );
    }

    return slots;
  }

  // State mutation methods - called strictly outside build() inside event handlers
  void bookSlot(String turfId, DateTime date, SlotModel slot, String bookedByName) {
    final key = _getKey(turfId, date);
    final currentSlots = state[key] ?? _createDefaultSlotsForId(turfId, date);

    final updated = currentSlots.map((s) {
      if (s.id == slot.id) {
        return s.copyWith(
          status: SlotState.booked,
          bookedBy: bookedByName,
        );
      }
      return s;
    }).toList();

    state = {...state, key: updated};
  }

  void toggleSlotOffline(String turfId, DateTime date, String slotId) {
    final key = _getKey(turfId, date);
    final currentSlots = state[key] ?? _createDefaultSlotsForId(turfId, date);

    final updated = currentSlots.map((s) {
      if (s.id == slotId) {
        final newStatus = s.status == SlotState.available
            ? SlotState.offlineBooked
            : SlotState.available;
        return s.copyWith(
          status: newStatus,
          bookedBy: newStatus == SlotState.offlineBooked ? 'Manager (Phone Booking)' : null,
        );
      }
      return s;
    }).toList();

    state = {...state, key: updated};
  }
}

final turfSlotsProvider =
    StateNotifierProvider<TurfSlotsNotifier, Map<String, List<SlotModel>>>((ref) {
  return TurfSlotsNotifier(ref);
});
