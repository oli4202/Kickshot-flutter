import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/routes/app_routes.dart';
import '../../providers/booking_provider.dart';
import '../../providers/ground_provider.dart';
import '../../widgets/booking_summary_card.dart';
import '../../widgets/custom_button.dart';
import 'player_main_screen.dart';

class BookingConfirmedScreen extends StatelessWidget {
  const BookingConfirmedScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final groundProvider = Provider.of<GroundProvider>(context);
    final bookingProvider = Provider.of<BookingProvider>(context);

    final ground = groundProvider.selectedGround;
    final selectedDate = bookingProvider.selectedDate;
    final slot = bookingProvider.selectedSlot;

    final dateStr = DateFormat('EEE, d MMM yyyy').format(selectedDate);
    final timeStr = slot != null ? '${slot.timeLabel} - 8 PM' : '7 PM - 8 PM';

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        Navigator.pushReplacementNamed(context, AppRoutes.playerMain);
      },
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
            child: Column(
              children: [
                const Spacer(flex: 2),

                // Success Checkmark Circle
                Container(
                  width: 80,
                  height: 80,
                  decoration: const BoxDecoration(
                    color: AppColors.primary,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: Color(0x330E6838),
                        blurRadius: 18,
                        offset: Offset(0, 8),
                      ),
                    ],
                  ),
                  child: const Center(
                    child: Icon(
                      Icons.check_rounded,
                      color: Colors.white,
                      size: 44,
                    ),
                  ),
                ),
                const SizedBox(height: 24),

                // Heading
                const Text(
                  'Booking confirmed',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                    letterSpacing: -0.4,
                  ),
                ),
                const SizedBox(height: 8),

                // Subtitle
                const Text(
                  'Your slot is reserved. Show this at the turf.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 15,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 28),

                // Ticket Receipt Card
                BookingSummaryCard(
                  groundName: ground.name,
                  dateText: dateStr,
                  timeText: timeStr,
                  totalPrice: ground.pricePerHour,
                  isTicketReceipt: true,
                ),

                const Spacer(flex: 3),

                // View my bookings button
                CustomButton(
                  text: 'View my bookings',
                  onPressed: () {
                    Navigator.pushAndRemoveUntil(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const PlayerMainScreen(initialIndex: 1),
                      ),
                      (route) => false,
                    );
                  },
                ),
                const SizedBox(height: 12),

                // Back to home button
                CustomButton(
                  text: 'Back to home',
                  variant: ButtonVariant.secondary,
                  onPressed: () {
                    Navigator.pushNamedAndRemoveUntil(
                      context,
                      AppRoutes.playerMain,
                      (route) => false,
                    );
                  },
                ),
                const SizedBox(height: 12),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
