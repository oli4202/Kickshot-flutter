import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../data/models/matchmaking_model.dart';

final selectedChallengeFilterProvider = StateProvider<String>((ref) => 'All');
final selectedFormatFilterProvider = StateProvider<String>((ref) => 'All');

class MatchmakingNotifier extends StateNotifier<List<MatchmakingModel>> {
  MatchmakingNotifier()
      : super([
          MatchmakingModel(
            challengeId: 'CH-101',
            hostCaptain: 'Capt. Tanvir Rahman',
            hostTeam: 'Sylhet Titans FC',
            turfName: 'Soccer Zone Kazitula',
            turfLocation: 'Kazitula, Central Sylhet',
            date: DateTime.now().add(const Duration(days: 1)),
            timeSlot: '9:00 PM – 10:00 PM',
            format: '5v5',
            skillLevel: 'Competitive',
            requestType: 'Need Opponent Team',
            contactWhatsApp: '+8801755678901',
            entryFeeShare: 150,
            filledSpots: 5,
            totalSpots: 5,
            teamRecord: '14W - 2L',
            badgeColor: const Color(0xFF0E6838),
            isVerifiedCaptain: true,
          ),
          MatchmakingModel(
            challengeId: 'CH-102',
            hostCaptain: 'Capt. Fahim Chowdhury',
            hostTeam: 'Shahjalal Warriors',
            turfName: 'Ball Park Turf',
            turfLocation: 'Block A, Shahjalal Uposhohor',
            date: DateTime.now().add(const Duration(days: 1)),
            timeSlot: '8:00 PM – 9:00 PM',
            format: '6v6',
            skillLevel: 'Intermediate',
            requestType: 'Need 2 Extra Players',
            contactWhatsApp: '+8801733456789',
            entryFeeShare: 140,
            filledSpots: 4,
            totalSpots: 6,
            teamRecord: '8W - 4L',
            badgeColor: const Color(0xFF1E3A8A),
            isVerifiedCaptain: true,
          ),
          MatchmakingModel(
            challengeId: 'CH-103',
            hostCaptain: 'Capt. Nabil Ahmed',
            hostTeam: 'Tilagor Kings',
            turfName: 'The Goal Station',
            turfLocation: 'Mirapara, Tilagor',
            date: DateTime.now().add(const Duration(days: 2)),
            timeSlot: '10:00 PM – 11:00 PM',
            format: '5v5',
            skillLevel: 'Casual',
            requestType: 'Need Goalkeeper & 1 Player',
            contactWhatsApp: '+8801891904045',
            entryFeeShare: 100,
            filledSpots: 3,
            totalSpots: 5,
            teamRecord: '6W - 3L',
            badgeColor: const Color(0xFFB45309),
            isVerifiedCaptain: true,
          ),
          MatchmakingModel(
            challengeId: 'CH-104',
            hostCaptain: 'Capt. Rayhan Uddin',
            hostTeam: 'Surma Futsal Club',
            turfName: 'Futsal Arena Sports Center',
            turfLocation: 'Boroikandi, Dakshin Surma',
            date: DateTime.now().add(const Duration(days: 2)),
            timeSlot: '7:00 PM – 8:00 PM',
            format: '7v7',
            skillLevel: 'Competitive',
            requestType: 'Need Opponent Team',
            contactWhatsApp: '+8801711234567',
            entryFeeShare: 160,
            filledSpots: 7,
            totalSpots: 7,
            teamRecord: '19W - 5L',
            badgeColor: const Color(0xFF0F766E),
            isVerifiedCaptain: true,
          ),
          MatchmakingModel(
            challengeId: 'CH-105',
            hostCaptain: 'Capt. Zubair Hasan',
            hostTeam: 'Kumarpara Blasters',
            turfName: 'Goal Arena Indoor Turf',
            turfLocation: 'Kumarpara Main Rd',
            date: DateTime.now().add(const Duration(days: 3)),
            timeSlot: '9:30 PM – 10:30 PM',
            format: '6v6',
            skillLevel: 'Intermediate',
            requestType: 'Need Goalkeeper',
            contactWhatsApp: '+8801799887766',
            entryFeeShare: 130,
            filledSpots: 5,
            totalSpots: 6,
            teamRecord: '11W - 4L',
            badgeColor: const Color(0xFF7C2D12),
            isVerifiedCaptain: false,
          ),
          MatchmakingModel(
            challengeId: 'CH-106',
            hostCaptain: 'Capt. Asif Al-Mahmud',
            hostTeam: 'Ambarkhana Strikers',
            turfName: 'Green Field Futsal',
            turfLocation: 'Ambarkhana Point',
            date: DateTime.now().add(const Duration(days: 3)),
            timeSlot: '11:00 PM – 12:00 AM',
            format: '5v5',
            skillLevel: 'Casual',
            requestType: 'Need Opponent Team',
            contactWhatsApp: '+8801722334455',
            entryFeeShare: 120,
            filledSpots: 5,
            totalSpots: 5,
            teamRecord: '5W - 2L',
            badgeColor: const Color(0xFF4C1D95),
            isVerifiedCaptain: true,
          ),
        ]);

  void addChallenge(MatchmakingModel challenge) {
    state = [challenge, ...state];
  }
}

final matchmakingListProvider =
    StateNotifierProvider<MatchmakingNotifier, List<MatchmakingModel>>((ref) {
  return MatchmakingNotifier();
});

final filteredMatchmakingProvider = Provider<List<MatchmakingModel>>((ref) {
  final challenges = ref.watch(matchmakingListProvider);
  final typeFilter = ref.watch(selectedChallengeFilterProvider);
  final formatFilter = ref.watch(selectedFormatFilterProvider);

  return challenges.where((ch) {
    // Challenge Type Filter
    if (typeFilter == 'Opponents' && !ch.requestType.contains('Opponent')) {
      return false;
    }
    if (typeFilter == 'Goalkeeper' && !ch.requestType.contains('Goalkeeper')) {
      return false;
    }
    if (typeFilter == 'Extra Players' &&
        !ch.requestType.contains('Player') &&
        !ch.requestType.contains('Extra')) {
      return false;
    }

    // Format Filter
    if (formatFilter != 'All' && ch.format != formatFilter) {
      return false;
    }

    return true;
  }).toList();
});
