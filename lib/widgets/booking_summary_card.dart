import 'package:flutter/material.dart';
import '../core/constants/app_colors.dart';
import 'turf_pitch_visual.dart';

class BookingSummaryCard extends StatelessWidget {
  final String groundName;
  final String dateText;
  final String timeText;
  final int totalPrice;
  final bool isTicketReceipt;

  const BookingSummaryCard({
    super.key,
    required this.groundName,
    required this.dateText,
    required this.timeText,
    required this.totalPrice,
    this.isTicketReceipt = false,
  });

  @override
  Widget build(BuildContext context) {
    if (isTicketReceipt) {
      return Container(
        margin: const EdgeInsets.symmetric(horizontal: 4, vertical: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(22),
          border: const Border(
            top: BorderSide(color: AppColors.accentLime, width: 4),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.06),
              blurRadius: 18,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 24),
        child: Column(
          children: [
            _buildReceiptRow('Ground', groundName, isBold: true),
            const SizedBox(height: 14),
            _buildReceiptRow('Date', dateText, isBold: true),
            const SizedBox(height: 14),
            _buildReceiptRow('Time', timeText, isBold: true),
            const SizedBox(height: 14),
            _buildReceiptRow('Total', '৳$totalPrice', isBold: true, isPrice: true),
          ],
        ),
      );
    }

    // Mini Summary Card (Page 11)
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      padding: const EdgeInsets.all(14),
      child: Row(
        children: [
          // Turf thumbnail
          const SizedBox(
            width: 72,
            height: 72,
            child: TurfPitchVisual(
              height: 72,
              compact: true,
              borderRadius: BorderRadius.all(Radius.circular(14)),
            ),
          ),
          const SizedBox(width: 14),

          // Ground details & price
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  groundName,
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '$dateText · $timeText',
                  style: const TextStyle(
                    fontSize: 13,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  '৳$totalPrice',
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReceiptRow(String label, String value, {bool isBold = false, bool isPrice = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 15,
            color: AppColors.textSecondary,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: isPrice ? 18 : 16,
            fontWeight: isBold ? FontWeight.bold : FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
      ],
    );
  }
}

