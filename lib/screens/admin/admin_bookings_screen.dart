import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../providers/booking_provider.dart';
import '../../providers/ground_provider.dart';
import '../../widgets/turf_pitch_visual.dart';

class AdminBookingsScreen extends StatefulWidget {
  final bool showBackButton;
  const AdminBookingsScreen({super.key, this.showBackButton = false});

  @override
  State<AdminBookingsScreen> createState() => _AdminBookingsScreenState();
}

class _AdminBookingsScreenState extends State<AdminBookingsScreen> {
  String _selectedFilter = 'All'; // 'All', 'Booked', 'Blocked'

  @override
  Widget build(BuildContext context) {
    final bookingProvider = Provider.of<BookingProvider>(context);
    final groundProvider = Provider.of<GroundProvider>(context);
    final selectedGround = groundProvider.selectedGround;

    final filters = ['All', 'Booked', 'Blocked'];

    // Slots that are booked or blocked
    final manageSlots = bookingProvider.slots.where((s) {
      if (_selectedFilter == 'Booked') return s.isBooked;
      if (_selectedFilter == 'Blocked') return s.isBlocked;
      return s.isBooked || s.isBlocked;
    }).toList();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: widget.showBackButton
          ? AppBar(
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
              title: const Text('Bookings'),
            )
          : null,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Top Title & Ground Badge
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Bookings',
                    style: TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                      letterSpacing: -0.5,
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    decoration: BoxDecoration(
                      color: const Color(0xFFE9EFEA),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      selectedGround.name,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),

              // Filter Chips: All, Booked, Blocked
              Row(
                children: filters.map((filter) {
                  final isSelected = _selectedFilter == filter;
                  return Padding(
                    padding: const EdgeInsets.only(right: 10),
                    child: GestureDetector(
                      onTap: () => setState(() => _selectedFilter = filter),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 180),
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 9),
                        decoration: BoxDecoration(
                          color: isSelected ? AppColors.primary : Colors.white,
                          borderRadius: BorderRadius.circular(24),
                          border: Border.all(
                            color: isSelected ? AppColors.primary : AppColors.border,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.02),
                              blurRadius: 6,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Text(
                          filter,
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: isSelected ? Colors.white : AppColors.textPrimary,
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 20),

              // Slot Items List
              if (manageSlots.isEmpty)
                Container(
                  padding: const EdgeInsets.symmetric(vertical: 40),
                  alignment: Alignment.center,
                  child: const Text(
                    'No bookings or blocked slots found',
                    style: TextStyle(color: AppColors.textSecondary, fontSize: 15),
                  ),
                )
              else
                ...manageSlots.map((slot) {
                  final isBooked = slot.isBooked;
                  final title = isBooked
                      ? (slot.bookedBy ?? 'Player Booking')
                      : (slot.blockReason ?? 'Maintenance');

                  return Container(
                    margin: const EdgeInsets.only(bottom: 16),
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
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const SizedBox(
                              width: 68,
                              height: 68,
                              child: TurfPitchVisual(
                                height: 68,
                                compact: true,
                                borderRadius: BorderRadius.all(Radius.circular(14)),
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        title,
                                        style: const TextStyle(
                                          fontSize: 17,
                                          fontWeight: FontWeight.bold,
                                          color: AppColors.textPrimary,
                                        ),
                                      ),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 10, vertical: 4),
                                        decoration: BoxDecoration(
                                          color: isBooked
                                              ? AppColors.statusOpenBg
                                              : AppColors.statusBlockedBg,
                                          borderRadius: BorderRadius.circular(12),
                                        ),
                                        child: Text(
                                          isBooked ? 'Booked' : 'Blocked',
                                          style: TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.bold,
                                            color: isBooked
                                                ? AppColors.statusOpenText
                                                : AppColors.statusBlockedText,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 6),
                                  const Text(
                                    'Fri, 13 Nov 2026',
                                    style: TextStyle(
                                      fontSize: 14,
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    '${slot.timeLabel} - ${_calculateEndTime(slot.timeLabel)}',
                                    style: const TextStyle(
                                      fontSize: 14,
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),

                        // Action Button (Block slot or Unblock slot)
                        SizedBox(
                          width: double.infinity,
                          height: 44,
                          child: OutlinedButton(
                            style: OutlinedButton.styleFrom(
                              side: const BorderSide(color: AppColors.border, width: 1.2),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            onPressed: () {
                              if (isBooked) {
                                bookingProvider.blockSlot(slot.id);
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text('Slot blocked for maintenance.'),
                                    backgroundColor: Color(0xFFDC2626),
                                  ),
                                );
                              } else {
                                bookingProvider.unblockSlot(slot.id);
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text('Slot unblocked and opened for booking.'),
                                    backgroundColor: AppColors.primary,
                                  ),
                                );
                              }
                            },
                            child: Text(
                              isBooked ? 'Block slot' : 'Unblock slot',
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.bold,
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                }),
            ],
          ),
        ),
      ),
    );
  }

  String _calculateEndTime(String startTime) {
    if (startTime.contains('PM')) {
      final hour = int.tryParse(startTime.replaceAll(RegExp(r'[^0-9]'), '')) ?? 6;
      final next = hour == 12 ? 1 : hour + 1;
      return '$next PM';
    } else if (startTime.contains('AM')) {
      final hour = int.tryParse(startTime.replaceAll(RegExp(r'[^0-9]'), '')) ?? 12;
      final next = hour == 12 ? 1 : hour + 1;
      return '$next AM';
    }
    return '7 PM';
  }
}
