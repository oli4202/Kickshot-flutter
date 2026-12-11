import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import '../../core/services/firebase_service.dart';
import '../models/booking_model.dart';
import '../models/matchmaking_model.dart';
import '../models/turf_model.dart';
import 'mock_turf_repository.dart';

/// Cloud Firestore repository for Grounds, Slot Locks, and Bookings.
/// All methods safely no-op or fall back when Firebase is not yet configured.
class FirestoreTurfRepository {
  FirestoreTurfRepository._();

  static FirebaseFirestore get _db => FirebaseFirestore.instance;

  static CollectionReference<Map<String, dynamic>> get _turfsCol =>
      _db.collection('turfs');

  static CollectionReference<Map<String, dynamic>> get _bookingsCol =>
      _db.collection('bookings');

  static CollectionReference<Map<String, dynamic>> get _slotLocksCol =>
      _db.collection('slot_locks');

  static CollectionReference<Map<String, dynamic>> get _notificationsCol =>
      _db.collection('notifications');

  static CollectionReference<Map<String, dynamic>> get _playerNotificationsCol =>
      _db.collection('player_notifications');

  /// Streams new-ground announcements for Players on the Home screen.
  static Stream<List<Map<String, dynamic>>> watchPlayerNotifications() {
    if (!FirebaseService.isInitialized) {
      return Stream.value([]);
    }
    return _playerNotificationsCol
        .orderBy('createdAt', descending: true)
        .limit(20)
        .snapshots()
        .map((snap) => snap.docs
            .map((d) => {'id': d.id, ...d.data()})
            .toList())
        .handleError((_) {});
  }

  /// Streams booking notifications for the Admin Dashboard.
  static Stream<List<Map<String, dynamic>>> watchNotifications() {
    if (!FirebaseService.isInitialized) {
      return Stream.value([]);
    }
    return _notificationsCol
        .orderBy('createdAt', descending: true)
        .limit(20)
        .snapshots()
        .map((snap) => snap.docs
            .map((d) => {'id': d.id, ...d.data()})
            .toList());
  }

  /// Marks all unread notifications as read.
  static Future<void> markAllNotificationsRead() async {
    if (!FirebaseService.isInitialized) return;
    final unread = await _notificationsCol.where('isRead', isEqualTo: false).get();
    final batch = _db.batch();
    for (final doc in unread.docs) {
      batch.update(doc.reference, {'isRead': true});
    }
    await batch.commit();
  }

  /// Seeds the `turfs` collection with the 28 Sylhet venues if empty.
  static Future<void> seedTurfsIfEmpty() async {
    if (!FirebaseService.isInitialized) return;
    try {
      final snap =
          await _turfsCol.limit(1).get().timeout(const Duration(seconds: 5));
      if (snap.docs.isNotEmpty) return;

      final batch = _db.batch();
      for (final turf in MockTurfRepository.sylhetVenues) {
        batch.set(_turfsCol.doc(turf.id), _turfToMap(turf));
      }
      await batch.commit().timeout(const Duration(seconds: 5));
    } catch (e) {
      debugPrint('Firestore seed skipped (using local venue fallback): $e');
    }
  }

  /// Streams the total number of registered user accounts from Firestore.
  static Stream<int> watchRegisteredUsersCount() {
    if (!FirebaseService.isInitialized) {
      return Stream.value(1);
    }
    return _db
        .collection('users')
        .snapshots()
        .map((snap) => snap.docs.length)
        .handleError((_) {});
  }

  /// Streams all turfs from Firestore.
  static Stream<List<TurfModel>> watchTurfs() {
    if (!FirebaseService.isInitialized) {
      return Stream.value(MockTurfRepository.sylhetVenues);
    }
    return _turfsCol.snapshots().map((snap) {
      if (snap.docs.isEmpty) return MockTurfRepository.sylhetVenues;
      return snap.docs.map((d) => _turfFromMap(d.id, d.data())).toList();
    }).handleError((_) {});
  }

  /// Admin CRUD: Add or update a ground in Firestore and broadcast a
  /// player notification so players see the new venue immediately.
  static Future<void> saveTurf(TurfModel turf) async {
    if (!FirebaseService.isInitialized) return;
    try {
      final batch = _db.batch();
      batch.set(_turfsCol.doc(turf.id), _turfToMap(turf), SetOptions(merge: true));
      batch.set(
        _playerNotificationsCol.doc(turf.id),
        {
          'id': turf.id,
          'turfId': turf.id,
          'turfName': turf.name,
          'zone': turf.zone,
          'sport': turf.sports.isNotEmpty ? turf.sports.first : 'Football',
          'dayPrice': turf.dayPrice,
          'nightPrice': turf.nightPrice,
          'address': turf.address,
          'createdAt': FieldValue.serverTimestamp(),
        },
        SetOptions(merge: true),
      );
      await batch.commit().timeout(const Duration(seconds: 5));
    } catch (e) {
      debugPrint('Firestore saveTurf failed: $e');
    }
  }

