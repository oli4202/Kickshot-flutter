import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../models/ground_model.dart';
import '../../providers/ground_provider.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/custom_text_field.dart';

class AdminAddGroundScreen extends StatefulWidget {
  const AdminAddGroundScreen({super.key});

  @override
  State<AdminAddGroundScreen> createState() => _AdminAddGroundScreenState();
}

class _AdminAddGroundScreenState extends State<AdminAddGroundScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _addressController = TextEditingController();
  final _priceController = TextEditingController();
  final _opensController = TextEditingController(text: '4 PM');
  final _closesController = TextEditingController(text: '12 AM');

  int _selectedSlotLength = 60; // 60 or 90
  bool _isLoading = false;

  @override
  void dispose() {
    _nameController.dispose();
    _addressController.dispose();
    _priceController.dispose();
    _opensController.dispose();
    _closesController.dispose();
    super.dispose();
  }

  void _handleSave() async {
    final name = _nameController.text.trim();
    final address = _addressController.text.trim();
    final price = int.tryParse(_priceController.text.trim());

    if (name.isEmpty || address.isEmpty || price == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fill all required ground details.')),
      );
      return;
    }

    setState(() => _isLoading = true);
    await Future.delayed(const Duration(milliseconds: 300));

    final newGround = GroundModel(
      id: 'ground_${DateTime.now().millisecondsSinceEpoch}',
      name: name,
      location: address,
      area: address.split(',').first.trim(),
      city: address.contains(',') ? address.split(',').last.trim() : 'Sylhet',
      pricePerHour: price,
      availableSlotsCount: 8,
      description: 'Brand new indoor turf with high quality synthetic turf, lighting and facilities.',
      features: ['5-a-side', 'Floodlights', 'Parking'],
      opens: _opensController.text.trim(),
      closes: _closesController.text.trim(),
      slotLengthMinutes: _selectedSlotLength,
    );

    if (!mounted) return;
    Provider.of<GroundProvider>(context, listen: false).addGround(newGround);
    setState(() => _isLoading = false);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${newGround.name} added successfully!'),
        backgroundColor: AppColors.primary,
      ),
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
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
          'Add ground',
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: AppColors.textPrimary,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Photo Upload Box (Dashed style)
              GestureDetector(
                onTap: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Image picker will be connected in Phase 2.')),
                  );
                },
                child: Container(
                  height: 150,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: const Color(0xFF9CA3AF),
                      width: 1.5,
                      style: BorderStyle.solid,
                    ),
                  ),
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: const [
                        Icon(
                          Icons.add,
                          size: 32,
                          color: AppColors.primary,
                        ),
                        SizedBox(height: 8),
                        Text(
                          'Add ground photo',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            color: AppColors.primary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Ground Name
              CustomTextField(
                label: 'Ground name',
                hintText: 'e.g. Your turf name',
                controller: _nameController,
              ),
              const SizedBox(height: 18),

              // Area / Address
              CustomTextField(
                label: 'Area / address',
                hintText: 'Area, city',
                controller: _addressController,
              ),
              const SizedBox(height: 18),

              // Price per hour & Slot length Row
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    flex: 5,
                    child: CustomTextField(
                      label: 'Price per hour',
                      hintText: '৳',
                      controller: _priceController,
                      keyboardType: TextInputType.number,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    flex: 6,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Slot length',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Expanded(
                              child: GestureDetector(
                                onTap: () => setState(() => _selectedSlotLength = 60),
                                child: Container(
                                  height: 52,
                                  decoration: BoxDecoration(
                                    color: _selectedSlotLength == 60
                                        ? AppColors.primary
                                        : Colors.white,
                                    borderRadius: BorderRadius.circular(26),
                                    border: Border.all(
                                      color: _selectedSlotLength == 60
                                          ? AppColors.primary
                                          : AppColors.border,
                                    ),
                                  ),
                                  alignment: Alignment.center,
                                  child: Text(
                                    '60 min',
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.bold,
                                      color: _selectedSlotLength == 60
                                          ? Colors.white
                                          : AppColors.textPrimary,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: GestureDetector(
                                onTap: () => setState(() => _selectedSlotLength = 90),
                                child: Container(
                                  height: 52,
                                  decoration: BoxDecoration(
                                    color: _selectedSlotLength == 90
                                        ? AppColors.primary
                                        : Colors.white,
                                    borderRadius: BorderRadius.circular(26),
                                    border: Border.all(
                                      color: _selectedSlotLength == 90
                                          ? AppColors.primary
                                          : AppColors.border,
                                    ),
                                  ),
                                  alignment: Alignment.center,
                                  child: Text(
                                    '90',
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.bold,
                                      color: _selectedSlotLength == 90
                                          ? Colors.white
                                          : AppColors.textPrimary,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),

              // Opens & Closes Row
              Row(
                children: [
                  Expanded(
                    child: CustomTextField(
                      label: 'Opens',
                      hintText: '4 PM',
                      controller: _opensController,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: CustomTextField(
                      label: 'Closes',
                      hintText: '12 AM',
                      controller: _closesController,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 36),

              // Action Buttons
              CustomButton(
                text: 'Save ground',
                isLoading: _isLoading,
                onPressed: _handleSave,
              ),
              const SizedBox(height: 12),
              CustomButton(
                text: 'Cancel',
                variant: ButtonVariant.secondary,
                onPressed: () => Navigator.pop(context),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}
