import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../data/models/turf_model.dart';
import '../../../widgets/turf_image_view.dart';
import '../../../widgets/turf_pitch_visual.dart';
import '../../explore/providers/explore_providers.dart';
import '../providers/booking_providers.dart';
import 'widgets/checkout_bottom_sheet.dart';
import 'widgets/slot_grid_view.dart';

class TurfDetailScreen extends ConsumerWidget {
  final String turfId;

  const TurfDetailScreen({super.key, required this.turfId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final allTurfs = ref.watch(allTurfsProvider);
    final turf = allTurfs.firstWhere(
      (t) => t.id == turfId,
      orElse: () => allTurfs.first,
    );

    final selectedSlot = ref.watch(selectedSlotProvider);
    final selectedDate = ref.watch(selectedDateProvider);
    final favorites = ref.watch(favoritesProvider);
    final isFav = favorites.contains(turf.id);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          CustomScrollView(
            slivers: [
              // Real Indoor Turf Photo Header with Back, Favorite & Share
              SliverAppBar(
                expandedHeight: 260,
                pinned: true,
                backgroundColor: AppColors.primaryHeader,
                leading: Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: CircleAvatar(
                    backgroundColor: Colors.white,
                    child: IconButton(
                      icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 16, color: AppColors.textPrimary),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ),
                ),
                actions: [
                  // Favorite Heart Action Button
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: CircleAvatar(
                      backgroundColor: Colors.white,
                      child: IconButton(
                        icon: Icon(
                          isFav ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                          size: 20,
                          color: isFav ? Colors.redAccent : AppColors.textPrimary,
                        ),
                        onPressed: () {
                          ref.read(favoritesProvider.notifier).toggleFavorite(turf.id);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                isFav
                                    ? 'Removed ${turf.name} from favorites'
                                    : 'Saved ${turf.name} to favorites ❤️',
                              ),
                              duration: const Duration(seconds: 1),
                              backgroundColor: isFav ? AppColors.textSecondary : AppColors.primary,
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                  // Share Button
                  Padding(
                    padding: const EdgeInsets.only(right: 12),
                    child: CircleAvatar(
                      backgroundColor: Colors.white,
                      child: IconButton(
                        icon: const Icon(Icons.share_rounded, size: 18, color: AppColors.textPrimary),
                        onPressed: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('Sharing ${turf.name} link!'),
                              backgroundColor: AppColors.primary,
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                ],
                flexibleSpace: FlexibleSpaceBar(
                  background: Stack(
                    fit: StackFit.expand,
                    children: [
                      TurfImageView(
                        path: turf.photoUrls.first,
                        fit: BoxFit.cover,
                        showGoal: true,
                      ),
                      DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Colors.black.withOpacity(0.55),
                              Colors.transparent,
                              Colors.black.withOpacity(0.75),
                            ],
                            stops: const [0.0, 0.45, 1.0],
                          ),
                        ),
                      ),
                      Positioned(
                        bottom: 16,
                        left: 18,
                        right: 18,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                              decoration: BoxDecoration(
                                color: AppColors.accentLime,
                                borderRadius: BorderRadius.circular(10),
                                boxShadow: [
                                  BoxShadow(color: Colors.black.withOpacity(0.25), blurRadius: 4),
                                ],
                              ),
                              child: Text(
                                turf.zone,
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                              decoration: BoxDecoration(
                                color: Colors.black.withOpacity(0.75),
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(color: Colors.white24),
                              ),
                              child: Text(
                                '${turf.rating} ★ (${turf.reviewCount} Google reviews)',
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Turf Overview & Details Body
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Row 1: Turf Title & "Open today" badge
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Text(
                              turf.name,
                              style: const TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                                color: AppColors.textPrimary,
                                letterSpacing: -0.3,
                              ),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: AppColors.statusOpenBg,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Text(
                              'Open today',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                color: AppColors.statusOpenText,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),

                      // Address with Pin
                      Row(
                        children: [
                          const Icon(Icons.location_on_outlined, size: 16, color: AppColors.textMuted),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              turf.address,
                              style: const TextStyle(
                                fontSize: 13,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),

                      // Feature Pills: 5-a-side, Floodlights, Parking
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          ...turf.formats.map((f) => _buildPill(f, Icons.sports_soccer_rounded)),
                          _buildPill('Floodlights', Icons.wb_incandescent_outlined),
                          _buildPill('Parking', Icons.local_parking_rounded),
                          if (turf.isOpen247) _buildPill('Open 24/7', Icons.all_inclusive_rounded),
                          if (turf.hasFemaleHours) _buildPinkPill('Female Friendly'),
                        ],
                      ),
                      const SizedBox(height: 18),

                      // Direct Contact & Navigation Actions
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(color: AppColors.border),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.03),
                              blurRadius: 10,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          children: [
                            _buildActionItem(
                              icon: Icons.phone_rounded,
                              label: 'Call Desk',
                              color: AppColors.primary,
                              onTap: () async {
                                final uri = Uri.parse('tel:${turf.phone}');
                                if (await canLaunchUrl(uri)) await launchUrl(uri);
                              },
                            ),
                            Container(width: 1, height: 32, color: AppColors.borderLight),
                            _buildActionItem(
                              icon: Icons.chat_rounded,
                              label: 'WhatsApp',
                              color: const Color(0xFF25D366),
                              onTap: () async {
                                final cleanPhone = turf.phone.replaceAll(RegExp(r'[^0-9]'), '');
                                final text = Uri.encodeComponent(
                                    'Hello! Checking slot availability for ${turf.name} via KickShot app.');
                                final uri = Uri.parse('https://wa.me/$cleanPhone?text=$text');
                                if (await canLaunchUrl(uri)) await launchUrl(uri);
                              },
                            ),
                            Container(width: 1, height: 32, color: AppColors.borderLight),
                            _buildActionItem(
                              icon: Icons.directions_rounded,
                              label: 'Directions',
                              color: Colors.blueAccent,
                              onTap: () async {
                                final uri = Uri.parse(
                                    'https://www.google.com/maps/dir/?api=1&destination=${turf.latitude},${turf.longitude}&travelmode=driving');
                                if (await canLaunchUrl(uri)) {
                                  await launchUrl(uri, mode: LaunchMode.externalApplication);
                                }
                              },
                            ),
                            Container(width: 1, height: 32, color: AppColors.borderLight),
                            _buildActionItem(
                              icon: Icons.map_rounded,
                              label: 'Turf Map',
                              color: AppColors.primary,
                              onTap: () => context.go('/map'),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 22),

                      // Real Indoor Turf Photo Gallery Strip
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Indoor Venue Gallery',
                            style: TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.bold,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          Text(
                            '${turf.photoUrls.length + 1} photos',
                            style: const TextStyle(fontSize: 12, color: AppColors.textMuted),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      SizedBox(
                        height: 115,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          itemCount: turf.photoUrls.length,
                          separatorBuilder: (_, __) => const SizedBox(width: 10),
                          itemBuilder: (context, index) {
                            final url = turf.photoUrls[index];
                            return GestureDetector(
                              onTap: () => _openGalleryViewer(
                                context,
                                turf.photoUrls,
                                index,
                              ),
                              child: TurfImageView(
                                path: url,
                                width: 150,
                                height: 115,
                                borderRadius: BorderRadius.circular(14),
                                fit: BoxFit.cover,
                                showGoal: true,
                              ),
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: 24),

                      // Amenities & Pitch Facilities Grid
                      const Text(
                        'Amenities & Ground Facilities',
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 10),
                      GridView.count(
                        crossAxisCount: 2,
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        crossAxisSpacing: 10,
                        mainAxisSpacing: 10,
                        childAspectRatio: 2.7,
                        children: const [
                          _AmenityTile(icon: Icons.wb_incandescent_rounded, title: 'High-Power LED', subtitle: 'Night Match Ready'),
                          _AmenityTile(icon: Icons.local_parking_rounded, title: 'Free Parking', subtitle: 'Bikes & Cars Area'),
                          _AmenityTile(icon: Icons.shower_rounded, title: 'Changing & Shower', subtitle: 'Fresh facilities'),
                          _AmenityTile(icon: Icons.sports_soccer_rounded, title: 'Bibs & Match Balls', subtitle: 'Free player kit'),
                          _AmenityTile(icon: Icons.local_cafe_rounded, title: 'Café & Drinks', subtitle: 'Energy refreshments'),
                          _AmenityTile(icon: Icons.wifi_rounded, title: 'Free High-Speed WiFi', subtitle: 'Mobile charging desk'),
                        ],
                      ),
                      const SizedBox(height: 24),

                      // Pitch Specifications Card
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(color: AppColors.border),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.02),
                              blurRadius: 8,
                            ),
                          ],
                        ),
                        child: Column(
                          children: [
                            _buildSpecRow('Pitch Dimensions', turf.dimensions),
                            const Divider(color: AppColors.borderLight, height: 18),
                            _buildSpecRow('Surface Grade', turf.turfSurface),
                            const Divider(color: AppColors.borderLight, height: 18),
                            _buildSpecRow('Day Hourly Rate', Formatters.currency(turf.dayPrice)),
                            const Divider(color: AppColors.borderLight, height: 18),
                            _buildSpecRow('Night Hourly Rate', Formatters.currency(turf.nightPrice)),
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),

                      // Community Reviews & Feedback
                      _buildReviewsSection(turf),
                      const SizedBox(height: 24),

                      // Slot Grid View (14-day date strip, duration, 3-col grid)
                      SlotGridView(
                        turf: turf,
                        onSlotSelected: (slot) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('Selected slot: ${slot.timeRangeLabel} (${Formatters.currency(slot.price)})'),
                              backgroundColor: AppColors.primary,
                              duration: const Duration(seconds: 1),
                            ),
                          );
                        },
                      ),
                      const SizedBox(height: 110), // padding for sticky bottom bar
                    ],
                  ),
                ),
              ),
            ],
          ),

          // Sticky Bottom Checkout Bar
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              decoration: BoxDecoration(
                color: Colors.white,
                border: const Border(top: BorderSide(color: AppColors.border)),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.08),
                    blurRadius: 16,
                    offset: const Offset(0, -4),
                  ),
                ],
              ),
              child: SafeArea(
                top: false,
                child: Row(
                  children: [
                    // Price on left
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text(
                          'Price',
                          style: TextStyle(
                            fontSize: 12,
                            color: AppColors.textMuted,
                          ),
                        ),
                        Text(
                          selectedSlot != null
                              ? Formatters.currency(selectedSlot.price)
                              : '৳${turf.dayPrice}/hr',
                          style: const TextStyle(
                            fontSize: 21,
                            fontWeight: FontWeight.bold,
                            color: AppColors.primary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(width: 20),

                    // Button on right (Select a slot / Proceed to Book)
                    Expanded(
                      child: SizedBox(
                        height: 52,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: selectedSlot != null
                                ? AppColors.primary
                                : AppColors.primaryDark,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                          onPressed: () {
                            if (selectedSlot == null) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('Please select an available time slot from the grid above.'),
                                  backgroundColor: AppColors.primary,
                                ),
                              );
                              return;
                            }

                            showModalBottomSheet(
                              context: context,
                              isScrollControlled: true,
                              backgroundColor: Colors.transparent,
                              builder: (ctx) => CheckoutBottomSheet(
                                turf: turf,
                                slot: selectedSlot,
                                date: selectedDate,
                              ),
                            );
                          },
                          child: Text(
                            selectedSlot != null ? 'Proceed to Book' : 'Select a slot',
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReviewsSection(TurfModel turf) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Player Reviews & Rating',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
              ),
              Row(
                children: [
                  const Icon(Icons.star_rounded, size: 18, color: Color(0xFFD97706)),
                  const SizedBox(width: 4),
                  Text(
                    '${turf.rating} / 5.0',
                    style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 14),

          // Rating breakdown mini bars
          _buildRatingBar('Pitch Grass Quality', 0.95),
          const SizedBox(height: 6),
          _buildRatingBar('Floodlight Brightness', 0.98),
          const SizedBox(height: 6),
          _buildRatingBar('Changing Facilities', 0.90),
          const SizedBox(height: 14),
          const Divider(color: AppColors.borderLight, height: 1),
          const SizedBox(height: 12),

          // Verified Player Review Card
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CircleAvatar(
                radius: 18,
                backgroundColor: AppColors.primaryLight,
                child: const Text('F', style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.primary)),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: const [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Fahim Chowdhury', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                        Text('3 days ago', style: TextStyle(color: AppColors.textMuted, fontSize: 11)),
                      ],
                    ),
                    SizedBox(height: 3),
                    Text(
                      'Best 3G pitch in Sylhet! Played a 6v6 tournament here on Friday night. The ball roll is smooth and parking was totally hassle-free.',
                      style: TextStyle(fontSize: 12, color: AppColors.textSecondary, height: 1.35),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildRatingBar(String label, double value) {
    return Row(
      children: [
        SizedBox(
          width: 130,
          child: Text(label, style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
        ),
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: value,
              minHeight: 6,
              backgroundColor: AppColors.border,
              valueColor: const AlwaysStoppedAnimation<Color>(AppColors.primary),
            ),
          ),
        ),
        const SizedBox(width: 8),
        Text('${(value * 5.0).toStringAsFixed(1)} ★', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
      ],
    );
  }

  Widget _buildPill(String label, IconData icon) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: AppColors.primary),
          const SizedBox(width: 4),
          Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPinkPill(String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: const Color(0xFFFCE7F3),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFFBCFE8)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.female_rounded, size: 14, color: AppColors.femaleFriendlyPink),
          const SizedBox(width: 4),
          Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: AppColors.femaleFriendlyPink,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionItem({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        child: Column(
          children: [
            Icon(icon, size: 22, color: color),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSpecRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 13, color: AppColors.textSecondary),
        ),
        Text(
          value,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.bold,
            color: AppColors.textPrimary,
          ),
        ),
      ],
    );
  }
}

