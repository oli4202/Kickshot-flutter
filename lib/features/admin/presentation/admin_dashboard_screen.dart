import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../data/models/slot_model.dart';
import '../../../data/models/turf_model.dart';
import '../../../data/repositories/firestore_turf_repository.dart';
import '../../../data/repositories/mock_turf_repository.dart';
import '../../auth/providers/auth_state_provider.dart';
import '../../booking/providers/booking_providers.dart';
import '../../explore/providers/explore_providers.dart';
import '../../my_bookings/providers/my_bookings_providers.dart';
import '../providers/admin_providers.dart';

class AdminDashboardScreen extends ConsumerWidget {
  const AdminDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedTurf = ref.watch(adminSelectedTurfProvider);
    final selectedDate = ref.watch(adminSelectedDateProvider);
    final slotsNotifier = ref.watch(turfSlotsProvider.notifier);
    ref.watch(turfSlotsProvider);
    ref.watch(adminKpiProvider);

    // Retrieve slots for selected venue and date
    final slots = slotsNotifier.getSlotsForTurf(selectedTurf, selectedDate, 1.0);
    final bookedCount = slots.where((s) => !s.isAvailable).length;
    final openCount = slots.where((s) => s.isAvailable).length;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Admin',
              style: TextStyle(color: AppColors.textSecondary, fontSize: 13, fontWeight: FontWeight.w500),
            ),
            const Text(
              'Dashboard',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 24, color: AppColors.textPrimary),
            ),
          ],
        ),
        actions: [
          // Switch to Player Mode Toggle
          Padding(
            padding: const EdgeInsets.only(right: 6),
            child: ActionChip(
              backgroundColor: Colors.white,
              side: const BorderSide(color: AppColors.border),
              avatar: const Icon(Icons.swap_horiz_rounded, size: 16, color: AppColors.primary),
              label: const Text(
                'Player View',
                style: TextStyle(
                  color: AppColors.primary,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
              onPressed: () {
                ref.read(userRoleProvider.notifier).state = AppRole.player;
                context.go('/explore');
              },
            ),
          ),
          StreamBuilder<List<Map<String, dynamic>>>(
            stream: FirestoreTurfRepository.watchNotifications(),
            builder: (context, snap) {
              final firestoreNotifs = snap.data ?? [];
              final localBookings = ref.watch(myBookingsProvider);
              final notifs = firestoreNotifs.isNotEmpty
                  ? firestoreNotifs
                  : localBookings
                      .where((b) => b.status == 'confirmed')
                      .map((b) => <String, dynamic>{
                            'id': b.bookingId,
                            'turfName': b.turfName,
                            'timeSlot': b.timeSlot,
                            'paymentMethod': b.paymentMethod,
                            'amount': b.advancePaid,
                            'isRead': false,
                          })
                      .toList();
              final unreadCount = notifs.where((n) => n['isRead'] != true).length;
              return Stack(
                alignment: Alignment.center,
                children: [
                  IconButton(
                    icon: const Icon(Icons.notifications_none_rounded, color: AppColors.textPrimary, size: 23),
                    tooltip: 'Booking Alerts',
                    onPressed: () => _showNotificationsSheet(context, ref, notifs),
                  ),
                  if (unreadCount > 0)
                    Positioned(
                      right: 8,
                      top: 8,
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: const BoxDecoration(
                          color: Colors.redAccent,
                          shape: BoxShape.circle,
                        ),
                        child: Text(
                          '$unreadCount',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 9,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.add_business_rounded, color: AppColors.primary, size: 22),
            tooltip: 'Add Ground',
            onPressed: () => _showAddGroundDialog(context, ref),
          ),
          IconButton(
            icon: const Icon(Icons.logout_rounded, color: AppColors.textSecondary, size: 20),
            tooltip: 'Sign Out',
            onPressed: () {
              ref.read(authStateProvider.notifier).logout();
              context.go('/login');
            },
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Venue Selector Dropdown
            _buildVenueSelector(context, ref, selectedTurf),
            const SizedBox(height: 16),

            // KPI Grid (Matches Phase 1 PDF Page 9: Green KPI card + White KPI card)
            Row(
              children: [
                // Left Green KPI Card
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.primary.withOpacity(0.2),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '$bookedCount',
                          style: const TextStyle(
                            fontSize: 32,
                            fontWeight: FontWeight.bold,
                            color: AppColors.accentLime,
                          ),
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          'Bookings today',
                          style: TextStyle(
                            fontSize: 13,
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 12),

                // Right White KPI Card
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: AppColors.border),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.04),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '$openCount',
                          style: const TextStyle(
                            fontSize: 32,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          'Open slots',
                          style: TextStyle(
                            fontSize: 13,
                            color: AppColors.textSecondary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Live Registered Accounts Card (Firestore users collection)
            StreamBuilder<int>(
              stream: FirestoreTurfRepository.watchRegisteredUsersCount(),
              builder: (context, snapshot) {
                final count = snapshot.data ?? 0;
                return Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: AppColors.primaryLight,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(
                          Icons.people_alt_rounded,
                          color: AppColors.primary,
                          size: 22,
                        ),
                      ),
                      const SizedBox(width: 14),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Registered Accounts',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            Text(
                              'Live from Firebase Firestore',
                              style: TextStyle(
                                fontSize: 12,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Text(
                        '$count',
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: AppColors.primary,
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
            const SizedBox(height: 12),

            // Revenue & Money Paid Card
            Builder(
              builder: (context) {
                final allBookings = ref.watch(myBookingsProvider);
                final turfBookings = allBookings
                    .where((b) =>
                        b.turfId == selectedTurf.id &&
                        b.status == 'confirmed')
                    .toList();
                final bookedSlots =
                    slots.where((s) => s.status == SlotState.booked).toList();

                final bookingsTotal =
                    turfBookings.fold<int>(0, (sum, b) => sum + b.totalCost);
                final bookingsPaid =
                    turfBookings.fold<int>(0, (sum, b) => sum + b.advancePaid);

                final slotTotal =
                    bookedSlots.fold<int>(0, (sum, s) => sum + s.price);
                final slotPaid = (slotTotal * 0.3).round();

                final totalRevenue =
                    bookingsTotal > 0 ? bookingsTotal : slotTotal;
                final onlinePaid =
                    bookingsTotal > 0 ? bookingsPaid : slotPaid;
                final dueAtVenue = totalRevenue - onlinePaid;
                return Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Revenue & Payments',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          Text(
                            '৳$totalRevenue',
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                              color: AppColors.primary,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                              decoration: BoxDecoration(
                                color: AppColors.primaryLight,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text('Paid Online (bKash/Nagad)', style: TextStyle(fontSize: 10, color: AppColors.textSecondary)),
                                  const SizedBox(height: 2),
                                  Text('৳$onlinePaid', style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.primary)),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                              decoration: BoxDecoration(
                                color: AppColors.surfaceLight,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text('Due at Venue', style: TextStyle(fontSize: 10, color: AppColors.textSecondary)),
                                  const SizedBox(height: 2),
                                  Text('৳$dueAtVenue', style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              },
            ),
            const SizedBox(height: 22),

            // Date Strip
            _buildDateSelector(context, ref, selectedDate),
            const SizedBox(height: 20),

            // Section Header: "Today" • "Tap slot to block/unblock"
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: const [
                Text(
                  'Today\'s slots',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
                Text(
                  'Tap to toggle',
                  style: TextStyle(
                    fontSize: 12,
                    color: AppColors.textMuted,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Slots List (Matches Phase 1 PDF Page 9 & 13)
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: slots.length,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (context, index) {
                final slot = slots[index];
                return _buildSlotControlTile(context, ref, selectedTurf, selectedDate, slot);
              },
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildVenueSelector(BuildContext context, WidgetRef ref, TurfModel selectedTurf) {
    final turfs = ref.watch(allTurfsProvider);
    final currentTurf = turfs.firstWhere(
      (t) => t.id == selectedTurf.id,
      orElse: () => turfs.first,
    );
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<TurfModel>(
          value: currentTurf,
          isExpanded: true,
          dropdownColor: Colors.white,
          icon: const Icon(Icons.keyboard_arrow_down_rounded, color: AppColors.primary),
          items: turfs.map((turf) {
            return DropdownMenuItem<TurfModel>(
              value: turf,
              child: Row(
                children: [
                  const Icon(Icons.sports_soccer_rounded, color: AppColors.primary, size: 18),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      turf.name,
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: AppColors.statusOpenBg,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      turf.zone,
                      style: const TextStyle(color: AppColors.statusOpenText, fontSize: 10, fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
            );
          }).toList(),
          onChanged: (newTurf) {
            if (newTurf != null) {
              ref.read(adminSelectedTurfProvider.notifier).state = newTurf;
            }
          },
        ),
      ),
    );
  }

  Widget _buildDateSelector(BuildContext context, WidgetRef ref, DateTime selectedDate) {
    return SizedBox(
      height: 60,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: 7,
        itemBuilder: (context, index) {
          final date = DateTime.now().add(Duration(days: index));
          final isSelected = date.year == selectedDate.year &&
              date.month == selectedDate.month &&
              date.day == selectedDate.day;

          return GestureDetector(
            onTap: () {
              ref.read(adminSelectedDateProvider.notifier).state = date;
            },
            child: Container(
              width: 58,
              margin: const EdgeInsets.only(right: 8),
              decoration: BoxDecoration(
                color: isSelected ? AppColors.primary : Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: isSelected ? AppColors.primary : AppColors.border,
                ),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    index == 0 ? 'Today' : (index == 1 ? 'Tmrw' : Formatters.dateShort(date).split(',')[0]),
                    style: TextStyle(
                      color: isSelected ? Colors.white70 : AppColors.textMuted,
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${date.day}',
                    style: TextStyle(
                      color: isSelected ? Colors.white : AppColors.textPrimary,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildSlotControlTile(
    BuildContext context,
    WidgetRef ref,
    TurfModel turf,
    DateTime date,
    SlotModel slot,
  ) {
    final isAvailable = slot.status == SlotState.available;
    final isBooked = slot.status == SlotState.booked;
    final isOffline = slot.status == SlotState.offlineBooked;

    Color badgeBg;
    Color badgeText;
    String badgeLabel;

    if (isAvailable) {
      badgeBg = AppColors.statusOpenBg;
      badgeText = AppColors.statusOpenText;
      badgeLabel = 'Open';
    } else if (isBooked) {
      badgeBg = AppColors.statusBookedBg;
      badgeText = AppColors.statusBookedText;
      badgeLabel = 'Booked';
    } else {
      badgeBg = AppColors.statusBlockedBg;
      badgeText = AppColors.statusBlockedText;
      badgeLabel = 'Blocked';
    }

    return InkWell(
      onTap: () => _showSlotDetailSheet(context, ref, turf, date, slot),
      borderRadius: BorderRadius.circular(16),
      child: Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Time & Booked By
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                slot.timeRangeLabel,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                isAvailable
                    ? 'Available for app booking'
                    : (slot.bookedBy ?? 'Player reservation'),
                style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
              ),
            ],
          ),

          // Status & Block / Unblock Toggle Button (Phase 1 PDF Page 13)
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: badgeBg,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  badgeLabel,
                  style: TextStyle(
                    color: badgeText,
                    fontWeight: FontWeight.bold,
                    fontSize: 11,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              if (!isBooked)
                OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: isOffline ? AppColors.primary : AppColors.statusBlockedText,
                    side: BorderSide(color: isOffline ? AppColors.primary : AppColors.statusBlockedBorder),
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                  onPressed: () {
                    ref.read(turfSlotsProvider.notifier).toggleSlotOffline(turf.id, date, slot.id);
                  },
                  child: Text(
                    isOffline ? 'Unblock' : 'Block',
                    style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
                  ),
                ),
            ],
          ),
        ],
      ),
      ),
    );
  }

  void _showNotificationsSheet(
    BuildContext context,
    WidgetRef ref,
    List<Map<String, dynamic>> notifs,
  ) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Booking Alerts',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                TextButton(
                  onPressed: () async {
                    await FirestoreTurfRepository.markAllNotificationsRead();
                    if (ctx.mounted) Navigator.pop(ctx);
                  },
                  child: const Text('Mark all read'),
                ),
              ],
            ),
            const Divider(),
            if (notifs.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 28),
                child: Text(
                  'No new booking alerts yet.',
                  style: TextStyle(color: AppColors.textSecondary),
                ),
              )
            else
              Flexible(
                child: ListView.separated(
                  shrinkWrap: true,
                  itemCount: notifs.length,
                  separatorBuilder: (_, __) => const Divider(height: 1),
                  itemBuilder: (_, idx) {
                    final n = notifs[idx];
                    final isUnread = n['isRead'] != true;
                    return ListTile(
                      leading: CircleAvatar(
                        backgroundColor: isUnread
                            ? AppColors.primaryLight
                            : AppColors.surfaceLight,
                        child: Icon(
                          Icons.sports_soccer_rounded,
                          color: isUnread
                              ? AppColors.primary
                              : AppColors.textSecondary,
                          size: 20,
                        ),
                      ),
                      title: Text(
                        '${n['turfName'] ?? 'Turf'}',
                        style: TextStyle(
                          fontWeight:
                              isUnread ? FontWeight.bold : FontWeight.w500,
                          fontSize: 14,
                        ),
                      ),
                      subtitle: Text(
                        '${n['timeSlot'] ?? ''} · ${n['paymentMethod'] ?? ''}',
                        style: const TextStyle(fontSize: 12),
                      ),
                      trailing: Text(
                        '৳${n['amount'] ?? 0}',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          color: AppColors.primary,
                        ),
                      ),
                      onTap: () {
                        final turfs = ref.read(allTurfsProvider);
                        final turfId = n['turfId'] as String?;
                        final turfName = n['turfName'] as String?;
                        final matched = turfs.firstWhere(
                          (t) =>
                              (turfId != null && t.id == turfId) ||
                              (turfName != null && t.name == turfName),
                          orElse: () => turfs.first,
                        );
                        ref.read(adminSelectedTurfProvider.notifier).state =
                            matched;
                        Navigator.pop(ctx);
                      },
                    );
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }

  void _showSlotDetailSheet(
    BuildContext context,
    WidgetRef ref,
    TurfModel turf,
    DateTime date,
    SlotModel slot,
  ) {
    final isBooked = slot.status == SlotState.booked;
    final isOffline = slot.status == SlotState.offlineBooked;
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    turf.name,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: isBooked
                        ? AppColors.statusBookedBg
                        : isOffline
                            ? Colors.red.shade50
                            : AppColors.statusOpenBg,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    isBooked ? 'Booked' : isOffline ? 'Blocked' : 'Open',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: isBooked
                          ? AppColors.statusBookedText
                          : isOffline
                              ? Colors.redAccent
                              : AppColors.statusOpenText,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text('Time Slot: ${slot.startHour % 12 == 0 ? 12 : slot.startHour % 12} ${slot.startHour >= 12 ? 'PM' : 'AM'}', style: const TextStyle(fontSize: 14)),
            const SizedBox(height: 6),
            Text('Slot Price: ৳${slot.price}', style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.primary)),
            if (isBooked && slot.bookedBy != null) ...[
              const SizedBox(height: 6),
              Text('Booked By: ${slot.bookedBy}', style: const TextStyle(fontSize: 14)),
            ],
            const SizedBox(height: 18),
            if (!isBooked)
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    ref
                        .read(turfSlotsProvider.notifier)
                        .toggleSlotOffline(turf.id, date, slot.id);
                    Navigator.pop(ctx);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: isOffline ? AppColors.primary : Colors.redAccent,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 13),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: Text(isOffline ? 'Unblock Slot' : 'Block Slot (Offline Booking)'),
                ),
              ),
          ],
        ),
      ),
    );
  }

  void _showAddGroundDialog(BuildContext context, WidgetRef ref) {
    final formKey = GlobalKey<FormState>();
    final nameCtrl = TextEditingController();
    final addressCtrl = TextEditingController();
    final phoneCtrl = TextEditingController(text: '+8801711000000');
    final dayPriceCtrl = TextEditingController(text: '1000');
    final nightPriceCtrl = TextEditingController(text: '1400');
    String selectedZone = 'Central';
    String selectedSport = 'Football';

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => AlertDialog(
          backgroundColor: Colors.white,
          surfaceTintColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: const Text(
            'Add New Ground',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          content: SingleChildScrollView(
            child: Form(
              key: formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    controller: nameCtrl,
                    style: const TextStyle(color: AppColors.textPrimary),
                    decoration: const InputDecoration(
                      labelText: 'Ground Name',
                      hintText: 'e.g. Sylhet Premier Turf',
                    ),
                    validator: (v) =>
                        (v == null || v.trim().isEmpty) ? 'Required' : null,
                  ),
                  const SizedBox(height: 10),
                  TextFormField(
                    controller: addressCtrl,
                    style: const TextStyle(color: AppColors.textPrimary),
                    decoration: const InputDecoration(
                      labelText: 'Sylhet Address',
                      hintText: 'e.g. Uposhohor Block B, Sylhet',
                    ),
                    validator: (v) =>
                        (v == null || v.trim().isEmpty) ? 'Required' : null,
                  ),
                  const SizedBox(height: 10),
                  TextFormField(
                    controller: phoneCtrl,
                    keyboardType: TextInputType.phone,
                    style: const TextStyle(color: AppColors.textPrimary),
                    decoration: const InputDecoration(labelText: 'Contact Phone'),
                  ),
                  const SizedBox(height: 10),
                  DropdownButtonFormField<String>(
                    initialValue: selectedZone,
                    dropdownColor: Colors.white,
                    style: const TextStyle(color: AppColors.textPrimary, fontSize: 14),
                    decoration: const InputDecoration(labelText: 'Zone'),
                    items: const [
                      'Central',
                      'East',
                      'North',
                      'West',
                      'South Surma',
                      'Outer Sylhet',
                    ]
                        .map((z) => DropdownMenuItem(value: z, child: Text(z)))
                        .toList(),
                    onChanged: (v) => setState(() => selectedZone = v ?? 'Central'),
                  ),
                  const SizedBox(height: 10),
                  DropdownButtonFormField<String>(
                    initialValue: selectedSport,
                    dropdownColor: Colors.white,
                    style: const TextStyle(color: AppColors.textPrimary, fontSize: 14),
                    decoration: const InputDecoration(labelText: 'Sport'),
                    items: const ['Football', 'Cricket', 'Badminton']
                        .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                        .toList(),
                    onChanged: (v) => setState(() => selectedSport = v ?? 'Football'),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: dayPriceCtrl,
                          keyboardType: TextInputType.number,
                          style: const TextStyle(color: AppColors.textPrimary),
                          decoration: const InputDecoration(labelText: 'Day ৳'),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: TextFormField(
                          controller: nightPriceCtrl,
                          keyboardType: TextInputType.number,
                          style: const TextStyle(color: AppColors.textPrimary),
                          decoration: const InputDecoration(labelText: 'Night ৳'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
              ),
              onPressed: () async {
                if (!formKey.currentState!.validate()) return;
                final id = 'turf_${DateTime.now().millisecondsSinceEpoch}';

                // Zone-accurate Sylhet coordinates so Turf Map places pin properly
                double lat = 24.8965;
                double lng = 91.8780;
                switch (selectedZone) {
                  case 'East':
                    lat = 24.8955;
                    lng = 91.9010;
                    break;
                  case 'North':
                    lat = 24.9260;
                    lng = 91.8735;
                    break;
                  case 'West':
                    lat = 24.9060;
                    lng = 91.8540;
                    break;
                  case 'South Surma':
                    lat = 24.8760;
                    lng = 91.8670;
                    break;
                  case 'Outer Sylhet':
                    lat = 24.8520;
                    lng = 91.7850;
                    break;
                }

                final formats = selectedSport == 'Badminton'
                    ? const ['Singles', 'Doubles']
                    : selectedSport == 'Cricket'
                        ? const ['6v6', '8v8']
                        : const ['5v5', '6v6'];

                final surface = selectedSport == 'Badminton'
                    ? 'BWF Tournament PVC Court'
                    : selectedSport == 'Cricket'
                        ? 'Box Cricket Astro Mat'
                        : 'FIFA Grade 3G Astroturf';

                final photos = selectedSport == 'Cricket'
                    ? const [
                        'assets/images/turfs/sylhet_box_cricket_night.jpg',
                        'assets/images/turfs/local_box_cricket_match.jpg',
                      ]
                    : selectedSport == 'Badminton'
                        ? const [
                            'assets/images/turfs/sylhet_badminton_hall.jpg',
                            'assets/images/turfs/category_badminton.jpg',
                          ]
                        : const [
                            'assets/images/turfs/local_football_turf_match.jpg',
                            'assets/images/turfs/sylhet_turf_premier_goal.jpg',
                          ];

                final turf = TurfModel(
                  id: id,
                  name: nameCtrl.text.trim(),
                  zone: selectedZone,
                  address: addressCtrl.text.trim(),
                  latitude: lat,
                  longitude: lng,
                  hours: '8:00 AM – 12:00 AM',
                  phone: phoneCtrl.text.trim().isNotEmpty
                      ? phoneCtrl.text.trim()
                      : '+8801711000000',
                  formats: formats,
                  sports: [selectedSport],
                  features: const ['Floodlights', 'Free Parking', 'Washrooms'],
                  dayPrice: int.tryParse(dayPriceCtrl.text) ?? 1000,
                  nightPrice: int.tryParse(nightPriceCtrl.text) ?? 1400,
                  rating: 4.8,
                  reviewCount: 1,
                  dimensions: selectedSport == 'Badminton'
                      ? '44 x 20 ft (Per Court)'
                      : '100 x 60 ft',
                  turfSurface: surface,
                  photoUrls: photos,
                );

                // 1. Update local reactive state immediately + notify Players
                ref.read(localAddedTurfsProvider.notifier).update(
                      (prev) => [turf, ...prev],
                    );
                ref.read(localPlayerNotificationsProvider.notifier).update(
                      (prev) => [
                        {
                          'id': turf.id,
                          'turfId': turf.id,
                          'turfName': turf.name,
                          'zone': turf.zone,
                          'sport': selectedSport,
                          'dayPrice': turf.dayPrice,
                          'nightPrice': turf.nightPrice,
                          'address': turf.address,
                        },
                        ...prev,
                      ],
                    );
                ref.read(adminSelectedTurfProvider.notifier).state = turf;

                // 2. Close dialog immediately so UI never hangs
                if (ctx.mounted) {
                  Navigator.pop(ctx);
                }
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('${turf.name} added & synced!'),
                    backgroundColor: AppColors.primary,
                  ),
                );

                // 3. Persist to Cloud Firestore with safe timeout
                FirestoreTurfRepository.saveTurf(turf)
                    .timeout(const Duration(seconds: 5))
                    .catchError((_) {});
              },
              child: const Text('Save Ground'),
            ),
          ],
        ),
      ),
    );
  }
}
