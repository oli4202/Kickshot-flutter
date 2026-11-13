import 'package:flutter/material.dart';
import '../core/constants/app_colors.dart';
import '../models/slot_model.dart';
import 'striped_container.dart';

class SlotChip extends StatelessWidget {
  final SlotModel slot;
  final bool isSelected;
  final VoidCallback? onTap;

  const SlotChip({
    super.key,
    required this.slot,
    this.isSelected = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    if (slot.isBooked) {
      return StripedContainer(
        backgroundColor: const Color(0xFFF1F5F2),
        stripeColor: const Color(0xFFE2E7E4),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE5E7EB)),
        child: Container(
          height: 52,
          alignment: Alignment.center,
          child: Text(
            slot.timeLabel,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: Color(0xFF6B7280),
              decoration: TextDecoration.lineThrough,
              decorationThickness: 2,
            ),
          ),
        ),
      );
    }

    if (slot.isBlocked) {
      return StripedContainer(
        backgroundColor: const Color(0xFFFFF0F0),
        stripeColor: const Color(0xFFFFDEDE),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFFCA5A5)),
        child: Container(
          height: 52,
          alignment: Alignment.center,
          child: Text(
            slot.timeLabel,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.bold,
              color: Color(0xFFDC2626),
            ),
          ),
        ),
      );
    }

    // Open Slot (Selected or Unselected)
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        height: 52,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary : Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: AppColors.primary,
            width: isSelected ? 2.0 : 1.5,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: AppColors.primary.withOpacity(0.25),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  )
                ]
              : null,
        ),
        child: Text(
          slot.timeLabel,
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.bold,
            color: isSelected ? Colors.white : AppColors.textPrimary,
          ),
        ),
      ),
    );
  }
}

