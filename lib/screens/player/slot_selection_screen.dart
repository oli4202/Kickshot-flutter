import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/routes/app_routes.dart';
import '../../providers/booking_provider.dart';
import '../../providers/ground_provider.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/slot_chip.dart';

class SlotSelectionScreen extends StatefulWidget {
  const SlotSelectionScreen({super.key});

  @override
  State<SlotSelectionScreen> createState() => _SlotSelectionScreenState();
}

class _SlotSelectionScreenState extends State<SlotSelectionScreen> {
  // Calendar days starting around Nov 12, 2026
  final List<DateTime> _dates = List.generate(
    7,
    (index) => DateTime(2026, 11, 12).add(Duration(days: index)),
  );

  @override
  Widget build(BuildContext context) {
    final groundProvider = Provider.of<GroundProvider>(context);
    final bookingProvider = Provider.of<BookingProvider>(context);

    final ground = groundProvider.selectedGround;
    final selectedDate = bookingProvider.selectedDate;
    final selectedSlot = bookingProvider.selectedSlot;
    final slots = bookingProvider.slots;

    final selectedDateStr = DateFormat('EEE d MMM').format(selectedDate);
    final dateHeadingStr = DateFormat('MMM d').format(selectedDate);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        leading: Padding(
          padding: const EdgeInsets.all(8.0),
          child: CircleAvatar(
            backgroundColor: Colors.white,
            child: IconButton(
              icon: const Icon(
                Icons.arrow_back_ios_new_rounded,
                size: 16,
                color: AppColors.textPrimary,
              ),
              onPressed: () => Navigator.pop(context),
            ),
          ),
        ),
        title: const Text(
          'Choose a slot',
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: AppColors.textPrimary,
          ),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Horizontal Date Picker
                  SizedBox(
                    height: 86,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: _dates.length,
                      separatorBuilder: (context, index) => const SizedBox(width: 12),
                      itemBuilder: (context, index) {
                        final date = _dates[index];
                        final isSelected = date.year == selectedDate.year &&
                            date.month == selectedDate.month &&
                            date.day == selectedDate.day;

                        final dayName = DateFormat('EEE').format(date);
                        final dayNumber = DateFormat('d').format(date);

                        return GestureDetector(
                          onTap: () => bookingProvider.selectDate(date),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 180),
                            width: 64,
                            decoration: BoxDecoration(
                              color: isSelected ? AppColors.primary : Colors.white,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: isSelected ? AppColors.primary : AppColors.border,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.03),
                                  blurRadius: 8,
                                  offset: const Offset(0, 3),
                                ),
                              ],
                            ),
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  dayName,
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    color: isSelected
                                        ? const Color(0xFFD6F5E3)
                                        : AppColors.textSecondary,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  dayNumber,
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
                  const SizedBox(height: 24),

                  // Ground Name & Date Heading
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        ground.name,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      Text(
                        dateHeadingStr,
                        style: const TextStyle(
                          fontSize: 15,
                          color: AppColors.textSecondary,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),

                  // 3-Column Slot Grid
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: slots.length,
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 3,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                      childAspectRatio: 2.1,
                    ),
                    itemBuilder: (context, index) {
                      final slot = slots[index];
                      final isSelected = selectedSlot?.id == slot.id;

                      return SlotChip(
                        slot: slot,
                        isSelected: isSelected,
                        onTap: () {
                          bookingProvider.selectSlot(slot);
                        },
                      );
                    },
                  ),
                  const SizedBox(height: 22),

                  // Legend Row: Open, Booked, Blocked
                  Row(
                    children: [
                      _buildLegendBadge('Open', AppColors.statusOpenBg, AppColors.statusOpenText),
                      const SizedBox(width: 10),
                      _buildLegendBadge('Booked', AppColors.statusBookedBg, AppColors.statusBookedText),
                      const SizedBox(width: 10),
                      _buildLegendBadge('Blocked', AppColors.statusBlockedBg, AppColors.statusBlockedText),
                    ],
                  ),
                ],
              ),
            ),
          ),

          // Bottom Bar: Selected slot info + Continue button
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(24),
                topRight: Radius.circular(24),
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.08),
                  blurRadius: 18,
                  offset: const Offset(0, -4),
                ),
              ],
            ),
            child: SafeArea(
              top: false,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Selected slot text & price
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        selectedSlot != null
                            ? '$selectedDateStr, ${selectedSlot.timeLabel} - ${_calculateEndTime(selectedSlot.timeLabel)}'
                            : 'Select a time slot',
                        style: const TextStyle(
                          fontSize: 13,
                          color: AppColors.textSecondary,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '৳${ground.pricePerHour}',
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ],
                  ),

                  // Continue button
                  SizedBox(
                    width: 150,
                    child: CustomButton(
                      text: 'Continue',
                      onPressed: selectedSlot != null
                          ? () {
                              Navigator.pushNamed(context, AppRoutes.bookingForm);
                            }
                          : null,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _calculateEndTime(String startTime) {
    if (startTime.contains('PM')) {
      final hour = int.tryParse(startTime.replaceAll(RegExp(r'[^0-9]'), '')) ?? 7;
      final next = hour == 12 ? 1 : hour + 1;
      return '$next PM';
    } else if (startTime.contains('AM')) {
      final hour = int.tryParse(startTime.replaceAll(RegExp(r'[^0-9]'), '')) ?? 12;
      final next = hour == 12 ? 1 : hour + 1;
      return '$next AM';
    }
    return '8 PM';
  }

  Widget _buildLegendBadge(String label, Color bg, Color textColor) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: textColor,
        ),
      ),
    );
  }
}
