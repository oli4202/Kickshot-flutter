import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../core/utils/formatters.dart';
import '../../../data/models/matchmaking_model.dart';
import '../../../data/repositories/mock_turf_repository.dart';
import '../providers/matchmaking_providers.dart';

class MatchmakingScreen extends ConsumerStatefulWidget {
  const MatchmakingScreen({super.key});

  @override
  ConsumerState<MatchmakingScreen> createState() => _MatchmakingScreenState();
}

class _MatchmakingScreenState extends ConsumerState<MatchmakingScreen> {
  void _openCreateChallengeSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => const _CreateChallengeBottomSheet(),
    );
  }

  Future<void> _launchWhatsApp({
    required String phone,
    required String captain,
    required String team,
    required String turf,
    required DateTime date,
    required String timeSlot,
    required String requestType,
  }) async {
    final cleanNumber = phone.replaceAll(RegExp(r'[^0-9]'), '');
    final dateStr = DateFormat('EEE, d MMM').format(date);
    final msg = Uri.encodeComponent(
      'Hi $captain! We saw your challenge for $team at $turf ($dateStr, $timeSlot) on KickShot Sylhet app. We want to accept the $requestType!',
    );
    final uri = Uri.parse('https://wa.me/$cleanNumber?text=$msg');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Contact $captain on WhatsApp: $phone')),
        );
      }
    }
  }

  Future<void> _callCaptain(String phone) async {
    final cleanNumber = phone.replaceAll(RegExp(r'[^0-9+]'), '');
    final uri = Uri.parse('tel:$cleanNumber');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    }
  }

  @override
  Widget build(BuildContext context) {
    final challenges = ref.watch(filteredMatchmakingProvider);
    final allChallenges = ref.watch(matchmakingListProvider);
    final activeFilter = ref.watch(selectedChallengeFilterProvider);
    final activeFormat = ref.watch(selectedFormatFilterProvider);

    return Scaffold(
      backgroundColor: const Color(0xFFF4F8F5), // Stadium Mint
      body: CustomScrollView(
        slivers: [
          // 1. Curved Green Header (Pitch Light Option 1)
          SliverToBoxAdapter(
            child: Container(
              padding: const EdgeInsets.only(
                left: 20,
                right: 20,
                top: 50,
                bottom: 24,
              ),
              decoration: const BoxDecoration(
                color: Color(0xFF0E6838), // Forest Green
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(32),
                  bottomRight: Radius.circular(32),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Top Pill & Post Button Row
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Flexible(
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.12),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: const Color(0xFFD4F833).withOpacity(0.3),
                            ),
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.bolt_rounded,
                                size: 14,
                                color: Color(0xFFD4F833),
                              ),
                              SizedBox(width: 4),
                              Flexible(
                                child: Text(
                                  'SYLHET COMMUNITY MATCHES',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFFD4F833),
                                    letterSpacing: 0.6,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      // Post Challenge Button
                      ElevatedButton.icon(
                        onPressed: () => _openCreateChallengeSheet(context),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFD4F833), // Neon Lime
                          foregroundColor: const Color(0xFF0E6838),
                          elevation: 0,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 8,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        icon: const Icon(Icons.add_circle, size: 18),
                        label: Text(
                          'Post Match',
                          style: GoogleFonts.outfit(
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 18),

                  // Header Title
                  Text(
                    'Squad Matchmaking',
                    style: GoogleFonts.outfit(
                      fontSize: 28,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                      letterSpacing: -0.5,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Challenge opponent teams, recruit free agents, or fill open squad spots across Sylhet.',
                    style: TextStyle(
                      fontSize: 13,
                      color: Color(0xFFD6F5E3),
                      height: 1.4,
                    ),
                  ),

                  const SizedBox(height: 18),

                  // Quick Stats Row
                  Row(
                    children: [
                      _buildQuickStat(
                        '${allChallenges.where((c) => c.requestType.contains('Opponent')).length}',
                        'Open Matches',
                        Icons.sports_soccer_rounded,
                      ),
                      const SizedBox(width: 8),
                      _buildQuickStat(
                        '${allChallenges.where((c) => c.requestType.contains('Goalkeeper')).length}',
                        'Need Goalkeeper',
                        Icons.sports_handball_rounded,
                      ),
                      const SizedBox(width: 8),
                      _buildQuickStat(
                        '${allChallenges.where((c) => c.requestType.contains('Player')).length}',
                        'Need Players',
                        Icons.group_add_rounded,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          // 2. Filter Bar (Type & Format)
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Challenge Type Horizontal Scroll
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        _buildFilterPill(
                          label: 'All (${allChallenges.length})',
                          isSelected: activeFilter == 'All',
                          onTap: () => ref
                              .read(selectedChallengeFilterProvider.notifier)
                              .state = 'All',
                        ),
                        const SizedBox(width: 8),
                        _buildFilterPill(
                          label: '⚔️ Need Opponents',
                          isSelected: activeFilter == 'Opponents',
                          onTap: () => ref
                              .read(selectedChallengeFilterProvider.notifier)
                              .state = 'Opponents',
                        ),
                        const SizedBox(width: 8),
                        _buildFilterPill(
                          label: '🧤 Need Goalkeepers',
                          isSelected: activeFilter == 'Goalkeeper',
                          onTap: () => ref
                              .read(selectedChallengeFilterProvider.notifier)
                              .state = 'Goalkeeper',
                        ),
                        const SizedBox(width: 8),
                        _buildFilterPill(
                          label: '👥 Fill Squad Spots',
                          isSelected: activeFilter == 'Extra Players',
                          onTap: () => ref
                              .read(selectedChallengeFilterProvider.notifier)
                              .state = 'Extra Players',
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 10),

                  // Format Selector (All, 5v5, 6v6, 7v7)
                  Row(
                    children: [
                      const Text(
                        'Format: ',
                        style: TextStyle(
                          fontSize: 12,
                          color: Color(0xFF718096),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(width: 4),
                      for (final fmt in ['All', '5v5', '6v6', '7v7']) ...[
                        GestureDetector(
                          onTap: () => ref
                              .read(selectedFormatFilterProvider.notifier)
                              .state = fmt,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            margin: const EdgeInsets.only(right: 6),
                            decoration: BoxDecoration(
                              color: activeFormat == fmt
                                  ? const Color(0xFF0E6838)
                                  : Colors.white,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: activeFormat == fmt
                                    ? const Color(0xFF0E6838)
                                    : const Color(0xFFE2EBE5),
                              ),
                            ),
                            child: Text(
                              fmt,
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: activeFormat == fmt
                                    ? FontWeight.bold
                                    : FontWeight.w500,
                                color: activeFormat == fmt
                                    ? Colors.white
                                    : const Color(0xFF4A5568),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
          ),

          // 3. Match Challenge Cards List
          challenges.isEmpty
              ? SliverToBoxAdapter(
                  child: Container(
                    margin: const EdgeInsets.all(24),
                    padding: const EdgeInsets.all(32),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: const Color(0xFFE2EBE5)),
                    ),
                    child: Column(
                      children: [
                        const Icon(
                          Icons.sports_soccer_outlined,
                          size: 48,
                          color: Color(0xFF0E6838),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'No challenges match this filter',
                          style: GoogleFonts.outfit(
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                            color: const Color(0xFF2D3748),
                          ),
                        ),
                        const SizedBox(height: 6),
                        const Text(
                          'Be the first to post a match challenge for this category!',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 13,
                            color: Color(0xFF718096),
                          ),
                        ),
                        const SizedBox(height: 16),
                        ElevatedButton.icon(
                          onPressed: () => _openCreateChallengeSheet(context),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF0E6838),
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          icon: const Icon(Icons.add, size: 16),
                          label: const Text('Post Challenge'),
                        ),
                      ],
                    ),
                  ),
                )
              : SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, index) {
                        final ch = challenges[index];
                        return _buildChallengeCard(ch);
                      },
                      childCount: challenges.length,
                    ),
                  ),
                ),

          const SliverToBoxAdapter(
            child: SizedBox(height: 90),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickStat(String count, String label, IconData icon) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.1),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: Colors.white.withOpacity(0.12)),
        ),
        child: Row(
          children: [
            Icon(icon, size: 15, color: const Color(0xFFD4F833)),
            const SizedBox(width: 6),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    count,
                    style: GoogleFonts.outfit(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 9.5,
                      color: Color(0xFFD6F5E3),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterPill({
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF0E6838) : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected
                ? const Color(0xFF0E6838)
                : const Color(0xFFE2EBE5),
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: const Color(0xFF0E6838).withOpacity(0.2),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  ),
                ]
              : null,
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12.5,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
            color: isSelected ? Colors.white : const Color(0xFF2D3748),
          ),
        ),
      ),
    );
  }

  Widget _buildChallengeCard(MatchmakingModel ch) {
    final isOpponentRequest = ch.requestType.contains('Opponent');
    final isGoalkeeperRequest = ch.requestType.contains('Goalkeeper');
    final isCompetitive = ch.skillLevel == 'Competitive';

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: const Color(0xFFE2EBE5)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 1. Top Bar: Team Avatar + Name + Record + Skill Level
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
            child: Row(
              children: [
                // Team Crest / Club Badge
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: ch.badgeColor,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: ch.badgeColor.withOpacity(0.35),
                        blurRadius: 8,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Center(
                    child: Text(
                      ch.hostTeam.substring(0, 1),
                      style: GoogleFonts.outfit(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),

                // Team Info
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              ch.hostTeam,
                              style: GoogleFonts.outfit(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: const Color(0xFF1A202C),
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          if (ch.isVerifiedCaptain) ...[
                            const SizedBox(width: 4),
                            const Icon(
                              Icons.verified,
                              size: 14,
                              color: Color(0xFF0E6838),
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 2),
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              ch.hostCaptain,
                              style: const TextStyle(
                                fontSize: 11.5,
                                color: Color(0xFF718096),
                                fontWeight: FontWeight.w500,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 5,
                              vertical: 1.5,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF0FDF4),
                              borderRadius: BorderRadius.circular(6),
                              border: Border.all(
                                color: const Color(0xFFBBF7D0),
                              ),
                            ),
                            child: Text(
                              ch.teamRecord,
                              style: const TextStyle(
                                fontSize: 9.5,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF166534),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 6),

                // Skill Level Pill
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 7,
                    vertical: 3.5,
                  ),
                  decoration: BoxDecoration(
                    color: isCompetitive
                        ? const Color(0xFFFEF3C7)
                        : const Color(0xFFE6F4EA),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: isCompetitive
                          ? const Color(0xFFFCD34D)
                          : const Color(0xFFA7F3D0),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        isCompetitive
                            ? Icons.local_fire_department_rounded
                            : Icons.emoji_events_outlined,
                        size: 12,
                        color: isCompetitive
                            ? const Color(0xFFD97706)
                            : const Color(0xFF0E6838),
                      ),
                      const SizedBox(width: 3),
                      Text(
                        ch.skillLevel,
                        style: TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.bold,
                          color: isCompetitive
                              ? const Color(0xFFB45309)
                              : const Color(0xFF0E6838),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // 2. Challenge Type Highlight Banner
          Container(
            width: double.infinity,
            margin: const EdgeInsets.symmetric(horizontal: 16),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: isOpponentRequest
                  ? const Color(0xFFECFDF5)
                  : (isGoalkeeperRequest
                      ? const Color(0xFFEFF6FF)
                      : const Color(0xFFFFFBEB)),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: isOpponentRequest
                    ? const Color(0xFFA7F3D0)
                    : (isGoalkeeperRequest
                        ? const Color(0xFFBFDBFE)
                        : const Color(0xFFFDE68A)),
              ),
            ),
            child: Row(
              children: [
                Icon(
                  isOpponentRequest
                      ? Icons.sports_kabaddi_rounded
                      : (isGoalkeeperRequest
                          ? Icons.sports_handball_rounded
                          : Icons.person_add_alt_1_rounded),
                  size: 16,
                  color: isOpponentRequest
                      ? const Color(0xFF059669)
                      : (isGoalkeeperRequest
                          ? const Color(0xFF2563EB)
                          : const Color(0xFFD97706)),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    ch.requestType,
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      color: isOpponentRequest
                          ? const Color(0xFF065F46)
                          : (isGoalkeeperRequest
                              ? const Color(0xFF1E40AF)
                              : const Color(0xFF92400E)),
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 7,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    ch.format,
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF0E6838),
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 12),

          // 3. Match Details Box (Pitch & Schedule)
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 16),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFFF9FBFA),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: const Color(0xFFE5EBE7)),
            ),
            child: Column(
              children: [
                // Venue Row
                Row(
                  children: [
                    const Icon(
                      Icons.stadium_rounded,
                      size: 16,
                      color: Color(0xFF0E6838),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        '${ch.turfName} • ${ch.turfLocation}',
                        style: const TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF2D3748),
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),

                // Date & Time + Cost Share
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Row(
                        children: [
                          const Icon(
                            Icons.calendar_today_rounded,
                            size: 14,
                            color: Color(0xFF718096),
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              '${DateFormat('EEE, d MMM').format(ch.date)} · ${ch.timeSlot}',
                              style: const TextStyle(
                                fontSize: 12,
                                color: Color(0xFF4A5568),
                                fontWeight: FontWeight.w600,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFD4F833).withOpacity(0.3),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: const Color(0xFFD4F833),
                        ),
                      ),
                      child: Text(
                        '${Formatters.currency(ch.entryFeeShare)} / player',
                        style: const TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF0E6838),
                        ),
                      ),
                    ),
                  ],
                ),

                // Squad Spot Indicator for player recruitments
                if (!isOpponentRequest) ...[
                  const SizedBox(height: 10),
                  const Divider(height: 1, color: Color(0xFFE2EBE5)),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Flexible(
                        child: Wrap(
                          spacing: 4,
                          runSpacing: 4,
                          children: [
                            for (int i = 0; i < (ch.totalSpots > 8 ? 8 : ch.totalSpots); i++)
                              Container(
                                width: 13,
                                height: 13,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: i < ch.filledSpots
                                      ? const Color(0xFF0E6838)
                                      : Colors.transparent,
                                  border: Border.all(
                                    color: const Color(0xFF0E6838),
                                    width: 1.5,
                                  ),
                                ),
                                child: i < ch.filledSpots
                                    ? const Icon(
                                        Icons.check,
                                        size: 9,
                                        color: Colors.white,
                                      )
                                    : null,
                              ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Flexible(
                        child: Text(
                          '${ch.filledSpots}/${ch.totalSpots} spots ready (${ch.totalSpots - ch.filledSpots} open)',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.right,
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF0E6838),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),

          const SizedBox(height: 14),

          // 4. Action Bar (WhatsApp + Quick Call)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: Row(
              children: [
                // Big WhatsApp Challenge Button
                Expanded(
                  child: SizedBox(
                    height: 48,
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF25D366), // Official WhatsApp Green
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      icon: const Icon(Icons.chat_rounded, size: 20),
                      label: Text(
                        isOpponentRequest
                            ? 'Challenge on WhatsApp'
                            : 'Join Squad on WhatsApp',
                        style: GoogleFonts.outfit(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      onPressed: () => _launchWhatsApp(
                        phone: ch.contactWhatsApp,
                        captain: ch.hostCaptain,
                        team: ch.hostTeam,
                        turf: ch.turfName,
                        date: ch.date,
                        timeSlot: ch.timeSlot,
                        requestType: ch.requestType,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),

                // Quick Call Button
                Container(
                  height: 48,
                  width: 48,
                  decoration: BoxDecoration(
                    color: const Color(0xFFF0FDF4),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: const Color(0xFFBBF7D0)),
                  ),
                  child: IconButton(
                    icon: const Icon(
                      Icons.call_rounded,
                      color: Color(0xFF0E6838),
                      size: 20,
                    ),
                    tooltip: 'Call Captain',
                    onPressed: () => _callCaptain(ch.contactWhatsApp),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CreateChallengeBottomSheet extends ConsumerStatefulWidget {
  const _CreateChallengeBottomSheet();

  @override
  ConsumerState<_CreateChallengeBottomSheet> createState() =>
      _CreateChallengeBottomSheetState();
}

class _CreateChallengeBottomSheetState
    extends ConsumerState<_CreateChallengeBottomSheet> {
  final _teamController = TextEditingController(text: 'Sylhet Rangers FC');
  final _captainController = TextEditingController(text: 'Capt. Imran');
  final _phoneController = TextEditingController(text: '+8801711223344');
  final _costController = TextEditingController(text: '140');

  String _format = '5v5';
  String _skill = 'Intermediate';
  String _requestType = 'Need Opponent Team';
  String _selectedTurf = MockTurfRepository.sylhetVenues.first.name;

  @override
  void dispose() {
    _teamController.dispose();
    _captainController.dispose();
    _phoneController.dispose();
    _costController.dispose();
    super.dispose();
  }

  void _postChallenge() {
    if (_teamController.text.trim().isEmpty ||
        _captainController.text.trim().isEmpty ||
        _phoneController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fill all required challenge fields')),
      );
      return;
    }

    final newChallenge = MatchmakingModel(
      challengeId: 'CH-${DateTime.now().millisecondsSinceEpoch % 10000}',
      hostCaptain: _captainController.text.trim(),
      hostTeam: _teamController.text.trim(),
      turfName: _selectedTurf,
      turfLocation: 'Sylhet',
      date: DateTime.now().add(const Duration(days: 1)),
      timeSlot: '9:00 PM – 10:00 PM',
      format: _format,
      skillLevel: _skill,
      requestType: _requestType,
      contactWhatsApp: _phoneController.text.trim(),
      entryFeeShare: int.tryParse(_costController.text.trim()) ?? 150,
      filledSpots: _requestType.contains('Goalkeeper') ? 4 : 5,
      totalSpots: _format == '7v7' ? 7 : (_format == '6v6' ? 6 : 5),
      teamRecord: 'New Team',
      badgeColor: const Color(0xFF0E6838),
      isVerifiedCaptain: true,
    );

    ref.read(matchmakingListProvider.notifier).addChallenge(newChallenge);
    Navigator.pop(context);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Match challenge for ${_teamController.text} posted live!'),
        backgroundColor: const Color(0xFF0E6838),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
        top: 16,
        left: 20,
        right: 20,
      ),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(28),
          topRight: Radius.circular(28),
        ),
      ),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            // Drag Handle
            Center(
              child: Container(
                width: 44,
                height: 4,
                decoration: BoxDecoration(
                  color: const Color(0xFFCBD5E1),
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Modal Title
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Post Match Challenge',
                      style: GoogleFonts.outfit(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: const Color(0xFF1E293B),
                      ),
                    ),
                    const SizedBox(height: 2),
                    const Text(
                      'Broadcast your squad fixture to all Sylhet players',
                      style: TextStyle(fontSize: 12, color: Color(0xFF64748B)),
                    ),
                  ],
                ),
                IconButton(
                  icon: const Icon(Icons.close_rounded),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),

            const SizedBox(height: 16),

            // Challenge Type Selector Chips
            const Text(
              'Challenge Objective',
              style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _buildTypeChip('Need Opponent Team'),
                _buildTypeChip('Need Goalkeeper'),
                _buildTypeChip('Need 2 Extra Players'),
              ],
            ),

            const SizedBox(height: 16),

            // Format & Skill Level Row
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Format',
                        style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 6),
                      DropdownButtonFormField<String>(
                        value: _format,
                        items: ['5v5', '6v6', '7v7'].map((f) {
                          return DropdownMenuItem(value: f, child: Text(f));
                        }).toList(),
                        onChanged: (val) {
                          if (val != null) setState(() => _format = val);
                        },
                        decoration: _buildInputDeco(),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Skill Level',
                        style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 6),
                      DropdownButtonFormField<String>(
                        value: _skill,
                        items: ['Casual', 'Intermediate', 'Competitive'].map((s) {
                          return DropdownMenuItem(value: s, child: Text(s));
                        }).toList(),
                        onChanged: (val) {
                          if (val != null) setState(() => _skill = val);
                        },
                        decoration: _buildInputDeco(),
                      ),
                    ],
                  ),
                ),
              ],
            ),

            const SizedBox(height: 16),

            // Team Name & Captain Name
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Your Team Name',
                        style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 6),
                      TextFormField(
                        controller: _teamController,
                        decoration: _buildInputDeco(hint: 'e.g. Titans FC'),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Captain Name',
                        style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 6),
                      TextFormField(
                        controller: _captainController,
                        decoration: _buildInputDeco(hint: 'e.g. Capt. Fahim'),
                      ),
                    ],
                  ),
                ),
              ],
            ),

            const SizedBox(height: 16),

            // Venue Selector Dropdown
            const Text(
              'Turf Venue in Sylhet',
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 6),
            DropdownButtonFormField<String>(
              value: _selectedTurf,
              isExpanded: true,
              items: MockTurfRepository.sylhetVenues.map((v) {
                return DropdownMenuItem(
                  value: v.name,
                  child: Text(
                    v.name,
                    overflow: TextOverflow.ellipsis,
                  ),
                );
              }).toList(),
              onChanged: (val) {
                if (val != null) setState(() => _selectedTurf = val);
              },
              decoration: _buildInputDeco(),
            ),

            const SizedBox(height: 16),

            // WhatsApp Number & Entry Share Row
            Row(
              children: [
                Expanded(
                  flex: 3,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'WhatsApp for Match Inquiries',
                        style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 6),
                      TextFormField(
                        controller: _phoneController,
                        keyboardType: TextInputType.phone,
                        decoration: _buildInputDeco(hint: '+88017XXXXXXXX'),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: 2,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        '৳ / Player',
                        style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 6),
                      TextFormField(
                        controller: _costController,
                        keyboardType: TextInputType.number,
                        decoration: _buildInputDeco(hint: '140'),
                      ),
                    ],
                  ),
                ),
              ],
            ),

            const SizedBox(height: 24),

            // Submit Button
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton.icon(
                onPressed: _postChallenge,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF0E6838), // Forest Green
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                icon: const Icon(Icons.campaign_rounded, size: 20),
                label: Text(
                  'Broadcast Match Challenge',
                  style: GoogleFonts.outfit(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTypeChip(String label) {
    final isSelected = _requestType == label;
    return ChoiceChip(
      label: Text(label),
      selected: isSelected,
      selectedColor: const Color(0xFFD4F833),
      labelStyle: TextStyle(
        fontSize: 12,
        fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
        color: isSelected ? const Color(0xFF0E6838) : const Color(0xFF334155),
      ),
      onSelected: (val) {
        if (val) setState(() => _requestType = label);
      },
    );
  }

  InputDecoration _buildInputDeco({String? hint}) {
    return InputDecoration(
      hintText: hint,
      isDense: true,
      filled: true,
      fillColor: const Color(0xFFF8FAFC),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFF0E6838), width: 1.5),
      ),
    );
  }
}
