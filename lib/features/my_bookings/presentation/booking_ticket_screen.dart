import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../data/models/booking_model.dart';
import '../../../data/models/matchmaking_model.dart';
import '../../../data/models/turf_model.dart';
import '../../../data/repositories/firestore_turf_repository.dart';
import '../../../widgets/pixel_admission_ticket.dart';
import '../../auth/providers/auth_state_provider.dart';
import '../../explore/providers/explore_providers.dart';
import '../../matchmaking/providers/matchmaking_providers.dart';
import '../providers/my_bookings_providers.dart';

class BookingTicketScreen extends ConsumerWidget {
  final String bookingId;

  const BookingTicketScreen({
    super.key,
    required this.bookingId,
  });

  Future<void> _shareOnWhatsApp(BuildContext context, BookingModel booking) async {
    final mapUrl =
        'https://www.google.com/maps/search/?api=1&query=${booking.latitude},${booking.longitude}';
    final balanceText = booking.isFullPaid
        ? 'Fully Paid Online'
        : '${Formatters.currency(booking.totalCost - booking.advancePaid)} (due at venue)';

    final message = '''
⚽ *Match Call-up: KickShot Booking*
🏟️ *Venue:* ${booking.turfName}
📍 *Address:* ${booking.turfAddress}
🗺️ *Map:* $mapUrl
📅 *Date:* ${Formatters.dateFull(booking.date)}
⏰ *Kickoff:* ${booking.timeSlot}
💰 *Your Share:* ${Formatters.currency(booking.splitPerPlayer)} (Squad of ${booking.playerCount})
💳 *Status:* ${booking.isFullPaid ? 'Paid in Full' : 'Advance Paid (Balance: $balanceText)'}
🎫 *Pass ID:* #${booking.bookingId}

See you on the pitch! 🥅🔥''';

    final uri = Uri.parse('https://wa.me/?text=${Uri.encodeComponent(message)}');
    try {
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      } else {
        await launchUrl(uri);
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Could not open WhatsApp: $e'),
            backgroundColor: AppColors.slotBooked,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final localBookings = ref.watch(myBookingsProvider);
    final firestoreBookings =
        ref.watch(userBookingsStreamProvider).valueOrNull ?? [];
    final allBookings = [...firestoreBookings, ...localBookings];
    final booking = allBookings.firstWhere(
      (b) => b.bookingId == bookingId,
      orElse: () => allBookings.isNotEmpty
          ? allBookings.first
          : BookingModel(
              bookingId: bookingId,
              turfId: 'goal_indoor',
              turfName: 'Goal Arena',
              turfAddress: 'Zindabazar, Sylhet',
              turfPhone: '+8801302750374',
              latitude: 24.8965,
              longitude: 91.8780,
              date: DateTime.now(),
              timeSlot: '7:00 PM – 8:00 PM',
              totalCost: 1800,
              advancePaid: 540,
              isFullPaid: false,
              paymentMethod: 'bKash',
              playerCount: 10,
              splitPerPlayer: 180,
              qrData: 'KICKSHOT-PASS-$bookingId',
              status: 'confirmed',
              createdAt: DateTime.now(),
            ),
    );

    final allTurfs = ref.watch(allTurfsProvider);
    TurfModel? matchedTurf;
    for (final t in allTurfs) {
      if (t.id == booking.turfId || t.name == booking.turfName) {
        matchedTurf = t;
        break;
      }
    }
    final currentUserName =
        ref.watch(authStateProvider).user?.name ?? 'KickShot Player';

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: AppColors.textPrimary),
          onPressed: () {
            if (context.canPop()) {
              context.pop();
            } else {
              context.go('/my-bookings');
            }
          },
        ),
        title: const Text(
          'Digital Match Pass',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: AppColors.textPrimary),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        child: Column(
          children: [
            // Big Green Checkmark Icon (Phase 1 PDF Page 7)
            Container(
              width: 80,
              height: 80,
              decoration: const BoxDecoration(
                color: AppColors.primary,
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.check_rounded, size: 48, color: Colors.white),
            ),
            const SizedBox(height: 16),

            // Title & Subtitle
            const Text(
              'Booking confirmed',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 4),
            const Text(
              'Your slot is reserved. Show this at the turf.',
              style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
            ),
            const SizedBox(height: 22),

            // White Card with Lime Accent Top Border (Phase 1 PDF Page 7)
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppColors.border),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 16,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              clipBehavior: Clip.antiAlias,
              child: Column(
                children: [
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        colors: [Color(0xFF0A4F2A), Color(0xFF0E6838)],
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'KICKSHOT MATCH PASS',
                          style: TextStyle(
                            color: Color(0xFFD4F833),
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 1.2,
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.16),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            booking.status.toUpperCase(),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      children: [
                  _buildDetailRow('Ground', booking.turfName),
                  const Divider(color: AppColors.borderLight, height: 24),
                  _buildDetailRow('Date', Formatters.dateFull(booking.date)),
                  const Divider(color: AppColors.borderLight, height: 24),
                  _buildDetailRow('Time', booking.timeSlot),
                  const Divider(color: AppColors.borderLight, height: 24),
                  _buildDetailRow('Squad', '${booking.playerCount} Players · ${Formatters.currency(booking.splitPerPlayer)} / each'),
                  const Divider(color: AppColors.borderLight, height: 24),
                  _buildDetailRow(
                    'Payment',
                    '${booking.paymentMethod} · ${booking.isFullPaid ? 'Full Paid' : '30% Advance'}',
                  ),
                  const Divider(color: AppColors.borderLight, height: 24),
                  _buildDetailRow(
                    'Paid At',
                    '${Formatters.dateFull(booking.createdAt)} · ${booking.createdAt.hour % 12 == 0 ? 12 : booking.createdAt.hour % 12}:${booking.createdAt.minute.toString().padLeft(2, '0')} ${booking.createdAt.hour >= 12 ? 'PM' : 'AM'}',
                  ),
                  const Divider(color: AppColors.borderLight, height: 24),
                  _buildDetailRow(
                    'Total',
                    Formatters.currency(booking.totalCost),
                    isBold: true,
                    valueColor: AppColors.primary,
                  ),
                  const SizedBox(height: 18),

                  // QR Code Section (Tap to open Retro Pixel Admission Ticket)
                  Center(
                    child: GestureDetector(
                      onTap: () => _showFullTicketDialog(
                        context,
                        booking,
                        matchedTurf,
                        currentUserName,
                      ),
                      child: Column(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: AppColors.surfaceLight,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(color: AppColors.border),
                            ),
                            child: QrImageView(
                              data: booking.qrData,
                              version: QrVersions.auto,
                              size: 150.0,
                              backgroundColor: Colors.transparent,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.primaryLight,
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: AppColors.primary.withValues(alpha: 0.25),
                              ),
                            ),
                            child: const Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.confirmation_number_rounded,
                                  size: 15,
                                  color: AppColors.primary,
                                ),
                                SizedBox(width: 6),
                                Text(
                                  'Tap QR to Open Admission Ticket',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.primary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Pass ID: #${booking.bookingId}',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textMuted,
                      letterSpacing: 1.0,
                    ),
                  ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Post to Squad Match Button
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.accentLime,
                  foregroundColor: AppColors.textPrimary,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                ),
                onPressed: () {
                  final user = ref.read(authStateProvider).user;
                  final match = MatchmakingModel(
                    challengeId: 'SM-${booking.bookingId}',
                    hostCaptain: user?.name ?? 'KickShot Player',
                    hostTeam: '${user?.name.split(' ').first ?? 'Sylhet'} Squad',
                    turfName: booking.turfName,
                    turfLocation: booking.turfAddress,
                    date: booking.date,
                    timeSlot: booking.timeSlot,
                    format: '${booking.playerCount ~/ 2}v${booking.playerCount ~/ 2}',
                    skillLevel: 'Casual',
                    requestType: 'Need Extra Players',
                    contactWhatsApp: user?.phone ?? '+8801700000000',
                    entryFeeShare: booking.splitPerPlayer,
                    filledSpots: 1,
                    totalSpots: booking.playerCount,
                  );
                  ref.read(matchmakingListProvider.notifier).addChallenge(match);
                  FirestoreTurfRepository.saveSquadMatch(match).catchError((_) {});
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Posted to Squad Match!')),
                  );
                  context.go('/matchmaking');
                },
                icon: const Icon(Icons.groups_rounded, size: 20),
                label: const Text(
                  'Find Players (Post to Squad Match)',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                ),
              ),
            ),
            const SizedBox(height: 10),

