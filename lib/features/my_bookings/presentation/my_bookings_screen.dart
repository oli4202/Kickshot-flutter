import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../data/models/booking_model.dart';
import '../../../data/repositories/mock_turf_repository.dart';
import '../../../widgets/turf_pitch_visual.dart';
import '../../../widgets/turf_image_view.dart';
import '../../explore/providers/explore_providers.dart';
import '../providers/my_bookings_providers.dart';

class MyBookingsScreen extends ConsumerStatefulWidget {
  const MyBookingsScreen({super.key});

  @override
  ConsumerState<MyBookingsScreen> createState() => _MyBookingsScreenState();
}

class _MyBookingsScreenState extends ConsumerState<MyBookingsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _shareOnWhatsApp(BookingModel booking) async {
    final mapUrl =
        'https://www.google.com/maps/search/?api=1&query=${booking.latitude},${booking.longitude}';
    final message = '''
⚽ *Match Call-up: KickShot Booking*
🏟️ *Venue:* ${booking.turfName}
📍 *Address:* ${booking.turfAddress}
🗺️ *Map:* $mapUrl
📅 *Date:* ${Formatters.dateFull(booking.date)}
⏰ *Kickoff:* ${booking.timeSlot}
💰 *Your Share:* ${Formatters.currency(booking.splitPerPlayer)} (Squad of ${booking.playerCount})
🎫 *Pass ID:* #${booking.bookingId}

See you on the pitch! 🥅🔥''';

