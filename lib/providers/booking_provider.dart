import 'package:flutter/foundation.dart';
import '../models/booking_model.dart';
import '../models/slot_model.dart';

class BookingProvider with ChangeNotifier {
  DateTime _selectedDate = DateTime(2026, 11, 13);
  SlotModel? _selectedSlot;

  final List<SlotModel> _slots = [
    SlotModel(
      id: 'slot_1',
      groundId: 'ground_1',
      date: DateTime(2026, 11, 13),
      timeLabel: '4 PM',
      status: SlotStatus.booked,
      bookedBy: 'Player X',
    ),
    SlotModel(
      id: 'slot_2',
      groundId: 'ground_1',
      date: DateTime(2026, 11, 13),
      timeLabel: '5 PM',
      status: SlotStatus.open,
    ),
    SlotModel(
      id: 'slot_3',
      groundId: 'ground_1',
      date: DateTime(2026, 11, 13),
      timeLabel: '6 PM',
      status: SlotStatus.open,
      bookedBy: 'Player A',
    ),
    SlotModel(
      id: 'slot_4',
      groundId: 'ground_1',
      date: DateTime(2026, 11, 13),
      timeLabel: '7 PM',
      status: SlotStatus.open,
    ),
    SlotModel(
      id: 'slot_5',
      groundId: 'ground_1',
      date: DateTime(2026, 11, 13),
      timeLabel: '8 PM',
      status: SlotStatus.booked,
      bookedBy: 'Player B',
    ),
    SlotModel(
      id: 'slot_6',
      groundId: 'ground_1',
      date: DateTime(2026, 11, 13),
      timeLabel: '9 PM',
      status: SlotStatus.open,
    ),
    SlotModel(
      id: 'slot_7',
      groundId: 'ground_1',
      date: DateTime(2026, 11, 13),
      timeLabel: '10 PM',
      status: SlotStatus.blocked,
      blockReason: 'Maintenance',
    ),
    SlotModel(
      id: 'slot_8',
      groundId: 'ground_1',
      date: DateTime(2026, 11, 13),
      timeLabel: '11 PM',
      status: SlotStatus.open,
    ),
    SlotModel(
      id: 'slot_9',
      groundId: 'ground_1',
      date: DateTime(2026, 11, 13),
      timeLabel: '12 AM',
      status: SlotStatus.open,
    ),
  ];

  final List<BookingModel> _bookings = [
    BookingModel(
      id: 'bk_1',
      groundId: 'ground_1',
      groundName: 'Goal Arena',
      groundLocation: 'Zindabazar, Sylhet',
      date: DateTime(2026, 11, 13),
      timeLabel: '7 PM - 8 PM',
      totalPrice: 1800,
      playerName: 'Player Name',
      playerPhone: '01711223344',
      playersCount: 10,
      status: BookingStatus.confirmed,
    ),
    BookingModel(
      id: 'bk_2',
      groundId: 'ground_2',
      groundName: 'Kick Zone',
      groundLocation: 'Amberkhana, Sylhet',
      date: DateTime(2026, 11, 15),
      timeLabel: '9 PM - 10 PM',
      totalPrice: 2200,
      playerName: 'Player Name',
      playerPhone: '01711223344',
      playersCount: 12,
      status: BookingStatus.confirmed,
    ),
    BookingModel(
      id: 'bk_3',
      groundId: 'ground_1',
      groundName: 'Goal Arena',
      groundLocation: 'Zindabazar, Sylhet',
      date: DateTime(2026, 11, 2),
      timeLabel: '6 PM - 7 PM',
      totalPrice: 1800,
      playerName: 'Player Name',
      playerPhone: '01711223344',
      playersCount: 10,
      status: BookingStatus.completed,
    ),
  ];

  BookingProvider() {
    _selectedSlot = _slots.firstWhere((s) => s.timeLabel == '7 PM', orElse: () => _slots[3]);
  }

  DateTime get selectedDate => _selectedDate;
  SlotModel? get selectedSlot => _selectedSlot;
  List<SlotModel> get slots => _slots;
  List<BookingModel> get bookings => _bookings;

  List<BookingModel> get upcomingBookings =>
      _bookings.where((b) => b.status == BookingStatus.confirmed).toList();

  List<BookingModel> get pastBookings =>
      _bookings.where((b) => b.status != BookingStatus.confirmed).toList();

  int get upcomingCount => upcomingBookings.length;
  int get playedCount => 8; // Matching Page 8 stat display

  // Admin stats
  int get bookingsTodayCount => 5; // Matching Page 9
  int get openSlotsCount => _slots.where((s) => s.isOpen).length;

  void selectDate(DateTime date) {
    _selectedDate = date;
    notifyListeners();
  }

  void selectSlot(SlotModel slot) {
    if (slot.status == SlotStatus.open) {
      _selectedSlot = slot;
      notifyListeners();
    }
  }

  BookingModel? createBooking({
    required String groundId,
    required String groundName,
    required String groundLocation,
    required DateTime date,
    required String timeLabel,
    required int totalPrice,
    required String playerName,
    required String playerPhone,
    required int playersCount,
    String? note,
  }) {
    final newBooking = BookingModel(
      id: 'bk_${DateTime.now().millisecondsSinceEpoch}',
      groundId: groundId,
      groundName: groundName,
      groundLocation: groundLocation,
      date: date,
      timeLabel: timeLabel,
      totalPrice: totalPrice,
      playerName: playerName,
      playerPhone: playerPhone,
      playersCount: playersCount,
      note: note,
      status: BookingStatus.confirmed,
    );

    _bookings.insert(0, newBooking);

    // Update slot status to booked
    if (_selectedSlot != null) {
      final index = _slots.indexWhere((s) => s.id == _selectedSlot!.id);
      if (index != -1) {
        _slots[index] = _slots[index].copyWith(
          status: SlotStatus.booked,
          bookedBy: playerName,
        );
      }
    }

    notifyListeners();
    return newBooking;
  }

  void cancelBooking(String bookingId) {
    final index = _bookings.indexWhere((b) => b.id == bookingId);
    if (index != -1) {
      _bookings[index] = _bookings[index].copyWith(status: BookingStatus.cancelled);
      notifyListeners();
    }
  }

  void blockSlot(String slotId, {String reason = 'Maintenance'}) {
    final index = _slots.indexWhere((s) => s.id == slotId);
    if (index != -1) {
      _slots[index] = _slots[index].copyWith(
        status: SlotStatus.blocked,
        blockReason: reason,
      );
      notifyListeners();
    }
  }

  void unblockSlot(String slotId) {
    final index = _slots.indexWhere((s) => s.id == slotId);
    if (index != -1) {
      _slots[index] = _slots[index].copyWith(
        status: SlotStatus.open,
        blockReason: null,
      );
      notifyListeners();
    }
  }
}
