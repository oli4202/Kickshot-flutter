import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constants/app_colors.dart';
import '../../providers/explore_providers.dart';

class SearchAndAttributeBar extends ConsumerWidget {
  const SearchAndAttributeBar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedFormat = ref.watch(selectedFormatProvider);
    final selectedAttributes = ref.watch(selectedAttributesProvider);

    final attributes = [
      '5v5',
      '6v6',
      '7v7',
      'Open 24/7',
      '3G / Super-C Turf',
      'Female-Friendly Hours',
    ];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        children: [
          // Search Bar Widget
          SearchBar(
            hintText: 'Search turf name, road, or neighborhood...',
            hintStyle: WidgetStateProperty.all(
              const TextStyle(color: AppColors.textMuted, fontSize: 14),
            ),
            textStyle: WidgetStateProperty.all(
              const TextStyle(color: AppColors.textPrimary, fontSize: 14),
            ),
            leading: const Padding(
              padding: EdgeInsets.only(left: 8),
              child: Icon(Icons.search_rounded, color: AppColors.primary, size: 22),
            ),
            trailing: [
              if (ref.watch(searchQueryProvider).isNotEmpty)
                IconButton(
                  icon: const Icon(Icons.close_rounded, size: 18, color: AppColors.textSecondary),
                  onPressed: () {
                    ref.read(searchQueryProvider.notifier).state = '';
                  },
                ),
            ],
            backgroundColor: WidgetStateProperty.all(AppColors.surface),
            elevation: WidgetStateProperty.all(0),
            side: WidgetStateProperty.all(
              const BorderSide(color: AppColors.border),
            ),
            shape: WidgetStateProperty.all(
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            ),
            padding: WidgetStateProperty.all(
              const EdgeInsets.symmetric(horizontal: 12),
            ),
            onChanged: (value) {
              ref.read(searchQueryProvider.notifier).state = value;
            },
          ),
          const SizedBox(height: 12),

          // Quick Attribute Filter Chips
          SizedBox(
            height: 36,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: attributes.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final attr = attributes[index];
                final isFormat = attr == '5v5' || attr == '6v6' || attr == '7v7';
                final isSelected = isFormat
                    ? selectedFormat == attr
                    : selectedAttributes.contains(attr);

                return FilterChip(
                  selected: isSelected,
                  label: Text(attr),
                  labelStyle: TextStyle(
                    fontSize: 11,
                    fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                    color: isSelected
                        ? (attr == 'Female-Friendly Hours'
                            ? Colors.white
                            : const Color(0xFF0F172A))
                        : AppColors.textSecondary,
                  ),
                  backgroundColor: AppColors.surface,
                  selectedColor: attr == 'Female-Friendly Hours'
                      ? AppColors.femaleFriendlyPink
                      : AppColors.primary,
                  showCheckmark: false,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                    side: BorderSide(
                      color: isSelected
                          ? (attr == 'Female-Friendly Hours'
                              ? AppColors.femaleFriendlyPink
                              : AppColors.primary)
                          : AppColors.border,
                    ),
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  onSelected: (_) {
                    if (isFormat) {
                      ref.read(selectedFormatProvider.notifier).state =
                          selectedFormat == attr ? null : attr;
                    } else {
                      final current = Set<String>.from(selectedAttributes);
                      if (current.contains(attr)) {
                        current.remove(attr);
                      } else {
                        current.add(attr);
                      }
                      ref.read(selectedAttributesProvider.notifier).state = current;
                    }
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