    final uri = Uri.parse('https://wa.me/?text=${Uri.encodeComponent(message)}');
    try {
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      } else {
        await launchUrl(uri);
      }
    } catch (_) {}
  }

  void _showCancelDialog(BookingModel booking) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Cancel booking?', style: TextStyle(fontWeight: FontWeight.bold)),
        content: Text(
          'Are you sure you want to cancel your slot at ${booking.turfName} on ${Formatters.dateShort(booking.date)} (${booking.timeSlot})?',
          style: const TextStyle(fontSize: 13, color: AppColors.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Keep slot', style: TextStyle(color: AppColors.textSecondary)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.slotBooked,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
            onPressed: () {
              ref.read(myBookingsProvider.notifier).cancelBooking(booking.bookingId);
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Booking has been cancelled.'),
                  backgroundColor: AppColors.primary,
                ),
              );
            },
            child: const Text('Cancel booking'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final localBookings = ref.watch(myBookingsProvider);
    final firestoreBookings = ref.watch(userBookingsStreamProvider).valueOrNull ?? [];
    final seenIds = <String>{};
    final bookings = <BookingModel>[
      for (final b in firestoreBookings)
        if (seenIds.add(b.bookingId)) b,
      for (final b in localBookings)
        if (seenIds.add(b.bookingId)) b,
    ];
    final upcomingList = bookings.where((b) => b.isUpcoming).toList();
    final pastList = bookings.where((b) => !b.isUpcoming).toList();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          'My bookings',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20, color: AppColors.textPrimary),
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(48),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            child: Container(
              height: 40,
              decoration: BoxDecoration(
                color: AppColors.background,
                borderRadius: BorderRadius.circular(12),
              ),
              child: TabBar(
                controller: _tabController,
                indicator: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(10),
                ),
                indicatorSize: TabBarIndicatorSize.tab,
                labelColor: Colors.white,
                unselectedLabelColor: AppColors.textSecondary,
                labelStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                tabs: const [
                  Tab(text: 'Upcoming'),
                  Tab(text: 'Past'),
                ],
              ),
            ),
          ),
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildBookingsList(upcomingList, isUpcoming: true),
          _buildBookingsList(pastList, isUpcoming: false),
        ],
      ),
    );
  }

  Widget _buildBookingsList(List<BookingModel> items, {required bool isUpcoming}) {
    if (items.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(18),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.calendar_month_outlined,
                  size: 44,
                  color: AppColors.textMuted,
                ),
              ),
              const SizedBox(height: 14),
              Text(
                isUpcoming ? 'No upcoming matches' : 'No past bookings',
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Browse indoor turfs in Sylhet and reserve your squad\'s next slot.',
                textAlign: TextAlign.center,
                style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
              ),
              if (isUpcoming) ...[
                const SizedBox(height: 18),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  onPressed: () => context.go('/explore'),
                  child: const Text('Find a turf'),
                ),
              ],
            ],
          ),
        ),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: items.length,
      separatorBuilder: (_, __) => const SizedBox(height: 14),
      itemBuilder: (context, index) {
        final booking = items[index];
        return _buildBookingCard(booking, isUpcoming);
      },
    );
  }

  Widget _buildBookingCard(BookingModel booking, bool isUpcoming) {
    Color statusBg;
    Color statusText;
    String statusLabel;
    if (booking.status == 'confirmed') {
      statusBg = AppColors.statusOpenBg;
      statusText = AppColors.statusOpenText;
      statusLabel = 'Confirmed';
    } else if (booking.status == 'completed') {
      statusBg = AppColors.statusBookedBg;
      statusText = AppColors.statusBookedText;
      statusLabel = 'Completed';
    } else {
      statusBg = AppColors.statusBlockedBg;
      statusText = AppColors.statusBlockedText;
      statusLabel = 'Cancelled';
    }

    final allTurfs = ref.watch(allTurfsProvider);
    final turf = allTurfs.firstWhere(
      (t) => t.id == booking.turfId,
      orElse: () => allTurfs.first,
    );

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Row with Turf Pitch Visual Thumbnail + Info + Status Pill (Phase 1 PDF Page 10)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TurfImageView(
                  path: turf.photoUrls.first,
                  width: 60,
                  height: 60,
                  fit: BoxFit.cover,
                  borderRadius: BorderRadius.circular(12),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        booking.turfName,
                        style: const TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 3),
                      Text(
                        Formatters.dateShort(booking.date),
                        style: const TextStyle(color: AppColors.textSecondary, fontSize: 12),
                      ),
                      Text(
                        booking.timeSlot,
                        style: const TextStyle(
                          color: AppColors.primary,
                          fontWeight: FontWeight.w600,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: statusBg,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    statusLabel,
                    style: TextStyle(
                      color: statusText,
                      fontWeight: FontWeight.bold,
                      fontSize: 11,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            const Divider(color: AppColors.borderLight, height: 1),
            const SizedBox(height: 10),

            // Actions Row: Cancel booking or View pass / Rebook (Phase 1 PDF Page 10)
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                if (isUpcoming && booking.status == 'confirmed')
                  TextButton(
                    onPressed: () => _showCancelDialog(booking),
                    style: TextButton.styleFrom(
                      foregroundColor: const Color(0xFFB91C1C),
                      padding: EdgeInsets.zero,
                    ),
                    child: const Text(
                      'Cancel booking',
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                    ),
                  )
                else
                  Text(
                    Formatters.currency(booking.totalCost),
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                      color: AppColors.textPrimary,
                    ),
                  ),
                Row(
                  children: [
                    if (isUpcoming) ...[
                      IconButton(
                        icon: const Icon(Icons.share_outlined, color: Color(0xFF25D366), size: 18),
                        onPressed: () => _shareOnWhatsApp(booking),
                        tooltip: 'Share WhatsApp Invite',
                      ),
                      const SizedBox(width: 4),
                    ],
                    ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                      onPressed: isUpcoming
                          ? () => context.push('/ticket/${booking.bookingId}')
                          : () => context.push('/turf/${booking.turfId}'),
                      icon: Icon(
                        isUpcoming ? Icons.qr_code_rounded : Icons.replay_rounded,
                        size: 15,
                      ),
                      label: Text(
                        isUpcoming ? 'View Pass' : 'Book Again',
                        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
