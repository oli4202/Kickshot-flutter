import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constants/app_colors.dart';
import '../../providers/explore_providers.dart';

class ZoneFilterBar extends ConsumerWidget {
  const ZoneFilterBar({super.key});

  static const zones = [
    'All',
    'Central (Kumarpara/Kazitula/Uposhohor)',
    'East (Tilagor/Shibganj/Major Tila)',
    'North (Airport Rd/Chowkidekhi/Tarapur)',
    'West (Subidbazar/Ghasitula/Technical Rd)',
    'South Surma (Boroikandi/Pirizpur/Bypass)',
    'Outer Sylhet (Bishwanath)',
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedZone = ref.watch(selectedZoneProvider);

    return SizedBox(
      height: 42,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: zones.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final zone = zones[index];
          final isSelected = selectedZone == zone;

          // Short label for readability
          String label = zone;
          if (zone.contains('(')) {
            final parts = zone.split('(');
            label = '${parts[0].trim()} · ${parts[1].replaceAll(')', '')}';
          }

          return FilterChip(
            selected: isSelected,
            label: Text(label),
            labelStyle: TextStyle(
              fontSize: 12,
              fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
              color: isSelected ? Colors.white : AppColors.textSecondary,
            ),
            backgroundColor: AppColors.surface,
            selectedColor: AppColors.primary,
            checkmarkColor: const Color(0xFF0F172A),
            showCheckmark: false,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
              side: BorderSide(
                color: isSelected ? AppColors.primary : AppColors.border,
              ),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            onSelected: (_) {
              ref.read(selectedZoneProvider.notifier).state = zone;
            },
          );
        },
      ),
    );
  }
}