class _AmenityTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;

  const _AmenityTile({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.surfaceLight,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.borderLight),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, size: 16, color: AppColors.primary),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  subtitle,
                  style: const TextStyle(fontSize: 9, color: AppColors.textMuted),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

void _openGalleryViewer(
    BuildContext context,
    List<String> photos,
    int initialIndex,
  ) {
    final controller = PageController(initialPage: initialIndex);
    int currentIndex = initialIndex;
    showDialog(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.92),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => Stack(
          children: [
            PageView.builder(
              controller: controller,
              itemCount: photos.length,
              onPageChanged: (idx) => setState(() => currentIndex = idx),
              itemBuilder: (_, idx) => Center(
                child: InteractiveViewer(
                  child: TurfImageView(
                    path: photos[idx],
                    width: double.infinity,
                    height: 360,
                    fit: BoxFit.contain,
                  ),
                ),
              ),
            ),
            Positioned(
              top: 44,
              left: 20,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.black54,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  '${currentIndex + 1} / ${photos.length}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
            Positioned(
              top: 38,
              right: 16,
              child: IconButton(
                icon: const Icon(Icons.close_rounded, color: Colors.white, size: 28),
                onPressed: () => Navigator.pop(ctx),
              ),
            ),
          ],
        ),
      ),
    );
}