  /// Admin CRUD: Delete a ground from Firestore.
  static Future<void> deleteTurf(String turfId) async {
    if (!FirebaseService.isInitialized) return;
    try {
      await _turfsCol.doc(turfId).delete().timeout(const Duration(seconds: 5));
    } catch (e) {
      debugPrint('Firestore deleteTurf failed: $e');
    }
  }

  /// Saves a squad match to Firestore `squad_matches` collection.
  static Future<void> saveSquadMatch(MatchmakingModel match) async {
    if (!FirebaseService.isInitialized) return;
    await _db.collection('squad_matches').doc(match.challengeId).set({
      'challengeId': match.challengeId,
      'hostCaptain': match.hostCaptain,
      'hostTeam': match.hostTeam,
      'turfName': match.turfName,
      'turfLocation': match.turfLocation,
      'date': Timestamp.fromDate(match.date),
      'timeSlot': match.timeSlot,
      'format': match.format,
      'skillLevel': match.skillLevel,
      'requestType': match.requestType,
      'contactWhatsApp': match.contactWhatsApp,
      'entryFeeShare': match.entryFeeShare,
      'filledSpots': match.filledSpots,
      'totalSpots': match.totalSpots,
      'createdAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  /// Streams bookings for a specific user from Firestore.
  static Stream<List<BookingModel>> watchUserBookings(String userId) {
    if (!FirebaseService.isInitialized || userId == 'guest_user') {
      return const Stream.empty();
    }
    return _bookingsCol
        .where('userId', isEqualTo: userId)
        .snapshots()
        .handleError((_) {})
        .map((snap) {
      return snap.docs.map((d) {
        final m = d.data();
        return BookingModel(
          bookingId: (m['bookingId'] as String?) ?? d.id,
          turfId: (m['turfId'] as String?) ?? '',
          turfName: (m['turfName'] as String?) ?? '',
          turfAddress: (m['turfAddress'] as String?) ?? '',
          turfPhone: (m['turfPhone'] as String?) ?? '',
          latitude: (m['latitude'] as num?)?.toDouble() ?? 24.8965,
          longitude: (m['longitude'] as num?)?.toDouble() ?? 91.8780,
          date: (m['date'] as Timestamp?)?.toDate() ?? DateTime.now(),
          timeSlot: (m['timeSlot'] as String?) ?? '',
          totalCost: (m['totalCost'] as num?)?.toInt() ?? 0,
          advancePaid: (m['advancePaid'] as num?)?.toInt() ?? 0,
          isFullPaid: (m['isFullPaid'] as bool?) ?? false,
          paymentMethod: (m['paymentMethod'] as String?) ?? 'Cash',
          playerCount: (m['playerCount'] as num?)?.toInt() ?? 10,
          splitPerPlayer: (m['splitPerPlayer'] as num?)?.toInt() ?? 0,
          qrData: (m['qrData'] as String?) ?? d.id,
          playerName: (m['playerName'] as String?) ?? '',
          status: (m['status'] as String?) ?? 'confirmed',
          createdAt: (m['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
        );
      }).toList()
        ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    });
  }

  /// Books a slot atomically using a Firestore transaction to prevent
  /// double-booking the same turf, date, and time slot.
  static Future<void> createBookingWithLock({
    required BookingModel booking,
    required String userId,
    required String dateKey,
  }) async {
    if (!FirebaseService.isInitialized) return;

    final safeSlot = booking.timeSlot.replaceAll(RegExp(r'[^a-zA-Z0-9]'), '_');
    final lockId = '${booking.turfId}_${dateKey}_$safeSlot';
    final lockRef = _slotLocksCol.doc(lockId);
    final bookingRef = _bookingsCol.doc(booking.bookingId);

    await _db.runTransaction((tx) async {
      final lockSnap = await tx.get(lockRef);
      if (lockSnap.exists && (lockSnap.data()?['isBooked'] == true)) {
        throw Exception('This time slot has already been booked.');
      }

      tx.set(lockRef, {
        'turfId': booking.turfId,
        'dateKey': dateKey,
        'timeSlot': booking.timeSlot,
        'isBooked': true,
        'bookingId': booking.bookingId,
        'bookedBy': userId,
        'updatedAt': FieldValue.serverTimestamp(),
      });

      tx.set(bookingRef, {
        'bookingId': booking.bookingId,
        'userId': userId,
        'turfId': booking.turfId,
        'turfName': booking.turfName,
        'turfAddress': booking.turfAddress,
        'turfPhone': booking.turfPhone,
        'latitude': booking.latitude,
        'longitude': booking.longitude,
        'date': Timestamp.fromDate(booking.date),
        'dateKey': dateKey,
        'timeSlot': booking.timeSlot,
        'totalCost': booking.totalCost,
        'advancePaid': booking.advancePaid,
        'isFullPaid': booking.isFullPaid,
        'paymentMethod': booking.paymentMethod,
        'playerCount': booking.playerCount,
        'splitPerPlayer': booking.splitPerPlayer,
        'qrData': booking.qrData,
        'playerName': booking.playerName,
        'status': booking.status,
        'createdAt': Timestamp.fromDate(booking.createdAt),
      });

      final notifRef = _notificationsCol.doc(booking.bookingId);
      tx.set(notifRef, {
        'turfId': booking.turfId,
        'turfName': booking.turfName,
        'timeSlot': booking.timeSlot,
        'dateKey': dateKey,
        'amount': booking.advancePaid,
        'totalCost': booking.totalCost,
        'paymentMethod': booking.paymentMethod,
        'isRead': false,
        'createdAt': FieldValue.serverTimestamp(),
      });
    });
  }

  /// Cancels a booking and releases its slot lock atomically.
  static Future<void> cancelBooking({
    required String bookingId,
    required String turfId,
    required String dateKey,
    required String timeSlot,
  }) async {
    if (!FirebaseService.isInitialized) return;

    final safeSlot = timeSlot.replaceAll(RegExp(r'[^a-zA-Z0-9]'), '_');
    final lockId = '${turfId}_${dateKey}_$safeSlot';
    final lockRef = _slotLocksCol.doc(lockId);
    final bookingRef = _bookingsCol.doc(bookingId);

    await _db.runTransaction((tx) async {
      tx.update(bookingRef, {'status': 'cancelled'});
      tx.delete(lockRef);
    });
  }

  static Map<String, dynamic> _turfToMap(TurfModel t) => {
        'name': t.name,
        'zone': t.zone,
        'address': t.address,
        'latitude': t.latitude,
        'longitude': t.longitude,
        'hours': t.hours,
        'phone': t.phone,
        'formats': t.formats,
        'sports': t.sports,
        'features': t.features,
        'dayPrice': t.dayPrice,
        'nightPrice': t.nightPrice,
        'rating': t.rating,
        'reviewCount': t.reviewCount,
        'dimensions': t.dimensions,
        'turfSurface': t.turfSurface,
        'isOpen247': t.isOpen247,
        'hasFemaleHours': t.hasFemaleHours,
        'femaleHoursDetails': t.femaleHoursDetails,
        'photoUrls': t.photoUrls,
      };

  static TurfModel _turfFromMap(String id, Map<String, dynamic> m) => TurfModel(
        id: id,
        name: (m['name'] as String?) ?? '',
        zone: (m['zone'] as String?) ?? 'Central',
        address: (m['address'] as String?) ?? '',
        latitude: (m['latitude'] as num?)?.toDouble() ?? 24.8965,
        longitude: (m['longitude'] as num?)?.toDouble() ?? 91.8780,
        hours: (m['hours'] as String?) ?? '8:00 AM – 12:00 AM',
        phone: (m['phone'] as String?) ?? '',
        formats: List<String>.from(m['formats'] ?? const ['5v5']),
        sports: List<String>.from(m['sports'] ?? const ['Football']),
        features: List<String>.from(m['features'] ?? const []),
        dayPrice: (m['dayPrice'] as num?)?.toInt() ?? 1000,
        nightPrice: (m['nightPrice'] as num?)?.toInt() ?? 1400,
        rating: (m['rating'] as num?)?.toDouble() ?? 4.5,
        reviewCount: (m['reviewCount'] as num?)?.toInt() ?? 0,
        dimensions: (m['dimensions'] as String?) ?? '100 x 60 ft',
        turfSurface: (m['turfSurface'] as String?) ?? '3G Artificial Grass',
        isOpen247: (m['isOpen247'] as bool?) ?? false,
        hasFemaleHours: (m['hasFemaleHours'] as bool?) ?? false,
        femaleHoursDetails: m['femaleHoursDetails'] as String?,
        photoUrls: List<String>.from(m['photoUrls'] ?? const []),
      );
}
