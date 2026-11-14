import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../data/models/booking_model.dart';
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
    final bookings = ref.watch(myBookingsProvider);
    final booking = bookings.firstWhere(
      (b) => b.bookingId == bookingId,
      orElse: () => bookings.isNotEmpty
          ? bookings.first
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
                border: const Border(
                  top: BorderSide(color: AppColors.accentLime, width: 4),
                  left: BorderSide(color: AppColors.border),
                  right: BorderSide(color: AppColors.border),
                  bottom: BorderSide(color: AppColors.border),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.04),
                    blurRadius: 14,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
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
                    'Total',
                    Formatters.currency(booking.totalCost),
                    isBold: true,
                    valueColor: AppColors.primary,
                  ),
                  const SizedBox(height: 18),

                  // QR Code Section
                  Center(
                    child: Container(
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
            const SizedBox(height: 20),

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
