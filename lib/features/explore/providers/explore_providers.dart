import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../data/models/turf_model.dart';
import '../../../data/repositories/firestore_turf_repository.dart';
import '../../../data/repositories/mock_turf_repository.dart';

enum AppRole {
  player,
  turfOwner,
}

final userRoleProvider = StateProvider<AppRole>((ref) => AppRole.player);

final searchQueryProvider = StateProvider<String>((ref) => '');
final selectedZoneProvider = StateProvider<String>((ref) => 'All');
final selectedSportFilterProvider = StateProvider<String>((ref) => 'All'); // All, Football, Cricket, Badminton
final selectedFormatProvider = StateProvider<String?>((ref) => null);
final selectedSportProvider = StateProvider<String?>((ref) => null);
final selectedAttributesProvider = StateProvider<Set<String>>((ref) => {});
final onlyFavoritesFilterProvider = StateProvider<bool>((ref) => false);

class FavoritesNotifier extends StateNotifier<Set<String>> {
  FavoritesNotifier() : super({'goal_indoor', 'soccer_zone', 'sports_kingdom'});

  void toggleFavorite(String turfId) {
    if (state.contains(turfId)) {
      state = state.where((id) => id != turfId).toSet();
    } else {
      state = {...state, turfId};
    }
  }

  bool isFavorite(String turfId) => state.contains(turfId);
}

final favoritesProvider =
    StateNotifierProvider<FavoritesNotifier, Set<String>>((ref) {
  return FavoritesNotifier();
});

final localAddedTurfsProvider = StateProvider<List<TurfModel>>((ref) => []);

final localPlayerNotificationsProvider =
    StateProvider<List<Map<String, dynamic>>>((ref) => []);

final readPlayerNotificationIdsProvider =
    StateProvider<Set<String>>((ref) => {});

final playerNotificationsStreamProvider =
    StreamProvider<List<Map<String, dynamic>>>((ref) {
  return FirestoreTurfRepository.watchPlayerNotifications();
});

final allPlayerNotificationsProvider =
    Provider<List<Map<String, dynamic>>>((ref) {
  final localList = ref.watch(localPlayerNotificationsProvider);
  final firestoreList =
      ref.watch(playerNotificationsStreamProvider).valueOrNull ?? [];
  final seen = <String>{};
  final merged = <Map<String, dynamic>>[];

  for (final item in localList) {
    final id = (item['id'] ?? item['turfId'] ?? '').toString();
    if (id.isNotEmpty && seen.add(id)) merged.add(item);
  }
  for (final item in firestoreList) {
    final id = (item['id'] ?? item['turfId'] ?? '').toString();
    if (id.isNotEmpty && seen.add(id)) merged.add(item);
  }
  return merged;
});

final turfsStreamProvider = StreamProvider<List<TurfModel>>((ref) {
  return FirestoreTurfRepository.watchTurfs();
});

final allTurfsProvider = Provider<List<TurfModel>>((ref) {
  final localAdded = ref.watch(localAddedTurfsProvider);
  final firestoreTurfs = ref.watch(turfsStreamProvider).valueOrNull ?? [];
  final seenIds = <String>{};
  final merged = <TurfModel>[];

  for (final t in localAdded) {
    if (seenIds.add(t.id)) merged.add(t);
  }
  for (final t in firestoreTurfs) {
    if (seenIds.add(t.id)) merged.add(t);
  }
  for (final t in MockTurfRepository.sylhetVenues) {
    if (seenIds.add(t.id)) merged.add(t);
  }
  return merged;
});

final filteredTurfsProvider = Provider<List<TurfModel>>((ref) {
  final allTurfs = ref.watch(allTurfsProvider);
  final query = ref.watch(searchQueryProvider).toLowerCase().trim();
  final zone = ref.watch(selectedZoneProvider);
  final sportFilter = ref.watch(selectedSportFilterProvider);
  final format = ref.watch(selectedFormatProvider);
  final attributes = ref.watch(selectedAttributesProvider);
  final onlyFavorites = ref.watch(onlyFavoritesFilterProvider);
  final favorites = ref.watch(favoritesProvider);

  return allTurfs.where((turf) {
    // 0. Favorites filter
    if (onlyFavorites && !favorites.contains(turf.id)) {
      return false;
    }

    // 1. Text Search (name, address, zone)
    if (query.isNotEmpty) {
      final matchesName = turf.name.toLowerCase().contains(query);
      final matchesAddress = turf.address.toLowerCase().contains(query);
      final matchesZone = turf.zone.toLowerCase().contains(query);
      if (!matchesName && !matchesAddress && !matchesZone) {
        return false;
      }
    }

    // 2. Zone Filter
    if (zone != 'All') {
      if (zone.startsWith('Central') && turf.zone != 'Central') return false;
      if (zone.startsWith('East') && turf.zone != 'East') return false;
      if (zone.startsWith('North') && turf.zone != 'North') return false;
      if (zone.startsWith('West') && turf.zone != 'West') return false;
      if (zone.startsWith('South Surma') && turf.zone != 'South Surma') return false;
      if (zone.startsWith('Outer Sylhet') && turf.zone != 'Outer Sylhet') return false;
    }

    // 3. Sport Category Filter
    if (sportFilter != 'All') {
      if (!turf.sports.contains(sportFilter)) {
        return false;
      }
    }

    // 4. Pitch Format
    if (format != null && !turf.formats.contains(format)) {
      return false;
    }

    // 5. Attributes (Open 24/7, 3G / Super-C, Female-Friendly Hours)
    if (attributes.contains('Open 24/7') && !turf.isOpen247) {
      return false;
    }
    if (attributes.contains('Female-Friendly Hours') && !turf.hasFemaleHours) {
      return false;
    }
    if (attributes.contains('3G / Super-C Turf')) {
      final isAdvanced = turf.turfSurface.contains('3G') ||
          turf.turfSurface.contains('Super') ||
          turf.turfSurface.contains('FIFA');
      if (!isAdvanced) return false;
    }

    return true;
  }).toList();
});
