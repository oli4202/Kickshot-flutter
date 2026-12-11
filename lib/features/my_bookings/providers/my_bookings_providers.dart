import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../data/models/booking_model.dart';
import '../../../data/repositories/firestore_turf_repository.dart';
import '../../auth/providers/auth_state_provider.dart';

class MyBookingsNotifier extends StateNotifier<List<BookingModel>> {
  MyBookingsNotifier()
      : super([
          BookingModel(
            bookingId: 'ST-94821',
            turfId: 'futsal_arena_south',
            turfName: 'Futsal Arena Sports Center',
            turfAddress: 'Road No. 4, Boroikandi, Dakshin Surma',
            turfPhone: '+8801711234567',
            latitude: 24.8785,
            longitude: 91.8685,
            date: DateTime.now().add(const Duration(days: 1)),
            timeSlot: '8:00 PM – 9:00 PM',
            totalCost: 1400,
            advancePaid: 450,
            isFullPaid: false,
            paymentMethod: 'bKash',
            playerCount: 10,
            splitPerPlayer: 140,
            qrData: 'SYLHET-TURF-PASS-ST-94821-FUTSAL-ARENA',
            status: 'confirmed',
            createdAt: DateTime.now().subtract(const Duration(hours: 3)),
          ),
          BookingModel(
            bookingId: 'ST-83210',
            turfId: 'goal_indoor',
            turfName: 'Goal Indoor Sports Centre',
            turfAddress: '35/2 Kumarpara Rd, Bhatipara House',
            turfPhone: '+8801302750374',
            latitude: 24.8965,
            longitude: 91.8780,
            date: DateTime.now().subtract(const Duration(days: 4)),
            timeSlot: '7:00 PM – 8:00 PM',
            totalCost: 1400,
            advancePaid: 1400,
            isFullPaid: true,
            paymentMethod: 'Nagad',
            playerCount: 12,
            splitPerPlayer: 117,
            qrData: 'SYLHET-TURF-PASS-ST-83210-COMPLETED',
            status: 'completed',
            createdAt: DateTime.now().subtract(const Duration(days: 5)),
          ),
        ]);

  void addBooking(BookingModel booking, {String userId = 'guest_user'}) {
    state = [booking, ...state];
    final dateKey =
        '${booking.date.year}-${booking.date.month.toString().padLeft(2, '0')}-${booking.date.day.toString().padLeft(2, '0')}';
    FirestoreTurfRepository.createBookingWithLock(
      booking: booking,
      userId: userId,
      dateKey: dateKey,
    ).catchError((_) {});
  }

  void cancelBooking(String bookingId) {
    BookingModel? target;
    state = state.map((b) {
      if (b.bookingId == bookingId) {
        target = b;
        return BookingModel(
          bookingId: b.bookingId,
          turfId: b.turfId,
          turfName: b.turfName,
          turfAddress: b.turfAddress,
          turfPhone: b.turfPhone,
          latitude: b.latitude,
          longitude: b.longitude,
          date: b.date,
          timeSlot: b.timeSlot,
          totalCost: b.totalCost,
          advancePaid: b.advancePaid,
          isFullPaid: b.isFullPaid,
          paymentMethod: b.paymentMethod,
          playerCount: b.playerCount,
          splitPerPlayer: b.splitPerPlayer,
          qrData: b.qrData,
          playerName: b.playerName,
          status: 'cancelled',
          createdAt: b.createdAt,
        );
      }
      return b;
    }).toList();

    if (target != null) {
      final b = target!;
      final dateKey =
          '${b.date.year}-${b.date.month.toString().padLeft(2, '0')}-${b.date.day.toString().padLeft(2, '0')}';
      FirestoreTurfRepository.cancelBooking(
        bookingId: b.bookingId,
        turfId: b.turfId,
        dateKey: dateKey,
        timeSlot: b.timeSlot,
      ).catchError((_) {});
    }
  }
}

final userBookingsStreamProvider = StreamProvider<List<BookingModel>>((ref) {
  final user = ref.watch(authStateProvider).user;
  if (user == null) return const Stream.empty();
  return FirestoreTurfRepository.watchUserBookings(user.id);
});

final myBookingsProvider =
    StateNotifierProvider<MyBookingsNotifier, List<BookingModel>>((ref) {
  return MyBookingsNotifier();
});

