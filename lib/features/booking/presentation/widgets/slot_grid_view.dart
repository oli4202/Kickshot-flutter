import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../data/models/slot_model.dart';
import '../../../../data/models/turf_model.dart';
import '../../../../widgets/striped_container.dart';
import '../../providers/booking_providers.dart';

class SlotGridView extends ConsumerWidget {
  final TurfModel turf;
  final Function(SlotModel) onSlotSelected;

  const SlotGridView({
    super.key,
    required this.turf,
    required this.onSlotSelected,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedDate = ref.watch(selectedDateProvider);
    final selectedDuration = ref.watch(selectedDurationProvider);
    final selectedSlot = ref.watch(selectedSlotProvider);

    // Watch reactive slot map from provider
    ref.watch(turfSlotsProvider);
    final slots = ref
        .read(turfSlotsProvider.notifier)
        .getSlotsForTurf(turf, selectedDate, selectedDuration);

    final dates = List.generate(
      14,
      (index) => DateTime.now().add(Duration(days: index)),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // 14-Day Date Selector Strip (Phase 1 PDF Page 6)
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Choose date',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            Text(
              DateFormat('d MMM yyyy').format(selectedDate),
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: AppColors.primary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 78,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: dates.length,
            separatorBuilder: (_, __) => const SizedBox(width: 8),
            itemBuilder: (context, index) {
              final d = dates[index];
              final isSelected = d.year == selectedDate.year &&
                  d.month == selectedDate.month &&
                  d.day == selectedDate.day;

              return GestureDetector(
                onTap: () {
                  ref.read(selectedDateProvider.notifier).state =
                      DateTime(d.year, d.month, d.day);
                  ref.read(selectedSlotProvider.notifier).state = null;
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  width: 58,
                  decoration: BoxDecoration(
                    color: isSelected ? AppColors.primary : Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: isSelected ? AppColors.primary : AppColors.border,
                      width: 1.5,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.04),
                        blurRadius: 6,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        DateFormat('EEE').format(d),
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: isSelected ? Colors.white70 : AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        DateFormat('d').format(d),
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: isSelected ? Colors.white : AppColors.textPrimary,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 18),

        // Duration Toggle (1 Hr, 1.5 Hrs, 2 Hrs)
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Duration',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            Row(
              children: [1.0, 1.5, 2.0].map((dur) {
                final isSelected = selectedDuration == dur;
                return Padding(
                  padding: const EdgeInsets.only(left: 6),
                  child: ChoiceChip(
                    selected: isSelected,
                    label: Text('${dur == 1.0 ? '60' : dur == 1.5 ? '90' : '120'} min'),
                    labelStyle: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: isSelected ? Colors.white : AppColors.textSecondary,
                    ),
                    selectedColor: AppColors.primary,
                    backgroundColor: Colors.white,
                    showCheckmark: false,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                      side: BorderSide(
                        color: isSelected ? AppColors.primary : AppColors.border,
                      ),
                    ),
                    onSelected: (_) {
                      ref.read(selectedDurationProvider.notifier).state = dur;
                    },
                  ),
                );
              }).toList(),
            ),
          ],
        ),
        const SizedBox(height: 16),

        // Status Legend (Open, Booked, Blocked from PDF Page 6)
        Row(
          children: [
            _buildLegendBadge('Open', AppColors.statusOpenBg, AppColors.statusOpenText),
            const SizedBox(width: 8),
            _buildLegendBadge('Booked', AppColors.statusBookedBg, AppColors.statusBookedText),
            const SizedBox(width: 8),
            _buildLegendBadge('Blocked', AppColors.statusBlockedBg, AppColors.statusBlockedText),
          ],
        ),
        const SizedBox(height: 16),

        // 3-Column Slot Grid (Open / Booked Striped / Blocked Striped)
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: slots.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
            crossAxisSpacing: 10,
            mainAxisSpacing: 10,
            childAspectRatio: 1.45,
          ),
          itemBuilder: (context, index) {
            final slot = slots[index];
            final isSelected = selectedSlot?.id == slot.id;

            // 1. Booked Slot (Grey Striped Background)
            if (slot.status == SlotState.booked) {
              return StripedContainer(
                backgroundColor: AppColors.statusBookedBg,
                stripeColor: const Color(0xFFD8DED9),
                border: Border.all(color: AppColors.statusBookedBorder),
                borderRadius: BorderRadius.circular(14),
                child: Center(
                  child: Text(
                    slot.timeRangeLabel.split('–')[0].trim(),
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: AppColors.statusBookedText,
                      decoration: TextDecoration.lineThrough,
                    ),
                  ),
                ),
              );
            }

            // 2. Offline / Blocked Slot (Pink Striped Background)
            if (slot.status == SlotState.offlineBooked) {
              return StripedContainer(
                backgroundColor: AppColors.statusBlockedBg,
                stripeColor: const Color(0xFFF9CFCE),
                border: Border.all(color: AppColors.statusBlockedBorder),
                borderRadius: BorderRadius.circular(14),
                child: Center(
                  child: Text(
                    slot.timeRangeLabel.split('–')[0].trim(),
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: AppColors.statusBlockedText,
                      decoration: TextDecoration.lineThrough,
                    ),
                  ),
                ),
              );
            }

            // 3. Open Slot (White card with Green border OR Solid Green when selected)
            return GestureDetector(
              onTap: () {
                ref.read(selectedSlotProvider.notifier).state = slot;
                onSlotSelected(slot);
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                decoration: BoxDecoration(
                  color: isSelected ? AppColors.primary : Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: AppColors.primary,
                    width: isSelected ? 2.5 : 1.5,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: isSelected
                          ? AppColors.primary.withOpacity(0.3)
                          : Colors.black.withOpacity(0.03),
                      blurRadius: isSelected ? 8 : 4,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      slot.timeRangeLabel.split('–')[0].trim(),
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: isSelected ? Colors.white : AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      Formatters.currency(slot.price),
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                        color: isSelected ? AppColors.accentLime : AppColors.primary,
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildLegendBadge(String label, Color bg, Color text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.bold,
          color: text,
        ),
      ),
    );
  }
}
