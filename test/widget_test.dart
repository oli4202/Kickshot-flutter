import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kickshot/data/models/booking_model.dart';
import 'package:kickshot/data/repositories/mock_turf_repository.dart';
import 'package:kickshot/features/my_bookings/providers/my_bookings_providers.dart';
import 'package:kickshot/main.dart';

void main() {
  group('MockTurfRepository Sport-Image Discipline', () {
    test('loads all 28 Sylhet venues with sport-accurate photos', () {
      final venues = MockTurfRepository.sylhetVenues;
      expect(venues.length, 28);

      for (final turf in venues) {
        expect(turf.photoUrls, isNotEmpty);
        if (turf.sports.length == 1) {
          final sport = turf.sports.first;
          for (final url in turf.photoUrls) {
            if (sport == 'Football') {
              expect(url.contains('cricket'), isFalse, reason: '${turf.name} has cricket photo');
              expect(url.contains('badminton'), isFalse, reason: '${turf.name} has badminton photo');
            } else if (sport == 'Cricket') {
              expect(url.contains('football'), isFalse, reason: '${turf.name} has football photo');
              expect(url.contains('badminton'), isFalse, reason: '${turf.name} has badminton photo');
            } else if (sport == 'Badminton') {
              expect(url.contains('football'), isFalse, reason: '${turf.name} has football photo');
              expect(url.contains('cricket'), isFalse, reason: '${turf.name} has cricket photo');
            }
          }
        }
      }
    });
  });

  group('MyBookingsNotifier', () {
    test('adds and cancels a booking cleanly', () {
      final notifier = MyBookingsNotifier();
      final initialCount = notifier.state.length;

      final booking = BookingModel(
        bookingId: 'TEST-101',
        turfId: 'goal_indoor',
        turfName: 'Goal Indoor Sports Centre',
        turfAddress: 'Kumarpara, Sylhet',
        turfPhone: '+8801700000000',
        latitude: 24.8965,
        longitude: 91.8780,
        date: DateTime(2026, 12, 10),
        timeSlot: '08:00 PM - 09:00 PM',
        totalCost: 1400,
        advancePaid: 500,
        isFullPaid: false,
        paymentMethod: 'bKash',
        playerCount: 10,
        splitPerPlayer: 140,
        qrData: 'TEST-101',
        createdAt: DateTime.now(),
      );

      notifier.addBooking(booking);
      expect(notifier.state.length, initialCount + 1);
      expect(notifier.state.first.status, 'confirmed');

      notifier.cancelBooking('TEST-101');
      final cancelled = notifier.state.firstWhere((b) => b.bookingId == 'TEST-101');
      expect(cancelled.status, 'cancelled');
    });
  });

  testWidgets('SylhetTurfApp boots cleanly', (WidgetTester tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: SylhetTurfApp(),
      ),
    );
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.byType(SylhetTurfApp), findsOneWidget);
  });
}
