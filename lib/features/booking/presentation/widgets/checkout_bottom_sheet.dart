import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../data/models/booking_model.dart';
import '../../../../data/models/slot_model.dart';
import '../../../../data/models/turf_model.dart';
import '../../../../widgets/turf_pitch_visual.dart';
import '../../../../widgets/turf_image_view.dart';
import '../../../auth/providers/auth_state_provider.dart';
import '../../../my_bookings/providers/my_bookings_providers.dart';
import '../../providers/booking_providers.dart';

class CheckoutBottomSheet extends ConsumerStatefulWidget {
  final TurfModel turf;
  final SlotModel slot;
  final DateTime date;

  const CheckoutBottomSheet({
    super.key,
    required this.turf,
    required this.slot,
    required this.date,
  });

  @override
  ConsumerState<CheckoutBottomSheet> createState() => _CheckoutBottomSheetState();
}

class _CheckoutBottomSheetState extends ConsumerState<CheckoutBottomSheet> {
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();

  @override
  void initState() {
    super.initState();
    final user = ref.read(authStateProvider).user;
    _nameController.text = user?.name ?? 'Guest Player';
    _phoneController.text = user?.phone ?? '+880 1700 000000';
  }
  bool _isAdvancePayment = true; // true = 30% Advance, false = 100% Full
  int _playerCount = 10; // 10 to 16
  String _paymentMethod = 'bKash';
  bool _isLoading = false;

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final totalCost = widget.slot.price;
    final advanceAmount = (totalCost * 0.3).round();
    final payableNow = _isAdvancePayment ? advanceAmount : totalCost;
    final splitPerPlayer = (totalCost / _playerCount).ceil();

    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(28),
          topRight: Radius.circular(28),
        ),
      ),
      padding: EdgeInsets.only(
        top: 16,
        left: 20,
        right: 20,
        bottom: MediaQuery.of(context).viewInsets.bottom + 20,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Handle bar
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.border,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 14),

            // Header Row (Matches Phase 1 PDF Page 11 "Confirm booking")
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Confirm booking',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close_rounded, color: AppColors.textMuted),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Ground Thumbnail & Slot Summary Card (Phase 1 PDF Page 11)
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.background,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.border),
              ),
              child: Row(
                children: [
                  TurfImageView(
                    path: widget.turf.photoUrls.first,
                    width: 56,
                    height: 56,
                    fit: BoxFit.cover,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.turf.name,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textPrimary,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${Formatters.dateShort(widget.date)} · ${widget.slot.timeRangeLabel}',
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    Formatters.currency(totalCost),
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: AppColors.primary,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Full Name Input
            const Text(
              'Full name',
              style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
            ),
            const SizedBox(height: 6),
            TextField(
              controller: _nameController,
              decoration: InputDecoration(
                filled: true,
                fillColor: AppColors.surfaceLight,
                contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppColors.border)),
                enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppColors.border)),
              ),
            ),
            const SizedBox(height: 14),

            // Phone Input
            const Text(
              'Phone',
              style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
            ),
            const SizedBox(height: 6),
            TextField(
              controller: _phoneController,
              keyboardType: TextInputType.phone,
              decoration: InputDecoration(
                filled: true,
                fillColor: AppColors.surfaceLight,
                contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppColors.border)),
                enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppColors.border)),
              ),
            ),
            const SizedBox(height: 16),

            // Squad Bill-Splitter Stepper ((-) 10 (+))
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Number of players',
                      style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                    ),
                    Text(
                      '${Formatters.currency(splitPerPlayer)} / player',
                      style: const TextStyle(fontSize: 11, color: AppColors.primary, fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
                Container(
                  decoration: BoxDecoration(
                    color: AppColors.surfaceLight,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Row(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.remove, size: 18),
                        onPressed: _playerCount > 6 ? () => setState(() => _playerCount--) : null,
                      ),
                      Text(
                        '$_playerCount',
                        style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                      ),
                      IconButton(
                        icon: const Icon(Icons.add, size: 18),
                        onPressed: _playerCount < 20 ? () => setState(() => _playerCount++) : null,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Advance 30% vs Full Payment
            Row(
              children: [
                Expanded(
                  child: GestureDetector(
                    onTap: () => setState(() => _isAdvancePayment = true),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 10),
                      decoration: BoxDecoration(
                        color: _isAdvancePayment ? AppColors.statusOpenBg : AppColors.surfaceLight,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: _isAdvancePayment ? AppColors.primary : AppColors.border,
                          width: _isAdvancePayment ? 1.8 : 1,
                        ),
                      ),
                      child: Column(
                        children: [
                          const Text('30% Advance', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                          Text(Formatters.currency(advanceAmount), style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.primary)),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: GestureDetector(
                    onTap: () => setState(() => _isAdvancePayment = false),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 10),
                      decoration: BoxDecoration(
                        color: !_isAdvancePayment ? AppColors.statusOpenBg : AppColors.surfaceLight,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: !_isAdvancePayment ? AppColors.primary : AppColors.border,
                          width: !_isAdvancePayment ? 1.8 : 1,
                        ),
                      ),
                      child: Column(
                        children: [
                          const Text('Full Amount', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                          Text(Formatters.currency(totalCost), style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.primary)),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Payment Method Selector
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildPaymentMethodOption('bKash', AppColors.bkash),
                _buildPaymentMethodOption('Nagad', AppColors.nagad),
                _buildPaymentMethodOption('Rocket', AppColors.rocket),
                _buildPaymentMethodOption('Venue Desk', AppColors.primary),
              ],
            ),
            const SizedBox(height: 20),

            // Total Bar & Confirm Button (Matches Phase 1 PDF Page 11)
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Total', style: TextStyle(color: AppColors.textMuted, fontSize: 12)),
                    Text(
                      Formatters.currency(payableNow),
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ],
                ),
                SizedBox(
                  width: 180,
                  height: 50,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    ),
                    onPressed: _isLoading
                        ? null
                        : () async {
                            setState(() => _isLoading = true);

                            final newBookingId =
                                'ST-${(10000 + (DateTime.now().millisecondsSinceEpoch % 90000))}';

                            final enteredName = _nameController.text.trim().isNotEmpty
                                ? _nameController.text.trim()
                                : (ref.read(authStateProvider).user?.name ?? 'Guest Player');

                            // 1. Lock slot in reactive state
                            ref.read(turfSlotsProvider.notifier).bookSlot(
                                  widget.turf.id,
                                  widget.date,
                                  widget.slot,
                                  enteredName,
                                );

                            // 2. Add pass to My Bookings
                            final newBooking = BookingModel(
                              bookingId: newBookingId,
                              turfId: widget.turf.id,
                              turfName: widget.turf.name,
                              turfAddress: widget.turf.address,
                              turfPhone: widget.turf.phone,
                              latitude: widget.turf.latitude,
                              longitude: widget.turf.longitude,
                              date: widget.date,
                              timeSlot: widget.slot.timeRangeLabel,
                              totalCost: totalCost,
                              advancePaid: _isAdvancePayment ? advanceAmount : totalCost,
                              isFullPaid: !_isAdvancePayment,
                              paymentMethod: _paymentMethod,
                              playerCount: _playerCount,
                              splitPerPlayer: splitPerPlayer,
                              qrData: 'KICKSHOT-PASS-$newBookingId-${widget.turf.id.toUpperCase()}',
                              playerName: enteredName,
                              status: 'confirmed',
                              createdAt: DateTime.now(),
                            );

                            final uid = ref.read(authStateProvider).user?.id ?? 'guest_user';
                            ref.read(myBookingsProvider.notifier).addBooking(newBooking, userId: uid);

                            await Future.delayed(const Duration(milliseconds: 500));
                            if (!mounted) return;

                            Navigator.pop(context); // close sheet
                            context.push('/ticket/$newBookingId'); // go to pass
                          },
                    child: _isLoading
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                          )
                        : const Text(
                            'Confirm booking',
                            style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                          ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPaymentMethodOption(String name, Color brandColor) {
    final isSelected = _paymentMethod == name;
    return GestureDetector(
      onTap: () => setState(() => _paymentMethod = name),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected ? brandColor.withOpacity(0.12) : AppColors.surfaceLight,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: isSelected ? brandColor : AppColors.border,
            width: isSelected ? 1.5 : 1,
          ),
        ),
        child: Text(
          name,
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.bold,
            color: isSelected ? brandColor : AppColors.textSecondary,
          ),
        ),
      ),
    );
  }
}
