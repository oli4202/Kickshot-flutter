import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/routes/app_routes.dart';
import '../../providers/booking_provider.dart';
import '../../providers/ground_provider.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/section_header.dart';

class AdminDashboardScreen extends StatelessWidget {
  final VoidCallback? onSwitchToBookings;
  final VoidCallback? onSwitchToGrounds;

  const AdminDashboardScreen({
    super.key,
    this.onSwitchToBookings,
    this.onSwitchToGrounds,
  });

  void _showAddOrBlockModal(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(24),
          topRight: Radius.circular(24),
        ),
      ),
      builder: (modalContext) {
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Slot Actions',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 16),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppColors.primaryLight,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.add_circle_outline, color: AppColors.primary),
                ),
                title: const Text('Add new ground', style: TextStyle(fontWeight: FontWeight.bold)),
                subtitle: const Text('List another turf facility'),
                onTap: () {
                  Navigator.pop(modalContext);
                  Navigator.pushNamed(context, AppRoutes.adminAddGround);
                },
              ),
              const Divider(height: 1, color: AppColors.border),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppColors.statusBlockedBg,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.block, color: AppColors.statusBlockedText),
                ),
                title: const Text('Block slot for maintenance', style: TextStyle(fontWeight: FontWeight.bold)),
                subtitle: const Text('Manage bookings and block hours'),
                onTap: () {
                  Navigator.pop(modalContext);
                  if (onSwitchToBookings != null) {
                    onSwitchToBookings!();
                  } else {
                    Navigator.pushNamed(context, AppRoutes.adminBookings);
                  }
                },
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final bookingProvider = Provider.of<BookingProvider>(context);
    final groundProvider = Provider.of<GroundProvider>(context);
    final selectedGround = groundProvider.selectedGround;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Top Header Row
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: const [
                      Text(
                        'Admin',
                        style: TextStyle(
                          fontSize: 14,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      SizedBox(height: 2),
                      Text(
                        'Dashboard',
                        style: TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary,
                          letterSpacing: -0.5,
                        ),
                      ),
                    ],
                  ),
                  // Current Turf Badge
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
              const SizedBox(height: 20),

              // Stats Row (Bookings today & Open slots)
              Row(
                children: [
                  // Bookings today (Dark Green Card with Lime text)
                  Expanded(
                    child: Container(
                      decoration: BoxDecoration(
                        color: AppColors.primary,
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.primary.withOpacity(0.25),
                            blurRadius: 14,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 22),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${bookingProvider.bookingsTodayCount}',
                            style: const TextStyle(
                              fontSize: 34,
                              fontWeight: FontWeight.bold,
                              color: AppColors.accentLime,
                            ),
                          ),
                          const SizedBox(height: 8),
                          const Text(
                            'Bookings today',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),

                  // Open slots (White Card)
                  Expanded(
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.04),
                            blurRadius: 14,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 22),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${bookingProvider.openSlotsCount}',
                            style: const TextStyle(
                              fontSize: 34,
                              fontWeight: FontWeight.bold,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 8),
                          const Text(
                            'Open slots',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // Today Section Header
              SectionHeader(
                title: 'Today',
                actionLabel: 'View all',
                onActionTap: onSwitchToBookings ?? () {},
              ),

              // Today's Bookings List (Page 9)
              _buildBookingRow('6 PM - 7 PM', 'Booked by Player A', 'Booked', isBooked: true),
              const SizedBox(height: 12),
              _buildBookingRow('7 PM - 8 PM', 'Booked by Player B', 'Booked', isBooked: true),
              const SizedBox(height: 12),
              _buildBookingRow('9 PM - 10 PM', 'Maintenance', 'Blocked', isBooked: false),
              const SizedBox(height: 28),

              // Add or block a slot button
              CustomButton(
                text: 'Add or block a slot',
                onPressed: () => _showAddOrBlockModal(context),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBookingRow(String time, String subtitle, String status, {required bool isBooked}) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                time,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                subtitle,
                style: const TextStyle(
                  fontSize: 14,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
            decoration: BoxDecoration(
              color: isBooked ? AppColors.statusOpenBg : AppColors.statusBlockedBg,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              status,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: isBooked ? AppColors.statusOpenText : AppColors.statusBlockedText,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

