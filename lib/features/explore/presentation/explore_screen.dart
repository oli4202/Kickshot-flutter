import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_colors.dart';
import '../../auth/providers/auth_state_provider.dart';
import '../providers/explore_providers.dart';
import 'widgets/turf_card.dart';
import 'widgets/zone_filter_bar.dart';

class ExploreScreen extends ConsumerStatefulWidget {
  const ExploreScreen({super.key});

  @override
  ConsumerState<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends ConsumerState<ExploreScreen> {
  final PageController _spotlightController = PageController();
  int _activeSpotlightIndex = 0;

  final List<Map<String, dynamic>> _spotlights = [
    {
      'tag': 'WEEKEND SPECIAL',
      'title': 'Night Floodlight Slots',
      'subtitle': 'Book midnight 11 PM – 2 AM slots with zero booking fee across Sylhet',
      'color': const Color(0xFF0E6838),
      'accent': const Color(0xFFD4F833),
      'icon': Icons.nightlight_round,
      'badge': '20% Off',
      'image': 'assets/images/turfs/sylhet_turf_rooftop_night.jpg',
    },
    {
      'tag': 'PREMIER ARENAS',
      'title': 'Sylhet Caged Astroturfs',
      'subtitle': 'FIFA standard shock-pad pitches & indoor arenas at Kazitula & Uposhohor',
      'color': const Color(0xFF1E3A8A),
      'accent': const Color(0xFF60A5FA),
      'icon': Icons.stadium_rounded,
      'badge': 'Top Rated',
      'image': 'assets/images/turfs/sylhet_turf_aerial_caged.jpg',
    },
    {
      'tag': 'SQUAD MATCH',
      'title': 'Looking for an Opponent Team?',
      'subtitle': 'Post a challenge on the Matchmaking board and find rivals in minutes',
      'color': const Color(0xFF1E293B),
      'accent': const Color(0xFF38BDF8),
      'icon': Icons.sports_soccer_rounded,
      'badge': 'New Challenges',
      'image': 'assets/images/turfs/local_football_turf_match.jpg',
    },
  ];

  @override
  void dispose() {
    _spotlightController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final turfs = ref.watch(filteredTurfsProvider);
    final role = ref.watch(userRoleProvider);
    final sportFilter = ref.watch(selectedSportFilterProvider);
    final onlyFavorites = ref.watch(onlyFavoritesFilterProvider);
    final favorites = ref.watch(favoritesProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        slivers: [
          // Curved Forest Green Header Banner (Phase 1 PDF Page 4)
          SliverToBoxAdapter(
            child: Container(
              padding: const EdgeInsets.fromLTRB(20, 44, 20, 24),
              decoration: const BoxDecoration(
                color: AppColors.primaryHeader,
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(30),
                  bottomRight: Radius.circular(30),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Top Row: Location & Weather Chip + Role Switcher Avatar
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      // Location & Sylhet Weather Chip
                      Flexible(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
                                decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.12),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: const Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(Icons.location_on, size: 12, color: AppColors.accentLime),
                                    SizedBox(width: 3),
                                    Text(
                                      'Sylhet, BD',
                                      style: TextStyle(
                                        fontSize: 11.5,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 5),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 5),
                                decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.08),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: const Text(
                                  '🌙 24°C',
                                  style: TextStyle(fontSize: 10.5, color: Colors.white70),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),

                      // Right Actions: Role Switcher, Notifications, Profile & Sign Out
                      Row(
                        children: [
                          GestureDetector(
                            onTap: () {
                              final newRole = role == AppRole.player
                                  ? AppRole.turfOwner
                                  : AppRole.player;
                              ref.read(userRoleProvider.notifier).state = newRole;
                              if (newRole == AppRole.turfOwner) {
                                context.push('/admin');
                              }
                            },
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
                              decoration: BoxDecoration(
                                color: role == AppRole.turfOwner
                                    ? AppColors.accentLime
                                    : const Color(0xFFCEFF27),
                                borderRadius: BorderRadius.circular(20),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.2),
                                    blurRadius: 6,
                                  ),
                                ],
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    role == AppRole.turfOwner ? Icons.admin_panel_settings : Icons.person_rounded,
                                    size: 14,
                                    color: const Color(0xFF0E6838),
                                  ),
                                  const SizedBox(width: 3),
                                  Text(
                                    role == AppRole.turfOwner ? 'Owner' : 'Player',
                                    style: const TextStyle(
                                      color: Color(0xFF0E6838),
                                      fontSize: 11,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(width: 2),
                          // Player Notification Bell (New Grounds Added)
                          Builder(
                            builder: (context) {
                              final playerNotifs =
                                  ref.watch(allPlayerNotificationsProvider);
                              final readIds =
                                  ref.watch(readPlayerNotificationIdsProvider);
                              final unreadCount = playerNotifs
                                  .where((n) =>
                                      !readIds.contains((n['id'] ?? '').toString()))
                                  .length;
                              return Stack(
                                alignment: Alignment.center,
                                children: [
                                  IconButton(
                                    icon: const Icon(
                                      Icons.notifications_none_rounded,
                                      size: 21,
                                      color: Colors.white,
                                    ),
                                    padding: EdgeInsets.zero,
                                    constraints: const BoxConstraints(
                                      minWidth: 33,
                                      minHeight: 34,
                                    ),
                                    tooltip: 'New Grounds & Alerts',
                                    onPressed: () =>
                                        _showPlayerNotificationsSheet(
                                      context,
                                      ref,
                                    ),
                                  ),
                                  if (unreadCount > 0)
                                    Positioned(
                                      right: 3,
                                      top: 4,
                                      child: Container(
                                        padding: const EdgeInsets.all(3.5),
                                        decoration: const BoxDecoration(
                                          color: Colors.redAccent,
                                          shape: BoxShape.circle,
                                        ),
                                        child: Text(
                                          '$unreadCount',
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontSize: 8.5,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ),
                                    ),
                                ],
                              );
                            },
                          ),
                          IconButton(
                            icon: const Icon(
                              Icons.account_circle_outlined,
                              size: 21,
                              color: Colors.white,
                            ),
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints(minWidth: 33, minHeight: 34),
                            tooltip: 'Profile & Settings',
                            onPressed: () => _showProfileSheet(context, ref),
                          ),
                          IconButton(
                            icon: const Icon(
                              Icons.logout_rounded,
                              size: 19,
                              color: Colors.white,
                            ),
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints(minWidth: 33, minHeight: 34),
                            tooltip: 'Sign Out',
                            onPressed: () {
                              ref.read(authStateProvider.notifier).logout();
                              context.go('/login');
                            },
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),

                  // Greeting & Title
                  Builder(
                    builder: (context) {
                      final userName = ref.watch(authStateProvider).user?.name;
                      final firstName = (userName != null && userName.isNotEmpty)
                          ? userName.split(' ').first
                          : null;
                      return Text(
                        firstName != null
                            ? 'Good evening, $firstName ⚽'
                            : 'Good evening ⚽',
                        style: const TextStyle(
                          fontSize: 14,
                          color: Colors.white70,
                          fontWeight: FontWeight.w500,
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 2),
                  const Text(
                    'Find your turf',
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                      letterSpacing: -0.5,
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Floating White Search Bar
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.08),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: TextField(
                      style: const TextStyle(color: AppColors.textPrimary, fontSize: 14),
                      onChanged: (val) {
                        ref.read(searchQueryProvider.notifier).state = val;
                      },
                      decoration: InputDecoration(
                        hintText: 'Search by turf name, road, or area...',
                        hintStyle: const TextStyle(color: AppColors.textMuted, fontSize: 14),
                        prefixIcon: const Icon(Icons.search_rounded, color: AppColors.primary, size: 22),
                        suffixIcon: ref.watch(searchQueryProvider).isNotEmpty
                            ? IconButton(
                                icon: const Icon(Icons.clear_rounded, size: 18, color: AppColors.textMuted),
                                onPressed: () {
                                  ref.read(searchQueryProvider.notifier).state = '';
                                },
                              )
                            : null,
                        border: InputBorder.none,
                        enabledBorder: InputBorder.none,
                        focusedBorder: InputBorder.none,
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Spotlight Feature Carousel Banner
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.only(top: 14),
              child: Column(
                children: [
                  SizedBox(
                    height: 130,
                    child: PageView.builder(
                      controller: _spotlightController,
                      itemCount: _spotlights.length,
                      onPageChanged: (idx) => setState(() => _activeSpotlightIndex = idx),
                      itemBuilder: (context, index) {
                        final spot = _spotlights[index];
                        final imagePath = spot['image'] as String?;
                        return Container(
                          margin: const EdgeInsets.symmetric(horizontal: 16),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(20),
                            boxShadow: [
                              BoxShadow(
                                color: (spot['color'] as Color).withOpacity(0.3),
                                blurRadius: 10,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(20),
                            child: Stack(
                              children: [
                                // Real pitch background photo
                                if (imagePath != null)
                                  Positioned.fill(
                                    child: Image.asset(
                                      imagePath,
                                      fit: BoxFit.cover,
                                    ),
                                  ),

                                // Dark Tint & Vignette Gradient
                                Positioned.fill(
                                  child: DecoratedBox(
                                    decoration: BoxDecoration(
                                      gradient: LinearGradient(
                                        colors: [
                                          (spot['color'] as Color).withOpacity(0.88),
                                          Colors.black.withOpacity(0.75),
                                        ],
                                        begin: Alignment.topLeft,
                                        end: Alignment.bottomRight,
                                      ),
                                    ),
                                  ),
                                ),

                                // Content
                                Padding(
                                  padding: const EdgeInsets.all(16),
                                  child: Row(
                                    children: [
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                          children: [
                                            Container(
                                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                              decoration: BoxDecoration(
                                                color: (spot['accent'] as Color).withOpacity(0.2),
                                                borderRadius: BorderRadius.circular(6),
                                                border: Border.all(color: (spot['accent'] as Color).withOpacity(0.6)),
                                              ),
                                              child: Text(
                                                spot['tag'] as String,
                                                style: TextStyle(
                                                  color: spot['accent'] as Color,
                                                  fontSize: 10,
                                                  fontWeight: FontWeight.bold,
                                                  letterSpacing: 0.5,
                                                ),
                                              ),
                                            ),
                                            Text(
                                              spot['title'] as String,
                                              style: const TextStyle(
                                                color: Colors.white,
                                                fontSize: 16,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                            Text(
                                              spot['subtitle'] as String,
                                              style: TextStyle(
                                                color: Colors.white.withOpacity(0.9),
                                                fontSize: 11,
                                                fontWeight: FontWeight.w500,
                                              ),
                                              maxLines: 2,
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          ],
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Container(
                                        width: 50,
                                        height: 50,
                                        decoration: BoxDecoration(
                                          color: Colors.white.withOpacity(0.2),
                                          shape: BoxShape.circle,
                                          border: Border.all(color: Colors.white.withOpacity(0.3)),
                                        ),
                                        child: Icon(spot['icon'] as IconData, color: spot['accent'] as Color, size: 26),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 8),
                  // Dots indicator
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(_spotlights.length, (i) {
                      return AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        margin: const EdgeInsets.symmetric(horizontal: 3),
                        width: _activeSpotlightIndex == i ? 18 : 6,
                        height: 5,
                        decoration: BoxDecoration(
                          color: _activeSpotlightIndex == i ? AppColors.primary : AppColors.border,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      );
                    }),
                  ),
                ],
              ),
            ),
          ),

          // Sport Category Bar (All Sports, Football, Cricket, Badminton)
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 4),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    _buildSportPill(
                      label: 'All Sports',
                      icon: Icons.sports_soccer_rounded,
                      isSelected: sportFilter == 'All',
                      onTap: () => ref.read(selectedSportFilterProvider.notifier).state = 'All',
                    ),
                    const SizedBox(width: 8),
                    _buildSportPill(
                      label: 'Football & Futsal',
                      icon: Icons.sports_soccer,
                      isSelected: sportFilter == 'Football',
                      onTap: () => ref.read(selectedSportFilterProvider.notifier).state = 'Football',
                    ),
                    const SizedBox(width: 8),
                    _buildSportPill(
                      label: 'Box Cricket',
                      icon: Icons.sports_cricket_rounded,
                      isSelected: sportFilter == 'Cricket',
                      onTap: () => ref.read(selectedSportFilterProvider.notifier).state = 'Cricket',
                    ),
                    const SizedBox(width: 8),
                    _buildSportPill(
                      label: 'Badminton',
                      icon: Icons.sports_tennis_rounded,
                      isSelected: sportFilter == 'Badminton',
                      onTap: () => ref.read(selectedSportFilterProvider.notifier).state = 'Badminton',
                    ),
                    const SizedBox(width: 8),
                    // Favorites Toggle Chip
                    GestureDetector(
                      onTap: () {
                        ref.read(onlyFavoritesFilterProvider.notifier).state = !onlyFavorites;
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        decoration: BoxDecoration(
                          color: onlyFavorites ? const Color(0xFFFEE2E2) : Colors.white,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: onlyFavorites ? Colors.redAccent : AppColors.border,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              onlyFavorites ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                              size: 14,
                              color: onlyFavorites ? Colors.redAccent : AppColors.textSecondary,
                            ),
                            const SizedBox(width: 5),
                            Text(
                              'Favorites (${favorites.length})',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: onlyFavorites ? Colors.redAccent : AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // Sylhet Zone Filter Chips (All, Central, East, North, West, South Surma)
          const SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.only(top: 8),
              child: ZoneFilterBar(),
            ),
          ),

          // Section Header: "Nearby turfs" • count
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Available Grounds',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppColors.primaryLight,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      '${turfs.length} Grounds Active',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Turf Cards List with Real Photos
          if (turfs.isEmpty)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(40),
                child: Column(
                  children: [
                    const Icon(Icons.search_off_rounded, size: 48, color: AppColors.textMuted),
                    const SizedBox(height: 12),
                    const Text(
                      'No Turfs Found',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Try clearing your search keyword or switching zone filters.',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
                    ),
                    const SizedBox(height: 14),
                    TextButton(
                      onPressed: () {
                        ref.read(searchQueryProvider.notifier).state = '';
                        ref.read(selectedZoneProvider.notifier).state = 'All';
                        ref.read(selectedSportFilterProvider.notifier).state = 'All';
                        ref.read(onlyFavoritesFilterProvider.notifier).state = false;
                      },
                      child: const Text('Reset All Filters'),
                    ),
                  ],
                ),
              ),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              sliver: SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    final turf = turfs[index];
                    return TurfCard(
                      turf: turf,
                      onTap: () => context.push('/turf/${turf.id}'),
                    );
                  },
                  childCount: turfs.length,
                ),
              ),
            ),

          const SliverToBoxAdapter(child: SizedBox(height: 30)),
        ],
      ),
    );
  }

  Widget _buildSportPill({
    required String label,
    required IconData icon,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? AppColors.primary : AppColors.border,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.03),
              blurRadius: 4,
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 14,
              color: isSelected ? Colors.white : AppColors.primary,
            ),
            const SizedBox(width: 5),
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
                color: isSelected ? Colors.white : AppColors.textPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showProfileSheet(BuildContext context, WidgetRef ref) {
    final auth = ref.read(authStateProvider);
    final user = auth.user;
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.border,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  CircleAvatar(
                    radius: 26,
                    backgroundColor: AppColors.primaryLight,
                    child: Text(
                      (user?.name.isNotEmpty == true)
                          ? user!.name[0].toUpperCase()
                          : 'G',
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          user?.name ?? 'Guest Player',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          user?.phone ?? '+880 1700 000000',
                          style: const TextStyle(
                            fontSize: 13,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppColors.primaryLight,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      user?.role == AppRole.turfOwner ? 'Owner' : 'Player',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              const Divider(),
              const SizedBox(height: 10),
              _profileInfoRow(Icons.location_on_outlined, 'Sylhet Zone', user?.sylhetZone ?? 'Zindabazar'),
              const SizedBox(height: 8),
              _profileInfoRow(Icons.sports_soccer_outlined, 'Primary Sport', user?.primarySport ?? 'Football'),
              const SizedBox(height: 8),
              _profileInfoRow(Icons.email_outlined, 'Account ID', user?.email ?? 'guest@kickshot.bd'),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () {
                    Navigator.pop(ctx);
                    ref.read(authStateProvider.notifier).logout();
                    context.go('/login');
                  },
                  icon: const Icon(Icons.logout_rounded),
                  label: const Text('Sign Out'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.redAccent,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 13),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _profileInfoRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, size: 18, color: AppColors.primary),
        const SizedBox(width: 10),
        Text(
          '$label: ',
          style: const TextStyle(
            fontSize: 13,
            color: AppColors.textSecondary,
            fontWeight: FontWeight.w500,
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(
              fontSize: 13,
              color: AppColors.textPrimary,
              fontWeight: FontWeight.w600,
            ),
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  void _showPlayerNotificationsSheet(BuildContext context, WidgetRef ref) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => Consumer(
        builder: (ctx, sheetRef, _) {
          final notifs = sheetRef.watch(allPlayerNotificationsProvider);
          final readIds = sheetRef.watch(readPlayerNotificationIdsProvider);
          return Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: AppColors.border,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Row(
                      children: [
                        Icon(
                          Icons.notifications_active_rounded,
                          color: AppColors.primary,
                          size: 20,
                        ),
                        SizedBox(width: 8),
                        Text(
                          'New Grounds & Alerts',
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ],
                    ),
                    if (notifs.isNotEmpty)
                      TextButton(
                        onPressed: () {
                          final allIds = notifs
                              .map((n) => (n['id'] ?? '').toString())
                              .where((id) => id.isNotEmpty)
                              .toSet();
                          sheetRef
                              .read(readPlayerNotificationIdsProvider.notifier)
                              .update((prev) => {...prev, ...allIds});
                        },
                        child: const Text('Mark all read'),
                      ),
                  ],
                ),
                const Divider(),
                if (notifs.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 30),
                    child: Column(
                      children: [
                        Icon(
                          Icons.stadium_outlined,
                          size: 40,
                          color: AppColors.textMuted,
                        ),
                        SizedBox(height: 10),
                        Text(
                          'No new ground alerts yet.',
                          style: TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 13.5,
                          ),
                        ),
                      ],
                    ),
                  )
                else
                  Flexible(
                    child: ListView.separated(
                      shrinkWrap: true,
                      itemCount: notifs.length,
                      separatorBuilder: (_, __) => const Divider(height: 1),
                      itemBuilder: (_, idx) {
                        final n = notifs[idx];
                        final id = (n['id'] ?? n['turfId'] ?? '').toString();
                        final turfId = (n['turfId'] ?? id).toString();
                        final isUnread = !readIds.contains(id);
                        final sport = (n['sport'] ?? 'Football').toString();
                        final sportIcon = sport == 'Cricket'
                            ? Icons.sports_cricket_rounded
                            : sport == 'Badminton'
                                ? Icons.sports_tennis_rounded
                                : Icons.sports_soccer_rounded;

                        return ListTile(
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 4,
                            vertical: 4,
                          ),
                          leading: CircleAvatar(
                            backgroundColor: isUnread
                                ? AppColors.primaryLight
                                : AppColors.surfaceLight,
                            child: Icon(
                              sportIcon,
                              color: isUnread
                                  ? AppColors.primary
                                  : AppColors.textSecondary,
                              size: 20,
                            ),
                          ),
                          title: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  'New Ground: ${n['turfName'] ?? 'Turf'}',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontWeight: isUnread
                                        ? FontWeight.bold
                                        : FontWeight.w600,
                                    fontSize: 14,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                              ),
                              if (isUnread)
                                Container(
                                  margin: const EdgeInsets.only(left: 6),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 6,
                                    vertical: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.accentLime,
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: const Text(
                                    'NEW',
                                    style: TextStyle(
                                      fontSize: 9.5,
                                      fontWeight: FontWeight.w800,
                                      color: AppColors.textPrimary,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                          subtitle: Text(
                            '${n['zone'] ?? 'Sylhet'} • $sport • From ৳${n['dayPrice'] ?? 1000}/hr',
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.textSecondary,
                            ),
                          ),
                          trailing: const Icon(
                            Icons.chevron_right_rounded,
                            color: AppColors.primary,
                          ),
                          onTap: () {
                            sheetRef
                                .read(readPlayerNotificationIdsProvider.notifier)
                                .update((prev) => {...prev, id});
                            Navigator.pop(ctx);
                            if (turfId.isNotEmpty) {
                              context.push('/turf/$turfId');
                            }
                          },
                        );
                      },
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}
