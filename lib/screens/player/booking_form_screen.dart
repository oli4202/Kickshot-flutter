import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/routes/app_routes.dart';
import '../../providers/auth_provider.dart';
import '../../providers/booking_provider.dart';
import '../../providers/ground_provider.dart';
import '../../widgets/booking_summary_card.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/custom_text_field.dart';

class BookingFormScreen extends StatefulWidget {
  const BookingFormScreen({super.key});

  @override
  State<BookingFormScreen> createState() => _BookingFormScreenState();
}

class _BookingFormScreenState extends State<BookingFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _phoneController;
  final _noteController = TextEditingController();

  int _playersCount = 10;
  String? _phoneError;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    final auth = Provider.of<AuthProvider>(context, listen: false);
    _nameController = TextEditingController(text: auth.userName);
    _phoneController = TextEditingController(text: auth.userPhone);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  void _handleConfirm() async {
    final phone = _phoneController.text.trim();
    if (phone.isEmpty || phone.length < 10) {
      setState(() {
        _phoneError = 'Enter a valid phone number';
      });
      return;
    } else {
      setState(() {
        _phoneError = null;
      });
    }

    setState(() => _isLoading = true);
    await Future.delayed(const Duration(milliseconds: 350));
    if (!mounted) return;

    final groundProvider = Provider.of<GroundProvider>(context, listen: false);
    final bookingProvider = Provider.of<BookingProvider>(context, listen: false);

    final ground = groundProvider.selectedGround;
    final slot = bookingProvider.selectedSlot;
    final timeStr = slot != null ? '${slot.timeLabel} - 8 PM' : '7 PM - 8 PM';

    bookingProvider.createBooking(
      groundId: ground.id,
      groundName: ground.name,
      groundLocation: ground.location,
      date: bookingProvider.selectedDate,
      timeLabel: timeStr,
      totalPrice: ground.pricePerHour,
      playerName: _nameController.text.trim().isEmpty ? 'Player Name' : _nameController.text.trim(),
      playerPhone: phone,
      playersCount: _playersCount,
      note: _noteController.text.trim().isNotEmpty ? _noteController.text.trim() : null,
    );

    if (!mounted) return;
    setState(() => _isLoading = false);

    Navigator.pushReplacementNamed(context, AppRoutes.bookingConfirmed);
  }

  @override
  Widget build(BuildContext context) {
    final groundProvider = Provider.of<GroundProvider>(context);
    final bookingProvider = Provider.of<BookingProvider>(context);

    final ground = groundProvider.selectedGround;
    final selectedDate = bookingProvider.selectedDate;
    final slot = bookingProvider.selectedSlot;
    final dateStr = DateFormat('EEE, d MMM yyyy').format(selectedDate);
    final timeStr = slot != null ? '${slot.timeLabel} - 8 PM' : '7 PM - 8 PM';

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
          'Confirm booking',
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
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Summary card on top
                    BookingSummaryCard(
                      groundName: ground.name,
                      dateText: dateStr,
                      timeText: timeStr,
                      totalPrice: ground.pricePerHour,
                      isTicketReceipt: false,
                    ),
                    const SizedBox(height: 24),

                    // Full Name
                    CustomTextField(
                      label: 'Full name',
                      hintText: 'Your name',
                      controller: _nameController,
                    ),
                    const SizedBox(height: 18),

                    // Phone with validation
                    CustomTextField(
                      label: 'Phone',
                      hintText: 'Phone number',
                      controller: _phoneController,
                      keyboardType: TextInputType.phone,
                      errorText: _phoneError,
                      onChanged: (val) {
                        if (_phoneError != null) {
                          setState(() => _phoneError = null);
                        }
                      },
                    ),
                    const SizedBox(height: 18),

                    // Number of Players Stepper
                    const Text(
                      'Number of players',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      height: 56,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: AppColors.border),
                      ),
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          // Decrement button
                          IconButton(
                            icon: Container(
                              width: 32,
                              height: 32,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(color: AppColors.border),
                              ),
                              alignment: Alignment.center,
                              child: const Icon(Icons.remove, size: 16, color: AppColors.textPrimary),
                            ),
                            onPressed: _playersCount > 2
                                ? () => setState(() => _playersCount--)
                                : null,
                          ),

                          // Count value
                          Text(
                            '$_playersCount',
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: AppColors.textPrimary,
                            ),
                          ),

                          // Increment button
                          IconButton(
                            icon: Container(
                              width: 32,
                              height: 32,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(color: AppColors.border),
                              ),
                              alignment: Alignment.center,
                              child: const Icon(Icons.add, size: 16, color: AppColors.textPrimary),
                            ),
                            onPressed: _playersCount < 22
                                ? () => setState(() => _playersCount++)
                                : null,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),

                    // Note for owner
                    CustomTextField(
                      label: 'Note for the owner (optional)',
                      hintText: 'Anything we should know?',
                      controller: _noteController,
                      maxLines: 2,
                    ),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),
          ),

          // Bottom Bar: Total & Confirm booking button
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
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Total',
                        style: TextStyle(
                          fontSize: 13,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 2),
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
                  SizedBox(
                    width: 170,
                    child: CustomButton(
                      text: 'Confirm booking',
                      isLoading: _isLoading,
                      onPressed: _handleConfirm,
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
}