            // Share WhatsApp Squad Call-up Button
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF25D366),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                ),
                onPressed: () => _shareOnWhatsApp(context, booking),
                icon: const Icon(Icons.chat_bubble_rounded, size: 20),
                label: const Text(
                  'Share Squad Call-up on WhatsApp',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                ),
              ),
            ),
            const SizedBox(height: 12),

            // "View my bookings" Button (Phase 1 PDF Page 7)
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                ),
                onPressed: () => context.go('/my-bookings'),
                child: const Text(
                  'View my bookings',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                ),
              ),
            ),
            const SizedBox(height: 10),

            // "Back to home" Outlined Button (Phase 1 PDF Page 7)
            SizedBox(
              width: double.infinity,
              height: 50,
              child: OutlinedButton(
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.textPrimary,
                  backgroundColor: Colors.white,
                  side: const BorderSide(color: AppColors.border),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                ),
                onPressed: () => context.go('/explore'),
                child: const Text(
                  'Back to home',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                ),
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  void _showFullTicketDialog(
    BuildContext context,
    BookingModel booking,
    TurfModel? turf,
    String fallbackPlayerName,
  ) {
    bool isLandscapeRotated = false;
    showDialog(
      context: context,
      barrierColor: const Color(0xFF0A1926).withValues(alpha: 0.92),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) {
          final ticket = PixelAdmissionTicket(
            booking: booking,
            turf: turf,
            fallbackPlayerName: fallbackPlayerName,
          );

          return Dialog(
            backgroundColor: Colors.transparent,
            insetPadding: const EdgeInsets.symmetric(
              horizontal: 10,
              vertical: 16,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Top Control Bar (Rotate Fullscreen + Close)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      TextButton.icon(
                        style: TextButton.styleFrom(
                          backgroundColor: Colors.white.withValues(alpha: 0.14),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 8,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                          ),
                        ),
                        onPressed: () => setState(
                          () => isLandscapeRotated = !isLandscapeRotated,
                        ),
                        icon: Icon(
                          isLandscapeRotated
                              ? Icons.stay_current_portrait_rounded
                              : Icons.screen_rotation_rounded,
                          size: 17,
                          color: const Color(0xFFD4F833),
                        ),
                        label: Text(
                          isLandscapeRotated
                              ? 'Portrait View'
                              : 'Rotate Fullscreen',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      IconButton(
                        style: IconButton.styleFrom(
                          backgroundColor: Colors.white.withValues(alpha: 0.14),
                          foregroundColor: Colors.white,
                        ),
                        icon: const Icon(Icons.close_rounded, size: 22),
                        onPressed: () => Navigator.pop(ctx),
                      ),
                    ],
                  ),
                ),

                // Perforated Retro Pixel Admission Ticket (Pinch-to-Zoom Ready)
                Flexible(
                  child: InteractiveViewer(
                    minScale: 0.9,
                    maxScale: 3.0,
                    child: isLandscapeRotated
                        ? RotatedBox(
                            quarterTurns: 1,
                            child: ticket,
                          )
                        : ticket,
                  ),
                ),

                if (!isLandscapeRotated) ...[
                  const SizedBox(height: 12),
                  Text(
                    'Pinch to zoom • Tap "Rotate Fullscreen" for full gate view',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.72),
                      fontSize: 11.5,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildDetailRow(
    String label,
    String value, {
    bool isBold = false,
    Color? valueColor,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 14, color: AppColors.textSecondary),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: isBold ? 17 : 14,
            fontWeight: isBold ? FontWeight.bold : FontWeight.w600,
            color: valueColor ?? AppColors.textPrimary,
          ),
        ),
      ],
    );
  }
}
